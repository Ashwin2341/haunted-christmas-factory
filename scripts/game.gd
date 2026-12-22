extends Node3D
const Run:=preload("res://scripts/run_state.gd")
const Space:=preload("res://scripts/space.gd")
const Player:=preload("res://scripts/player.gd")
const Brain:=preload("res://scripts/brain.gd")
const Quests:=preload("res://scripts/quests.gd")
const Stage:=preload("res://scripts/stage.gd")
const Exterior:=preload("res://scripts/exterior.gd")
const Hands:=preload("res://scripts/Hands.gd")
var ui:=preload("res://scripts/interface.gd").new()
var audio:=preload("res://scripts/sound.gd").new()
var archive:=preload("res://scripts/archive.gd").new()
var run:=Run.new()
var pl:=Player.new()
var q:=Quests.new()
var world:Space
var ai:Brain
var stage:Stage
var outer:Exterior
var camera:Camera3D
var hands:Hands
var film:=""
var beat:=-1
var elapsed:=0.0
var focus:=""
var choices:Array[String]=[]
var noises:Array=[]
var debug_view:=false
var auto_test:=false
var target_lock:=""
var reload_time:=0.0
var damage_wave:=0.0
var dead_time:=0.0
var enemy_step:=0.0
var throw_vis:MeshInstance3D
var toss_start:Vector3
var toss_end:Vector3
var toss_elapsed:=0.0

func _ready()->void:
	var verify:=DisplayServer.get_name()=="headless" and "--factory-test" in OS.get_cmdline_user_args()
	if verify:
		auto_test=true
		call_deferred("verify_run")
	add_child(fade)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.color=Color(0,0,0,0)
	fade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(ui)
	ui.setup("user://test_prefs.json" if auto_test else "user://factory_preferences.json")
	ui.command.connect(_command)
	add_child(audio)
	audio.setup()
	audio.volumes(ui.settings)
	if auto_test:
		archive.path="user://qa_slot_%s.json" % OS.get_process_id()
	menu()

func verify_run()->void:
	set_physics_process(false)
	var bot:RefCounted=load("res://scripts/rehearsal.gd").new()
	var success:bool=bot.call("play",self)
	archive.erase()
	clear_scene()
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit(0 if success else 1)

func clear_scene()->void:
	shots.clear()
	for obj:Node in [outer,stage]:
		if is_instance_valid(obj):
			remove_child(obj)
			obj.queue_free()
	outer=null
	stage=null
	ai=null
	choices.clear()
	noises.clear()
	throw_vis=null
	reload_time=0
	dead_time=0
	enemy_step=0
	damage_wave=0
	focus=""

func menu()->void:
	fade.color.a=0
	clear_scene()
	film=""
	outer=Exterior.new()
	add_child(outer)
	outer.setup()
	ui.show_panel("menu",{"has_save":archive.restore()!=null})
	audio.ambience(-1,false,false)

func store()->void:
	if not archive.save(run):
		ui.toast("Cannot save. Check available storage.")

func _command(action:String,value:String="")->void:
	match action:
		"new":
			if not is_instance_valid(outer):menu()
			run=Run.new()
			archive.erase()
			store()
			cinema("opening")
		"continue":
			var existing:=archive.restore()
			if existing:
				run=existing
				build_floor()
			else:menu()
		"resume":ui.show_panel("play")
		"menu":menu()
		"retry":build_floor()
		"credits":ui.show_panel("credits")
		"quit":get_tree().quit()
		"skip":end_film()
		"submit":
			ui.show_panel("play")
			q.answer(target_lock,value)
			outcome()
		"settings_changed":
			audio.volumes(ui.settings)
			if stage:settings()

func cinema(name_id:String)->void:
	film=name_id
	elapsed=0
	beat=-1
	frame(0)

