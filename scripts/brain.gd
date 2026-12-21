extends RefCounted
## One planar brain per floor. All times are seconds. X,Y map to world X,Z.
## Tick only on simulation frames. Events are consumed by the caller, never scheduled
## as asynchronous callbacks. Changing state therefore invalidates a queued wind-up.

const DOG := 0
const CANDY := 1
const WOOD := 2
const ELF := 3
const SNOW := 4
const SANTA := 5
const NONE := Vector2.INF
const EPS := 0.000001

var pos: Vector2
var facing: Vector2
var height: float
var state: String
var progress: float
var speed: float
var cause: String
var last_known: Vector2
var timer: float
var log: Array[Dictionary] = []
var hp: int
var phase: int
var events: Array[Dictionary] = []
var attack_target: Vector2
var config: Dictionary
var shared: Dictionary
var rng := RandomNumberGenerator.new()
var age: float

var _index: int
var _world: RefCounted
var _path: Array[Vector2]
var _way: int
var _dir: int
var _duration: float
var _blocked: float
var _destination: Vector2
var _probe: Vector2
var _inspecting: Vector2
var _checks: Array[Vector2] = []
var _time_left: float
var _reveal: bool
var _cooldown: float
var _bump: bool
var _bait: Vector2
var _player: Vector2
var _ready: Dictionary
var _turn: float
var _previous: String
var _side: int

func setup(index: int, world: RefCounted, patrol: Array[Vector2]) -> void:
	assert(not patrol.is_empty())
	var tune: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))
	shared = tune.shared
	config = tune.actors[index]
	_index = index
	_world = world
	_path = patrol.duplicate()
	_way = 1 % _path.size()
	_dir = 1
	pos = _path[0]
	facing = pos.direction_to(_path[_way])
	if facing.is_zero_approx():
		facing = Vector2.DOWN
	height = 0.0
	speed = 0.0
	hp = 0
	phase = 0
	age = 0.0
	_cooldown = 0.0
	_blocked = 0.0
	_bump = false
	_reveal = false
	_side = 1
	last_known = NONE
	attack_target = NONE
	_destination = NONE
	_probe = NONE
	_inspecting = NONE
	_bait = NONE
	_player = NONE
	state = ""
	events.clear()
	log.clear()
	_checks.clear()
	_change("idle" if index == SANTA else "patrol", "floor entry")

func _change(next: String, why: String, seconds: float = 0.0) -> void:
	if next != state:
		log.append({"time": age, "from": state, "state": next, "cause": why, "position": pos})
		if log.size() > int(shared.log_size):
			log.pop_front()
	cause = why
	state = next
	timer = seconds
	_duration = seconds
	progress = 0.0
	_blocked = 0.0

func _advance(dt: float) -> bool:
	timer = maxf(0.0, timer - dt)
	if timer < EPS:
		timer = 0.0
	progress = (1.0 - timer / _duration) if _duration > 0.0 else 0.0
	return timer == 0.0

func _cue(sound: String, text: String) -> void:
	events.append({"type": "cue", "sound": sound, "text": text})

func _shoot(kind: String, target: Vector2) -> void:
	events.append({"type": "shoot", "kind": kind, "target": target, "speed": float(config.projectile)})

func _clear(at: Vector2) -> bool:
	return bool(_world.call("clear", pos, at))

func _inside(at: Vector2) -> bool:
	return bool(_world.call("territory", at))

func _safe(at: Vector2) -> bool:
	return bool(_world.call("safe", at))

func _face(at: Vector2) -> void:
	if not pos.is_equal_approx(at):
		facing = pos.direction_to(at)

func visible(at: Vector2) -> bool:
	if float(config.sight) <= 0.0 or pos.distance_to(at) > float(config.sight):
		return false
	if pos != at and facing.dot(pos.direction_to(at)) < cos(deg_to_rad(float(shared.fov) * 0.5)) - EPS:
		return false
	return _clear(at)

func hears(noise: Dictionary) -> bool:
	if _index == DOG or _index == SANTA:
		return false
	var kind: String = noise.type
	var at: Vector2 = noise.pos
	var radius: float
	if config.hearing.has(kind):
		radius = config.hearing[kind]
	elif kind in ["throw", "impact", "door"]:
		radius = float(noise.get("radius", shared.prop))
	else:
		return false
	if not _clear(at):
		radius *= float(shared.muffled)
	return pos.distance_to(at) <= radius

