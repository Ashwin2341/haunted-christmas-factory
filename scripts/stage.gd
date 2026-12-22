extends Node3D
const Space:=preload("res://scripts/space.gd")
const Builder:=preload("res://scripts/Facets.gd")
const Models:=preload("res://scripts/EnemyModel.gd")
const PALETTES:=[["41242b","854038","ffd598","3b3035"],["392535","ad4453","ffdda9","644453"],["263331","95603a","ffe097","504137"],["193934","872d3e","ffda8b","214744"],["254062","5b8cad","bef5ff","92b1d1"],["162e50","96273d","ffe7ac","cbdff7"]]
var f:=Builder.new()
var props:=preload("res://scripts/Props.gd").new()
var w:Space
var env:=Environment.new()
var actors:Dictionary={}
var tags:Dictionary={}
var lights:Array[OmniLight3D]=[]
var enemy:=Models.new()
var elapsed:=0.0
var base:Node3D
var lamp:OmniLight3D
var tint:Array
var panels:Array[Node3D]=[]
var cupboards:Dictionary={}

func v(a:Vector2,h:float=0.0)->Vector3:
	return Vector3(a.x,h,a.y)

func tag(n:Node3D,s:String,y:float,ink:String="ffe4a1",sz:int=36)->Label3D:
	var l:=Label3D.new()
	l.text=s
	l.font_size=sz
	l.pixel_size=.0065
	l.outline_size=10
	l.modulate=Color.from_string(ink,Color.WHITE)
	l.position.y=y
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test=false
	l.visibility_range_end=9.8
	l.double_sided=true
	n.add_child(l)
	return l

func light(pt:Vector3,color:String,power:float,r:float)->OmniLight3D:
	var l:=OmniLight3D.new()
	l.light_color=Color.from_string(color,Color.WHITE)
	l.omni_range=r
	l.light_energy=power
	add_child(l)
	l.position=pt
	return l

func setup(space:Space)->void:
	w=space
	base=f.joint(self,Vector3.ZERO)
	tint=PALETTES[w.index]
	var sky:=WorldEnvironment.new()
	sky.environment=env
	add_child(sky)
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("102136")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("c1cfe3")
	env.ambient_light_energy=.59
	env.fog_enabled=true
	env.fog_light_color=Color.from_string(tint[0],Color.WHITE)
	env.fog_density=.028 if w.index<5 else .017
	var moon:=DirectionalLight3D.new()
	add_child(moon)
	moon.rotation_degrees=Vector3(-52,-31,0)
	moon.light_energy=.6
	moon.light_color=Color("d8e4ff")
	lamp=light(Vector3.ZERO,"fff2d0",1.35,5.2)
	for a:Array in w.plan.areas:
		var width:float=a[2]-a[0]
		var depth:float=a[3]-a[1]
		var center:=Vector3((a[0]+a[2])*.5,-.09,(a[1]+a[3])*.5)
		f.box(base,center,Vector3(width,.17,depth),tint[3])
		if w.index<5:
			f.box(base,center+Vector3.UP*4.39,Vector3(width,.2,depth),tint[0])
		if width>=6 and depth>=6 and w.index<5:
			var lamp_pt:=center+Vector3.UP*3.99
			f.box(base,lamp_pt,Vector3(2,.085,.36),tint[2],Vector3.ZERO,true)
			lights.append(light(lamp_pt-Vector3.UP*.22,"ff8547" if w.index==0 else tint[2],3.8,9))
	for key:Vector2i in w.cells:
		var here:=Vector3(key.x+.5,-.027,key.y+.5)
		if w.index<5:
			f.box(base,here,Vector3(.97,.05,.97),Color.from_string(tint[3],Color.WHITE).lightened(.035 if (key.x+key.y)%2 else .095).to_html(false))
	for r in w.walls:
		var pt:=v(r.get_center())
		var size:=Vector3(r.size.x,0,r.size.y)
		var roof:=w.index==5
		var high:=1.12 if roof else 4.27
		f.box(base,pt+Vector3.UP*high*.5,size+Vector3.UP*high,tint[0])
		for h:float in [.1,1.05,1.18,3.58]:
			if roof and h>1.1:continue
			f.box(base,pt+Vector3.UP*h,size+Vector3(.045,.072,.045),tint[1] if h!=1.18 else "b99355")
		var axis:=Vector3.RIGHT if size.x>size.z else Vector3.BACK
		var count:=maxi(1,int(maxf(size.x,size.z)/2))
		for i in count:
			var x:=pt+axis*(float(i)/count-.5)*maxf(size.x,size.z)
			f.box(base,x+Vector3.UP*high*.5,Vector3(.21,high,.21),"271e23")
			if not roof:
				f.box(base,x+Vector3.UP*3.4,Vector3(.255,.13,.255),tint[2],Vector3.ZERO,true)
	var decor:=preload("res://scripts/Furnish.gd").new()
	add_child(decor)
	decor.setup(w.index)
	if w.index<5:
		for i in w.plan.rooms.size():
			var pt:Vector2=[Vector2(-7,10),Vector2(-7,-9),Vector2(7,-9),Vector2(7,10)][i]
			var n:=f.joint(self,v(pt))
			tag(n,w.plan.rooms[i].to_upper(),3.12,tint[2],39)
		for dx in [-1,1]:
			f.box(base,Vector3(dx*1.32,1.7,15.74),Vector3(.22,3.4,.28),"bb9658")
		f.box(base,Vector3(0,3.2,15.77),Vector3(2.7,.3,.22),"b99552")
		tag(f.joint(self,Vector3(0,0,15.49)),"▲   LIFT",2.93)
	for id:String in w.items:
		var anchor:=f.joint(self,v(w.items[id]),id)
		actors[id]=anchor
		var hidden:=id.begins_with("hide")
		var special:=w.doors.has(id)
		var label:String=w.labels[id]
		if id in ["gift","wrong","wrong2"]:
			label+=("   ○ ○" if id=="wrong2" else "   ◇ ◇")
			w.labels[id]=label
		tags[id]=tag(anchor,label,2.07 if special or hidden else 1.62,"a7e3db" if hidden else "ffdf95",28)
		if special:
			var rr:Rect2=w.doors[id]
			var approach:Vector2={"kitchen":Vector2.LEFT,"kitchen2":Vector2.UP,"kitchen3":Vector2.DOWN,"return":Vector2.UP,"door":Vector2.LEFT}[id]
			tags[id].position+=v(approach*.23)
			f.box(anchor,v(rr.get_center()-Vector2(w.items[id]),1.74),Vector3(rr.size.x,3.48,rr.size.y),"8d4e30")
		elif hidden:
			props.build(anchor,id,w.index)
			if anchor.has_node("Artwork/Leaf1"):
				cupboards[id]=[anchor.get_node("Artwork/Leaf-1"),anchor.get_node("Artwork/Leaf1")]
			tags[id].position.y=2.25
		elif id=="lift":
			for side in [-1,1]:
				var panel:=f.joint(anchor,Vector3.ZERO)
				panels.append(panel)
				f.box(panel,Vector3(.62*side,1.4,.11),Vector3(1.19,2.8,.16),"454953")
				f.box(panel,Vector3(.125*side,1.3,-.01),Vector3(.055,1.05,.05),"dbb380")
			tags[id].position.y=2
		else:
			fixture(anchor,id)
	f.finish()
	add_child(enemy)
	enemy.setup(w.index)

