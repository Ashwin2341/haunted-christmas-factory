extends RefCounted
## Scene-free deterministic exercises against the same brain used on every floor.
const Brain := preload("res://scripts/brain.gd")

class Room extends RefCounted:
	var hides: Array[Vector2] = [Vector2(3, 0)]
	var speaker := Vector2(-8, 0)
	var oven := Vector2(4, 0)
	var wall := false
	var candle := false
	var blocked := false
	func clear(_a: Vector2, _b: Vector2) -> bool:
		return not wall
	func navigate(a: Vector2, b: Vector2, d: float) -> Vector2:
		return a if blocked else a.move_toward(b, d)
	func territory(at: Vector2) -> bool:
		return at.length() <= 6.0 and at.y >= 0.0
	func safe(at: Vector2) -> bool:
		return candle and at.distance_to(Vector2(3.5, 0)) <= 3.0

var world: Room
var brain: Brain
var player: Dictionary

func _setup(index: int) -> void:
	world = Room.new()
	brain = Brain.new()
	brain.rng.seed = 416
	var route: Array[Vector2] = [Vector2.ZERO, Vector2(5, 0), Vector2(0, 4)]
	brain.setup(index, world, route)
	player = {"pos": Vector2(3, 0), "moving": false, "hidden": false,
		"hide_pos": Vector2(3, 0), "safe": false, "glue": Vector2.INF, "noises": [], "music": false}

func _frames(frames: int) -> void:
	for i in range(frames):
		brain.tick(1.0 / 60.0, player)
		player.noises = []

func _until(desired: String, limit: int = 600) -> void:
	var frames := 0
	while brain.state != desired and frames < limit:
		_frames(1)
		frames += 1
	assert(brain.state == desired, str("Expected ", desired, ", got ", brain.state, " / ", brain.cause))

func _count(event: String) -> int:
	var n := 0
	for item: Dictionary in brain.events:
		if item.type == event:
			n += 1
	return n

func _noise(kind: String, x: float) -> Dictionary:
	return {"pos": Vector2(x, 0), "time": brain.age, "type": kind, "radius": 20.0}

func shared_ai() -> void:
	for i in [1, 2, 3, 4]:
		_setup(i)
		assert(brain.visible(Vector2(1,0)) == (i != 2))
		assert(not brain.visible(Vector2(-1,0)))
		if i != 2:
			var range_m: float = brain.config.sight
			assert(brain.visible(Vector2(range_m,0)))
			assert(not brain.visible(Vector2(range_m+0.05,0)))
			assert(brain.visible(Vector2.RIGHT.rotated(deg_to_rad(54.9))))
			assert(not brain.visible(Vector2.RIGHT.rotated(deg_to_rad(55.1))))
		for key: String in brain.config.hearing:
			var radius: float = brain.config.hearing[key]
			assert(brain.hears(_noise(key, radius - 0.01)))
			assert(not brain.hears(_noise(key, radius + 0.01)))
			world.wall = true
			assert(brain.hears(_noise(key, radius / 2.0 - 0.01)))
			assert(not brain.hears(_noise(key, radius / 2.0 + 0.01)))
			assert(not brain.visible(Vector2.RIGHT))
			world.wall = false
	_setup(1)
	_frames(1)
	assert(brain.state == "chase")
	var seen: Vector2 = brain.last_known
	world.wall = true
	player.pos = Vector2(3, -2)
	_frames(1)
	assert(brain.state == "search" and brain.last_known == seen)
	_frames(598)
	assert(brain.state == "search" and brain.last_known == seen)
	_frames(1)
	assert(brain.state == "return" and brain.last_known == Vector2.INF)
	assert(brain.log.back().cause == "search expired")
	_setup(3)
	player.pos = Vector2(1, 0)
	_frames(1)
	assert(brain.state == "attack")
	_frames(23)
	assert(_count("hit") == 0)
	player.music = true
	_frames(100)
	assert(brain.state == "music" and _count("hit") == 0)
	player.music = false
	player.pos = Vector2(100, 20)
	_frames(1)
	assert(brain.state == "search")
	for i in [1, 3]:
		_setup(i)
		_frames(1)
		player.hidden = true
		_frames(61)
		if i == 1:
			assert(brain.state == "search")
			_frames(650)
			assert(_count("hit") == 0)
		else:
			assert(brain.state == "inspect")
			_until("attack")
			_frames(24)
			assert(_count("hit") == 1)
	_setup(3)
	_frames(1)
	player.hidden = true
	_until("inspect")
	_frames(70)
	player.music = true
	_frames(200)
	assert(brain.state == "music" and _count("hit") == 0)
	_setup(3)
	_frames(1)
	player.hidden = true
	_until("inspect")
	player.hidden = false
	player.pos = Vector2(100, 50)
	_frames(120)
	assert(brain.state == "search" and brain.timer > 18.0 and _count("hit") == 0)
	print("PASS brain perception, last sighting, noise radii, inspection and attack interruption")

