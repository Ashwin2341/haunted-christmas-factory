extends Node3D

## Camera-space courier hands. All tools are original, generated on the same
## wrist rig. The visible depth is shorter than the player collision radius.
const Sculptor := preload("Facets.gd")
const INDIGO := "1b2437"
const LEATHER := "613b36"
const EDGE := "b47446"
const WOOL := "e7d9b1"
const GOLD := "efb65a"
const CYAN := "58edff"

var _m := Sculptor.new()
var _tools: Dictionary = {}
var _fists: Array[Node3D] = []
var _right: Node3D
var _left: Node3D
var _flame: Node3D
var _flash: Node3D
var flashing:=true
var _drum: Node3D
var _elastic: Node3D
var _nozzle: Node3D
var _tool := ""
var _action := ""
var _phase := 1.0
var _change := 0.0
var _clock := 0.0
var _stride := 0.0
var _pace := 0.0

func setup() -> void:
	for side: int in [-1,1]:
		var fist := _m.joint(self,Vector3.ZERO,"Courier glove")
		_fists.append(fist)
		_glove(fist,side)
	_left = _fists[0]
	_right = _fists[1]
	for name_id: String in ["meatloaf","slingshot","prop","lighter","glue","cannon"]:
		var part := _m.joint(_right,Vector3.ZERO,name_id)
		_tools[name_id] = part
		match name_id:
			"meatloaf": _loaf(part)
			"slingshot": _sling(part)
			"prop": _parcel(part)
			"lighter": _zip(part)
			"glue": _glue(part)
			"cannon": _relic(part)
		part.visible = false
	_m.finish()
	for piece: MeshInstance3D in find_children("*","MeshInstance3D",true,false):
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	equip("empty")
	animate(0,0)

func equip(tool: String) -> void:
	if tool == _tool:
		return
	_tool = tool
	for name_id: String in _tools:
		_tools[name_id].visible = name_id == tool
	_change = 1.0

func play(action: String) -> void:
	_action = action
	_phase = 0.0

func _glove(fist: Node3D, side: int) -> void:
	_m.rod(fist,Vector3(0.156*side,-0.201,0.401),Vector3(0.018*side,-0.028,0.087),0.138,0.093,"135661",9)
	_m.rod(fist,Vector3(0.084*side,-0.099,0.213),Vector3(0.052*side,-0.067,0.171),0.119,0.107,EDGE,9)
	_m.rod(fist,Vector3(0.053*side,-0.069,0.175),Vector3(0.014*side,-0.021,0.088),0.106,0.094,INDIGO,9)
	_m.rod(fist,Vector3(0.036*side,-0.05,0.138),Vector3(0.034*side,-0.041,0.113),0.111,0.109,WOOL,9)
	_m.egg(fist,Vector3.ZERO,Vector3(0.081,0.089,0.125),LEATHER,9,6)
	_m.box(fist,Vector3(side*0.035,0.05,0.024),Vector3(0.085,0.056,0.129),EDGE,Vector3(0,0,-side*0.25))
	for i in range(4):
		var y := 0.057-0.035*i
		_m.rod(fist,Vector3(0.028*side,y,-0.043),Vector3(0.024*side,y,-0.131),0.026,0.022,LEATHER,7)
		_m.rod(fist,Vector3(0.028*side,y,-0.129),Vector3(-0.051*side,y,-0.125),0.022,0.017,EDGE,7)
		_m.rod(fist,Vector3(-0.048*side,y,-0.131),Vector3(-0.066*side,y,-0.074),0.018,0.019,LEATHER)
	_m.rod(fist,Vector3(-0.037*side,0.022,0.049),Vector3(-0.082*side,0.069,-0.044),0.038,0.032,LEATHER,7)
	_m.egg(fist,Vector3(-0.077*side,0.069,-0.05),Vector3(0.035,0.032,0.043),EDGE)
	_m.box(fist,Vector3(side*0.028,0.079,0.047),Vector3(0.042,0.005,0.04),GOLD,Vector3(0,0.785,-side*0.25))

func _loaf(part: Node3D) -> void:
	_m.egg(part,Vector3(-0.034,0.127,-0.069),Vector3(0.142,0.089,0.178),"854337")
	_m.egg(part,Vector3(-0.034,0.148,-0.072),Vector3(0.139,0.077,0.174),"b63e25")
	for i in range(3):
		var z := i*0.066-0.126
		_m.chain(part,[Vector3(-0.13,0.189,z),Vector3(-0.042,0.225,z+0.009),Vector3(0.024,0.201,z)],0.009,"f69851")
	_m.egg(part,Vector3(-0.014,0.084,-0.033),Vector3(0.165,0.017,0.215),WOOL,9,4)

