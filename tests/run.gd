extends SceneTree

func _init() -> void:
	assert(Engine.get_version_info().major == 4)
	assert(load("res://scenes/factory.tscn") != null)
	print("PASSED engine and scene")
	motion()
	print("PASSED motion")
	interact()
	print("PASSED interact")
	inventory()
	print("PASSED inventory")
	locks()
	print("PASSED locks")
	lives()
	print("PASSED lives")
	checkpoint()
	print("PASSED checkpoint")
	state_machine()
	print("PASSED state_machine")
	navigation()
	print("PASSED navigation")
	sight()
	print("PASSED sight")
	sound_limits()
	print("PASSED sound_limits")
	last_position()
	print("PASSED last_position")
	hiding()
	print("PASSED hiding")
	interrupts()
	print("PASSED interrupts")
	blockout()
	print("PASSED blockout")
	cells()
	print("PASSED cells")
	kitchen()
	print("PASSED kitchen")
	fuse()
	print("PASSED fuse")
	territory()
	print("PASSED territory")
	bait()
	print("PASSED bait")
	recipe()
	print("PASSED recipe")
	core()
	print("PASSED core")
	power()
	print("PASSED power")
	toys()
	print("PASSED toys")
	patch()
	print("PASSED patch")
	carol()
	print("PASSED carol")
	parcel()
	print("PASSED parcel")
	warmth()
	print("PASSED warmth")
	snowball()
	print("PASSED snowball")
	candles()
	print("PASSED candles")
	thaw()
	print("PASSED thaw")
	seal()
	print("PASSED seal")
	boss()
	print("PASSED boss")
	final_hit()
	print("PASSED final_hit")
	aim_sweep()
	print("PASSED aim_sweep")
	quit()

func motion() -> void:
	var pl := preload("res://scripts/player.gd").new()
	for k in ["walk","run","crouch"]:
		var here := Vector2.ZERO
		for i in 60:
			here += pl.vector(Vector2.UP,k=="run",k=="crouch",1.0/60)
		assert(is_equal_approx(here.length(),float(pl.tune[k])))
	assert(pl.vector(Vector2.ZERO,false,false,1).is_zero_approx())

func interact() -> void:
	var w:=preload("res://scripts/space.gd").new()
	w.setup(0,{})
	assert(w.nearby(Vector2(-11,4),Vector2.LEFT,["draw1"])=="draw1")
	assert(w.nearby(Vector2(-1,7),Vector2.RIGHT,["kitchen"])=="kitchen")
	assert(not w.clear(Vector2(-1,7),Vector2(1,7)))
	assert(w.landing(Vector2(-1,7),Vector2.RIGHT,4).x<0)
	assert(w.slide(Vector2(-1,7),Vector2(4,0)).x<0)
	w.items.fake=Vector2(1,7)
	assert(w.nearby(Vector2(-1,7),Vector2.RIGHT,["fake"])=="")

func inventory() -> void:
	var r:=preload("res://scripts/run_state.gd").new()
	assert(r.take("frame","frame"))
	assert(not r.take("frame","frame"))
	assert(not r.recipe(["frame","band"],"sling","Sling") and r.bag.has("frame"))
	r.take("band","Band")
	assert(r.recipe(["frame","band"],"sling","Sling") and r.bag.size()==1)
	r.refill()
	assert(r.candy==5)

func locks() -> void:
	var r:=preload("res://scripts/run_state.gd").new()
	for lock in ["box","dial","wires","keypad"]:
		assert(not r.check_lock(lock,"8345") and not r.has(lock))
	assert(r.check_lock("box","3725"))
	assert(not r.unlock("kitchen","k"))
	r.take("k","Kitchen key")
	assert(r.unlock("kitchen","k") and not r.bag.has("k"))
	assert(r.missing().size()==7)

func lives() -> void:
	var r:=preload("res://scripts/run_state.gd").new()
	for level in 6:
		r.level=level
		r.flags.fixture=true
		assert(not r.lose() and r.lives==2)
		assert(not r.lose() and r.lives==2)
		r.grace=0
		assert(not r.lose() and r.lives==1)
		r.grace=0
		assert(r.lose() and r.level==0 and r.flags.is_empty() and r.lives==3)
	r.lives=1
	for item in ["part1","part2","part3","part4","part5","book","power"]:
		r.flags[item]=true
	assert(r.travel() and r.lives==3)

