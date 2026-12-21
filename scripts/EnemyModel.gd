extends Node3D

## The creatures of Vale. Local -Z is forward and the root is the footprint.
## The game owns world movement. These joints only animate relative to it.
const Sculptor := preload("Facets.gd")
const INK := "171426"
const SHADOW := "292232"
const BONE := "fff0c8"
const BRASS := "d88a3d"
const GOLD := "ffcd66"
const SCARLET := "bc263e"
const WINE := "650f2d"
const ICE := "94f9ff"
const FROST := "d6f3fc"
const FIR := "15554e"
const PINE := "0a333f"

var _m := Sculptor.new()
var _kind: int
var _body: Node3D
var _heads: Array[Node3D] = []
var _jaws: Array[Node3D] = []
var _legs: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _lids: Array[Node3D] = []
var _time := 0.0
var _stride := 0.0
var _step := 0.0
var _pose := 0.0
var _bite := 0.0
var _drop := 0.0
var _old := ""
var _tail: Node3D
var _key: Node3D
var _core: Node3D
var _snow: Node3D
var _sleigh: Node3D
var _halves: Array[Node3D] = []
var _grounded := false
var _recover := 0.0
var _last_lift := 0.0

func setup(floor_index: int) -> void:
	_kind = floor_index
	_body = _m.joint(self, Vector3.ZERO, "Body")
	match _kind:
		0: _hound()
		1: _biscuit()
		2: _soldier()
		3: _packer()
		4: _winter()
		5: _master()
	_m.finish()
	animate(0.0, "patrol", 0.0, 0.0)

func set_grounded(value: bool) -> void:
	_grounded = value
	if _sleigh:
		_sleigh.visible = not value

func set_key_visible(value: bool) -> void:
	if _key:
		_key.visible = value

func _head(origin: Vector3) -> Node3D:
	var pivot := _m.joint(_body, origin, "Head")
	_heads.append(pivot)
	return pivot

func _leg(origin: Vector3) -> Node3D:
	var pivot := _m.joint(_body, origin, "Hip")
	_legs.append(pivot)
	return pivot

func _arm(origin: Vector3) -> Node3D:
	var pivot := _m.joint(_body, origin, "Shoulder")
	_arms.append(pivot)
	return pivot

func _hound() -> void:
	# Blue-black hide, garnet undercoat and brass saddle. A separate neck
	# and hinge for each head let the sentries sweep different sight lines.
	_m.egg(_body,Vector3(0,0.88,0.07),Vector3(0.54,0.45,0.96),SHADOW)
	_m.egg(_body,Vector3(0,0.95,-0.27),Vector3(0.65,0.62,0.63),"393345")
	_m.egg(_body,Vector3(0,0.89,0.72),Vector3(0.44,0.44,0.51),"211c2b")
	for i in 5:
		_m.rod(_body,Vector3(0,1.38-i*0.035,0.04+i*0.2),Vector3(0,1.62-i*0.053,0.26+i*0.2),0.116,0.0,INK,5)
	for s: int in [-1,1]:
		_m.chain(_body,[Vector3(s*0.4,1.02,-0.76),Vector3(s*0.2,0.72,-0.8),Vector3(0,0.61,-0.87)],0.038,BRASS)
		for d: int in [-1,1]:
			var leg := _leg(Vector3(s*0.33,0.88,0.5*d+0.1))
			var knee := Vector3(0,-0.43,0.13*d)
			_m.egg(leg,Vector3(0,-0.1,0),Vector3(0.23,0.36,0.22),SHADOW)
			_m.rod(leg,Vector3.ZERO,knee,0.2,0.13,SHADOW)
			_m.rod(leg,knee,Vector3(0,-0.75,0.0),0.135,0.105,"211a25")
			_m.rod(leg,Vector3(0,-0.56,0.07*d),Vector3(0,-0.64,0.04*d),0.143,0.137,BRASS)
			_m.egg(leg,Vector3(0,-0.757,-0.075),Vector3(0.17,0.125,0.21),INK)
			for toe in range(-1,2):
				_m.rod(leg,Vector3(toe*0.081,-0.773,-0.185),Vector3(toe*0.09,-0.829,-0.34+abs(toe)*0.03),0.05,0.0,BONE,5)
	_m.hoop(_body,Vector3(0,0.59,-0.89),Vector2(0.098,0.11),0.026,GOLD)
	_tail = _m.joint(_body,Vector3(0,0.92,1.02),"Tail")
	_m.rod(_tail,Vector3.ZERO,Vector3(0,0.28,0.42),0.165,0.091,SHADOW)
	_m.rod(_tail,Vector3(0,0.28,0.42),Vector3(0,0.72,0.54),0.09,0.02,INK)
	_m.rod(_tail,Vector3(0,0.54,0.49),Vector3(0,0.75,0.58),0.052,0.0,"fa5637",5,true)
	for lane in [-1,0,1]:
		var top: float = 1.22 if lane else 1.49
		var joint := Vector3(lane*0.5,top,-0.65)
		_m.rod(_body,Vector3(lane*0.24,0.96,-0.31),joint,0.31,0.285,WINE)
		var h := _head(joint)
		_m.rod(h,Vector3(0,0,0.1),Vector3(0,0,-0.036),0.338,0.36,BRASS,10)
		_m.egg(h,Vector3(0,0.02,-0.19),Vector3(0.323,0.315,0.355),"282034",10)
		_m.egg(h,Vector3(0,-0.036,-0.506),Vector3(0.199,0.14,0.229),"493548")
		_m.egg(h,Vector3(0,0.005,-0.697),Vector3(0.116,0.079,0.085),"0c0c18")
		var jaw := _m.joint(h,Vector3(0,-0.108,-0.32),"Jaw")
		_jaws.append(jaw)
		_m.egg(jaw,Vector3(0,-0.102,-0.142),Vector3(0.18,0.085,0.24),"191421")
		_m.egg(jaw,Vector3(0,-0.056,-0.154),Vector3(0.118,0.065,0.191),"f85232",7,4,true)
		for s: int in [-1,1]:
			_m.rod(h,Vector3(s*0.179,0.2,-0.157),Vector3(s*0.283,0.563,-0.046),0.151,0.0,INK,5)
			_m.rod(h,Vector3(s*0.17,0.223,-0.243),Vector3(s*0.266,0.485,-0.126),0.082,0.0,"a33941",4)
			_m.rod(h,Vector3(s*0.199,-0.045,-0.21),Vector3(s*0.359,-0.196,-0.017),0.152,0.0,INK,5)
			_m.egg(h,Vector3(s*0.165,0.094,-0.453),Vector3(0.079,0.042,0.055),"ff541d",6,4,true,Vector3(0,0,s*0.27))
			_m.egg(h,Vector3(s*0.156,0.094,-0.493),Vector3(0.024,0.031,0.021),"ffd866",5,4,true)
			_m.rod(h,Vector3(s*0.034,0.121,-0.501),Vector3(s*0.265,0.21,-0.4),0.046,0.068,"413848",5)
			for i in 3:
				var zpos := -0.605+i*0.083
				_m.rod(h,Vector3(s*0.124,-0.08,zpos),Vector3(s*0.153,-0.212+i*0.015,zpos-0.011),0.039,0.0,BONE,5)
				_m.rod(jaw,Vector3(s*0.138,-0.082,zpos+0.361),Vector3(s*0.137,0.022,zpos+0.354),0.031,0.0,BONE,5)