func frame(dt:float)->void:
	elapsed+=dt
	var lines:Array
	var duration:float
	match film:
		"opening":
			lines=q.story.opening
			duration=run.cfg.opening
		"ending":
			lines=q.story.end
			duration=run.cfg.ending
			fade.color.a=clampf(elapsed/3,0,1)
		"assembly":
			lines=q.story.assembly
			duration=run.cfg.assembly
			stage.reveal(minf(1,elapsed/(duration*.5)))
			hands.equip("cannon" if elapsed>=duration*.5 else "empty")
			hands.animate(dt,0)
		"lift":
			lines=[q.story.memory[run.level-1]]
			duration=run.cfg.lift_time
			stage.lift(elapsed/duration,ui.settings.flash)
			fade.color.a=smoothstep(.64,1.0,elapsed/duration)
		_:
			return
	var part:=int(elapsed*lines.size()/duration)
	if part>=lines.size():
		end_film()
	elif part!=beat:
		beat=part
		if film=="opening":
			if part==3:
				build_floor()
			elif outer:outer.beat(part)
			if part==2:audio.play("bang")
		ui.show_panel("film",{"title":{"opening":"CHRISTMAS EVE","lift":"THE LIFT","assembly":"THE SEAL","ending":"CHRISTMAS MORNING"}[film],"text":lines[part],"skip":true})

func end_film()->void:
	var was:=film
	fade.color.a=0
	film=""
	if was=="ending":
		ui.show_panel("end")
		return
	if was=="assembly":
		run.phase=1
		run.take("weapon","Enchanted Hand Cannon")
		store()
		ai.start_boss(1)
		refresh()
		ui.show_panel("play")
		return
	if was=="opening" and beat==3:
		ui.show_panel("play")
	else:build_floor()

func settings()->void:
	camera.fov=ui.settings.fov
	hands.flashing=ui.settings.flash
	stage.env.ambient_light_energy=.62*float(ui.settings.brightness)

func build_floor()->void:
	clear_scene()
	world=Space.new()
	world.setup(run.level,run.flags)
	ai=Brain.new()
	ai.setup(run.level,world,world.route)
	if run.level==1 and run.has("defeated"):
		ai.state="dead"
		dead_time=5
	pl=Player.new()
	pl.pos=world.start
	pl.yaw=PI*.5 if run.level!=5 else 0.0
	q=Quests.new()
	q.setup(run,world,ai)
	if run.level==5 and run.phase>0:ai.start_boss(run.phase)
	stage=Stage.new()
	add_child(stage)
	stage.setup(world)
	if run.level==0:stage.mark_guard()
	if run.level==5:stage.enemy.set_grounded(run.phase==2)
	camera=Camera3D.new()
	stage.add_child(camera)
	camera.near=.025
	camera.current=true
	hands=Hands.new()
	camera.add_child(hands)
	hands.setup()
	settings()
	refresh()
	if run.level==5 and run.has("won"):
		dead_time=3
		unseal()
	audio.ambience(run.level,false,false)
	ui.show_panel("play")
	sync(0)

func refresh()->void:
	world.update(run.flags)
	choices.clear()
	for id:String in world.items:
		var visible_now:=q.active(id)
		stage.actors[id].visible=visible_now
		if visible_now:choices.append(id)
	if run.level==5:
		stage.actors.tree.visible=true
		stage.tags.tree.visible=run.phase==0
		stage.seal.visible=not run.has("won")
		stage.portal.visible=run.has("won")
		stage.storm.emitting=not run.has("won")
	if run.level==4:
		for id:String in world.items:
			if id.begins_with("wick") or id=="torch":
				var on:=not q.active(id)
				stage.actors[id].visible=true
				stage.actors[id].get_node("Flame").visible=on
				stage.tags[id].text="Warmth" if on else "Ignite "+str(world.labels[id])
	if run.level==2:
		stage.test_lane(q.glue!=Vector2.INF)
		stage.actors.patch.visible=true
		stage.tags.patch.visible=not run.has("trapped")
		world.labels.patch="Scrape up glue" if q.glue!=Vector2.INF else "Pour industrial glue"
		stage.tags.patch.text=world.labels.patch
		stage.actors.key.position=stage.v(world.items.key)
		stage.enemy.set_key_visible(not run.has("key"))
	hands.equip(tool())