func _move(to: Vector2, rate: float, dt: float, look: bool = true) -> bool:
	if pos.distance_to(to) <= float(shared.close):
		return true
	var old := pos
	var step: Vector2 = _world.call("navigate", pos, to, rate * dt)
	if _index == SNOW and _safe(step) and not _safe(pos):
		step = pos
	if _index == DOG and state != "bait" and _inside(pos) and not _inside(step):
		step = pos
	if _bump and step.distance_to(_player) < float(config.avoid) and step.distance_to(_player) <= pos.distance_to(_player):
		var away := pos - _player
		if away.is_zero_approx():
			away = -facing
		var aside := away.normalized().rotated(1.25 * _dir)
		step = _world.call("navigate", pos, pos + aside * float(config.avoid), rate * dt)
	if step.is_equal_approx(old):
		_blocked += dt
	else:
		_blocked = 0.0
		if look:
			_face(step)
		pos = step
		speed = old.distance_to(pos) / maxf(dt, EPS)
	return pos.distance_to(to) <= float(shared.close)

func _next_point() -> void:
	if _index == DOG:
		_way = (_way + rng.randi_range(1, maxi(1, _path.size() - 1))) % _path.size()
	else:
		if rng.randf() < float(shared.reverse_chance):
			_dir *= -1
		_way = posmod(_way + _dir, _path.size())

func _resume(why: String) -> void:
	last_known = NONE
	attack_target = NONE
	_reveal = false
	_checks.clear()
	_change("return", why)

func _patrol(dt: float) -> void:
	if state in ["idle", "listen"]:
		facing = facing.rotated(float(shared.scan) * dt * _dir)
		if _advance(dt):
			_resume("quiet again")
		return
	if not _move(_path[_way], config.patrol, dt) and _blocked < float(shared.repath):
		return
	var returning := state == "return"
	_next_point()
	_blocked = 0.0
	if _index == WOOD and not returning:
		_change("listen", "listening for movement", config.listen)
		_cue("wood", "Wooden joints click. Listening…")
	elif _index != DOG and not returning and rng.randf() < float(shared.idle_chance):
		_change("idle", "checking gifts" if _index == ELF else "looking around", rng.randf_range(shared.idle_min, shared.idle_max))
	else:
		_change("patrol", "following route")

func _search(why: String) -> void:
	_change("search", why, config.search)
	_destination = last_known
	_checks.clear()
	_inspecting = NONE
	if _index == ELF:
		var hides: Array = _world.get("hides")
		for point: Vector2 in hides:
			if point.distance_to(last_known) <= float(shared.inspection_radius):
				_checks.append(point)
		_checks.sort_custom(func(a: Vector2, b: Vector2) -> bool:
			return a.distance_squared_to(last_known) < b.distance_squared_to(last_known))

func _look_around(dt: float) -> void:
	if _advance(dt):
		_resume("search expired")
		return
	if not _checks.is_empty():
		_inspecting = _checks[0]
		if pos.distance_to(_inspecting) <= float(shared.inspection_distance) and _clear(_inspecting):
			_checks.pop_front()
			_face(_inspecting)
			_time_left = timer
			_change("inspect", "checking hiding place", config.inspect)
			_cue("paper", "The Elf checks a hiding place")
		elif _blocked >= float(shared.repath):
			_checks.pop_front()
			_blocked = 0.0
		else:
			_move(_inspecting, config.patrol, dt)
		return
	if _move(_destination, config.patrol, dt) or _blocked > float(shared.repath):
		_destination = last_known + Vector2.RIGHT.rotated(rng.randf() * TAU) * float(shared.search_radius)
		_blocked = 0.0

func _inspect(dt: float, p: Dictionary) -> void:
	if not _advance(dt):
		return
	if p.hidden and Vector2(p.hide_pos).distance_to(_inspecting) < float(shared.close):
		_reveal = true
		_contact("found in hiding place")
		return
	_change("search", "empty hiding place", _time_left)

func _investigate(dt: float) -> void:
	if _advance(dt):
		if _index == WOOD:
			_change("listen", "last sound faded", config.listen)
		elif _index == ELF:
			_search("checking noise source")
		else:
			_resume("no more evidence")
		return
	if _move(last_known, config.chase, dt):
		facing = facing.rotated(float(shared.scan) * dt * _dir)

func _hear(noises: Array) -> void:
	var time := -INF
	var heard := NONE
	var reason := ""
	for n: Dictionary in noises:
		if float(n.time) >= time and hears(n):
			time = n.time
			heard = n.pos
			reason = n.type
	if heard != NONE:
		last_known = heard
		_face(heard)
		_change("investigate", "heard " + reason, config.investigate)

