extends RefCounted

var tune: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/tuning.json"))
var pos: Vector2
var yaw := 0.0
var pitch := 0.0
var stance := "walk"
var speed := 0.0
var hidden := ""
var step := 0.0
var eye := 1.62

func look(delta: Vector2) -> void:
	yaw -= delta.x
	pitch = clampf(pitch - delta.y, -1.48, 1.48)

func vector(input: Vector2, sprint: bool, low: bool, dt: float) -> Vector2:
	stance = "crouch" if low else ("run" if sprint else "walk")
	eye = move_toward(eye, tune.duck if low else tune.height, dt*5)
	return input.limit_length().rotated(-yaw) * float(tune[stance]) * dt if hidden.is_empty() else Vector2.ZERO

func noise(at: Vector2, kind: String, radius: float) -> Dictionary:
	return {"pos":at, "time":Time.get_ticks_msec()/1000.0,"type":kind,"radius":radius}

func hide(id:String) -> void:
	hidden=id
	speed=0.0

func sensory(noises:Array, hide_position:Vector2,glue:Vector2,music:bool,protected_zone:bool) -> Dictionary:
	return {"pos":pos,"moving":speed>.025,"hidden":hidden!="","hide_pos":hide_position,"glue":glue,"noises":noises,"music":music,"safe":protected_zone}