func tool()->String:
	if run.level==0 and run.has("bait"):return "meatloaf"
	if run.level==1 and run.has("sling"):return "slingshot"
	if run.level==2 and run.has("adhesive"):return "glue"
	if run.level==4:return "lighter"
	if run.level==5 and run.phase>0:return "cannon"
	return "empty"

func journal()->void:
	var txt:=q.goal()+"\n\nPACK   /   "+("Empty" if run.bag.is_empty() else ", ".join(run.bag.values()))
	txt+="\n\n"+ui.hint("interact")+"   Inspect, pick up or hide     "+ui.hint("throw_prop")+"   Throw\n"+ui.hint("use")+"   Use equipped tool     "+ui.hint("crouch")+"   Crouch"
	for title:String in run.notes:
		txt+="\n\n"+title.to_upper()+"\n"+str(run.notes[title])
	ui.show_panel("inventory",{"title":"Alex’s journal","text":txt})

func interact(id:String)->void:
	if pl.hidden!="":
		pl.hide("")
		return
	if id=="":return
	if id.begins_with("hide"):
		pl.hide(id)
		ui.caption("Hidden  •  Use interact to leave")
		return
	if id.begins_with("wick") or id=="torch":hands.play("light")
	if id=="patch":hands.play("pour")
	q.use(id,pl.pos)
	outcome()

func outcome()->void:
	if q.effect=="melt":shots.clear()
	if q.effect=="light" and world.safe(pl.pos):
		run.warmth=run.cfg.warmth
		q.penalty=0
	if q.kind=="assembly":
		pl.pos=Vector2(0,-9.75)
		pl.yaw=0
		pl.pitch=0
		sync(0)
		stage.tags.tree.visible=false
		audio.play("chime")
		cinema("assembly")
		return
	if q.kind=="travel":
		store()
		camera.position=Vector3(0,1.57,13.74)
		camera.rotation=Vector3(0,PI,0)
		hands.visible=false
		stage.tags.lift.visible=false
		audio.play("lift")
		if run.level==1:cue("growl","One last growl")
		cinema("lift")
		return
	if q.puzzle!="":
		target_lock=q.puzzle
		ui.show_panel(q.kind,{"title":q.title,"text":q.reading})
		return
	if q.reading!="":
		ui.show_panel("note",{"title":q.title,"text":q.reading})
	if q.message!="":ui.toast(q.message)
	if q.effect!="":audio.play(q.effect)
	if q.effect in ["pickup","unlock","paper"]:hands.play("pickup")
	if q.noise_radius>0:noises.append(pl.noise(pl.pos,"door" if q.effect=="door" else "impact",q.noise_radius))
	refresh()
	store()

func direction()->Vector2:
	return Vector2.UP.rotated(-pl.yaw)

func toss()->void:
	if is_instance_valid(throw_vis):return
	toss_elapsed=0
	var landing:=world.landing(pl.pos,direction(),clampf(float(run.cfg.throw)+pl.pitch*4,1.2,8))
	toss_start=camera.position
	toss_end=stage.v(landing,.14)
	throw_vis=orb(toss_start,.17,"b64132" if run.has("bait") else "efbd78")
	hands.play("throw")
	audio.play("throw")

func orb(at:Vector3,size:float,ink:String)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	var shape:=SphereMesh.new()
	shape.radial_segments=10
	shape.rings=5
	shape.radius=size
	shape.height=2*size
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(ink)
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	shape.material=mat
	node.mesh=shape
	stage.add_child(node)
	node.position=at
	return node

func throw_tick(dt:float)->void:
	if not is_instance_valid(throw_vis):return
	toss_elapsed+=dt
	var u:=minf(1,toss_elapsed/.45)
	throw_vis.position=toss_start.lerp(toss_end,u)+Vector3.UP*(u*(1-u)*3)
	if u>=1:
		var pt:=Vector2(toss_end.x,toss_end.z)
		q.toss(pt)
		if run.level==2:audio.play("toy",pl.pos.direction_to(pt).rotated(pl.yaw).x)
		if q.bait!=pt:throw_vis.queue_free()
		else:throw_vis.name="Meatloaf"
		throw_vis=null
		if q.noise_radius>0:
			noises.append(pl.noise(pt,"throw",q.noise_radius))
			q.noise_radius=0
		outcome()