func _parcel(part: Node3D) -> void:
	_m.box(part,Vector3(0,0.119,-0.067),Vector3(0.169,0.151,0.166),"9b2941")
	_m.box(part,Vector3(0,0.119,-0.067),Vector3(0.035,0.153,0.169),GOLD)
	_m.box(part,Vector3(0,0.119,-0.067),Vector3(0.17,0.154,0.035),GOLD)
	for i: int in [-1,1]:
		_m.hoop(part,Vector3(i*0.027,0.209,-0.067),Vector2(0.021,0.015),0.008,WOOL,false,7)

func _sling(part: Node3D) -> void:
	_m.rod(part,Vector3(0,-0.121,-0.054),Vector3(0,0.139,-0.072),0.036,0.039,EDGE,8)
	_m.rod(part,Vector3(0,0.085,-0.069),Vector3(0,0.124,-0.071),0.044,0.044,GOLD,8)
	_elastic = _m.joint(part,Vector3(0,0.283,-0.12),"Draw")
	for s: int in [-1,1]:
		_m.rod(part,Vector3(0,0.124,-0.071),Vector3(s*0.096,0.231,-0.116),0.032,0.021,EDGE)
		_m.rod(part,Vector3(s*0.095,0.218,-0.111),Vector3(s*0.106,0.311,-0.12),0.022,0.019,EDGE)
		_m.rod(part,Vector3(s*0.102,0.265,-0.12),Vector3(s*0.105,0.294,-0.12),0.025,0.025,WOOL)
		_m.rod(_elastic,Vector3(s*0.101,0,0),Vector3(s*0.014,-0.028,0.104),0.007,0.007,"da353e",6)
	_m.egg(_elastic,Vector3(0,-0.027,0.105),Vector3(0.038,0.022,0.013),LEATHER,8,4)

func _zip(part: Node3D) -> void:
	_m.box(part,Vector3(-0.019,0.048,-0.068),Vector3(0.094,0.143,0.062),GOLD)
	_m.box(part,Vector3(-0.018,0.074,-0.065),Vector3(0.095,0.079,0.065),"145f62")
	_m.box(part,Vector3(-0.019,0.074,-0.032),Vector3(0.032,0.032,0.008),GOLD,Vector3(0,0,PI/4))
	_m.box(part,Vector3(-0.025,0.133,-0.068),Vector3(0.066,0.042,0.058),INDIGO)
	_m.box(part,Vector3(0.037,0.115,-0.121),Vector3(0.085,0.047,0.059),GOLD,Vector3(-0.6,0.23,-0.72))
	for j in range(3):
		_m.box(part,Vector3(-0.042+j*0.015,0.132,-0.038),Vector3(0.007,0.015,0.003),GOLD)
	_flame = _m.joint(part,Vector3(-0.022,0.149,-0.067),"Pilot flame")
	_m.rod(_flame,Vector3.ZERO,Vector3(0,0.028,0),0.01,0.023,"ff9528",7,true)
	_m.rod(_flame,Vector3(0,0.028,0),Vector3(0.011,0.094,0),0.023,0.0,"fff35b",7,true)
	_m.rod(_flame,Vector3(0,0.003,0.015),Vector3(0.006,0.056,0.018),0.013,0.0,WOOL,7,true)

func _glue(part: Node3D) -> void:
	_m.rod(part,Vector3(0,-0.102,-0.09),Vector3(0,0.139,-0.09),0.079,0.081,"ffcc63",10)
	_m.rod(part,Vector3(0,0.054,-0.09),Vector3(0,0.111,-0.09),0.083,0.083,INDIGO,10)
	_m.rod(part,Vector3(0,0.133,-0.09),Vector3(0,0.173,-0.09),0.082,0.052,WOOL,10)
	_m.rod(part,Vector3(0,0.169,-0.09),Vector3(0,0.21,-0.09),0.058,0.052,"bc3e23")
	_m.rod(part,Vector3(0,0.21,-0.09),Vector3(0,0.282,-0.09),0.033,0.011,WOOL)
	_nozzle = _m.joint(part,Vector3(0,0.274,-0.09),"Pour")
	_m.rod(_nozzle,Vector3.ZERO,Vector3(0,0.127,-0.098),0.012,0.008,GOLD,7,true)

