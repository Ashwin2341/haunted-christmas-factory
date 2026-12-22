extends Node3D

## A miniature Vale street. Coordinates are local metres, factory doors at (0,0,0).
const Facets := preload("res://scripts/Facets.gd")
const NIGHT := "#132531"
const PINE := "#103c38"
const GOLD := "#c7964a"
const WINE := "#843034"
const LIGHT := "#ffd28b"
const SNOW := "#d6e6ea"
const STRAND: Array[String] = ["#f89b58","#fa6752","#fff2ae","#84d7b9","#fdc374"]
var camera: Camera3D
var _f := Facets.new()
var _rng := RandomNumberGenerator.new()
var _street: Node3D
var _door_left: Node3D
var _door_right: Node3D
var _parcel: Node3D
var _stage: int = -1
var _elapsed: float = 0.0
var _blackout: MeshInstance3D
var _film_lights: Array[OmniLight3D] = []

func setup() -> void:
	_rng.seed = 2412
	_street = _f.joint(self,Vector3.ZERO,"Ember Street")
	camera = Camera3D.new()
	add_child(camera)
	camera.fov = 47.0
	camera.current = true
	_blackout = MeshInstance3D.new()
	_blackout.mesh = QuadMesh.new()
	_blackout.mesh.size = Vector2(16,5)
	_blackout.position = Vector3(0,0,-0.17)
	var dark := StandardMaterial3D.new()
	dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dark.albedo_color = Color.BLACK
	dark.disable_fog = true
	_blackout.material_override = dark
	camera.add_child(_blackout)
	_sky()
	_factory()
	_gate()
	_foreground()
	_present()
	_f.finish()
	beat(-1)

func beat(index: int) -> void:
	if index == _stage and _elapsed > 0.0:
		return
	_stage = index
	_elapsed = 0
	_blackout.visible = _stage >= 2
	_street.visible = _stage < 2
	_parcel.visible = _stage == 0
	_process(0)

func _process(delta: float) -> void:
	if not camera:
		return
	_elapsed += delta
	var t: float = _elapsed
	match _stage:
		-1:
			camera.position = Vector3(-8.2,3.0,25.2)
			camera.look_at(to_global(Vector3(-5.9,5.85,0)))
			_door_left.rotation.y = 0
			_door_right.rotation.y = 0
		0:
			var a: float = smoothstep(0,5,t)
			camera.position = Vector3(0.35,1.81,12.5-4*a)
			camera.look_at(to_global(Vector3(0,0.5+2.8*a,0)))
			_parcel.position = Vector3(0.11,-0.215-0.165*a,-0.885)
			_parcel.rotation = Vector3(0.25,-0.29,0.04)
			_door_left.rotation.y = 1.01
			_door_right.rotation.y = -1.01
		1:
			camera.position = Vector3(-0.12,1.68,7.9-3.12*smoothstep(0,4,t))
			camera.look_at(to_global(Vector3(0,2.04,0)))
			var shut: float = 1.0-smoothstep(3.5,3.89,t)
			_door_left.rotation.y = 1.01*shut
			_door_right.rotation.y = -1.01*shut
			for lantern: OmniLight3D in _film_lights:
				lantern.light_energy = 2.2*shut
		_:
			pass

func _torch(pos: Vector3, radius: float, energy: float, color: String = "#ffc986") -> OmniLight3D:
	var light := OmniLight3D.new()
	light.omni_range = radius
	light.light_color = Color(color)
	light.light_energy = energy
	_street.add_child(light)
	light.position = pos
	return light

func _sign(parent: Node3D, pos: Vector3, text: String, pixels: float, tint: String = LIGHT) -> Label3D:
	var label := Label3D.new()
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Georgia","Cambria","Times New Roman","DejaVu Serif"])
	font.font_weight = 700
	label.text = text
	label.font = font
	label.font_size = 112
	label.outline_size = 0
	label.pixel_size = pixels / 112.0
	label.modulate = Color(tint)
	label.shaded = false
	parent.add_child(label)
	label.position = pos
	return label

func _box(x: float, y: float, z: float, w: float, h: float, d: float, tint: String, light: bool = false) -> void:
	_f.box(_street,Vector3(x,y,z),Vector3(w,h,d),tint,Vector3.ZERO,light)

func _pole(a: Vector3,b: Vector3,r: float,color: String) -> void:
	_f.rod(_street,a,b,r,r,color,7)

