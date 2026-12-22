extends SceneTree
## Real floor, command, projectile and save integration checks.
## Uses debug floor starts and direct interaction calls to isolate each rule.
const DT:=1.0/60.0
var g:=preload("res://scripts/game.gd").new()

func _init()->void:
	call_deferred("go")

func go()->void:
	g.auto_test=true
	root.add_child(g)
	g.set_physics_process(false)
	g.archive.path="user://regression_%s.json" % OS.get_process_id()
	g.archive.erase()
	for i in 6:
		losses(i)
		await process_frame
	print("PASS six floors, locked lifts and seal, saved life loss, retry, Continue, game over, empty restart")
	bait_and_fridge()
	empty_sling()
	glue_and_key()
	present()
	print("PASS wasted bait, candy, glue and codes, wiring sparks, retries, music reset and persistent trap")
	await process_frame
	candles()
	print("PASS snow projectile across candle edge, cold death, torch interruption, reload during thaw and single relic")
	await process_frame
	terrace()
	g.debug_start(5)
	use("tree")
	g._command("skip")
	assert(g.hands._tools.cannon.visible)
	g.run.lives=1
	g.hurt("last life")
	assert(g.ui.mode=="over")
	g.ui._select()
	assert(g.film=="opening" and g.stage==null and is_instance_valid(g.outer))
	assert(g.run.bag.is_empty() and g.archive.restore().level==0)
	print("PASS phase retries, crash checkpoint, won reload and accessible door")
	g.archive.erase()
	g.queue_free()
	await process_frame
	await process_frame
	print("PASS integrated regression")
	quit()

func use(id:String)->void:
	g.interact(id)
	if g.ui.mode=="note":g._command("resume")

func resume_save()->void:
	g._command("menu")
	assert(g.ui.mode=="menu" and g.ui._buttons.has("Continue"))
	g._command("continue")
	assert(g.ui.mode=="play" and g.pl.pos==g.world.start)

func losses(i:int)->void:
	g.debug_start(i)
	if i<5:
		use("lift")
		assert(g.q.failed and g.run.level==i and g.ui.mode=="play")
	else:
		g.run.bag.erase("ice")
		use("tree")
		assert(g.q.failed and g.run.phase==0 and g.ui.mode=="play")
	g.run.notes["Fixture"]="saved note"
	g.hurt("first hit")
	g.hurt("duplicate")
	assert(g.ui.mode=="retry" and g.archive.restore().lives==2)
	g._command("retry")
	assert(g.run.lives==2 and g.run.grace>0 and g.pl.pos==g.world.start)
	g.hurt("invulnerability")
	assert(g.run.lives==2 and g.ui.mode=="play")
	g.run.grace=0
	g.hurt("second hit")
	assert(g.ui.mode=="retry" and g.archive.restore().lives==1)
	resume_save()
	assert(g.run.lives==1 and g.run.level==i and g.run.notes.Fixture=="saved note")
	g.run.grace=0
	g.hurt("third hit")
	assert(g.ui.mode=="over" and g.archive.restore()==null)
	assert(g.run.level==0 and g.run.lives==3 and g.run.notes.is_empty() and g.run.flags.is_empty() and g.run.bag.is_empty())
	g._command("menu")
	assert(not g.ui._buttons.has("Continue"))
	g._command("new")
	g._command("skip")
	assert(g.ui.mode=="play" and g.world.index==0 and g.archive.restore().lives==3)

func bait_and_fridge()->void:
	g.debug_start(0)
	use("fridge")
	assert(g.q.failed)
	use("drawer")
	for n in 3:
		use("fridge")
		assert(g.run.bag.has("bait"))
		g.q.toss(g.world.start)
		g.outcome()
		assert(g.q.failed and not g.run.has("bait"))
	use("fridge")
	g.q.toss(g.ai.pos)
	g.outcome()
	assert(g.q.bait!=Vector2.INF)
	g.hurt("distracted")
	resume_save()
	assert(g.q.bait==Vector2.INF and not g.run.has("bait"))
	use("fridge")
	assert(g.run.has("bait") and not g.q.failed)

func empty_sling()->void:
	g.debug_start(1)
	for id in ["frame","band","handle","pliers","bench","candy"]:use(id)
	assert(g.run.candy==5 and g.tool()=="slingshot")
	for n in 5:
		g.fire()
		for tick in 25:g.projectiles(DT)
	assert(g.run.candy==0 and g.archive.restore().candy==0)
	g.fire()
	assert(g.run.candy==0 and g.ai.state!="dead")
	resume_save()
	use("candy")
	assert(g.run.candy==5 and g.run.has("sling"))
	use("wires")
	g._command("submit","132")
	assert(g.q.failed and g.noises.back().radius==18 and not g.run.has("wires"))
	use("wires")
	g._command("submit","312")
	use("lever")
	assert(g.q.failed and g.run.has("wires") and not g.run.has("lever"))
	g.ai.lure_oven()
	for i in 120:
		g._physics_process(DT)
		if g.ai.state=="core":break
	assert(g.ai.state=="core")
	g.ai.shoot(true)
	g.consume()
	g.hurt("test loss")
	resume_save()
	assert(g.ai.state=="dead" and g.q.active("vial"))
	use("vial")
	use("lever")
	assert(g.run.missing().is_empty())