func fixture(n:Node3D,id:String)->void:
	if id.begins_with("wick") or id=="torch":
		firelight(n,id=="torch")
		if id=="torch":tags[id].position.y=3.35
		return
	if id=="ice":
		var glacier:=f.joint(n,Vector3.ZERO,"Ice")
		f.rod(glacier,Vector3.ZERO,Vector3.UP*1.92,1.1,.82,"7ac2e5",8)
		for i in 6:
			var a:=i*PI/3
			f.rod(glacier,Vector3(cos(a),0,sin(a)),Vector3(cos(a)*.8,1+i*.27,sin(a)*.8),.29,.035,"a2eaff",6)
		f.hoop(n,Vector3.UP*.73,Vector2(.28,.28),.052,"e4c480")
		f.egg(n,Vector3.UP*.73,Vector3(.27,.27,.14),"81faff",12,6,true)
		tags[id].position.y=2.64
		return
	if id=="tree":
		rooftop(n)
		return
	if id=="key" or id=="patch":return
	props.build(n,id,w.index)
	tags[id].position.y=props.height(id)

func animate(dt:float,at:Vector3,flash:bool)->void:
	elapsed+=dt
	lamp.position=at
	if lights.size():
		lights[0].light_energy=3.65+(.14*sin(elapsed*11.2)+.18*sin(elapsed*18) if flash else 0.0)

func lift(t:float,flash:bool)->void:
	for i in panels.size():
		panels[i].position.x=(2*i-1)*1.16*smoothstep(.08,.86,t)
	lamp.light_energy=1.35+(.43*sin(t*31.0) if flash else 0.0)

func inspect(at:Vector2,progress:float)->void:
	for id:String in cupboards:
		var angle:=sin(progress*PI)*1.32 if w.items[id]==at else 0.0
		cupboards[id][0].rotation.y=-angle
		cupboards[id][1].rotation.y=angle

func mark_guard()->void:
	var line:Array=[]
	for k in 41:
		var a:=PI*(float(k)/40.0+.5)
		var p:=Vector3(13,.026,-7)+Vector3(cos(a),0,sin(a))*float(w.tune.territory)
		line.append(p)
		if k%2==0:f.box(base,p,Vector3(.16,.03,.46),"ff5841",Vector3(0,-a,0),true)
	f.chain(base,line,.045,"ff5734",true)
	f.finish()

