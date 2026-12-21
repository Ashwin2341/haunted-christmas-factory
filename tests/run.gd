extends SceneTree

func _init() -> void:
	assert(Engine.get_version_info().major == 4)
	assert(load("res://scenes/factory.tscn") != null)
	print("PASSED engine and scene")
	motion()
	print("PASSED motion")
	interact()
	print("PASSED interact")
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
