extends SceneTree
const Hands := preload("res://scripts/Hands.gd")
func _initialize() -> void:
	var cam := Camera3D.new()
	root.add_child(cam)
	var m := Hands.new()
	cam.add_child(m)
	m.setup()
	for fov in [55,75,105]:
		cam.fov=fov
		for tool in ["empty","meatloaf","slingshot","glue","lighter","cannon","prop"]:
			m.equip(tool)
			for action in ["pickup","throw","pour","light","fire"]:
				m.play(action)
				for t in 60:
					m.animate(1.0/60.0,action.length()*0.67)
					assert(m._fists.size()==2)
					assert(m._right.position.is_finite())
					for name_id in m._tools:
						assert(m._tools[name_id].visible == (name_id==tool))
	m.flashing=false
	m.equip("cannon")
	m.play("fire")
	m.animate(.01,0)
	assert(not m._flash.visible)
	print("PASS seven tools over five actions at each FOV")
	cam.free()
	quit()