func _biscuit() -> void:
	const DOUGH := "bd5d2c"
	const CRUST := "8d391f"
	_m.egg(_body,Vector3(0,1.05,0),Vector3(0.45,0.628,0.211),CRUST,12)
	_m.egg(_body,Vector3(0,1.084,-0.046),Vector3(0.443,0.6,0.19),DOUGH,12)
	for s: int in [-1,1]:
		var leg := _leg(Vector3(s*0.217,0.746,0))
		_m.rod(leg,Vector3.ZERO,Vector3(s*0.113,-0.56,0),0.205,0.172,DOUGH)
		_m.egg(leg,Vector3(s*0.119,-0.572,-0.029),Vector3(0.194,0.181,0.228),DOUGH)
		var arm := _arm(Vector3(s*0.318,1.38,0))
		_m.rod(arm,Vector3.ZERO,Vector3(s*0.426,-0.479,-0.066),0.17,0.155,DOUGH)
		_m.egg(arm,Vector3(s*0.432,-0.493,-0.066),Vector3(0.165,0.169,0.164),DOUGH)
		for t in 2:
			var f := 0.11*t
			_m.chain(leg,[Vector3(s*-0.089,-0.389+f,-0.135),Vector3(s*0.019,-0.43+f,-0.171),Vector3(s*0.133,-0.372+f,-0.178),Vector3(s*0.242,-0.397+f,-0.098)],0.024,BONE)
			_m.chain(arm,[Vector3(s*(0.192-f),-0.45+f,-0.17),Vector3(s*(0.297-f),-0.418+f,-0.204),Vector3(s*(0.367-f),-0.299+f,-0.188),Vector3(s*(0.458-f),-0.27+f,-0.122)],0.024,BONE)
		_m.egg(_body,Vector3(s*0.233,0.83,-0.212),Vector3(0.091,0.083,0.044),BONE)
		_m.egg(_body,Vector3(s*0.234,0.833,-0.238),Vector3(0.06,0.056,0.035),SCARLET)
	_m.rod(_body,Vector3(0,1.35,-0.192),Vector3(0,1.35,-0.256),0.36,0.34,CRUST,14)
	_m.hoop(_body,Vector3(0,1.35,-0.267),Vector2(0.326,0.326),0.034,BONE)
	_core = _m.joint(_body,Vector3(0,1.35,-0.305),"Open heart")
	_m.egg(_core,Vector3.ZERO,Vector3(0.32,0.32,0.116),"ff263d",12,6,true)
	_m.hoop(_core,Vector3(0,0,-0.104),Vector2(0.205,0.205),0.028,GOLD,true)
	_m.egg(_core,Vector3(0,0,-0.121),Vector3(0.14,0.14,0.05),"fffae4",7,4,true)
	for s: int in [-1,1]:
		var door := _m.joint(_body,Vector3(s*0.3,1.35,-0.306),"Cookie lid")
		_lids.append(door)
		_m.box(door,Vector3(-s*0.149,0,0),Vector3(0.284,0.445,0.086),DOUGH)
		_m.box(door,Vector3(-s*0.205,0,0),Vector3(0.16,0.568,0.085),DOUGH)
		_m.chain(door,[Vector3(-s*0.238,0.208,-0.047),Vector3(-s*0.067,0.103,-0.047),Vector3(-s*0.23,-0.038,-0.047),Vector3(-s*0.064,-0.186,-0.047)],0.026,BONE)
	var head := _head(Vector3(0,1.894,0.045))
	_m.egg(head,Vector3.ZERO,Vector3(0.465,0.438,0.212),CRUST,14,8)
	_m.egg(head,Vector3(0,0,-0.075),Vector3(0.443,0.426,0.167),DOUGH,14,8)
	_m.hoop(head,Vector3(0,0,-0.166),Vector2(0.372,0.361),0.022,BONE,false,18)
	for s: int in [-1,1]:
		_m.egg(head,Vector3(s*0.156,0.077,-0.232),Vector3(0.099,0.102,0.036),INK)
		_m.egg(head,Vector3(s*0.15,0.073,-0.261),Vector3(0.042,0.044,0.021),"ff5342",7,5,true)
		_m.rod(head,Vector3(s*0.037,0.135,-0.258),Vector3(s*0.277,0.236,-0.207),0.025,0.04,BONE)
		_m.egg(head,Vector3(s*0.281,-0.051,-0.202),Vector3(0.047,0.042,0.018),SCARLET)
	_m.egg(head,Vector3(0,-0.119,-0.226),Vector3(0.24,0.103,0.033),INK)
	for t in range(-3,4):
		var p := 0.059*t
		var d := absf(p)*0.24
		_m.rod(head,Vector3(p,-0.055-d*0.37,-0.25),Vector3(p,-0.146+d,-0.255),0.035,0,BONE,4)
		_m.rod(head,Vector3(p,-0.201+d,-0.251),Vector3(p,-0.139+d,-0.258),0.031,0,BONE,4)