func _unhandled_input(event:InputEvent)->void:
	if ui.mode!="play" or not stage:return
	if ai.state=="crash":return
	if event is InputEventMouseMotion:
		pl.look(event.relative*float(ui.settings.sensitivity))
	if event is InputEventKey and event.pressed and not event.echo and OS.is_debug_build():
		if event.keycode==KEY_F3:debug_view=not debug_view
		if debug_view and event.keycode>=KEY_1 and event.keycode<=KEY_6:
			debug_start(event.keycode-KEY_1)
			return
	if event.is_action_pressed("pause"):
		ui.show_panel("pause")
	elif event.is_action_pressed("inventory"):journal()
	elif event.is_action_pressed("interact"):interact(focus)
	elif pl.hidden=="": 
		if event.is_action_pressed("throw_prop"):toss()
		elif event.is_action_pressed("use"):use_tool()

func debug_start(index:int)->void:
	run=Run.new()
	run.level=index
	if index>=1:
		for i in 5:run.take("part"+str(i+1),"Fragment "+str(i+1))
	if index>=2:run.take("vial","Unknown Enchantment I")
	if index>=4:run.take("lighter","Lighter")
	if index>=5:run.take("ice","Unknown Fragment VI")
	build_floor()

func use_tool()->void:
	if tool()=="meatloaf":toss()
	elif tool() in ["slingshot","cannon"]:fire()
	else:interact(focus)

func hurt(reason:String)->void:
	if run.grace>0 or ui.mode!="play":return
	audio.play("hurt")
	if run.lose():
		archive.erase()
		ui.show_panel("over")
	else:
		store()
		ui.show_panel("retry",{"lives":run.lives,"reason":reason})

func cue(sound:String,text:String)->void:
	var dir:=pl.pos.direction_to(ai.pos).rotated(pl.yaw)
	var where:=("Left" if dir.x<0 else "Right") if absf(dir.x)>.52 else ("Ahead" if dir.y<=0 else "Behind")
	audio.play(sound,dir.x)
	ui.caption(where+"   /   "+text)

func consume()->void:
	for e:Dictionary in ai.events:
		match e.type:
			"shoot":incoming(e)
			"crash":
				shots.clear()
				run.phase=2
				store()
				ui.toast(q.story.crash[0])
			"ground":
				stage.enemy.set_grounded(true)
				ui.toast(q.story.crash[1])
			"cue":cue(e.sound,e.text)
			"hit":hurt(ai.config.name)
			"defeat":
				if run.level==1:cue("impact","The gingerbread guard crumbles")
				if run.level==5:
					run.flags.won=true
					shots.clear()
					unseal()
					audio.play("warm")
					store()
				if run.level==1:
					run.flags.defeated=true
					ui.toast("The core shatters. Collect the sealed vial.")
					refresh()
					store()
			"trapped":
				q.trapped()
				refresh()
				store()
			"bait_end":
				q.bait=Vector2.INF
				var food:=stage.get_node_or_null("Meatloaf")
				if food:food.queue_free()
	ai.events.clear()

func movement(dt:float)->void:
	pl.look(Input.get_vector("look_left","look_right","look_up","look_down")*float(ui.settings.pad_sensitivity)*dt)
	var input:=Input.get_vector("left","right","forward","back")
	var old:=pl.pos
	pl.pos=world.slide(old,pl.vector(input,Input.is_action_pressed("run"),Input.is_action_pressed("crouch"),dt))
	pl.speed=old.distance_to(pl.pos)/dt
	pl.step-=pl.speed*dt
	if pl.speed>.02 and pl.step<=0:
		pl.step=run.cfg.step_length
		noises.append(pl.noise(pl.pos,pl.stance,0))
		audio.play("step")

