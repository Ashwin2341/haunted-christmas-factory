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
	if r.level==4 and r.has("torch"):ai.state="dead"
	if r.level==2:
		if r.has("placed"):glue=w.items.patch
		if r.has("trapped"):
			ai.pos=w.vec(r.flags.stuck_at)
			ai.facing=w.vec(r.flags.stuck_face)
			ai.state="trapped"
			w.items.key=ai.pos-ai.facing*.42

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
		if id=="wires":
			noise_radius=r.cfg.sparks
			fail("Sparks! The cables disconnected. Check the diagram.")
			return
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
		if r.level==1 and at.distance_to(w.items.oven)<=float(r.cfg.oven) and not r.has("defeated"):
			ai.lure_oven()
			say("The oven calls him. Watch his chest.","throw")
			return
		noise_radius=r.cfg.prop
		say("Loose part thrown.","throw")

func chamber(id:String,p:Vector2)->void:
	match id:
		"door":gate(id,"secret","The lock clicks open.","Solve the dials for the chamber key.")
		"return":
			if p.y>=-2:fail("Barred from the other side.")
			else:
				r.flags["return"]=true
				say("Shortcut opened. Head south to the lift.","unlock")
		"book":
			give(id,"Mira’s book")
			note("Mira’s book",story.book)
		"part2":
			if r.unlock("cab","tiny"):give(id,"Unknown Fragment II")
			else:fail("Locked. Feel underneath Mira’s desk.")
		"tiny":give(id,"Taped drawer key")
		"part1","part3","part4","part5":give(id,"Unknown Fragment "+["I","II","III","IV","V"][int(id.right(1))-1])
		"hint":note("Keeper’s rule","Do not cross the dashed arc unprotected. Throw meatloaf inside the room. The beast ignores you as it approaches the food and eats. Unbar the passage inside the old room to get back.")
		"note":note("Loose page","A sixth piece sleeps in the ice. The drawer key is taped beneath my desk. Unbolt the south passage from here and take the long route to the lift.")

func active(id:String)->bool:
	if id.begins_with("kitchen"):
		return not r.has("kitchen")
	if id=="fuse":return r.has("dial") and not r.has("fuse")
	if id=="switch":return not r.has("power")
	if id.begins_with("wick"):return id not in ["wick0","wick3","wick6"] and not r.has(id)
	if id=="tree":return r.phase==0
	if id=="key":return r.has("trapped") and not r.has("key")
	if id=="patch":return not r.has("trapped")
	if id=="bench":return not r.has("sling")
	if id=="vial":return r.has("defeated") and not r.has("vial")
	return not r.has(id)

func use(id:String,p:Vector2)->void:
	begin()
	if not active(id):return
	if id=="lift":
		if not r.missing().is_empty():
			fail("Still needed  •  "+", ".join(r.missing()))
		else:
			if r.level==2:r.unlock("second","key")
			r.travel()
			kind="travel"
		return
	match r.level:
		0:
			cells(id)
			kitchen(id)
			machine(id)
			chamber(id,p)
		1:sweets(id)
		2:toys(id,p)
		3:wrapping(id)
		4:winter(id)
		5:roof(id)

