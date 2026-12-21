extends RefCounted

const Run := preload("res://scripts/run_state.gd")
const VERSION := 1
const FIELDS := ["bag","flags","level","lives","code","candy","notes","warmth","phase","thaw"]
var path: String = "user://vale_run.json"

func erase() -> void:
	for suffix:String in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(path+suffix):
			DirAccess.remove_absolute(path+suffix)

func _write(dest:String,encoded:String) -> bool:
	var f := FileAccess.open(dest+".tmp",FileAccess.WRITE)
	if f==null:
		return false
	f.store_string(encoded)
	f.flush()
	var ok:=f.get_error()==OK
	f.close()
	return ok and DirAccess.rename_absolute(dest+".tmp",dest)==OK

func save(r:Run) -> bool:
	var data:Dictionary={"version":VERSION}
	for key:String in FIELDS:
		data[key]=r.get(key)
	var payload:=JSON.stringify(data)
	return _write(path,payload) and _write(path+".bak",payload)

func restore() -> Run:
	for suffix:String in ["",".bak"]:
		if not FileAccess.file_exists(path+suffix):
			continue
		var decoder:=JSON.new()
		if decoder.parse(FileAccess.get_file_as_string(path+suffix))!=OK:
			continue
		var data:Variant=decoder.data
		if not data is Dictionary or data.get("version")!=VERSION or not data.has_all(FIELDS):
			continue
		if not (data.bag is Dictionary and data.flags is Dictionary and data.notes is Dictionary and data.code is String):
			continue
		if not (data.level is float and data.lives is float and data.candy is float and data.phase is float and data.warmth is float and data.thaw is float):
			continue
		if data.level<0 or data.level>5 or data.lives<=0 or data.lives>3:
			continue
		var r:=Run.new()
		for k:String in FIELDS:
			r.set(k,data[k])
		r.grace=r.cfg.grace
		return r
	return null