func _legs_booted(length: float, spacing: float, fabric: String, shoe: String) -> void:
	for s: int in [-1,1]:
		var leg := _leg(Vector3(s*spacing,length,0))
		var w: float = spacing * 0.8
		_m.rod(leg,Vector3.ZERO,Vector3(0,-length*0.76,0),w*1.1,w*0.77,fabric)
		if _kind == 3:
			for i in range(4):
				var k := 0.16+i*0.12
				_m.rod(leg,Vector3(0,-length*k,0),Vector3(0,-length*(k+0.065),0),w*1.03,w,SCARLET)
		_m.rod(leg,Vector3(0,-length*0.645,0),Vector3(0,-length*0.89,0),w*1.15,w,shoe)
		_m.rod(leg,Vector3(0,-length*0.58,0),Vector3(0,-length*0.66,0),w*1.18,w*1.24,GOLD if _kind != 5 else BONE)
		_m.egg(leg,Vector3(0,-length*0.87,-0.088),Vector3(w*1.17,length*0.13,w*1.69),shoe)
		if _kind == 3:
			_m.rod(leg,Vector3(0,-length*0.87,-0.17),Vector3(s*0.052,-length*0.71,-0.376),w*0.78,0.019,shoe)
			_m.egg(leg,Vector3(s*0.052,-length*0.71,-0.376),Vector3(0.048,0.052,0.048),GOLD)
		else:
			_m.box(leg,Vector3(0,-length+0.04,-0.067),Vector3(w*2.19,0.08,w*3.07),INK)

func _belt(y: float, radius: float) -> void:
	_m.rod(_body,Vector3(0,y-0.078,0),Vector3(0,y+0.078,0),radius,radius,INK,12)
	_m.box(_body,Vector3(0,y,-radius),Vector3(0.224,0.165,0.066),BRASS)
	_m.box(_body,Vector3(0,y,-radius-0.033),Vector3(0.154,0.11,0.016),INK)
	_m.box(_body,Vector3(0.035,y,-radius-0.05),Vector3(0.106,0.025,0.02),GOLD)