func test_lane(poured:bool)->void:
	var n:Node3D=actors.patch
	var patch:=n.get_node_or_null("Surface") as Node3D
	if patch:
		patch.visible=poured
		return
	for i in 10:
		for j in [-1,1]:
			f.box(n,Vector3(-.9+i*.2,.03,j),Vector3(.19,.04,.15),"efd475" if i%2==0 else "15181d")
	f.box(n,Vector3(0,.018,0),Vector3(2,.02,2),"40505b")
	patch=f.joint(n,Vector3.ZERO,"Surface")
	f.box(patch,Vector3(0,.042,0),Vector3(2,.025,2),"c4e8ad",Vector3.ZERO,true)
	for i in 19:
		f.egg(patch,Vector3(sin(i*34)*.89,.062,cos(i*3)*.85),Vector3(.095,.026,.12),"edfcd1")
	patch.visible=poured
	f.finish()

func firelight(n:Node3D,big:bool)->void:
	var y:=1.86 if big else .91
	var width:=.28 if big else .085
	f.rod(n,Vector3.ZERO,Vector3.UP*(y*.63),width*1.45,width*.85,"af773c")
	f.rod(n,Vector3.UP*(y*.63),Vector3.UP*y,width*.8,width*1.55 if big else width*.9,"a95c27" if big else "fff3b4")
	var flame:=f.joint(n,Vector3.UP*y,"Flame")
	f.rod(flame,Vector3.ZERO,Vector3.UP*width*4.6,width*1.2,.01,"ff9c31",8,true)
	f.egg(flame,Vector3.UP*width,Vector3(1.22,1.5,1.22)*width,"ffef82",8,4,true)
	var shine:=OmniLight3D.new()
	flame.add_child(shine)
	shine.light_color=Color("ff913b")
	shine.light_energy=4 if big else 2.3
	shine.omni_range=8 if big else 4
	if not big:
		for k in 36:
			var a:=k*TAU/36
			f.box(flame,Vector3(cos(a)*3,.04-y,sin(a)*3),Vector3(.07,.02,.25),"ffdf81",Vector3(0,-a,0),true)

var seal:Node3D
var portal:Node3D
var pieces:Array[Node3D]=[]
var storm:CPUParticles3D
func rooftop(n:Node3D)->void:
	var root:=f.joint(n,Vector3(0,0,-3),"Pine")
	f.rod(root,Vector3.ZERO,Vector3.UP*6,1.85,1.09,"4c2b2d",12)
	for i in 7:
		var radius:=5.0-i*.59
		var bottom:=3.42+i*1.40
		f.rod(root,Vector3.UP*bottom,Vector3.UP*(bottom+4.2),radius,.12,"164941" if i%2==0 else "24584a",12)
		f.rod(root,Vector3.UP*(bottom+.63),Vector3.UP*(bottom+4.34),radius*.90,.06,"b8d5db",12)
		for j in 22:
			var angle:=j*TAU/22
			f.egg(root,Vector3(cos(angle)*radius,bottom+.13*sin(4*angle),sin(angle)*radius),Vector3.ONE*.12,["ffc675","cd4249","80ece9"][j%3],6,4,true)
	for j in 5:
		f.box(root,Vector3.UP*14.65,Vector3(.21,2,.2),"ffdd73",Vector3(0,0,j*PI/5),true)
	portal=f.joint(root,Vector3(0,0,1.81))
	f.box(portal,Vector3.UP*1.41,Vector3(2.6,2.82,.12),"fff0a4",Vector3.ZERO,true)
	portal.visible=false
	seal=f.joint(root,Vector3(0,0,1.87))
	f.box(seal,Vector3.UP*1.42,Vector3(2.3,2.84,.21),"722a31")
	f.hoop(seal,Vector3(0,1.47,.2),Vector2(.77,.77),.055,"ffd678",true)
	for j in 6:
		var piece:=f.joint(seal,Vector3(0,1.47,.2))
		f.egg(piece,Vector3.ZERO,Vector3(.13,.15,.16),"9bfaff",6,4,true)
		pieces.append(piece)
	reveal(0)
	storm=CPUParticles3D.new()
	add_child(storm)
	storm.position.y=14
	storm.amount=1850
	storm.lifetime=6.5
	storm.preprocess=5
	storm.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	storm.emission_box_extents=Vector3(24,1,24)
	storm.direction=Vector3(.4,-1,0)
	storm.gravity=Vector3(0,-.9,0)
	storm.initial_velocity_min=2.9
	storm.initial_velocity_max=4
	storm.mesh=BoxMesh.new()
	storm.mesh.size=Vector3(.045,.092,.045)
	light(Vector3(0,2.3,-11),"ffa045",3.3,6)

func reveal(t:float)->void:
	for j in pieces.size():
		var angle:=TAU*j/6+t*TAU
		var radius:=.62*(1-t)
		pieces[j].position=Vector3(cos(angle)*radius,1.47+sin(angle)*radius,.25+t*.65)
