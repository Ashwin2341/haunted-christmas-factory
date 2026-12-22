extends RefCounted
## Headless acceptance route. Commands enter through the same run, interaction,
## movement and shot handlers as play. The bot can read the grid and enemy position.
const Game:=preload("res://scripts/game.gd")
const DT:=1.0/60.0
var g:Game
var problem:=""
var metres:=0.0
var count:=0
var clock:=0
var last:=""
var grid:AStarGrid2D

func demand(ok:bool,label:String)->void:
	if not ok and problem.is_empty():
		problem=label
		print("FAIL ",label,"  ",last," player ",g.pl.pos," enemy ",g.ai.pos," ",g.ai.state," mode ",g.ui.mode," ",g.q.message)
func frames(n:int)->void:
	for k in n:
		if not problem.is_empty():return
		var old:=g.pl.pos
		var floor_id:=g.world.index
		g._physics_process(DT)
		if floor_id==g.world.index:metres+=old.distance_to(g.pl.pos)
		clock+=1
		demand(g.ui.mode not in ["retry","over"],"caught")

func face(pt:Vector2,h:float=1.62)->void:
	g.pl.yaw=-Vector2.UP.angle_to(g.pl.pos.direction_to(pt))
	g.pl.pitch=atan2(h-g.pl.eye,g.pl.pos.distance_to(pt))
	g.sync(0)

func map_floor()->void:
	var zones:=g.world.candles
	g.world.candles=[]
	g.world.bake()
	grid=g.world.grid
	g.world.grid=null
	g.world.candles=zones
	g.ai.rng.seed=175+g.run.level

func path_to(pt:Vector2)->PackedVector2Array:
	return grid.get_point_path(Vector2i((g.pl.pos*2).round()),Vector2i((pt*2).round()))

func walk(route:PackedVector2Array)->void:
	if not problem.is_empty():return
	demand(not route.is_empty(),"no route")
	Input.action_press("forward")
	Input.action_press("run")
	for goal:Vector2 in route:
		for t in 16:
			if problem!="" or g.pl.pos.distance_to(goal)<.062:break
			g.pl.yaw=-Vector2.UP.angle_to(g.pl.pos.direction_to(goal))
			frames(1)
			if g.film!="":break
		if problem!="" or g.film!="":break
		demand(g.pl.pos.distance_to(goal)<.13,"blocked at "+str(goal))
	Input.action_release("run")
	Input.action_release("forward")

func visit(id:String)->void:
	if problem!="":return
	last=id
	var pt:Vector2=g.world.items[id]
	var route:=PackedVector2Array()
	var best:=INF
	for dx in range(-4,5):
		for dz in range(-4,5):
			var at:=((pt*2).round()+Vector2(dx,dz))*.5
			var d:=at.distance_to(pt)
			if d<1.0 or d>1.83 or not g.world.walkable(at,.34):continue
			if id=="return" and at.y>=-2:continue
			if id=="key" and g.ai.facing.dot(g.ai.pos.direction_to(at))>-.25:continue
			var cost:=g.pl.pos.distance_to(at)+absf(d-1.3)
			if cost>=best or g.world.nearby(at,at.direction_to(pt),g.choices)!=id:continue
			var path:=path_to(at)
			if path.is_empty():continue
			route=path
			best=cost
	walk(route)
	if problem!="":return
	face(pt)
	demand(g.focus==id,"cannot focus "+id+" saw "+g.focus)
	if problem!="":return
	g.interact(g.focus)
	if id in ["box","dial","wires","keypad"]:g._command("submit",{"box":"3725","dial":"0123","wires":"312","keypad":g.run.code}[id])
	if g.ui.mode=="note":g._command("resume")
	demand(not g.q.failed,id+" "+g.q.message)
	if id in ["kitchen","door","return"]:map_floor()
	count+=1

func visit_all(ids:Array)->void:
	for id:String in ids:visit(id)

func ride()->void:
	if problem!="":return
	var next:=g.run.level+1
	visit("lift")
	if problem!="":return
	demand(g.film=="lift" and g.archive.restore().level==next,"lift checkpoint")
	g.frame(g.run.cfg.lift_time)
	demand(g.world.index==next and g.run.lives==3 and g.ui.mode=="play","arrival")
	map_floor()
	print("Arrived ",g.world.plan.title," at ",clock/60.0," s")