func goal()->String:
	if r.level==0:
		if not r.has("box"):return "Find the four drawings and open the box in the west cells."
		if not r.has("kitchen"):return "Use the kitchen key in the east wing."
		if not r.has("stove"):return "Search behind the stove for a key."
		if not r.has("bait") and bait==Vector2.INF and not r.has("door"):
			return "Refetch meatloaf from the fridge." if r.has("open_fridge") else "Find the fridge key and take meatloaf."
		if not r.has("dial"):return "Set the four dials in the northwest room."
		if not r.has("fuse"):return "Recover the fuse near the dials."
		if not r.has("door"):
			if bait!=Vector2.INF:return "Cross while the hound is distracted. Open the east door."
			return "Throw meatloaf inside the hound room. Cross the arc."
		if not r.has("book"):return "Read Mira’s book in the chamber."
		if r.missing().size()>(0 if r.has("power") else 1):return "Find the five fragments. Open the shortcut."
		if not r.has("power"):return "Fit the fuse and switch on the lift."
	if r.level==1:
		if not r.has("sling"):return "Find the hall frame, Storage band and pliers, then repair the slingshot in the northeast."
		if not r.has("defeated"):return "Refill at the bench. Throw near the southeast oven. Shoot the glowing core."
		if not r.has("vial"):return "Collect the vial near the oven."
		if not r.has("lever"):return "Read the lift diagram. Connect the cables and pull the lever."
	if r.level==2:
		if not r.has("pot") or not r.has("cabkey"):return "Stand still to stay safe. Find the pot and key in northwest Storage."
		if not r.has("trapped"):
			if glue!=Vector2.INF:return "Throw a toy past the glue. Stand still."
			return "Pour on the southeast test lane." if r.has("adhesive") else "Unlock the northeast cabinet. Fill the pot at the vat."
		if not r.has("key"):return "Take the key from behind his uniform."
	if r.level==3:
		if not r.has("gift"):
			if not r.has("ribbon"):return "Find the ledger and ribbon key in northwest Storage. Music draws the Elf away."
			return "Unlock the secret present in the southeast. Check the ledger."
		if not r.has("keypad"):return "Use the keypad beside the lift. Code   "+r.code
	if r.level==4:
		if not r.has("torch"):return "Follow the candles to the great torch in the northeast."
		if not r.has("ice"):return "The ice is melting. Find the last fragment in the southeast."
	if r.level==5:
		if r.has("won"):return "Enter the glowing door in the tree."
		if r.phase==0:return "Approach the seal on the north tree."
		return "Defeat Vale. Dodge and fire between throws."
	return "Return to the elevator in the south gallery."

func sweets(id:String)->void:
	match id:
		"vial":give("vial","Unknown Enchantment I")
		"frame","band","handle","pliers":give(id,w.labels[id])
		"bench":
			if r.recipe(["frame","band","handle","pliers"],"sling","Slingshot"):
				say("Slingshot repaired. Stock up at the dispenser.","unlock")
			else:fail("Needs a frame, band, pliers, handle and trigger.")
		"candy":
			r.refill()
			say("Five hard candies. Return here for more.")
		"ovenhint","oven":note("Baker’s orders","The heat exposes his heart for three seconds. Throw a loose part near the oven, then hit the glowing core with hard candy. Refill by the bench. Storage is northwest, Repair northeast, Oven southeast.")
		"diagram":note("Wall diagram","Match the symbols on the loose cables to their terminals. Circle goes to 3, square to 1 and triangle to 2.")
		"wires":ask("wires","wiring","Use the wall diagram beside the lift. A short circuit will make noise.")
		"lever":
			if not r.has("vial"):fail("Collect the sealed vial first.")
			elif not r.has("wires"):fail("The cables are disconnected.")
			else:
				r.flags.lever=true
				say("Power flows to the elevator.","unlock")

func toys(id:String,p:Vector2)->void:
	match id:
		"gluenote":note("Testing rules","The soldier is blind. Stay perfectly still. Pour glue on the striped test lane in the southeast room, then throw a loose part beyond it. Scrape the glue up to try again.")
		"pot","cabkey":give(id,w.labels[id])
		"cabinet":
			gate("cabinet","cabkey","Adhesive cabinet opened.","Find the cabinet key in Wooden Storage.")
			if not failed:
				effect="door"
				noise_radius=ai.config.hearing.door
		"vat":
			if not r.has("cabinet") or not r.has("pot"):fail("Open the cabinet and bring an empty container.")
			elif glue!=Vector2.INF:fail("Scrape up the existing patch first.")
			else:give("adhesive","Industrial glue")
		"patch":
			if glue!=Vector2.INF:
				glue=Vector2.INF
				r.flags.erase("placed")
				give("adhesive","Industrial glue")
				say("Scraped up. Pour again when ready.","glue")
			elif r.bag.has("adhesive"):
				r.bag.erase("adhesive")
				glue=w.items.patch
				r.flags.placed=true
				say("Trap set. Stand off to one side and throw beyond it.","glue")
			else:fail("Fill the container at the glue vat.")
		"key":
			if ai.facing.dot(ai.pos.direction_to(p))>-.05:fail("Go behind the trapped soldier.")
			else:give("key","Elevator key")

