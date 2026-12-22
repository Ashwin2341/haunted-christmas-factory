extends SceneTree
var g:=preload("res://scripts/game.gd").new()
func _init()->void:
	call_deferred("go")
func go()->void:
	g.auto_test=true
	root.add_child(g)
	g._command("new")
	g._command("skip")
	g.set_physics_process(false)
	for id in ["draw1","draw2","draw3","draw4","box","kitchen","drawer","fridge","stove","dial","fuse","hint"]:
		visit(id)
	g.pl.pos=Vector2(5,-7)
	g.pl.yaw=-PI*.5
	g.sync(.016)
	g.toss()
	frames(40)
	assert(g.ai.state in ["eat","bait"])
	for id in ["door","book","part1","tiny","part2","part3","part4","part5","note"]:
		visit(id)
	frames(900)
	assert(g.ai.state!="eat" and g.run.lives==3)
	for id in ["return","switch","switch","lift"]:
		visit(id)
	assert(g.run.level==1 and g.archive.restore().has("part5"))
	g.end_film()
	assert(g.world.index==1 and g.run.lives==3)
	print("PASSED route through Basement and lift to Ground")
	g.archive.erase()
	g.queue_free()
	await process_frame
	await process_frame
	await create_timer(.12).timeout
	quit()
func frames(n:int)->void:
	for k in n:g._physics_process(1.0/60.0)
func visit(id:String)->void:
	var pt:Vector2=g.world.items[id]
	var reached:=false
	for k in 32:
		var pt2:=pt+Vector2.UP.rotated(k*TAU/32)*1.2
		if not g.world.walkable(pt2) or (id=="return" and pt2.y>=-2):continue
		g.pl.pos=pt2
		g.pl.yaw=-Vector2.UP.angle_to(pt2.direction_to(pt))
		g.sync(0)
		if g.focus==id:
			reached=true
			break
	assert(reached,"Cannot focus "+id)
	g.interact(g.focus)
	if id in ["box","dial","wires","keypad"]:g._command("submit",{"box":"3725","dial":"0123","wires":"312","keypad":g.run.code}[id])
	if g.ui.mode=="note":g._command("resume")
	assert(not g.q.failed,id+" "+g.q.message)