func _soldier() -> void:
	const WOOD := "d8975b"
	const NAVY := "203359"
	_legs_booted(0.932,0.175,NAVY,INK)
	_m.rod(_body,Vector3(0,0.83,0),Vector3(0,1.79,0),0.34,0.39,SCARLET,12)
	_belt(1.074,0.38)
	for i in 4:
		var y := 1.24+0.136*i
		_m.chain(_body,[Vector3(-0.234,y+0.059,-0.291),Vector3(0,y,-0.386),Vector3(0.234,y+0.059,-0.291)],0.023,GOLD)
		for s: int in [-1,1]:
			_m.egg(_body,Vector3(s*0.236,y+0.058,-0.292),Vector3(0.043,0.043,0.041),BRASS,6,4)
	_m.rod(_body,Vector3(0,1.68,0),Vector3(0,1.8,0),0.4,0.391,NAVY,12)
	_m.rod(_body,Vector3(0,1.678,0),Vector3(0,1.717,0),0.404,0.395,GOLD,12)
	var head := _head(Vector3(0,2.047,0))
	_m.rod(head,Vector3(0,-0.268,0),Vector3(0,0.248,0),0.341,0.355,WOOD,12)
	_m.rod(head,Vector3(0,0.204,0),Vector3(0,0.75,0),0.4,0.442,INK,12)
	_m.rod(head,Vector3(0,0.185,0),Vector3(0,0.245,0),0.412,0.414,BRASS,12)
	_m.rod(head,Vector3(0,0.675,0),Vector3(0,0.737,0),0.446,0.45,BRASS,12)
	_m.box(head,Vector3(0,0.433,-0.426),Vector3(0.21,0.21,0.041),GOLD,Vector3(0,0,0.785))
	_m.box(head,Vector3(0,0.433,-0.455),Vector3(0.125,0.125,0.02),SCARLET,Vector3(0,0,0.785))
	# Tight cloth bound where the eyes used to be. Brass ears still work.
	_m.rod(head,Vector3(0,0.002,0),Vector3(0,0.15,0),0.369,0.371,SHADOW,12)
	_m.box(head,Vector3(0,0.09,-0.359),Vector3(0.461,0.011,0.014),BRASS,Vector3(0,0,0.155))
	_m.rod(head,Vector3(0,-0.017,-0.329),Vector3(0,-0.085,-0.491),0.078,0.031,WOOD,5)
	var jaw := _m.joint(head,Vector3(0,-0.17,-0.322),"Hinge")
	_jaws.append(jaw)
	_m.box(jaw,Vector3(0,-0.081,0.026),Vector3(0.331,0.254,0.145),INK)
	for i in range(-2,3):
		_m.box(jaw,Vector3(0.057*i,-0.025,-0.045),Vector3(0.051,0.128,0.038),BONE)
	for s: int in [-1,1]:
		_m.egg(head,Vector3(s*0.336,0.012,0),Vector3(0.094,0.133,0.138),BRASS,8,6)
		_m.egg(head,Vector3(s*0.418,0.012,0),Vector3(0.04,0.082,0.087),GOLD,8,4,true)
		_m.egg(head,Vector3(s*0.244,-0.092,-0.25),Vector3(0.059,0.062,0.042),SCARLET)
		_m.rod(head,Vector3(s*0.025,-0.123,-0.369),Vector3(s*0.237,-0.17,-0.293),0.071,0.042,INK)
		_m.rod(head,Vector3(s*0.227,-0.17,-0.298),Vector3(s*0.318,-0.081,-0.284),0.046,0,INK)
		_m.rod(head,Vector3(s*0.308,-0.07,0.073),Vector3(s*0.347,-0.346,0.083),0.109,0.051,BONE)
		var arm := _arm(Vector3(s*0.467,1.653,0))
		_m.rod(arm,Vector3.ZERO,Vector3(0,-0.702,0),0.129,0.117,SCARLET)
		_m.rod(arm,Vector3(0,0.062,0),Vector3(0,-0.12,0),0.173,0.178,BRASS)
		_m.egg(arm,Vector3(0,0.066,0),Vector3(0.172,0.078,0.172),GOLD)
		_m.rod(arm,Vector3(0,-0.527,0),Vector3(0,-0.708,0),0.134,0.136,NAVY)
		_m.rod(arm,Vector3(0,-0.626,0),Vector3(0,-0.657,0),0.138,0.138,GOLD)
		_m.egg(arm,Vector3(0,-0.799,0),Vector3(0.131,0.144,0.134),WOOD)
	_key = _m.joint(_body,Vector3(0,1.66,0.422),"Lift key")
	_m.egg(_key,Vector3.ZERO,Vector3(0.055,0.047,0.07),BRASS)
	_m.hoop(_key,Vector3(0,-0.083,0.021),Vector2(0.105,0.103),0.022,GOLD,true)
	_m.box(_key,Vector3(0,-0.297,0.025),Vector3(0.048,0.251,0.037),GOLD,Vector3.ZERO,true)
	for i in 2:
		_m.box(_key,Vector3(0.054,-0.398+i*0.074,0.025),Vector3(0.12,0.043,0.039),GOLD,Vector3.ZERO,true)