func _sky() -> void:
	# Backdrop, moon and specks are unlit so the scene works with any night lighting.
	_box(0,25,-67,260,100,2,"#132a3d",true)
	_f.egg(_street,Vector3(5,37,-59),Vector3(7.0,7.0,1.0),"#ffebbc",20,16,true)
	for i: int in 120:
		var x: float = _rng.randf_range(-72,72)
		var y: float = _rng.randf_range(12,55)
		var s: float = _rng.randf_range(0.02,0.082)
		_box(x,y,-63,s,s,0.08,"#dae8dd",true)
	for i: int in 23:
		var x: float = -65.0 + i*6.0
		var h: float = _rng.randf_range(13,29)
		_f.rod(_street,Vector3(x,0,-39),Vector3(x+4,h,-42),11,0.1,"#244353",6,true)
	for i: int in 17:
		var x: float = -37.0 + i*4.6
		var h: float = _rng.randf_range(12,22)
		_f.rod(_street,Vector3(x,0,-23),Vector3(x,h,-23),4.2,0.05,"#1a3542",5,true)
	var snowfall := CPUParticles3D.new()
	_street.add_child(snowfall)
	snowfall.position = Vector3(-2.5,19,8)
	snowfall.amount = 1000
	snowfall.lifetime = 13.5
	snowfall.preprocess = 12
	snowfall.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	snowfall.emission_box_extents = Vector3(23,1,14)
	snowfall.direction = Vector3(0.2,-1,0)
	snowfall.spread = 15
	snowfall.gravity = Vector3(0,-0.04,0)
	snowfall.initial_velocity_min = 1.45
	snowfall.initial_velocity_max = 2.2
	snowfall.scale_amount_min = 0.4
	snowfall.scale_amount_max = 1.1
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.037,0.054,0.034)
	var snow_mat := StandardMaterial3D.new()
	snow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	snow_mat.albedo_color = Color("#dce9ea")
	mesh.material = snow_mat
	snowfall.mesh = mesh

func _festoon(a: Vector3, b: Vector3, depth: float, count: int) -> void:
	var last: Vector3 = a
	for i: int in count + 1:
		var p: float = float(i)/count
		var spot: Vector3 = a.lerp(b,p) - Vector3.UP*sin(PI*p)*depth
		if i > 0:
			_pole(last,spot,0.038,PINE)
		_f.egg(_street,spot-Vector3.UP*0.08,Vector3(0.084,0.12,0.084),STRAND[i%STRAND.size()],6,3,true)
		last = spot

func _window(x: float, y: float, z: float) -> void:
	var lit: bool = _rng.randf() > 0.30
	_box(x,y,z,1.53,2.04,0.25,NIGHT)
	_box(x,y,z+0.14,1.31,1.84,0.045,["#fdb978","#ecd5a5","#eb945d"].pick_random() if lit else "#263b43",lit)
	_box(x,y,z+0.2,0.092,1.96,0.13,NIGHT)
	for j: float in [-0.34,0.34]:
		_box(x,y+j,z+0.2,1.45,0.09,0.13,NIGHT)
	_box(x,y+1.07,z+0.05,1.85,0.18,0.36,"#ae9078")
	_box(x,y-1.04,z+0.11,1.89,0.2,0.53,"#9a7970")
	_box(x,y-0.93,z+0.24,1.88,0.075,0.39,SNOW)