func basement() -> void:
	_setup(0)
	player.pos = Vector2(1, 0)
	_frames(1)
	assert(brain.state == "attack")
	brain.distract(Vector2(1, 1))
	assert(brain.state == "bait")
	_until("eat")
	assert(is_equal_approx(brain.timer, 12.0))
	_frames(719)
	assert(brain.state == "eat" and _count("hit") == 0)
	player.pos = Vector2(0, -1)
	_frames(1)
	assert(_count("bait_end") == 1 and brain.state != "eat")
	_frames(2000)
	assert(_count("hit") == 0 and world.territory(brain.pos))
	player.pos = brain.pos
	_frames(25)
	assert(_count("hit") == 1)
	print("PASS guardian territory, cancellable attack and full eating window")

func middle() -> void:
	_setup(1)
	_frames(1)
	assert(not brain.shoot(true))
	brain.lure_oven()
	_until("core")
	assert(not brain.shoot(false))
	_frames(179)
	assert(brain.state == "core")
	_frames(1)
	assert(not brain.shoot(true))
	brain.lure_oven()
	_until("core")
	assert(brain.shoot(true))
	assert(not brain.shoot(true) and _count("defeat") == 1)
	_setup(2)
	player.pos = Vector2(0.1, 0)
	assert(brain.hears(_noise("throw", 24.0)))
	assert(not brain.hears(_noise("throw", 26.0)))
	assert(not brain.hears(_noise("machine", 0.1)))
	_frames(400)
	assert(_count("hit") == 0)
	_setup(2)
	player.pos = Vector2(-1,0)
	player.noises = [_noise("throw", 7.0)]
	player.glue = Vector2(4, 0)
	_frames(1)
	assert(brain.state == "investigate" and brain.last_known == Vector2(7, 0))
	_frames(90)
	assert(brain.state == "trapped" and _count("trapped") == 1 and _count("hit") == 0)
	_setup(2)
	player.pos = Vector2(1, 0)
	player.moving = true
	_frames(1)
	assert(brain.state == "attack")
	player.moving = false
	_frames(25)
	assert(_count("hit") == 0)
	print("PASS single core hit, blind listening, safe silence, glue override")

func winter() -> void:
	_setup(4)
	player.pos = Vector2(8, 0)
	_frames(1)
	assert(brain.state == "throw")
	_frames(48)
	player.pos = Vector2(8, 2)
	_frames(24)
	assert(_count("shoot") == 1 and brain.events.back().target == Vector2(8, 0))
	_setup(4)
	player.pos = Vector2(8, 0)
	_frames(10)
	player.safe = true
	world.candle = true
	_frames(120)
	assert(_count("shoot") == 0 and not world.safe(brain.pos))
	_setup(4)
	player.pos = Vector2(8, 0)
	_frames(41)
	brain.melt()
	brain.melt()
	_frames(200)
	assert(_count("shoot") == 0 and _count("defeat") == 1)
	_setup(5)
	assert(not brain.shoot(true))
	brain.start_boss(1)
	assert(brain.hp == 120)
	brain.shoot(false)
	brain.start_boss(1)
	assert(brain.hp == 120)
	for i in range(5):
		assert(brain.shoot(false))
	assert(brain.hp == 60 and brain.state == "crash" and not brain.shoot(false))
	_frames(150)
	assert(brain.hp == 30 and brain.phase == 2 and _count("ground") == 1)
	brain.shoot(false)
	brain.start_boss(2)
	assert(brain.hp == 30 and brain.height == 0.0)
	for i in range(3):
		assert(brain.shoot(false))
	assert(brain.hp == 0 and brain.state == "dead")
	assert(_count("crash") == 1 and _count("defeat") == 1)
	_setup(5)
	brain.start_boss(1)
	var previous := ""
	var seen: Dictionary = {}
	for i in range(4200):
		var was := brain.state
		_frames(1)
		if brain.state != was and brain.state in ["barrage", "dive_warn", "tracking"]:
			assert(previous != brain.state)
			previous = brain.state
			seen[brain.state] = true
	assert(seen.size() == 3)
	print("PASS safe candles, frozen aim, torch, all airborne choices, crash and phase retries")

func run() -> void:
	shared_ai()
	basement()
	middle()
	winter()