func _packer() -> void:
	const SKIN := "be916e"
	_legs_booted(0.631,0.134,BONE,SHADOW)
	_m.rod(_body,Vector3(0,0.529,0),Vector3(0,1.134,0),0.349,0.234,FIR,11)
	_belt(0.793,0.351)
	for s: int in [-1,1]:
		_m.rod(_body,Vector3(s*0.14,1.146,-0.04),Vector3(s*0.12,0.911,-0.268),0.142,0.0,SCARLET,5)
		_m.egg(_body,Vector3(s*0.12,0.911,-0.267),Vector3(0.039,0.04,0.039),GOLD)
		var arm := _arm(Vector3(s*0.272,1.06,0))
		_m.rod(arm,Vector3.ZERO,Vector3(s*0.103,-0.455,-0.119),0.119,0.121,FIR)
		_m.rod(arm,Vector3(s*0.103,-0.419,-0.101),Vector3(s*0.115,-0.524,-0.139),0.127,0.135,BONE)
		_m.egg(arm,Vector3(s*0.138,-0.558,-0.194),Vector3(0.122,0.128,0.135),WINE)
		_m.egg(arm,Vector3(s*0.059,-0.501,-0.26),Vector3(0.062,0.052,0.061),SCARLET)
		for i in range(3):
			var x := s*0.14+0.052*(i-1)
			_m.rod(arm,Vector3(x,-0.615,-0.224),Vector3(x,-0.723,-0.318),0.029,0,BRASS,5)
	var head := _head(Vector3(0,1.323,-0.054))
	_m.egg(head,Vector3.ZERO,Vector3(0.315,0.293,0.288),SKIN,10)
	_m.egg(head,Vector3(0,0.117,0.074),Vector3(0.329,0.219,0.256),WINE)
	_m.rod(head,Vector3(0,0.155,0),Vector3(0.063,0.551,0),0.33,0.178,FIR,10)
	_m.rod(head,Vector3(0,0.134,0),Vector3(0,0.212,0),0.351,0.355,WINE,10)
	_m.rod(head,Vector3(0.05,0.441,0),Vector3(0.113,0.545,0),0.232,0.179,SCARLET)
	_m.rod(head,Vector3(0.079,0.533,0),Vector3(0.338,0.656,0.026),0.174,0.088,FIR)
	_m.rod(head,Vector3(0.314,0.658,0.026),Vector3(0.52,0.421,0.033),0.107,0.02,FIR)
	_m.egg(head,Vector3(0.52,0.416,0.033),Vector3(0.091,0.093,0.091),GOLD)
	_m.rod(head,Vector3(0,0.015,-0.245),Vector3(0,-0.04,-0.438),0.068,0.024,SKIN,5)
	for s: int in [-1,1]:
		_m.rod(head,Vector3(s*0.241,-0.005,0),Vector3(s*0.599,0.232,0.155),0.128,0,SKIN,5)
		_m.hoop(head,Vector3(s*0.375,-0.021,0.007),Vector2(0.05,0.072),0.016,GOLD)
		_m.egg(head,Vector3(s*0.136,0.032,-0.241),Vector3(0.094,0.073,0.041),INK,8,4)
		_m.egg(head,Vector3(s*0.128,0.026,-0.276),Vector3(0.031,0.05,0.019),"9dff76",6,4,true)
		_m.rod(head,Vector3(s*0.021,0.055,-0.298),Vector3(s*0.255,0.153,-0.196),0.032,0.054,WINE)
	_m.egg(head,Vector3(0,-0.124,-0.228),Vector3(0.171,0.067,0.065),INK,10)
	for i in range(-2,3):
		_m.rod(head,Vector3(i*0.05,-0.083,-0.283+abs(i)*0.006),Vector3(i*0.04,-0.159,-0.298),0.027,0.0,BONE,4)


func _winter() -> void:
	const BRANCH := "5d4344"
	_m.egg(_body,Vector3(0,0.433,0),Vector3(0.662,0.566,0.612),"aecadf",11)
	_m.egg(_body,Vector3(0,0.966,0),Vector3(0.521,0.557,0.49),"c5e2ed",11)
	for i in 3:
		_m.egg(_body,Vector3(0.027*i,0.55+i*0.263,-0.585+i*0.072),Vector3(0.066,0.071,0.038),INK,7,4)
	for j in 9:
		var a := TAU*j/9
		_m.egg(_body,Vector3(0.551*sin(a),0.051,0.491*cos(a)),Vector3(0.192,0.094,0.204),"7ed2eb",7,4)
		var drip := Vector3(0.411*sin(a),1.455,0.381*cos(a))
		_m.rod(_body,drip,drip-Vector3(0,0.166+0.141*sin(a*3.0),0.0),0.073,0.016,FROST)
	_m.rod(_body,Vector3(0,1.238,0),Vector3(0,1.399,0),0.478,0.442,WINE,12)
	_m.rod(_body,Vector3(0,1.282,0),Vector3(0,1.322,0),0.474,0.466,SCARLET,12)
	_m.box(_body,Vector3(-0.27,0.907,-0.481),Vector3(0.185,0.86,0.064),WINE,Vector3(0.103,0,0.193))
	_m.box(_body,Vector3(-0.329,0.571,-0.52),Vector3(0.191,0.048,0.071),GOLD,Vector3(0.107,0,0.193))
	var head := _head(Vector3(0.047,1.615,-0.055))
	_m.egg(head,Vector3.ZERO,Vector3(0.439,0.367,0.421),FROST,11,8)
	for s: int in [-1,1]:
		var y: float = 0.07*s
		_m.egg(head,Vector3(s*0.173,0.037+y,-0.346),Vector3(0.102,0.092,0.08),PINE,7,4)
		_m.egg(head,Vector3(s*0.176,0.026+y,-0.41),Vector3(0.051,0.054,0.045),ICE,6,4,true)
		_m.rod(head,Vector3(s*0.072,0.134+y,-0.409),Vector3(s*0.291,0.215+y,-0.291),0.063,0.035,FROST)
		var arm := _arm(Vector3(s*0.383,1.092,0))
		_m.rod(arm,Vector3.ZERO,Vector3(s*0.314,-0.211,0.081),0.077,0.063,BRANCH)
		_m.rod(arm,Vector3(s*0.314,-0.211,0.081),Vector3(s*0.488,-0.443,-0.179),0.065,0.044,BRANCH)
		for i in range(-1,2):
			_m.rod(arm,Vector3(s*0.469,-0.424,-0.163),Vector3(s*(0.49+i*0.112),-0.613,-0.311),0.037,0.004,BRANCH,5)
		_m.rod(arm,Vector3(s*0.28,-0.192,0.068),Vector3(s*0.49,0.022,0.055),0.045,0.009,BRANCH)
		_m.egg(arm,Vector3(s*0.23,-0.087,0.049),Vector3(0.164,0.078,0.073),FROST)
	_m.rod(head,Vector3(0,0.013,-0.377),Vector3(0.119,-0.111,-0.72),0.085,0.006,"df703a",7)
	for i in range(-3,4):
		var x := 0.076*i
		_m.egg(head,Vector3(x,-0.18-0.012*i+0.01*i*i,-0.344+absf(x)*0.124),Vector3(0.044,0.046,0.05),INK,6,4)
	var hat := _m.joint(head,Vector3(-0.044,0.246,0.021),"Crooked topper")
	hat.rotation.z = 0.37
	_m.rod(hat,Vector3.ZERO,Vector3(0,0.066,0),0.467,0.458,INK,12)
	_m.rod(hat,Vector3(0,0.059,0),Vector3(0,0.451,0),0.283,0.334,SHADOW,12)
	_m.rod(hat,Vector3(0,0.075,0),Vector3(0,0.165,0),0.318,0.312,FIR,12)
	_m.egg(hat,Vector3(0,0.439,0.066),Vector3(0.327,0.073,0.308),FROST)
	_snowball(Vector3(-0.483,-0.521,-0.307))

