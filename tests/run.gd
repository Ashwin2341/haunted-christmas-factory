extends SceneTree

func _init() -> void:
	assert(Engine.get_version_info().major == 4)
	assert(load("res://scenes/factory.tscn") != null)
	print("PASSED engine and scene")
	motion()
	print("PASSED motion")
	quit()

func motion() -> void:
	var pl := preload("res://scripts/player.gd").new()
	for k in ["walk","run","crouch"]:
		var here := Vector2.ZERO
		for i in 60:
			here += pl.vector(Vector2.UP,k=="run",k=="crouch",1.0/60)
		assert(is_equal_approx(here.length(),float(pl.tune[k])))
	assert(pl.vector(Vector2.ZERO,false,false,1).is_zero_approx())