func checkpoint() -> void:
	var file:=preload("res://scripts/archive.gd").new()
	file.path="user://test_checkpoint.json"
	file.erase()
	var r:=preload("res://scripts/run_state.gd").new()
	r.flags.glue=true
	r.take("vial","Spell")
	assert(file.save(r))
	r.lose()
	assert(file.save(r))
	for suffix:String in [".tmp",""]:
		var out:=FileAccess.open(file.path+suffix,FileAccess.WRITE)
		out.store_string("{")
		out.close()
		var result:=file.restore()
		assert(result!=null and result.lives==2 and result.flags.glue and result.has("vial"))
	file.erase()
	assert(file.restore()==null)

func state_machine() -> void:
	var suite:=preload("res://tests/test_brain.gd").new()
	suite.shared_ai()
	assert(not suite.brain.log.is_empty())

func navigation() -> void:
	var w:=preload("res://scripts/space.gd").new()
	w.setup(1,{})
	var a:=Vector2(-11,8)
	var b:=Vector2(-6,8)
	for n in 180:
		a=w.navigate(a,b,.07)
		assert(w.walkable(a,.27))
	assert(a.distance_to(b)<.1)

func sight() -> void:
	var w:=preload("res://scripts/space.gd").new()
	w.setup(1,{})
	var ai:=preload("res://scripts/brain.gd").new()
	ai.setup(1,w,w.route)
	ai.pos=Vector2(-11,8)
	ai.facing=Vector2.RIGHT
	assert(not ai.visible(Vector2(-5,8)) and ai.visible(Vector2(-10.5,8)))
	ai.setup(2,w,w.route)
	assert(not ai.visible(ai.pos+ai.facing))

func sound_limits() -> void:
	var suite:=preload("res://tests/test_brain.gd").new()
	suite._setup(2)
	assert(suite.brain.hears(suite._noise("throw",24)) and not suite.brain.hears(suite._noise("throw",26)))

func last_position() -> void:
	var suite:=preload("res://tests/test_brain.gd").new()
	suite._setup(1)
	suite._frames(1)
	var seen:=suite.brain.last_known
	suite.world.wall=true
	suite.player.pos=Vector2(8,2)
	suite._frames(60)
	assert(suite.brain.last_known==seen)
	suite._frames(605)
	assert(suite.brain.last_known==Vector2.INF)

func hiding() -> void:
	var p:=preload("res://scripts/player.gd").new()
	p.hide("hide0")
	assert(p.sensory([],Vector2.ZERO,Vector2.INF,false,false).hidden)
	assert(p.vector(Vector2.RIGHT,false,false,1)==Vector2.ZERO)
	p.hide("")
	assert(not p.sensory([],Vector2.ZERO,Vector2.INF,false,false).hidden)

func interrupts() -> void:
	var suite:=preload("res://tests/test_brain.gd").new()
	suite._setup(3)
	suite.player.pos=Vector2(1,0)
	suite._frames(1)
	assert(suite.brain.state=="attack")
	suite.player.music=true
	suite._frames(120)
	assert(suite.brain.state=="music" and suite._count("hit")==0)

func blockout() -> void:
	var w:=preload("res://scripts/space.gd").new()
	w.setup(0,{})
	var stage:=preload("res://scripts/stage.gd").new()
	stage.setup(w)
	assert(stage.actors.size()==w.items.size())
	assert(w.walkable(w.start) and not w.walkable(Vector2(0,7)))
	stage.free()

func cells() -> void:
	var q:=preload("res://scripts/quests.gd").new()
	q.r=preload("res://scripts/run_state.gd").new()
	for id in ["draw1","draw2","draw3","draw4"]: q.cells(id)
	assert(q.r.notes.size()==4)
	q.answer("box","3725")
	assert(q.r.has("kitchen_key") and q.reading==q.RIDDLE)

func kitchen() -> void:
	var q:=preload("res://scripts/quests.gd").new()
	q.r=preload("res://scripts/run_state.gd").new()
	q.kitchen("fridge")
	assert(not q.r.has("bait"))
	for id in ["drawer","fridge","stove"]:q.kitchen(id)
	assert(q.r.has("bait") and q.r.has("stove"))

func fuse() -> void:
	var q:=preload("res://scripts/quests.gd").new()
	q.r=preload("res://scripts/run_state.gd").new()
	q.answer("dial","0123")
	q.kitchen("stove")
	for id in ["fuse","switch","switch"]:q.machine(id)
	assert(q.r.has("secret") and q.r.has("power") and not q.r.bag.has("fuse"))

func territory() -> void:
	var w:=preload("res://scripts/space.gd").new()
	w.setup(0,{})
	assert(w.territory(Vector2(8.01,-7)) and not w.territory(Vector2(7.99,-7)))
	preload("res://tests/test_brain.gd").new().basement()

