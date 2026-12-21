extends RefCounted

var cfg: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/tuning.json"))
var bag: Dictionary={}
var flags: Dictionary={}
var level:=0
var lives:=3
var candy:=0
var code:=""
var warmth:=100.0
var phase:=0
var notes:Dictionary={}
var grace:=0.0
var thaw:=0.0

func has(id:String) -> bool:
	return bag.has(id) or flags.has(id)

func take(id:String,label:String) -> bool:
	if has(id):
		return false
	bag[id]=label
	return true

func recipe(parts:Array,id:String,label:String) -> bool:
	for part:String in parts:
		if not bag.has(part):
			return false
	if not take(id,label):
		return false
	for part:String in parts:
		bag.erase(part)
		flags[part]=true
	return true

func refill() -> void:
	candy=int(cfg.candies)