func _physics_process(dt:float)->void:
	if ui.mode=="film":
		frame(dt)
		return
	if ui.mode!="play" or not stage:return
	if ai.state=="crash":
		ai.tick(dt,pl.sensory([],Vector2.INF,Vector2.INF,false,false))
		consume()
		sync(dt)
		return
	run.grace=maxf(0,run.grace-dt)
	q.tick(dt)
	audio.ambience(run.level,q.music>0,(run.level==4 and run.has("torch")) or run.has("won"))
	movement(dt)
	if run.level==5 and run.has("won") and absf(pl.pos.x)<1.11 and pl.pos.y< -13.15:
		archive.erase()
		audio.play("warm")
		cinema("ending")
		return
	throw_tick(dt)
	projectiles(dt)
	var warm_before:=run.warmth
	if q.climate(dt,pl.pos):
		hurt("Frozen in the workshop")
		return
	if warm_before>float(run.cfg.warning) and run.warmth<=float(run.cfg.warning):
		audio.play("cold")
		ui.toast("Freezing. Reach a lit candle.")
	var hidden_pos:Vector2=world.items.get(pl.hidden,Vector2.INF)
	ai.tick(dt,pl.sensory(noises,hidden_pos,q.glue,q.music>0,world.safe(pl.pos)))
	noises.clear()
	footfall(dt)
	consume()
	sync(dt)

func footfall(dt:float)->void:
	if ai.speed<.05 or ai.state in ["trapped","dead","crash"]:return
	enemy_step-=ai.speed*dt
	if enemy_step>0.0:return
	enemy_step=1.85 if ai.phase!=1 else 7.5
	if ai.pos.distance_to(pl.pos)>11.0 or not world.clear(ai.pos,pl.pos):return
	var s:String=["chain","step","wood","paper","snow","sleigh" if ai.phase==1 else "heavy"][run.level]
	if ui._caption_time<=0.0:
		cue(s,str(ai.config.name)+(" overhead" if ai.phase==1 else " nearby"))
	else:
		audio.play(s,pl.pos.direction_to(ai.pos).rotated(pl.yaw).x)

func sync(dt:float)->void:
	camera.position=stage.v(pl.pos,pl.eye if pl.hidden=="" else 1.02)
	camera.rotation=Vector3(pl.pitch,pl.yaw,0)
	damage_wave=move_toward(damage_wave,0,dt*.6)
	if ui.settings.shake:camera.rotation.x+=damage_wave*.28
	if run.level==3:stage.inspect(ai._inspecting if ai.state=="inspect" else Vector2.INF,ai.progress)
	hands.animate(dt,pl.speed)
	hands.visible=pl.hidden==""
	stage.animate(dt,camera.position,ui.settings.flash)
	if run.level==4 and run.has("torch"):
		stage.actors.ice.get_node("Ice").scale.y=maxf(.001,run.thaw/float(run.cfg.thaw))
		stage.tags.ice.text="Unknown Fragment VI" if run.thaw<=0 else "Melting  •  %ds" % ceili(run.thaw)
		stage.tags.ice.position.y=1.29+1.35*run.thaw/float(run.cfg.thaw)
	if ai.state=="dead":dead_time+=dt
	stage.enemy.visible=dead_time<1.4 and (run.level!=5 or ai.phase>0)
	stage.enemy.position=stage.v(ai.pos,ai.height)
	stage.enemy.rotation.y=atan2(-ai.facing.x,-ai.facing.y)
	stage.enemy.animate(dt,ai.state,ai.progress,ai.speed)
	if ai.state=="crash":
		camera.position=stage.enemy.position+Vector3(0,3.5,8)
		camera.look_at(stage.enemy.position+Vector3.UP*1.35)
		if ui.settings.shake:
			camera.rotation.z+=.035*sin(ai.age*57.0)*sin(PI*ai.progress)
		hands.visible=false
	focus=world.nearby(pl.pos,direction(),choices)
	var prompt:="" if focus=="" else ui.hint("interact")+"   "+str(world.labels[focus])
	if pl.hidden!="":prompt=ui.hint("interact")+"   Leave hiding place"
	var debug:=""
	if OS.is_debug_build() and debug_view:
		debug="F3     1–6 skip   %s   %s\nSeen %s  timer %.1f   sight %s\nHearing %s  •  position %s" % [ai.state,ai.cause,ai.last_known,ai.timer,ai.config.sight,ai.config.hearing,pl.pos.round()]
	var bearing:String=["N","NE","E","SE","S","SW","W","NW"][posmod(roundi(-pl.yaw*4.0/PI),8)]
	ui.hud({"heading":bearing,"title":world.plan.title,"lives":run.lives,"objective":q.goal(),"prompt":prompt,"warmth":run.warmth if run.level==4 else -1,"ammo":ammo(),"hp":ai.hp if ai.phase>0 else -1,"hidden":pl.hidden!="","debug":debug,"cross":true})

