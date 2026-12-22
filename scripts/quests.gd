extends RefCounted
const Run:=preload("res://scripts/run_state.gd")
const Space:=preload("res://scripts/space.gd")
const Brain:=preload("res://scripts/brain.gd")
var story:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
var r:Run
var w:Space
var ai:Brain
var message:=""
var effect:=""
var reading:=""
var title:=""
var puzzle:=""
var kind:=""
var noise_radius:=0.0
var music:=0.0
var cooldown:=0.0
var glue:=Vector2.INF
var bait:=Vector2.INF
var penalty:=0.0
var failed:=false

func setup(run:Run,world:Space,enemy:Brain)->void:
	r=run
	w=world
	ai=enemy

func begin()->void:
	message=""
	effect=""
	reading=""
	title=""
	puzzle=""
	kind=""
	noise_radius=0
	failed=false

func say(s:String,sfx:String="pickup")->void:
	message=s
	effect=sfx

func fail(s:String)->void:
	say(s,"wrong")
	failed=true

func note(name:String,s:String)->void:
	title=name
	reading=s
	r.notes[name]=s
	effect="paper"

func give(id:String,name:String)->void:
	if r.take(id,name):
		say("Collected   •   "+name)

func gate(id:String,key:String,info:String,denial:String)->void:
	if r.unlock(id,key):
		say(info,"unlock")
	else:
		fail(denial)

func ask(id:String,panel:String,hint:String)->void:
	title=w.labels[id]
	reading=hint
	kind=panel
	puzzle=id

const RIDDLE:="The tree comes before the gift. The bell rings right after the tree. The gift is opened before the snow falls."
func answer(id:String,s:String)->void:
	begin()
	if not r.check_lock(id,s):
		fail("Incorrect. Check the clues and try again.")
		return
	match id:
		"box":
			give("kitchen_key","Kitchen key")
			note("Kitchen key   /   Dial instructions",RIDDLE)
		"dial":
			give("secret","Secret-room key")
			say("Secret-room key released. Maintenance compartment exposed.","unlock")
		"wires":say("Cables connected. Pull the lever.","unlock")
		"keypad":say("Third Floor unlocked.","unlock")

func cells(id:String)->void:
	match id:
		"draw1":note("Lily   /   Tree","Seven baubles on the tree.   ● ● ● ● ● ● ●")
		"draw2":note("Sam   /   Bells","Three bells ring at midnight.   ◇ ◇ ◇")
		"draw3":note("Kit   /   Gift","Five bows on one present.   × × × × ×")
		"draw4":note("Noel   /   Snow","Two snowmen wait outside.   ○ ○")
		"box":ask(id,"code","Count the children’s drawings in this order.\nBELL     TREE     SNOWMAN     PRESENT")

func kitchen(id:String)->void:
	match id:
		"kitchen","kitchen2","kitchen3":gate("kitchen","kitchen_key","All kitchen entrances unlocked.","Find the kitchen key in the Cells.")
		"drawer":give("drawer","Fridge key")
		"fridge":
			if not r.has("open_fridge") and not r.unlock("open_fridge","drawer"):
				fail("Find the refrigerator key in a kitchen drawer.")
			elif r.bag.has("bait") or bait!=Vector2.INF:
				fail("Only one meatloaf at a time.")
			else:
				give("bait","Meatloaf")
		"stove":give("stove","Maintenance key")

func machine(id:String)->void:
	match id:
		"dial":ask(id,"symbols",RIDDLE if r.has("box") else "The instructions are locked in the Cells.")
		"fuse":
			if r.unlock("service","stove"):give("fuse","Elevator fuse")
			else:fail("Find the maintenance key behind the stove.")
		"switch":
			if r.unlock("installed","fuse"):
				say("Fuse fitted. Use the switch again.","unlock")
			elif r.has("installed"):
				r.flags.power=true
				say("Power restored.","door")
			else:fail("A fuse is missing. Check the Punishment Room.")

func toss(at:Vector2)->void:
	begin()
	if r.level==0 and r.bag.has("bait"):
		r.bag.erase("bait")
		if Rect2(1,-13,12,12).has_point(at) and w.walkable(at):
			bait=at
			ai.distract(at)
			say("The hound follows the meatloaf.","throw")
		else:fail("Throw inside the hound room. There’s more in the fridge.")
	else:
		noise_radius=r.cfg.prop
		say("Loose part thrown.","throw")