func bait() -> void:
	var q:=preload("res://scripts/quests.gd").new()
	q.r=preload("res://scripts/run_state.gd").new()
	q.w=preload("res://scripts/space.gd").new()
	q.w.setup(0,{})
	q.ai=preload("res://scripts/brain.gd").new()
	q.ai.setup(0,q.w,q.w.route)
	q.kitchen("drawer")
	q.kitchen("fridge")
	q.toss(Vector2(-7,7))
	assert(not q.r.has("bait"))
	q.kitchen("fridge")
	q.toss(q.ai.pos)
	q.ai.tick(.01,{"pos":Vector2.ZERO,"hidden":false})
	assert(q.ai.state=="eat" and q.ai.timer==12.0)

func recipe() -> void:
	var q:=preload("res://scripts/quests.gd").new()
	q.r=preload("res://scripts/run_state.gd").new()
	q.w=preload("res://scripts/space.gd").new()
	q.w.setup(1,{})
	q.r.level=1
	for id in ["handle","frame","band","bench"]:q.use(id,Vector2.ZERO)
	assert(q.failed and q.r.bag.size()==3)
	for id in ["pliers","bench","candy"]:q.use(id,Vector2.ZERO)
	assert(q.r.bag.has("sling") and q.r.candy==5)

func core() -> void:
	var s:=preload("res://tests/test_brain.gd").new()
	s._setup(1)
	assert(not s.brain.shoot(true))
	s.brain.lure_oven()
	s._until("core")
	assert(not s.brain.shoot(false) and s.brain.shoot(true) and not s.brain.shoot(true))

func power() -> void:
	var q:=preload("res://scripts/quests.gd").new()
	q.r=preload("res://scripts/run_state.gd").new()
	q.r.level=1
	q.answer("wires","132")
	assert(q.noise_radius==18 and not q.r.has("wires"))
	q.answer("wires","312")
	q.sweets("lever")
	assert(not q.r.travel())
	q.give("vial","Spell")
	q.sweets("lever")
	assert(q.r.travel() and q.r.has("vial"))

func toys() -> void:
	var q:=preload("res://scripts/quests.gd").new()
	q.r=preload("res://scripts/run_state.gd").new()
	q.w=preload("res://scripts/space.gd").new()
	q.w.setup(2,{})
	q.r.level=2
	q.ai=preload("res://scripts/brain.gd").new()
	q.ai.setup(2,q.w,q.w.route)
	for id in ["pot","cabkey","cabinet","vat"]:
		q.use(id,Vector2.ZERO)
		if id=="cabinet":assert(q.effect=="door" and q.noise_radius==12)
	assert(q.r.has("adhesive"))
	preload("res://tests/test_brain.gd").new().middle()

func patch() -> void:
	var q:=preload("res://scripts/quests.gd").new()
	q.r=preload("res://scripts/run_state.gd").new()
	q.r.level=2
	q.w=preload("res://scripts/space.gd").new()
	q.w.setup(2,{})
	q.ai=preload("res://scripts/brain.gd").new()
	q.ai.setup(2,q.w,q.w.route)
	q.r.take("adhesive","Glue")
	for id in ["patch","patch","patch"]:q.use(id,Vector2.ZERO)
	assert(q.glue==Vector2(7,7))
	q.trapped()
	q.use("key",q.ai.pos+q.ai.facing)
	assert(q.failed)
	q.use("key",q.ai.pos-q.ai.facing)
	q.use("lift",q.w.start)
	assert(q.r.level==3 and not q.r.bag.has("key"))

func carol() -> void:
	var q:=preload("res://scripts/quests.gd").new()
	q.r=preload("res://scripts/run_state.gd").new()
	q.wrapping("remote")
	assert(q.failed)
	q.wrapping("music")
	assert(q.music==30)
	q.tick(30)
	assert(q.cooldown==45)
	q.tick(45)
	q.wrapping("remote")
	assert(q.music==30)

func parcel() -> void:
	var q:=preload("res://scripts/quests.gd").new()
	q.r=preload("res://scripts/run_state.gd").new()
	q.r.level=3
	q.wrapping("ribbon")
	q.wrapping("gift")
	assert(q.r.has("lighter") and q.r.code.length()==4)
	var bad:="0001" if q.r.code=="0000" else "0000"
	q.answer("keypad",bad)
	assert(not q.r.travel())
	q.answer("keypad",q.r.code)
	assert(q.r.travel() and q.r.has("lighter"))