var shots:=preload("res://scripts/shots.gd").new()
func fire()->void:
	if reload_time>0 or ai.state in ["crash","dead"]:return
	var candy:=run.level==1
	if candy:
		if run.candy<=0:
			ui.toast("Refill hard candy in the Repair room.")
			return
		run.candy-=1
		store()
	var start:=camera.position
	var velocity:Vector3=-camera.global_basis.z*float(run.cfg.candy_speed if candy else run.cfg.shot_speed)
	shots.add(orb(start,.085 if candy else .18,"ff5975" if candy else "e7fcff"),start,velocity,"candy" if candy else "cannon")
	hands.play("fire")
	audio.play("shot" if candy else "cannon")
	reload_time=.38 if candy else float(run.cfg.reload)
	damage_wave=.04 if candy else .11

func projectiles(dt:float)->void:
	reload_time=maxf(0,reload_time-dt)
	var centre:=stage.v(ai.pos,ai.height+float(run.cfg.hit_height if run.level==1 else run.cfg.boss_height))
	for result in shots.tick(dt,world,stage.v(pl.pos,1.1),centre):
		if result in ["body","core","cannon"]:
			if ai.shoot(result!="body"):audio.play("impact")
			if ai.state in ["crash","dead"]:
				shots.clear()
				break
		elif result=="snow":
			if not world.safe(pl.pos) and not run.has("torch"):
				q.penalty=run.cfg.penalty_time
				run.warmth=maxf(0,run.warmth-float(run.cfg.snow_hit))
				cue("cold","Freezing faster")
		else:hurt("Hit by a rooftop attack")

func ammo()->String:
	if run.level==5 and run.phase>0:return "Recharging   %.1fs" % reload_time if reload_time>0 else ui.hint("use")+"   Fire    •    Unlimited"
	if run.level==2 and q.glue!=Vector2.INF and not run.has("trapped"):return ui.hint("throw_prop")+"   Throw a toy"
	if q.music>0:return "Carol   •   %ds" % ceili(q.music)
	if q.cooldown>0:return "Music ready in %ds" % ceili(q.cooldown)
	if tool()=="meatloaf":return ui.hint("throw_prop")+"   Throw meatloaf"
	if tool()=="slingshot":return "%s Throw     %s Fire    •    %d / 5" % [ui.hint("throw_prop"),ui.hint("use"),run.candy]
	return ""

func incoming(e:Dictionary)->void:
	var at:=stage.v(ai.pos,ai.height+1.62)
	var end:=stage.v(e.target,1.1)
	var size:=.39 if e.kind=="strong" else .18
	var ball:=orb(at,size,"ffb595" if e.kind=="strong" else "d4faff")
	shots.add(ball,at,at.direction_to(end)*float(e.speed),e.kind,end)

var fade:=ColorRect.new()
func unseal()->void:
	ai.state="dead"
	ai.hp=0
	world.blocks.remove_at(0)
	world.blocks.append(Rect2(-2,-17,4,3))
	refresh()
	stage.light(Vector3(0,2,-11.7),"fff9ac",6,10)
	ui.toast("The storm fades. Enter the glowing tree.")