func _snowball(at: Vector3) -> void:
	_snow = _m.joint(_arms[0],at,"Packed snow")
	_m.egg(_snow,Vector3.ZERO,Vector3(0.19,0.199,0.19),"80cef5",9,6,true)
	_m.egg(_snow,Vector3(0,0.023,-0.027),Vector3(0.184,0.19,0.188),"eefbff",9,6,true)
	for i in 4:
		var a := TAU*i/4.0
		_m.egg(_snow,Vector3(0.236*cos(a),0.226*sin(a),0),Vector3(0.027,0.045,0.017),ICE,4,3,true)

func _master() -> void:
	const FUR := "f3dbb0"
	const VELVET := "8d1630"
	_legs_booted(0.839,0.263,INK,INK)
	_m.egg(_body,Vector3(0,1.158,0),Vector3(0.663,0.754,0.572),VELVET,12,8)
	_m.rod(_body,Vector3(0,0.536,0),Vector3(0,1.116,0),0.685,0.608,VELVET,12)
	_m.rod(_body,Vector3(0,0.509,0),Vector3(0,0.616,0),0.701,0.702,FUR,12)
	_m.box(_body,Vector3(0,0.812,-0.671),Vector3(0.114,0.478,0.068),FUR)
	_belt(1.065,0.664)
	_m.rod(_body,Vector3(0,1.567,0),Vector3(0,1.736,0),0.675,0.497,SCARLET,12)
	_m.rod(_body,Vector3(0,1.511,0),Vector3(0,1.582,0),0.695,0.671,BRASS,12)
	_m.egg(_body,Vector3(0,1.407,-0.584),Vector3(0.116,0.136,0.071),GOLD)
	_m.egg(_body,Vector3(0,1.414,-0.646),Vector3(0.081,0.089,0.043),"75eeea",6,4,true)
	var head := _head(Vector3(0,2.015,-0.147))
	_m.egg(head,Vector3.ZERO,Vector3(0.392,0.341,0.343),"544049",12,8)
	for s: int in [-1,1]:
		var arm := _arm(Vector3(s*0.564,1.519,0.0))
		_m.egg(arm,Vector3(s*0.109,-0.244,0),Vector3(0.224,0.39,0.212),VELVET)
		_m.rod(arm,Vector3(s*0.132,-0.391,-0.036),Vector3(s*0.17,-0.65,-0.234),0.184,0.182,SCARLET)
		_m.rod(arm,Vector3(s*0.151,-0.526,-0.141),Vector3(s*0.17,-0.656,-0.232),0.212,0.208,FUR)
		_m.egg(arm,Vector3(s*0.174,-0.716,-0.296),Vector3(0.174,0.198,0.195),INK)
		_m.egg(arm,Vector3(s*0.061,-0.689,-0.361),Vector3(0.072,0.101,0.096),SHADOW)
		for j in range(3):
			_m.rod(arm,Vector3(s*0.17+0.081*(j-1),-0.813,-0.346),Vector3(s*0.172+0.071*(j-1),-0.953,-0.472),0.061,0.0,BRASS)
		_m.egg(head,Vector3(s*0.178,0.045,-0.314),Vector3(0.124,0.071,0.044),INK)
		_m.egg(head,Vector3(s*0.162,0.05,-0.345),Vector3(0.07,0.033,0.038),"ff4029",6,5,true)
		_m.rod(head,Vector3(s*0.041,0.076,-0.361),Vector3(s*0.304,0.179,-0.257),0.044,0.084,BONE)
		_m.rod(head,Vector3(s*0.029,-0.086,-0.362),Vector3(s*0.323,-0.1,-0.312),0.091,0.054,FUR)
		_m.rod(head,Vector3(s*0.318,-0.102,-0.313),Vector3(s*0.382,-0.037,-0.296),0.056,0.0,BONE)
		for j in 3:
			var x := s*(0.046+j*0.122)
			var tip := Vector3(x*0.76,-0.591+j*0.101,-0.399+absf(x)*0.344)
			_m.rod(head,Vector3(x,-0.19,-0.302+absf(x)*0.256),tip,0.15,0.0,FUR if j%2 else FROST)
		_m.egg(head,Vector3(s*0.349,0.125,0.057),Vector3(0.135,0.252,0.209),FUR)
	_m.egg(head,Vector3(0,-0.007,-0.349),Vector3(0.082,0.089,0.079),"b7544b")
	_m.rod(head,Vector3(0,0.159,0),Vector3(0,0.309,0),0.453,0.429,FUR,12)
	_m.rod(head,Vector3(0,0.244,0),Vector3(-0.061,0.644,0.054),0.397,0.227,SCARLET,12)
	_m.rod(head,Vector3(-0.061,0.605,0.054),Vector3(-0.369,0.698,0.142),0.241,0.128,SCARLET)
	_m.rod(head,Vector3(-0.327,0.701,0.127),Vector3(-0.61,0.391,0.151),0.15,0.058,SCARLET)
	_m.egg(head,Vector3(-0.611,0.394,0.15),Vector3(0.147,0.154,0.147),BONE)
	# Vale's broken crown is fused into the velvet cap.
	_m.rod(head,Vector3(0,0.318,0),Vector3(0,0.394,0),0.412,0.4,BRASS,12)
	for i in range(-2,3):
		var theta := PI*i/6
		var offset := Vector3(sin(theta),0,-cos(theta))
		_m.rod(head,offset*0.365+Vector3(0,0.381,0),offset*0.458+Vector3(0,0.61-0.034*absf(i),0),0.081,0.0,GOLD,4)
	_snowball(Vector3(-0.176,-0.903,-0.464))
	_sled()

