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

func unlock(lock:String,key:String) -> bool:
	if flags.has(lock) or not bag.has(key):
		return false
	bag.erase(key)
	flags[key]=true
	flags[lock]=true
	return true

func missing() -> PackedStringArray:
	var result:=PackedStringArray()
	var needs: Dictionary=[
		{"part1":"Fragment I","part2":"Fragment II","part3":"Fragment III","part4":"Fragment IV","part5":"Fragment V","book":"Mira’s book","power":"Fuse and power switch"},
		{"vial":"Unknown Enchantment I","lever":"Electrical power"},
		{"key":"Uniform key"},
		{"gift":"Secret present","lighter":"Lighter","keypad":"Keypad"},
		{"ice":"Unknown Fragment VI"},
		{"won":"Tree door"}][level]
	for id:String in needs:
		if not has(id):
			result.append(needs[id])
	return result

func check_lock(id:String,entry:String) -> bool:
	var valid:Dictionary={"box":"3725","dial":"0123","wires":"312","keypad":code}
	if entry.is_empty() or valid.get(id,"")!=entry:
		return false
	flags[id]=true
	return true

func lose() -> bool:
	if grace>0:
		return false
	lives-=1
	grace=cfg.grace
	warmth=cfg.revive
	if lives<=0:
		reset()
		return true
	return false

func reset() -> void:
	level=0
	bag.clear()
	flags.clear()
	notes.clear()
	lives=int(cfg.lives)
	warmth=cfg.warmth
	thaw=0.0
	phase=0
	grace=0.0
	code=""
	candy=0

func travel() -> bool:
	if not missing().is_empty() or level>=5:
		return false
	level+=1
	lives=int(cfg.lives)
	grace=0
	warmth=cfg.warmth
	return true
