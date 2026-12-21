extends SceneTree

func _init() -> void:
	assert(Engine.get_version_info().major == 4)
	assert(load("res://scenes/factory.tscn") != null)
	print("PASSED engine and scene")
	quit()