func glue_and_key()->void:
	g.debug_start(2)
	for id in ["pot","cabkey","cabinet","vat","patch"]:use(id)
	for n in 3:
		assert(g.q.glue==g.world.items.patch)
		use("patch")
		assert(g.q.glue==Vector2.INF and g.run.has("adhesive"))
		use("patch")
	g.hurt("trap recovery")
	resume_save()
	assert(g.q.glue==g.world.items.patch and not g.run.has("adhesive"))
	g.pl.pos=Vector2(7,4.5)
	g.pl.yaw=PI
	g.sync(0)
	g.toss()
	for n in 180:g._physics_process(DT)
	assert(g.ai.state=="trapped" and g.run.has("trapped") and g.run.lives==2)
	var at:=g.ai.pos
	resume_save()
	assert(g.ai.state=="trapped" and g.ai.pos.is_equal_approx(at))
	g.pl.pos=g.ai.pos+g.ai.facing
	use("key")
	assert(g.q.failed)
	g.pl.pos=g.ai.pos-g.ai.facing
	use("key")
	assert(g.run.bag.has("key") and g.run.missing().is_empty())

func present()->void:
	g.debug_start(3)
	for id in ["remote","gift","keypad"]:
		use(id)
		assert(g.q.failed)
	for id in ["music","ribbon","gift"]:use(id)
	assert(g.q.music>0 and g.run.has("lighter"))
	var code:=g.run.code
	for n in 4:
		use("keypad")
		g._command("submit","%04d" % ((int(code)+n+1)%10000))
		assert(g.q.failed and not g.run.has("keypad"))
	g.hurt("music reset")
	resume_save()
	assert(g.run.code==code and g.q.music==0 and code in str(g.run.notes))
	use("keypad")
	g._command("submit",code)
	assert(g.run.missing().is_empty())

func candles()->void:
	g.debug_start(4)
	for step_inside in [false,true]:
		g.ai.pos=Vector2(8,4)
		g.pl.pos=Vector2(8,6.98)
		assert(not g.world.safe(g.pl.pos))
		g.incoming({"target":g.pl.pos,"speed":10.0,"kind":"snow"})
		for i in 14:g.projectiles(DT)
		assert(g.shots.list.size()==1)
		if step_inside:
			g.pl.pos=g.world.slide(g.pl.pos,Vector2(0,.05))
			assert(g.world.safe(g.pl.pos))
		g.projectiles(DT)
		assert(g.shots.list.is_empty())
		if step_inside:
			assert(g.run.warmth==100 and g.q.penalty==0)
		else:
			assert(g.run.warmth==90 and g.q.penalty==6)
			g.q.climate(DT,g.world.start)
	use("wick1")
	g.pl.pos=Vector2(11,-10)
	g.run.warmth=.01
	g._physics_process(DT)
	assert(g.ui.mode=="retry" and g.run.lives==2 and g.run.warmth==60)
	resume_save()
	assert(g.world.safe(g.world.items.wick1) and g.run.warmth==60)
	g._physics_process(DT)
	assert(g.run.warmth==100)
	g.ai.state="throw"
	g.incoming({"target":g.pl.pos,"speed":10.0,"kind":"snow"})
	use("torch")
	assert(g.shots.list.is_empty() and g.ai.state=="dead")
	use("ice")
	assert(g.q.failed)
	resume_save()
	assert(g.ai.state=="dead" and g.run.thaw>0)
	for n in 481:g._physics_process(DT)
	assert(g.shots.list.is_empty() and g.run.thaw==0)
	use("ice")
	assert(g.run.missing().is_empty() and not g.q.active("ice"))
	var count:=g.run.bag.size()
	use("ice")
	assert(g.run.bag.size()==count)

func terrace()->void:
	g.debug_start(5)
	use("tree")
	g._command("skip")
	assert(g.ai.phase==1 and g.ai.hp==120 and g.run.has("weapon"))
	g.ai.shoot(true)
	g.hurt("air phase")
	resume_save()
	assert(g.ai.phase==1 and g.ai.hp==120 and g.run.lives==2)
	for i in 5:g.ai.shoot(true)
	g.consume()
	assert(g.ai.state=="crash" and g.ai.hp==60 and g.archive.restore().phase==2)
	resume_save()
	assert(g.ai.phase==2 and g.ai.hp==30 and not g.q.active("tree"))
	g.ai.shoot(true)
	g.run.grace=0
	g.hurt("ground phase")
	resume_save()
	assert(g.ai.phase==2 and g.ai.hp==30 and g.run.lives==1)
	for i in 3:g.ai.shoot(true)
	g.consume()
	assert(g.ai.state=="dead" and g.run.has("won"))
	resume_save()
	assert(g.ai.state=="dead" and g.ai.hp==0 and g.stage.portal.visible)
	assert(g.world.walkable(Vector2(0,-13.25)))
