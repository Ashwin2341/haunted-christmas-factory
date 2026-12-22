extends SceneTree
## CPU-side soak for the six real layouts. No graphics, audio, input, disk saves or UI.
## Run the editor binary headless with --path . --script tests/profile.gd.
## Timings use the monotonic elapsed clock and include any OS scheduling delays.
const Brain := preload("res://scripts/brain.gd")
const Space := preload("res://scripts/space.gd")
const Player := preload("res://scripts/player.gd")
const Run := preload("res://scripts/run_state.gd")
const Quests := preload("res://scripts/quests.gd")
const Shots := preload("res://scripts/shots.gd")
const HZ := 60
const DT := 1.0 / HZ
const FRAMES := 300 * HZ

# The walker follows open corridors, pausing on some corners, with no puzzle solves.
const LOOP := [Vector2(-6.5,14),Vector2(-6.5,6.5),Vector2(-6.5,-6.5),
	Vector2(6.5,-6.5),Vector2(6.5,6.5),Vector2(6.5,14),Vector2(0,14)]
const ROOF := [Vector2(-11,15),Vector2(-11,-10),Vector2(11,-10),Vector2(11,15)]
var space: Space
var ai: Brain
var run: Run
var walker: Player
var quests: Quests
var shots := Shots.new()
var goals: Array
var point := 0
var pause := 0
var entries := 0
var retries := 0
var restarts := 0
var fired := 0
var setups_us := 0
var stage := 0
var states := {}
var ok := true

func _init() -> void:
	call_deferred("go")

func enter(phase: int) -> void:
	var begin := Time.get_ticks_usec()
	shots.clear()
	space = Space.new()
	space.setup(stage,run.flags)
	ai = Brain.new()
	ai.rng.seed = 5640 + stage * 100 + entries
	ai.setup(stage,space,space.route)
	if stage == 5:
		ai.start_boss(phase)
	walker = Player.new()
	walker.pos = space.start
	quests = Quests.new()
	quests.setup(run,space,ai)
	point = 0
	pause = 0
	entries += 1
	setups_us += Time.get_ticks_usec() - begin

func walk(frame: int) -> Array:
	var destination: Vector2 = goals[point]
	var before := walker.pos
	if pause > 0:
		pause -= 1
	elif before.distance_to(destination) < .13:
		point = (point + 1) % goals.size()
		pause = HZ if point % 3 == 1 else 0
	else:
		var input := before.direction_to(destination)
		var delta := walker.vector(input,point % 4 == 2,point % 4 == 3,DT)
		walker.pos = space.slide(before,delta)
	var dist := before.distance_to(walker.pos)
	walker.speed = dist * HZ
	walker.step -= dist
	var noises := []
	if dist > 0 and walker.step <= 0:
		walker.step = run.cfg.step_length
		noises.append(walker.noise(walker.pos,walker.stance,0))
	if frame % (8 * HZ) == 0:
		var landing := space.landing(walker.pos,before.direction_to(destination),run.cfg.throw)
		noises.append(walker.noise(landing,"throw",run.cfg.prop))
	return noises

func tick(frame: int) -> bool:
	run.grace = maxf(0.0,run.grace-DT)
	quests.tick(DT)
	var noises := walk(frame)
	var hero := Vector3(walker.pos.x,1.1,walker.pos.y)
	var harm := false
	for kind in shots.tick(DT,space,hero,Vector3.ZERO):
		if kind == "snow":
			if not space.safe(walker.pos):
				quests.penalty = run.cfg.penalty_time
				run.warmth = maxf(0.0,run.warmth - float(run.cfg.snow_hit))
		else:
			harm = true
	if quests.climate(DT,walker.pos):
		harm = true
	ai.tick(DT,walker.sensory(noises,Vector2.INF,Vector2.INF,false,space.safe(walker.pos)))
	for e: Dictionary in ai.events:
		if e.type == "hit":
			harm = true
		if e.type == "shoot":
			var src := Vector3(ai.pos.x,ai.height+1.62,ai.pos.y)
			var goal := Vector3(e.target.x,1.1,e.target.y)
			shots.add(MeshInstance3D.new(),src,src.direction_to(goal)*float(e.speed),e.kind,goal)
			fired += 1
	ai.events.clear()
	return harm and run.grace <= 0.0

func soak(index: int) -> void:
	stage = index
	goals = LOOP.duplicate()
	if stage == 0:
		goals = LOOP.slice(0,3) + [Vector2(11,-6.5)]
	elif stage == 5:
		goals = ROOF
	entries = 0
	retries = 0
	restarts = 0
	fired = 0
	setups_us = 0
	states.clear()
	run = Run.new()
	run.level = stage
	var phase := 1
	enter(phase)
	var timings := PackedInt64Array()
	var total := 0
	var over := 0
	var grids := 0
	var peak_grid := 0
	var peak_log := 0
	for frame in FRAMES:
		# Give each boss phase equal time, independently of damage or retries.
		if stage == 5 and frame == FRAMES / 2:
			phase = 2
			run = Run.new()
			run.level = stage
			enter(phase)
		var waiting := space.grid == null
		var t := Time.get_ticks_usec()
		var hit := tick(frame)
		var us := Time.get_ticks_usec() - t
		timings.append(us)
		total += us
		if us > 1000000.0 * DT:
			over += 1
		if waiting and space.grid != null:
			grids += 1
			peak_grid = maxi(us,peak_grid)
		peak_log = maxi(peak_log,ai.log.size())
		states[ai.state] = true
		if not ai.pos.is_finite() or peak_log > int(ai.shared.log_size) or (stage == 0 and not space.territory(ai.pos)) or (stage == 4 and space.safe(ai.pos)):
			ok = false
			printerr("FAIL %s at tick %d state %s pos %s" % [space.plan.title,frame,ai.state,ai.pos])
			break
		if hit:
			if run.lose():
				# Re-enter this test floor after the real third-life reset.
				restarts += 1
				run.level = stage
			else:
				retries += 1
			enter(phase)
	timings.sort()
	var n := timings.size()
	print("%s ticks=%d mean/p50/p95/p99/max(ms)=%.4f/%.3f/%.3f/%.3f/%.3f over16.67=%d gridTicks=%d gridPeakMs=%.3f" % [
		space.plan.title,n,total/(1000.0*n),timings[n/2]*.001,timings[int(n*.95)]*.001,
		timings[int(n*.99)]*.001,timings[n-1]*.001,over,grids,peak_grid*.001])
	print("  entries=%d meanSetupMs=%.3f retries=%d restarts=%d projectiles=%d peakLog=%d states=%s" % [
		entries,setups_us/(1000.0*entries),retries,restarts,fired,peak_log,", ".join(states.keys())])
	shots.clear()

func go() -> void:
	var start := Time.get_ticks_usec()
	for i in 6:
		soak(i)
		await process_frame
	print("Wall time %.3fs" % ((Time.get_ticks_usec()-start)*.000001))
	if ok:
		print("PASS 6 layouts, 108000 ticks, 30 simulated minutes with live AI and collision")
	quit(0 if ok else 1)