func _sled() -> void:
	_sleigh = _m.joint(self,Vector3.ZERO,"Vale sleigh")
	for s: int in [-1,1]:
		var half := _m.joint(_sleigh,Vector3.ZERO,"Runner")
		_halves.append(half)
		_m.box(half,Vector3(s*0.359,0.293,0.062),Vector3(0.716,0.152,2.243),WINE)
		_m.box(half,Vector3(s*0.689,0.493,0.016),Vector3(0.127,0.404,2.303),SCARLET)
		_m.box(half,Vector3(s*0.689,0.679,0.017),Vector3(0.158,0.07,2.371),BRASS)
		_m.box(half,Vector3(s*0.348,0.721,1.179),Vector3(0.711,0.889,0.159),WINE,Vector3(-0.147,0,0))
		_m.box(half,Vector3(s*0.349,0.697,-1.122),Vector3(0.708,0.605,0.137),WINE,Vector3(-0.35,0,0))
		_m.box(half,Vector3(s*0.349,1.003,-1.235),Vector3(0.713,0.102,0.131),GOLD)
		for i in range(5):
			_m.box(half,Vector3(s*0.761,0.489,-0.782+i*0.39),Vector3(0.04,0.141,0.141),GOLD,Vector3(PI/4,0,0))
		var x := s*0.589
		_m.chain(half,[Vector3(x,0.264,1.142),Vector3(x,0.072,1.117),Vector3(x,0.072,-1.12),Vector3(x,0.254,-1.641),Vector3(x,0.565,-1.686),Vector3(x,0.663,-1.546)],0.064,BRASS)
		for d in [-1,1]:
			_m.rod(half,Vector3(x,0.119,d*0.78),Vector3(x,0.284,d*0.729),0.055,0.039,BRASS)
			_m.egg(half,Vector3(s*0.671,0.821,d*1.166),Vector3(0.094,0.149,0.092),"ffcf77",7,4,true)
		_m.chain(half,[Vector3(x,0.072,1.118),Vector3(x,0.072,-1.117),Vector3(x,0.257,-1.641)],0.069,"9ce2fc",true)