func _contact(why: String) -> void:
	attack_target = _player
	_face(attack_target)
	_change("attack", why, shared.windup)
	var sound := ["growl", "clink", "wood", "paper", "snow"][_index] as String
	_cue(sound, "Incoming strike")

func _finish_contact(dt: float, allowed: bool) -> void:
	if not allowed:
		_resume("strike cancelled")
	elif _advance(dt):
		events.append({"type": "hit"})
		_resume("contact")

func _hunter(dt: float, p: Dictionary) -> void:
	var visible_now := not bool(p.hidden) and visible(_player)
	var near := pos.distance_to(_player) <= float(shared.reach) and _clear(_player)
	if state == "attack":
		if _reveal:
			near = bool(p.hidden) and Vector2(p.hide_pos).distance_to(_inspecting) < float(shared.close)
		elif bool(p.hidden) or (_index == WOOD and not bool(p.moving)):
			near = false
		_finish_contact(dt, near)
		return
	if state == "inspect":
		_inspect(dt, p)
		return
	if _index == SNOW and state == "throw":
		_wind_throw(dt, visible_now)
		return
	if visible_now:
		last_known = _player
		if state != "chase":
			_change("chase", "sighted")
	elif state == "chase":
		_search("lost sight")
	if not visible_now:
		_hear(p.noises)
	if near and not bool(p.hidden) and _index != SNOW:
		if (_index == WOOD and bool(p.moving)) or visible_now:
			_contact("within reach")
			return
	match state:
		"chase":
			if _index == SNOW:
				_snow(dt)
			else:
				_move(last_known, config.chase, dt)
		"investigate": _investigate(dt)
		"search": _look_around(dt)
		_: _patrol(dt)


func distract(at: Vector2) -> void:
	if _index != DOG:
		return
	_bait = at
	last_known = NONE
	attack_target = NONE
	_face(at)
	_change("bait", "meatloaf landed")
	_cue("growl", "All three heads turn")

func _guard(dt: float, p: Dictionary) -> void:
	if state == "bait":
		if _move(_bait, config.patrol, dt):
			_change("eat", "eating meatloaf", config.eat)
			_cue("eat", "Cerberus is eating")
		return
	if state == "eat":
		if _advance(dt):
			events.append({"type": "bait_end"})
			_cue("growl", "Cerberus guards again")
			_resume("finished eating")
		else:
			return
	var trespass := not bool(p.hidden) and _inside(_player)
	var catchable := trespass and pos.distance_to(_player) <= float(shared.reach) and _clear(_player)
	if state == "attack":
		_finish_contact(dt, catchable)
		return
	if trespass:
		last_known = _player
		if state != "chase":
			_change("chase", "territory crossed")
			_cue("growl", "You crossed the line")
		if catchable:
			_contact("guarding")
		else:
			_move(_player, config.chase, dt)
	else:
		if state == "chase":
			_resume("left territory")
		_patrol(dt)

func lure_oven() -> void:
	if _index == CANDY and state not in ["dead", "core"]:
		last_known = _world.get("oven")
		_face(last_known)
		_change("lure", "impact at oven")

func _oven(dt: float) -> void:
	if state == "core":
		if _advance(dt):
			_resume("core closed")
		return
	var oven: Vector2 = _world.get("oven")
	if _move(oven, config.chase, dt) or pos.distance_to(oven) <= float(config.oven_distance) and _clear(oven):
		_face(_player)
		_change("core", "oven heat", config.core)
		_cue("crackle", "Glowing chest exposed")

func _music(dt: float) -> void:
	var speaker: Vector2 = _world.get("speaker")
	if state != "music":
		_reveal = false
		attack_target = NONE
		last_known = NONE
		_change("music", "carol playing", config.to_speaker)
		_cue("music", "The Elf follows the music")
	var rate := minf(float(config.patrol), pos.distance_to(speaker) / maxf(timer, dt))
	_advance(dt)
	_move(speaker, rate, dt)
	_face(speaker)

func _glue(at: Vector2) -> bool:
	if at != NONE and absf(at.x - pos.x) <= 1.0 and absf(at.y - pos.y) <= 1.0:
		_change("trapped", "glued legs")
		speed = 0.0
		events.append({"type": "trapped"})
		_cue("wood", "Both boots stuck")
		return true
	return false