func warmth() -> void:
	var r:=preload("res://scripts/run_state.gd").new()
	r.level=4
	var q:=preload("res://scripts/quests.gd").new()
	var w:=preload("res://scripts/space.gd").new()
	w.setup(4,{})
	q.setup(r,w,null)
	assert(not q.climate(30,Vector2(11,-10)) and is_equal_approx(r.warmth,1))
	assert(q.climate(.4,Vector2(11,-10)))
	r.lose()
	assert(r.lives==2 and r.warmth==60)
	q.climate(.1,w.start)
	assert(r.warmth==100)

func snowball() -> void:
	var w:=preload("res://scripts/space.gd").new()
	w.setup(4,{})
	var q:=preload("res://scripts/quests.gd").new()
	q.w=w
	q.r=preload("res://scripts/run_state.gd").new()
	q.r.level=4
	q.r.warmth=90
	q.penalty=6.0
	q.climate(6,Vector2(11,-10))
	assert(is_equal_approx(q.r.warmth,50.4) and q.penalty==0)
	var suite:=preload("res://tests/test_brain.gd").new()
	suite._setup(4)
	suite.player.pos=Vector2(8,0)
	suite._frames(49)
	suite.player.pos=Vector2(8,3)
	suite._frames(24)
	assert(suite.brain.events.back().target==Vector2(8,0))

func candles() -> void:
	var w:=preload("res://scripts/space.gd").new()
	w.setup(4,{})
	var q:=preload("res://scripts/quests.gd").new()
	q.r=preload("res://scripts/run_state.gd").new()
	q.r.level=4
	q.w=w
	q.r.take("lighter","Lighter")
	assert(w.candles.size()==3 and w.safe(w.start))
	q.penalty=5
	q.r.warmth=26
	q.climate(.016,w.start)
	assert(q.r.warmth==100 and q.penalty==0)
	for i in [1,2,4,5]:q.winter("wick"+str(i))
	assert(w.candles.size()==7)

func thaw() -> void:
	var r:=preload("res://scripts/run_state.gd").new()
	var w:=preload("res://scripts/space.gd").new()
	var b:=preload("res://scripts/brain.gd").new()
	var q:=preload("res://scripts/quests.gd").new()
	r.level=4
	r.take("lighter","Lighter")
	w.setup(4,{})
	b.setup(4,w,w.route)
	q.setup(r,w,b)
	b.state="throw"
	q.use("torch",w.items.torch)
	assert(b.state=="dead" and r.thaw==8)
	q.use("ice",w.items.ice)
	assert(q.failed)
	q.tick(8)
	q.use("ice",w.items.ice)
	assert(not q.active("ice") and r.bag.size()==2 and r.travel())

func seal() -> void:
	var q:=preload("res://scripts/quests.gd").new()
	q.r=preload("res://scripts/run_state.gd").new()
	q.r.level=5
	q.use("tree",Vector2.ZERO)
	assert(q.failed and not q.r.has("weapon"))
	for id in ["part1","part2","part3","part4","part5","ice","vial"]:q.give(id,id)
	q.use("tree",Vector2.ZERO)
	assert(q.kind=="assembly")
	q.r.phase=1
	assert(not q.active("tree"))

func boss() -> void:
	preload("res://tests/test_brain.gd").new().winter()

func final_hit() -> void:
	var s:=preload("res://tests/test_brain.gd").new()
	s._setup(5)
	s.brain.start_boss(2)
	for hp in [20,10,0]:
		assert(s.brain.shoot(true) and s.brain.hp==hp)
	s._frames(300)
	assert(s.brain.state=="dead" and s._count("defeat")==1)

func aim_sweep() -> void:
	var shots:=preload("res://scripts/shots.gd").new()
	var w:=preload("res://scripts/space.gd").new()
	w.setup(1,{})
	var target:=Vector3(9,1.35,7)
	for n in range(20,81):
		for y in [1.35,.64]:
			var at:=Vector3(9-n*.1,1.62,7)
			var v:=at.direction_to(Vector3(9,y,7))*float(w.tune.candy_speed)
			var ball:=MeshInstance3D.new()
			root.add_child(ball)
			shots.add(ball,at,v,"candy")
			var hits:Array[String]=[]
			for k in 20:hits.append_array(shots.tick(1.0/60,w,Vector3.ZERO,target))
			assert(hits==["core" if y>1.0 else "body"],"aim at %s m, y %s, got %s" % [n*.1,y,hits])
	w=preload("res://scripts/space.gd").new()
	w.setup(4,{})
	for point in w.route:assert(w.walkable(point) and not w.safe(point))