func _factory() -> void:
	# Two brick wings, alternating lintels and a deep blue slate roof line.
	for side: int in [-1,1]:
		var x: float = side*15.0
		_box(x,4.2,-7.6,19,8.4,10,"#652e36")
		for y: float in [0.32,4.05,7.93]:
			_box(x,y,-2.55,19.4,0.44,0.58,"#82564b")
			_box(x,y+0.245,-2.36,19.6,0.10,0.3,SNOW)
		for i: int in 7:
			var wx: float = side*(6.95+i*2.65)
			for wy: float in [2.18,5.99]:
				_window(wx,wy,-2.56)
			_box(wx+1.26*side,4,-2.51,0.32,8.22,0.51,"#73373a")
		_box(x,8.43,-7.5,19.8,0.24,10.75,SNOW)
		for k: int in 3:
			_festoon(Vector3(side*(5.4+k*6),7.99,-2.03),Vector3(side*(11.4+k*6),7.99,-2.03),0.73,13)
		for k: int in 2:
			var h: float = 13 + k*3
			var stack := Vector3((9.6+k*4)*side,0,-9.0-k*2)
			_f.rod(_street,stack,stack+Vector3.UP*h,1.45,0.94,"#75383a",9)
			for level: float in [h-2,h-1,h]:
				_f.rod(_street,stack+Vector3.UP*(level-0.27),stack+Vector3.UP*level,1.05,1.05,NIGHT,9)
			_f.rod(_street,stack+Vector3.UP*h,stack+Vector3.UP*(h+0.12),1.02,1.03,SNOW,9)
	_box(0,4.52,-4.78,11.3,9.04,9.8,"#753039")
	_box(0,0.38,0.13,11.55,0.76,0.36,"#6c6160")
	for i: int in 9:
		_box(0,9.2+i*0.39,-4.86,11.3-i*1.30,0.42,9.94,"#7d3f37")
	for side: int in [-1,1]:
		var a: float = -0.54*side
		for j: int in 2:
			_f.box(_street,Vector3(3.0*side,10.55+j*0.28,-4.82),Vector3(7.48,0.35,11.23),NIGHT if j==0 else SNOW,Vector3(0,0,a))
		for j: int in 3:
			_window(side*3.94,1.92+j*2.86,0.15)
		_box(side*5.35,4.6,0.26,0.57,9.2,0.66,"#804746")
		_box(side*2.72,4.65,0.20,0.34,9.3,0.43,"#8f634f")
		_festoon(Vector3(0,12.03,0.78),Vector3(6*side,8.6,0.78),0.57,16)
	_box(0,5.9,0.34,7.0,1.23,0.42,GOLD)
	_box(0,5.9,0.58,6.87,1.08,0.13,PINE)
	_sign(_street,Vector3(0,5.89,0.682),"VALE  TOY  FACTORY",0.48)
	_box(0,6.57,0.53,7.28,0.16,0.6,SNOW)
	# A working-day clock stopped just short of midnight.
	var clock := Vector3(0,8.70,0.6)
	_f.rod(_street,clock-Vector3.BACK*0.5,clock,1.95,1.95,NIGHT,24)
	_f.rod(_street,clock,clock+Vector3.BACK*0.1,1.61,1.61,"#ffda98",24,true)
	_f.hoop(_street,clock+Vector3.BACK*0.12,Vector2.ONE*1.76,0.09,GOLD,false,24)
	clock.z += 0.16
	for i: int in 12:
		var v := Vector3(sin(i*PI/6),cos(i*PI/6),0)
		_pole(clock+v*1.26,clock+v*1.53,0.052,NIGHT)
	_pole(clock,clock+Vector3(-0.36,1.19,0),0.05,NIGHT)
	_pole(clock,clock+Vector3(-0.05,0.83,0),0.09,NIGHT)


func _gate()->void:
	_box(0,2.37,.59,5.4,4.74,.11,"#141B21")
	_door_left=_f.joint(_street,Vector3(-2.45,0,.7))
	_door_right=_f.joint(_street,Vector3(2.45,0,.7))
	for side:int in [-1,1]:
		var n:=_door_left if side==-1 else _door_right
		for i in 8:
			_f.box(n,Vector3(-side*(.15+i*.305),2.25,0),Vector3(.3,4.5,.2),WINE)
		for h:float in [.36,2.2,4.04]:
			_f.box(n,Vector3(-1.22*side,h,.14),Vector3(2.47,.12,.14),GOLD)
		_f.egg(n,Vector3(-side*2.22,1.32,.21),Vector3.ONE*.13,LIGHT)
		_film_lights.append(_torch(Vector3(2*side,2,2.1),6,2.2))
		_box(2.55*side,2.33,.61,.22,4.7,.3,GOLD)

func _foreground()->void:
	_box(0,-.18,9,140,.35,58,SNOW)
	for side:int in [-1,1]:
		for k in 6:
			var center:=Vector3((6.6+k*.64)*side,0,3.2*k+1.0)
			var ht:=_rng.randf_range(3.5,7.2)
			for t in 4:
				var start:=center+Vector3.UP*(t*ht*.18)
				_f.rod(_street,start,start+Vector3.UP*ht*.47,2-.34*t,.03,PINE)
				_f.rod(_street,start+Vector3.UP*.44,start+Vector3.UP*(ht*.47+.2),1.85-.34*t,.02,SNOW)
		for j in 3:
			var p:=Vector3(side*4.2,0,2+j*6)
			_pole(p,p+Vector3.UP*3,.08,NIGHT)
			_f.box(_street,p+Vector3.UP*3,Vector3(.36,.56,.36),LIGHT,Vector3.ZERO,true)
			_torch(p+Vector3.UP*3,5,1.2)
	var moon:=DirectionalLight3D.new()
	add_child(moon)
	moon.rotation_degrees=Vector3(-38,22,0)
	moon.light_color=Color("#9dc0e2")
	moon.light_energy=1.15

func _present()->void:
	_parcel=_f.joint(camera,Vector3.ZERO)
	_f.box(_parcel,Vector3.ZERO,Vector3(.58,.23,.38),"#bc9164")
	_f.box(_parcel,Vector3.ZERO,Vector3(.6,.24,.034),WINE)
	_f.box(_parcel,Vector3.ZERO,Vector3(.034,.24,.39),WINE)
	_f.box(_parcel,Vector3(.15,.123,.08),Vector3(.18,.005,.09),SNOW)