func _snow(dt: float) -> void:
	var distance := pos.distance_to(_player)
	var toward := pos.direction_to(_player)
	if toward.is_zero_approx():
		toward = facing
	_face(_player)
	if distance < float(config.min):
		var back := pos - toward * float(config.sidestep)
		_move(back, config.chase, dt, false)
		if speed < float(config.back_min) and distance <= float(shared.reach):
			_contact("cornered swipe")
	elif distance > float(config.max):
		_move(_player, config.chase, dt)
	elif _cooldown <= 0.0:
		attack_target = last_known
		_change("throw", "packing snow", config.windup)
		_cue("snow", "Snowball incoming")
	else:
		_move(pos + toward.orthogonal() * _side * float(config.sidestep), config.chase, dt, false)

func _wind_throw(dt: float, seen: bool) -> void:
	if timer > float(config.lock) + EPS and seen:
		attack_target = _player
		last_known = _player
		_face(_player)
	if _advance(dt):
		_shoot("snow", attack_target)
		_cooldown = config.cooldown
		_side *= -1
		if seen:
			_change("chase", "repositioning")
		else:
			_search("last known target")

func _die(why: String) -> void:
	_change("dead", why)
	attack_target = NONE
	speed = 0.0
	events.append({"type": "defeat"})

func melt() -> void:
	if _index == SNOW and state != "dead":
		_die("torch heat")

func shoot(core: bool) -> bool:
	if state in ["dead", "trapped", "crash"]:
		return false
	if _index == CANDY:
		if state == "core" and core:
			_die("core shattered")
			return true
		_cue("clink", "Candy bounced off")
		if state not in ["core", "lure", "attack"] and _player != NONE:
			last_known = _player
			_face(_player)
			_change("investigate", "slingshot noise", config.investigate)
		return false
	if _index != SANTA or phase == 0:
		return false
	hp = maxi(0, hp - int(config.air_damage if phase == 1 else config.ground_damage))
	if phase == 1 and hp <= int(config.threshold):
		hp = config.threshold
		_change("crash", "sleigh breaking", config.crash_time)
		events.append({"type": "crash"})
		_cue("crash", "The sleigh breaks apart")
		_destination = pos
		_start_height = height
		_land = _path[0]
		for anchor: Vector2 in _path:
			if pos.distance_squared_to(anchor) < pos.distance_squared_to(_land):
				_land = anchor
	elif hp == 0:
		_die("storm ending")
	return true

func tick(dt: float, p: Dictionary) -> void:
	speed = 0.0
	if state in ["dead", "trapped"] or dt <= 0.0:
		return
	age += dt
	_player = p.pos
	_bump = _index == WOOD and not bool(p.moving) and not bool(p.hidden)
	_cooldown = maxf(0.0, _cooldown - dt)
	if _index == DOG:
		_guard(dt, p)
		return
	if _index == SANTA:
		if phase > 0:
			_boss(dt)
		return
	if _index == WOOD and _glue(p.glue):
		return
	if bool(p.safe):
		if state not in ["patrol", "idle", "return", "listen"]:
			_resume("protected player")
		_patrol(dt)
		return
	if _index == ELF:
		if bool(p.music):
			_music(dt)
			return
		if state == "music":
			last_known = pos
			_search("music stopped")
	if _index == CANDY and state in ["lure", "core"]:
		_oven(dt)
		return
	_hunter(dt, p)
	if _index == WOOD:
		_glue(p.glue)


var _land: Vector2
var _current_attack: String
var _start_height: float

func start_boss(start_phase: int) -> void:
	if _index != SANTA or state == "dead":
		return
	pos = _path[0]
	_enter_phase(start_phase)

func _enter_phase(value: int) -> void:
	phase = value
	height = float(config.height) if phase == 1 else 0.0
	hp = int(config.hp) if phase == 1 else int(config.threshold) - int(config.crash_damage)
	_turn = rng.randf_range(config.turn_min, config.turn_max)
	_ready = {}
	_previous = ""
	_current_attack = ""
	attack_target = NONE
	_change("orbit", "sleigh arriving" if phase == 1 else "on foot", config.entry_grace)

func _choose_attack() -> String:
	var moves: Array = ["barrage", "dive", "tracking"] if phase == 1 else ["normal", "strong"]
	var available: Array[String] = []
	for attack: String in moves:
		if age >= float(_ready.get(attack, 0.0)) and (phase == 2 or attack != _previous):
			available.append(attack)
	if available.is_empty():
		return ""
	return available[rng.randi_range(0, available.size() - 1)]