func animate(delta: float, state: String, progress: float, speed: float) -> void:
	var t := clampf(progress,0.0,1.0)
	var fast := speed > 3.55
	var walk := clampf(speed/2.4,0.0,1.0)
	var looming := state == "attack"
	var trapped := state == "trapped"
	var flying := _kind == 5 and not _grounded
	var cast := state in ["throw","normal","strong","barrage","tracking"]
	if state != _old:
		if _old in ["throw","normal","strong","barrage","tracking"] and state in ["recover","return","patrol","orbit","chase","search","retreat","reposition"]:
			_recover = 0.28
		_old = state
	_time += delta
	_stride += delta*(3.9+1.8*minf(6.0,speed))
	_step = move_toward(_step,0.0 if flying or trapped or state == "dead" else walk,delta*8.0)
	_bite = move_toward(_bite,1.0 if looming else 0.0,delta*9.0)
	_drop = move_toward(_drop,1.0 if state == "dead" else 0.0,delta*1.8)
	var glance := state in ["idle","listen","investigate","search"]
	var swing := sin(_stride)*_step
	var shift := sin(_time*2.4)
	var bounce := absf(swing)*0.056
	var tilt := -_step*(0.07 if fast else 0.025)-0.152*_bite
	var inspect := sin(t*PI) if state == "inspect" else 0.0
	if trapped:
		tilt = sin(_time*3.0)*0.013
		bounce = 0
	if _kind == 3:
		bounce += maxf(0.0, sin(_time*7.0))*0.096 if state == "music" else 0.0
		tilt -= 0.63*inspect
	if _kind == 4:
		bounce = 0.018*shift
	_body.position.y = bounce
	_body.rotation = Vector3(tilt, 0.0, 0.034*swing)
	_body.scale = Vector3.ONE
	if state == "dead":
		if _kind == 4:
			_body.scale = Vector3(1.0+_drop*0.27,1.0-_drop*0.953,1.0+_drop*0.27)
		else:
			_body.rotation.x = -_drop*1.48
			_body.position.y += 0.28*_drop
		_body.rotation.z += 0.077*_drop
	for i in _legs.size():
		var leg := _legs[i]
		var sign_x := signf(leg.position.x)
		var arc := swing*sign_x*(0.64 if fast else 0.419)
		if _kind == 0:
			arc *= signf(leg.position.z-0.1)
		if _kind == 2:
			arc = clampf(arc*1.42,-0.538,0.538)
		leg.rotation.x = arc-tilt*(1.0-_drop)
		if flying:
			leg.rotation.x = 0.61
	for i in _heads.size():
		var head := _heads[i]
		var yaw := sin(_time*2.1+1.9*i)*(0.68 if glance else 0.091)
		var pitch := 0.033*sin(_time*3.3+i)
		var roll := 0.04*shift
		if _kind == 2:
			if state == "listen":
				yaw += sin(_time*2.1)*0.66
				roll = 0.29
			if trapped:
				yaw = 0.225*sin(_time*1.5)
			_jaws[0].position.y = -0.17-0.025*absf(swing)-_bite*0.087
			_key.rotation.z = 0.125*swing
		if _kind == 0:
			var eating := state == "eat"
			_pose = move_toward(_pose,1.0 if eating else 0.0,delta*1.36)
			var lane := i-1
			var phase := sin(_time*11.0+i*2.2)
			var focus := state in ["bait","chase","eat","attack"]
			yaw = -0.15*lane if focus else -0.313*lane+0.338*sin(_time*1.93+i*2.0)
			pitch += _pose*(-0.73+0.083*phase)-0.13*_bite
			head.position.y = (1.49 if lane == 0 else 1.22)-_pose*(0.764 if lane == 0 else 0.599)
			head.position.z = -0.65-0.064*swing-0.106*_bite
			_jaws[i].rotation.x = -0.202+0.081*phase-_bite*0.448+_pose*(phase*0.211-0.096)
			_tail.rotation.z = -0.452*sin(_time*5.1)
		if _kind == 3:
			pitch = pitch-0.4*inspect
			yaw += inspect*sin(_time*6.0)*0.4
			roll += 0.283*shift if state == "music" else 0.0
		if _kind == 4:
			roll += 0.135
		if flying:
			pitch -= 0.29
		head.rotation = Vector3(pitch,yaw,roll)
	if _kind == 1:
		var opened := state == "core"
		_core.visible = opened
		_core.scale = Vector3.ONE * (1.0+0.042*sin(_time*7.4))
		for lid in _lids:
			lid.rotation.y = -signf(lid.position.x)*1.895 if opened else 0.0
	for i in _arms.size():
		var arm := _arms[i]
		var side := signf(arm.position.x)
		var swing_angle := -swing*side*0.503
		var spread := side*(0.057+0.025*shift)
		swing_angle += _bite*(1.22+0.631*t)
		if trapped:
			swing_angle = 0.19+0.173*sin(_time*3.31+i)
		if _kind == 3:
			swing_angle += inspect*(1.69 if i == 0 else 1.077)
			if state == "music" and speed < 0.1:
				spread += side*(0.439+0.233*shift)
		if _kind == 5 and state in ["dive","dive_warn","pull_up"]:
			swing_angle = 1.09
		if i == 0 and _snow:
			_last_lift = move_toward(_last_lift,1.0 if cast else 0.0,delta*4.62)
			if _recover > 0.0:
				swing_angle = 1.1*(_recover/0.28)
				_recover = maxf(0.0, _recover-delta)
				_last_lift = 0.0
			else:
				swing_angle = lerpf(swing_angle,1.597+1.096*smoothstep(0.03,0.76,t)-1.443*smoothstep(0.876,1.0,t),_last_lift)
			_snow.visible = cast
			var scale_by := 1.659 if state == "strong" else 1.0
			_snow.scale = Vector3.ONE*(0.119+0.881*smoothstep(0.0,0.67,t))*scale_by
			_snow.rotation.y = _time*2.4
		arm.rotation = Vector3(swing_angle,0.0,spread)
	if _kind == 5:
		_sleigh.visible = flying or state == "crash"
		var crash := state == "crash"
		_sleigh.rotation.z = sin(_time*31.0)*0.14 if crash else 0.041*shift
		_sleigh.rotation.x = -0.342 if state == "dive" else (0.22 if state == "pull_up" else 0.0)
		if crash:
			_body.rotation.z += 0.103*sin(_time*29)
		var split := smoothstep(0.72,1.0,t) if crash else 0.0
		for i in _halves.size():
			var half := _halves[i]
			var sign_x := 1.0 if i else -1.0
			half.rotation = Vector3(0.281*split,0.399*sign_x*split,-0.39*sign_x*split)
			half.position = Vector3(sign_x*split,0.324*split,sign_x*0.44*split)

