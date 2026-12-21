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