func _start_attack(action: String) -> void:
	_current_attack = action
	attack_target = _player
	_face(_player)
	_change("dive_warn" if action == "dive" else action, "preparing " + action, config.windups[action])
	match action:
		"barrage": _cue("sleigh", "Barrage! Move behind cover")
		"dive": _cue("dive", "Sleigh diving! Sidestep")
		"tracking": _cue("sleigh", "Tracking your position")
		"normal": _cue("snow", "Incoming snowball")
		"strong": _cue("impact", "Heavy throw! Wide blast")

func _fire_boss() -> void:
	var action := _current_attack
	_ready[action] = age + float(config.cooldowns[action])
	_previous = action
	if action == "dive":
		_change("dive", "swooping")
		return
	if action == "barrage":
		var count := int(config.barrage_count)
		for i in range(count):
			var angle := (i - (count - 1) * 0.5) * deg_to_rad(config.spread)
			_shoot("barrage", pos + (attack_target - pos).rotated(angle))
	else:
		_shoot(action, attack_target)
	_change("recover", "after " + action, config.flight_recovery if phase == 1 else config.recovery)

func _roof_clamp(point: Vector2) -> Vector2:
	var extents := Vector2.ONE * float(config.roof_edge)
	var result := point.clamp(-extents, extents)
	var tree := Vector2(float(config.tree_x), float(config.tree_z))
	var trunk := float(config.tree_clearance)
	if result.distance_to(tree) < trunk:
		var away := tree.direction_to(result)
		if away.is_zero_approx():
			away = Vector2.DOWN
		result = (tree + away * trunk).clamp(-extents, extents)
	return result

func _circle(dt: float) -> void:
	_turn -= dt
	if _turn <= 0.0:
		_side *= -1
		_turn = rng.randf_range(config.turn_min, config.turn_max)
	var airborne := phase == 1
	var nearest := float(config.near_air if airborne else config.near_ground)
	var farthest := float(config.far_air if airborne else config.far_ground)
	var distance := pos.distance_to(_player)
	var aim := pos.direction_to(_player)
	if aim.is_zero_approx():
		aim = Vector2.DOWN
	var wish := aim.orthogonal() * _side
	if distance < nearest:
		wish -= aim
	elif distance > farthest:
		wish += aim
	if airborne:
		var step := _roof_clamp(pos + wish.normalized() * float(config.flight) * dt)
		if step.distance_to(pos) < float(config.flight) * dt * 0.5:
			_side *= -1
			step = _roof_clamp(pos + aim * float(config.flight) * dt)
		speed = pos.distance_to(step) / dt
		pos = step
	else:
		if not _clear(_player):
			_move(_player, config.patrol, dt, false)
		else:
			_move(_roof_clamp(pos + wish.normalized() * float(config.stride)), config.patrol, dt, false)
		if _blocked > float(shared.repath):
			_side *= -1
			_blocked = 0.0
	_face(_player)

func _dive(dt: float) -> void:
	var step := pos.move_toward(attack_target, float(config.dive_speed) * dt)
	speed = pos.distance_to(step) / dt
	pos = step
	var distance := pos.distance_to(attack_target)
	var descent := clampf(distance / float(config.dive_start), 0.0, 1.0)
	height = lerpf(config.dive_height, config.height, descent)
	progress = 1.0 - descent
	var hit := pos.distance_to(_player) <= float(config.dive_contact) and height <= float(shared.reach) and _clear(_player)
	if hit:
		events.append({"type": "hit"})
	if hit or distance < EPS:
		_start_height = height
		_change("pull_up", "leaving dive", config.pull_up)

func _crash(dt: float) -> void:
	var landed := _advance(dt)
	pos = _destination.lerp(_land, progress)
	height = _start_height * (1.0 - progress * progress)
	if landed:
		_enter_phase(2)
		events.append({"type": "ground"})

func _boss(dt: float) -> void:
	match state:
		"crash": _crash(dt)
		"dive": _dive(dt)
		"pull_up":
			if _advance(dt):
				_change("orbit", "airborne again", config.flight_recovery)
				height = config.height
			else:
				height = lerpf(_start_height, float(config.height), progress)
				_circle(dt)
		"recover":
			if _advance(dt):
				_change("orbit", "recovered")
		"orbit":
			_circle(dt)
			if _advance(dt) and (phase == 1 or _clear(_player)):
				var next := _choose_attack()
				if next != "":
					_start_attack(next)
		"barrage", "tracking", "dive_warn", "normal", "strong":
			if state == "tracking":
				attack_target = _player
				_face(attack_target)
			if _advance(dt):
				_fire_boss()