func trapped()->void:
	r.flags.trapped=true
	r.flags.stuck_at=[ai.pos.x,ai.pos.y]
	r.flags.stuck_face=[ai.facing.x,ai.facing.y]
	w.items.key=ai.pos-ai.facing*.42

func tick(dt:float)->void:
	r.thaw=maxf(0,r.thaw-dt)
	if music>0:
		music=maxf(0,music-dt)
		if music<.00001:
			music=0
			cooldown=r.cfg.cool
	else:cooldown=maxf(0,cooldown-dt)

func wrapping(id:String)->void:
	match id:
		"music","remote":
			if id=="remote" and not r.has("linked"):fail("Start the player in Music Control to pair this switch.")
			elif music>0 or cooldown>.001:fail("Player busy. Wait for the remote to reset.")
			else:
				r.flags.linked=true
				music=r.cfg.music
				say("Music on. The Elf follows it for 30 seconds.","music")
		"ledger":note("Elf’s ledger","The one without a name wears green and gold.\nLook for two diamonds and no name tag. A ribbon key opens it.")
		"ribbon":give(id,"Ribbon key")
		"wrong","wrong2":
			noise_radius=12
			fail("An ordinary gift. The ledger describes the right one.")
		"gift":
			if not r.unlock("gift","ribbon"):fail("Look for the ribbon key in Storage.")
			else:
				give("lighter","Unknown Lighter")
				r.code="%04d" % randi_range(0,9999)
				note("Secret present","Unknown Lighter and Elevator Passcode   •   "+r.code+"\nRead this again in your journal.")
		"keypad":
			if not r.has("lighter") or r.code.is_empty():fail("Open the secret present first.")
			else:ask(id,"code","Enter the four digits from the secret present. Reopen your journal if needed.")

func climate(dt:float,p:Vector2)->bool:
	if r.level!=4:return false
	if r.has("torch") or w.safe(p):
		penalty=0
		r.warmth=r.cfg.warmth
	else:
		var extra:=minf(penalty,dt)*(float(r.cfg.penalty)-1)
		penalty=maxf(0,penalty-dt)
		r.warmth=maxf(0,r.warmth-float(r.cfg.drain)*(dt+extra))
	return r.warmth<=0

func winter(id:String)->void:
	if id=="coldnote":
		note("Frost warning","Light small candles to stay warm. Their rings block the Snowman and his shots. Beyond the frozen stores, the great torch melts the old relic.")
	elif not r.has("lighter"):
		fail("The lighter is missing.")
	elif id.begins_with("wick"):
		r.flags[id]=true
		w.update(r.flags)
		say("Candle lit. Warmth restored.","light")
	elif id=="torch":
		r.flags.torch=true
		ai.melt()
		r.thaw=r.cfg.thaw
		r.warmth=r.cfg.warmth
		penalty=0
		say("Heat spreads. The ice begins to melt.","melt")
	elif id=="ice":
		if not r.has("torch"):fail("Solid ice. Ignite the great torch.")
		elif r.thaw>0:fail("Thawing   •   %ds" % ceili(r.thaw))
		else:give("ice","Unknown Fragment VI")

func roof(id:String)->void:
	if id=="notice":
		note("Final delivery","Mira marked the tree on the north side of the roof. Approach the seal. Keep moving between the chimneys when the bells sound.")
	elif id=="tree" and r.phase==0:
		for k in ["part1","part2","part3","part4","part5","ice","vial"]:
			if not r.has(k):
				fail("Bring the six fragments and the enchantment.")
				return
		kind="assembly"