func _relic(part: Node3D) -> void:
	const BRONZE := "8f4d35"
	_m.rod(part,Vector3(0,-0.113,-0.052),Vector3(0,0.149,-0.089),0.049,0.054,BRONZE,9)
	_m.rod(part,Vector3(0,0.129,-0.044),Vector3(0,0.129,-0.529),0.114,0.085,"264656",10)
	_m.rod(part,Vector3(0,0.13,-0.421),Vector3(0,0.13,-0.601),0.09,0.123,BRONZE,10)
	for i in range(4):
		var z := -0.169-i*0.115
		var r := 0.116-i*0.006
		_m.rod(part,Vector3(0,0.13,z),Vector3(0,0.13,z-0.034),r,r,GOLD,10)
	_m.rod(part,Vector3(0,0.13,-0.557),Vector3(0,0.13,-0.614),0.12,0.133,GOLD,10)
	_m.rod(part,Vector3(0,0.13,-0.55),Vector3(0,0.13,-0.565),0.117,0.123,CYAN,10,true)
	_drum = _m.joint(part,Vector3(0,0.13,-0.045),"Seal")
	_m.rod(_drum,Vector3.ZERO,Vector3(0,0,0.055),0.119,0.115,BRONZE,10)
	_m.hoop(_drum,Vector3(0,0,0.052),Vector2(0.104,0.104),0.012,GOLD)
	_m.egg(_drum,Vector3(0,0,0.053),Vector3(0.058,0.058,0.034),CYAN,8,5,true)
	for j in 6:
		var theta := TAU*j/6.0
		_m.box(_drum,Vector3(0.082*sin(theta),0.082*cos(theta),0.059),Vector3(0.019,0.021,0.008),WOOL,Vector3(0,0,-theta),true)
	_m.box(part,Vector3(0,0.24,-0.227),Vector3(0.019,0.025,0.145),GOLD)
	_flash = _m.joint(part,Vector3(0,0.13,-0.616),"Release")
	_m.rod(_flash,Vector3.ZERO,Vector3(0,0,-0.18),0.144,0,CYAN,8,true)
	_m.egg(_flash,Vector3.ZERO,Vector3(0.171,0.159,0.077),"fffec8",9,5,true)


func animate(delta: float, speed: float) -> void:
	_clock += delta
	_stride += delta*(3.0+speed*1.7)
	_pace = move_toward(_pace,clampf(speed/6.0,0.0,1.0),delta*6)
	_change = maxf(0.0,_change-delta*4.2)
	var duration := 0.48
	if _action == "pour":
		duration = 0.79
	elif _action == "fire":
		duration = 0.35
	_phase = minf(1.0,_phase+delta/duration)
	var lift := sin(PI*_phase)
	var throw_blend := lift if _action == "throw" else 0.0
	var pour_blend := lift if _action == "pour" else 0.0
	var light_blend := lift if _action == "light" else 0.0
	var reach := lift if _action in ["pickup","throw"] else 0.0
	var kick := exp(-4.5*_phase)*sin(_phase*PI*1.4) if _action == "fire" and _phase<1 else 0.0
	var holding := _tool not in ["","empty"]
	var correction := 1.0
	if get_parent() is Camera3D:
		var cam := get_parent() as Camera3D
		correction = tan(deg_to_rad(cam.fov)*0.5)/tan(deg_to_rad(75.0)*0.5)
	# Scale X and Y in view space to keep silhouettes legible at any chosen FOV.
	scale = Vector3(0.24*correction,0.24*correction,0.24)
	var bob := sin(_clock*1.82)*0.006+absf(sin(_stride))*0.017*_pace
	var sway := cos(_stride)*0.019*_pace
	var lower := 0.2*_change+0.017*_pace
	var assist := 0.0
	if _tool == "cannon" or _tool == "slingshot":
		assist = 1.0
	_left.position = Vector3(-0.306+0.071*assist+sway+0.091*reach,-0.349+bob+0.062*assist+0.117*reach,-0.384-0.044*assist-0.184*reach)
	_left.rotation = Vector3(-0.26+0.46*reach,-0.253,-0.223)
	var hand_y := -0.289 if holding else -0.36
	var hand_x := 0.256 if _tool == "cannon" else 0.296
	var raise_hand := 0.067*throw_blend + 0.149*reach+0.097*pour_blend+0.061*light_blend
	_right.position = Vector3(hand_x-sway-0.147*reach-0.086*pour_blend,hand_y+bob-lower+raise_hand,-0.479-0.139*reach+0.163*kick-0.073*light_blend)
	_right.rotation = Vector3(0.047*_pace-0.22*_change-1.89*pour_blend-0.743*throw_blend-0.242*light_blend+0.582*kick,0.201+0.241*reach,-0.065-0.312*pour_blend)
	_flame.scale = Vector3(1,0.933+0.09*sin(_clock*18)+0.57*light_blend,1)
	_flame.rotation.z = 0.142*sin(_clock*13)+0.208*light_blend
	_flash.visible = flashing and _action == "fire" and _phase < 0.195
	_nozzle.visible = pour_blend>0.704
	_drum.rotation.z = _clock*0.243+kick
	_elastic.scale.z = 1.0-1.39*kick

