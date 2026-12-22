extends SceneTree
func _init()->void:
	call_deferred("audit")
func audit()->void:
	var g:=preload("res://scripts/game.gd").new()
	g.auto_test=true
	root.add_child(g)
	g.set_physics_process(false)
	var labels:=0
	for i in 6:
		g.debug_start(i)
		assert(g.stage.lamp.light_energy>0 and g.stage.env.ambient_light_energy>.3)
		for id:String in g.world.items:
			var tag:Label3D=g.stage.tags[id]
			assert(tag.text!="" and tag.outline_size>=6 and tag.font_size>=24 and not tag.no_depth_test)
			assert(g.stage.actors[id].global_position.is_finite())
			if i==3 and id in ["wrong","wrong2","gift"]:
				assert(("○" in tag.text) if id=="wrong2" else ("◇" in tag.text))
			labels+=1
		if i==4:
			assert(g.stage.actors.wick0.get_node("Flame").visible)
			assert(not g.stage.actors.wick1.get_node("Flame").visible)
		if i==5:assert(g.stage.seal.visible and not g.stage.portal.visible)
		await process_frame
	print("PASS lighting, shapes, ",labels," object labels across 6 floors")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