func start()->void:
	g.ui.settings.shake=false
	g.ui.settings.flash=false
	g.ui.settings.captions=true
	g.audio.volumes({"music":0,"effects":0,"voice":0})
	g._command("new")
	for beat in 4:g.frame(5)
	demand(g.ui.mode=="play" and g.run.level==0,"opening")
	map_floor()
	visit_all(["draw1","draw2","draw3","draw4","box","kitchen","drawer","fridge","stove","dial","fuse","hint"])
	if problem!="":return
	walk(path_to(Vector2(5,-7)))
	face(Vector2(11,-7))
	g.toss()
	frames(40)
	demand(g.ai.state in ["eat","bait"],"bait")
	visit_all(["door","book","part1","tiny","part2","part3","part4","part5","note"])
	frames(900)
	demand(g.ai.state!="eat","guard resumed")
	visit_all(["return","switch","switch"])
	ride()

func sweets()->void:
	visit_all(["ovenhint","frame","band","pliers","handle","bench","candy"])
	if problem!="":return
	walk(path_to(Vector2(7,3)))
	face(g.world.items.oven)
	g.toss()
	for t in 550:
		frames(1)
		if problem!="" or g.ai.state=="core":break
	demand(g.ai.state=="core","no core")
	face(g.ai.pos,g.run.cfg.hit_height)
	g.fire()
	frames(18)
	demand(g.run.has("defeated"),"chest hit")
	visit_all(["vial","diagram","wires","lever"])
	ride()

func factory()->void:
	visit_all(["gluenote","pot","cabkey","cabinet","vat","patch"])
	if problem!="":return
	walk(path_to(Vector2(7,4.5)))
	face(Vector2(7,11))
	g.toss()
	frames(330)
	demand(g.ai.state=="trapped","glue")
	visit("key")
	ride()

func winter()->void:
	visit_all(["ledger","ribbon","music","gift","keypad"])
	ride()
	if problem!="":return
	visit_all(["coldnote","wick1","wick2","wick4","torch","wick5"])
	frames(490)
	visit("ice")
	ride()

func fight()->void:
	visit_all(["notice","tree"])
	if problem!="":return
	demand(g.film=="assembly" and g.tool()=="empty","seal")
	g.frame(3.1)
	g.frame(3.0)
	demand(g.tool()=="cannon" and g.ai.hp==120,"assembly")
	var turns:=[Vector2(11,-11),Vector2(11,11),Vector2(-11,11),Vector2(-11,-11)]
	var goal:=0
	var crash_count:=0
	var previous:Vector2=g.ai.pos
	var last_hp:=120
	Input.action_press("forward")
	Input.action_press("run")
	for k in 5400:
		if problem!="" or g.run.has("won"):break
		if g.ai.state!="crash":
			if g.pl.pos.distance_to(turns[goal])<.4:goal=(goal+1)%4
			if g.reload_time<=0:
				var lead:=g.ai.pos+(g.ai.pos-previous)*(g.pl.pos.distance_to(g.ai.pos)/float(g.run.cfg.shot_speed))/DT
				face(lead,g.ai.height+float(g.run.cfg.boss_height))
				g.fire()
			g.pl.yaw=-Vector2.UP.angle_to(g.pl.pos.direction_to(turns[goal]))
		previous=g.ai.pos
		frames(1)
		if g.ai.hp!=last_hp:
			print("Boss HP ",g.ai.hp," at ",k/60.0," s")
			if g.ai.hp==60:crash_count+=1
			last_hp=g.ai.hp
	Input.action_release("forward")
	Input.action_release("run")
	demand(g.run.has("won") and crash_count==1,"boss")
	if problem!="":return
	map_floor()
	walk(path_to(Vector2(0,-12)))
	walk(path_to(Vector2(0,-13.5)))
	demand(g.film=="ending","portal")
	g.frame(3)
	g.frame(3.1)
	demand(g.ui.mode=="end" and g.archive.restore()==null,"ending")
	g.ui._select()
	demand(g.ui.mode=="credits","credits")

func play(game:Game)->bool:
	g=game
	start()
	if problem=="":sweets()
	if problem=="":factory()
	if problem=="":winter()
	if problem=="":fight()
	if problem!="":return false
	print("PASS New Game to credits, six floors, %d interactions, %.1f m walked, %.1f s simulated" % [count,metres,clock/60.0])
	return true
