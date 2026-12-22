extends SceneTree
var g:=preload("res://scripts/game.gd").new()
func _init()->void:
	call_deferred("go")
func go()->void:
	g.auto_test=true
	root.add_child(g)
	g.set_physics_process(false)
	await snap("menu")
	g._command("new")
	await snap("opening")
	g._command("skip")
	await snap("first")
	var positions:=[Vector2(4,-7),Vector2(4,5),Vector2(7,10),Vector2(8,11),Vector2(5,-8),Vector2(0,13)]
	for i in 6:
		g.debug_start(i)
		g.pl.pos=positions[i]
		if i==5:
			g.ai.start_boss(1)
			g.run.phase=1
			g.refresh()
		g.ai.facing=g.ai.pos.direction_to(g.pl.pos)
		g.pl.yaw=-Vector2.UP.angle_to(g.pl.pos.direction_to(g.ai.pos))
		g.sync(.016)
		await snap("floor"+str(i))
	g.archive.erase()
	quit()
func snap(label:String)->void:
	for k in 5:await process_frame
	var tex:=root.get_texture().get_image()
	if tex and not tex.is_empty():
		var output:=OS.get_environment("FACTORY_CAPTURES")
		if output.is_empty():output=ProjectSettings.globalize_path("user://captures")
		DirAccess.make_dir_recursive_absolute(output)
		var status:=tex.save_png(output.path_join(label+".png"))
		assert(status==OK)
		print("Captured ",label)
