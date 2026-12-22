extends Node3D
## Vale's architecture. Local positive Z faces the room on all wall panels.
## The floor plan supplies every blocking footprint. Wall and ceiling pieces
## sit outside the playable space, leaving the breadcrumb clues uncovered.

const Facets := preload("res://scripts/Facets.gd")
const BRASS := "cd9755"
const GOLD := "f3c370"
const IRON := "29313a"
const STEEL := "5e7478"
const PINE := "17554a"
const VELVET := "ab3341"
const PAPER := "f2dfb5"
const BOX := "97552f"
const WOOD := "532d24"
const ICE := "c8eeff"
const BLUE := "4584a7"
const DARK := "161f2a"
const LAMPS := ["ffce85","ff8972","a2debd","ffe4a2","b4dbef"]
const SWATCHES := ["b33336","357e79","ba743f","425572","95344d","267962"]
var f := Facets.new()
var _flames: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _fans: Array[Node3D] = []
var _swings: Array[Node3D] = []
var _age := 0.0
var _level: int

func setup(index: int) -> void:
	_level = index
	var plans: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/plans.json"))
	var plan: Dictionary = plans[index]
	for i in plan.blocks.size():
		var b: Array = plan.blocks[i]
		if b[2] <= 1.0 or (index == 5 and i == 0):
			continue
		var cover := f.joint(self,Vector3(b[0],0,b[1]),"Cover")
		var width := float(b[2])
		var depth := float(b[3])
		if depth > width:
			cover.rotation.y = PI * 0.5
			width = b[3]
			depth = b[2]
		_cover(cover,i,width,depth)
	if index < 5:
		for room in 4:
			var area: Array = plan.areas[room]
			var center := Vector3(area[0]+6,0,area[1]+6)
			var bay := f.joint(self,center,"Department")
			for side in 4:
				var wall := f.joint(bay,Vector3.ZERO,"Wall")
				wall.rotation.y = side*PI*.5
				for sign_x in [-1.0,1.0]:
					var offset := float(sign_x)*3.94
					_panel(wall,offset,room,side)
			_overhead(bay,room)
		_arrival()
		if index == 0:
			_chamber()
	else:
		_skyline()
	f.finish()
	set_process(_level != 5 or not _fans.is_empty())

func _process(delta: float) -> void:
	_age += delta
	for i in _flames.size():
		var h := 1.0 + .13*sin(_age*9.0+1.61*i)+.09*sin(_age*6.4+2*i)
		_flames[i].scale.y = h
		_flames[i].rotation.z = .12*sin(_age*7.0+i)
	for i in _arms.size():
		_arms[i].rotation.z = .34*sin(_age*1.7+i*1.4)
	for i in _swings.size():
		_swings[i].rotation.z = .055*sin(_age*1.15+i*.82)
	for i in _fans.size():
		_fans[i].rotation.z = _age*(1.2+.26*i)

func _box(n:Node3D, p:Vector3, size:Vector3, color:String, angle:float=0, glow:bool=false)->void:
	f.box(n,p,size,color,Vector3(0,0,angle),glow)

func _lamp(n:Node3D,p:Vector3,r:float,color:String)->void:
	f.egg(n,p,Vector3(r,1.17*r,r),color,5,3,true)

func _panel(n:Node3D,x:float,room:int,side:int) -> void:
	# Inner edge is 2.26 m from the side's midpoint. Door jambs are at most 2 m.
	var plate := Vector3(x,1.88,-5.86)
	var left := x<0
	var ornate := (room+side)%2==0
	var trim:String=[WOOD,"7d3e49",IRON,"295445","436585"][_level]
	_box(n,plate,Vector3(3.36,2.96,.075),trim)
	for edge in [-1.0,1.0]:
		_box(n,plate+Vector3(float(edge)*1.61,0,.05),Vector3(.085,3,.075),IRON)
		_box(n,plate+Vector3(0,float(edge)*1.43,.05),Vector3(3.22,.055,.05),BRASS if _level!=4 else BLUE)
	match _level:
		0:
			if room == 3:
				_kitchen(n,plate,left)
			elif (room==0 or room==2) and left or side==1:
				_grille(n,plate)
			elif ornate:
				_notice(n,plate,room==2)
			else:
				_pipes(n,plate,IRON,BRASS)
			if left and side==0:
				_candle(n,Vector3(x,2.48,-5.76))
		1:
			if left:
				_pipes(n,plate,"a85d37","edb97d")
			elif room==1 or room==2:
				_tins(n,plate,ornate)
			else:
				_peppermint(n,plate)
		2:
			if left and ornate:
				_pipes(n,plate,STEEL,BRASS)
			elif left:
				_tools(n,plate)
			elif room==0 or room==3:
				_gears(n,plate)
			else:
				_tins(n,plate,false)
		3:
			if room==2 and not left:
				_speakers(n,plate)
			elif not left and ornate:
				_wreath(n,plate+Vector3(0,0,.135),.88)
			else:
				_rolls(n,plate,side+room)
		4:
			if left and not ornate:
				_pipes(n,plate,"739db1",ICE)
			else:
				_grille(n,plate,true)
			_icicles(n,plate+Vector3(0,1.44,.125),3.2,8)

func _grille(n:Node3D,p:Vector3,frost:bool=false)->void:
	_box(n,p+Vector3(0,0,.05),Vector3(3,2.6,.045),"4277a3" if frost else "150f19")
	for j in 10:
		var x := -.5*2.7+j*.30
		var ink:=ICE if frost else ("874435" if j%4==1 else "454352")
		_box(n,p+Vector3(x,0,.123),Vector3(.064,2.62,.076),ink)
	for y in [-1.08,-.36,.78,1.1]:
		_box(n,p+Vector3(0,y,.164),Vector3(3.04,.094,.058),BLUE if frost else "60413c")
	if frost:
		_box(n,p+Vector3(0,-1.26,.156),Vector3(3.06,.145,.155),ICE)
	else:
		_box(n,p+Vector3(.29,-.24,.19),Vector3(.25,.26,.048),BRASS)
		_box(n,p+Vector3(.29,-.24,.218),Vector3(.054,.111,.02),DARK)

func _candle(n:Node3D,p:Vector3)->void:
	_box(n,p,Vector3(.26,.047,.19),BRASS)
	var top:=p+Vector3(0,.21,.02)
	f.rod(n,p,top,.052,.042,PAPER)
	var flame:=f.joint(n,top,"Wick")
	f.rod(flame,Vector3.ZERO,Vector3(.022,.16,0),.052,0,"ff922f",6,true)
	_lamp(flame,Vector3(0,.035,.014),.038,"fff6b1")
	_flames.append(flame)

func _pipes(n:Node3D,p:Vector3,metal:String,ring:String)->void:
	for j in 3:
		var y:=.76-.48*j
		var x:=.20+.49*j
		f.chain(n,[p+Vector3(-1.54,y,.126),p+Vector3(x-.12,y,.126),p+Vector3(x,y-.14,.126),p+Vector3(x,-1.32,.126)],.069,metal)
		for a in [-1.2,-.29]:
			_box(n,p+Vector3(a,y,.126),Vector3(.08,.175,.177),ring)
	_box(n,p+Vector3(-.8,-.85,.11),Vector3(.72,.56,.115),DARK)
	for i in 4:
		_box(n,p+Vector3(-.8,-1.01+.1*i,.18),Vector3(.57,.046,.06),STEEL)

func _notice(n:Node3D,p:Vector3,warning:bool)->void:
	_box(n,p+Vector3(0,0,.06),Vector3(2.85,2.43,.06),"572629" if warning else "89533c")
	if warning:
		f.chain(n,[p+Vector3(-1,-.76,.15),p+Vector3(0,1,.15),p+Vector3(1,-.76,.15),p+Vector3(-1,-.76,.15)],.065,"f48b57",true)
		_box(n,p+Vector3(0,.14,.18),Vector3(.137,.72,.054),GOLD)
		_box(n,p+Vector3(0,-.46,.18),Vector3(.148,.137,.054),GOLD)
	else:
		for j in 6:
			var origin:=p+Vector3(-.82+.82*(j%3),.49 if j<3 else -.48,.122)
			_box(n,origin,Vector3(.61,.8,.022),PAPER,-.046+j*.02)
			_box(n,origin+Vector3(0,.29,.02),Vector3(.33,.052,.02),VELVET)
			for i in 4:
				_box(n,origin+Vector3(0,.12-i*.114,.02),Vector3(.44-.036*(i%3),.017,.01),WOOD)

func _kitchen(n:Node3D,p:Vector3,oven:bool)->void:
	if oven:
		for i in 4:
			_box(n,p+Vector3(0,-1.05+i*.69,.05),Vector3(3.0,.62,.045),"ae8262")
		for j in 4:
			var a:=p+Vector3(-1.08+.71*j,.01+.19*(j%2),.12)
			f.rod(n,a,a+Vector3.BACK*.084,.29,.267,IRON,10)
			_box(n,a+Vector3(0,.51,.04),Vector3(.085,.6,.08),DARK)
		_box(n,p+Vector3(0,.86,.132),Vector3(3,.071,.07),BRASS)
	else:
		_tins(n,p,false)

func _tins(n:Node3D,p:Vector3,bright:bool)->void:
	for shelf in 3:
		var row:=p+Vector3(0,-1.04+.77*shelf,.14)
		_box(n,row,Vector3(3.1,.105,.176),WOOD)
		for j in 6:
			var a:=row+Vector3(-1.26+.502*j,.27,.0)
			var hue:String=SWATCHES[(j+shelf)%6] if bright else [PINE,STEEL,"9c4836","c8ab69"][(j+shelf)%4]
			_box(n,a,Vector3(.30,.42,.144),hue)
			_box(n,a+Vector3(0,.222,0),Vector3(.32,.044,.167),GOLD)
			_box(n,a+Vector3(0,0,.074),Vector3(.15,.095,.013),PAPER)

func _peppermint(n:Node3D,p:Vector3)->void:
	f.rod(n,p+Vector3(0,0,.075),p+Vector3(0,0,.15),1.11,1.06,"f2c994",16)
	f.rod(n,p+Vector3(0,0,.15),p+Vector3(0,0,.171),1,1,VELVET,16)
	for i in 12:
		var a:=TAU*i/12
		var axis:=Vector3(cos(a),sin(a),0)
		_box(n,p+axis*.614+Vector3.BACK*.185,Vector3(.695,.165,.021),PAPER,a+.28)
	f.rod(n,p+Vector3.BACK*.15,p+Vector3.BACK*.2,.25,.23,PAPER,9)

func _tools(n:Node3D,p:Vector3)->void:
	_box(n,p+Vector3(0,0,.06),Vector3(3,2.63,.05),"714b32")
	for i in 6:
		var o:=p+Vector3(-1.25+.5*i,.04+(.33 if i%2 else -.28),.127)
		_box(n,o,Vector3(.10,1.19,.094),BRASS)
		_box(n,o+Vector3(0,.48,.02),Vector3(.39,.195,.134),STEEL)
		_box(n,o+Vector3(0,-.46,.026),Vector3(.124,.35,.135),VELVET)

func _gears(n:Node3D,p:Vector3)->void:
	for k in 2:
		var gear:=f.joint(n,p+Vector3(-.67+.69*2*k,.34-.56*k,.134),"Drive")
		var r:=.63-.087*k
		f.hoop(gear,Vector3.ZERO,Vector2.ONE*r,.057,BRASS, false,14)
		f.rod(gear,Vector3.FORWARD*.054,Vector3.BACK*.05,.15,.15,GOLD)
		for i in 12:
			var t:=TAU*i/12
			var unit:=Vector3(cos(t),sin(t),0)
			_box(gear,unit*(r+.061),Vector3(.152,.108,.082),BRASS,t)
			if i%3==0:
				_box(gear,unit*r*.51,Vector3(r,.097,.089),BRASS,t)
		if k==1: _fans.append(gear)

func _rolls(n:Node3D,p:Vector3,row:int)->void:
	for i in 9:
		var a:=p+Vector3(-1.32+i*.33,-1.24,.13)
		var h:=2.47-.14*((i+row)%4)
		var color:String=SWATCHES[(row+i)%6]
		_box(n,a+Vector3.UP*h*.5,Vector3(.279,h,.116),color)
		for y in [.27,h-.23]:
			_box(n,a+Vector3(0,y,.007),Vector3(.295,.075,.13),GOLD if i%2 else PAPER)
	_box(n,p+Vector3(0,-1.23,.11),Vector3(3.11,.11,.184),BRASS)

func _speakers(n:Node3D,p:Vector3)->void:
	for x in [-.76,.76]:
		var a:=p+Vector3(x,0,.09)
		_box(n,a,Vector3(1.18,2.35,.075),DARK)
		for j in 2:
			var disk:=a+Vector3(0,.51-j,.06)
			var r:=.45-.1*j
			f.rod(n,disk,disk+Vector3.BACK*.044,r,r*.78,STEEL,12)
			f.rod(n,disk+Vector3.BACK*.05,disk+Vector3.BACK*.064,r*.77,.12,IRON,12)
			_lamp(n,disk+Vector3.BACK*.062,.043,"ed9344")

func _wreath(n:Node3D,p:Vector3,r:float)->void:
	for i in 16:
		var a:=TAU*i/16
		var q:=p+Vector3(sin(a)*r,cos(a)*r,0)
		_box(n,q,Vector3(r*.55,r*.33,.103),PINE if i%2==0 else "316d47",-.42-a)
		if i%2==0:
			_lamp(n,q+Vector3.BACK*.052,r*.069,"d43741" if i%4 else GOLD)
	for side in [-1.0,1.0]:
		_box(n,p+Vector3(.14*float(side),-r,.062),Vector3(.3,.2,.045),VELVET,.24*float(side))

func _icicles(n:Node3D,p:Vector3,width:float,count:int)->void:
	for j in count:
		var origin:=p+Vector3.RIGHT*(width*((j+.5)/count-.5))
		f.rod(n,origin,origin+Vector3.DOWN*(.25+.115*((j*3)%5)),.091+.013*(j%3),0.0,ICE if j%2 else "98cced",5)

func _overhead(n:Node3D,room:int)->void:
	for side in [-1.0,1.0]:
		var z:=float(side)*3.8
		_box(n,Vector3(0,4.05,z),Vector3(11.86,.19,.27),IRON)
		var line:Array=[]
		for i in 17:
			var x:=i*.675-5.4
			var a:=Vector3(x,3.87-.51*sin(i*PI/16),z)
			line.append(a)
			if i%2:
				var hue:String=LAMPS[(room+i)%5] if _level in [1,2,3] else (ICE if _level==4 else "eb6f36")
				_lamp(n,a+Vector3.DOWN*.085,.076,hue)
		f.chain(n,line,.027,PINE if _level in [1,2,3] else DARK)
		if _level == 4:
			_icicles(n,Vector3(0,3.98,z),11.2,22)
		elif _level == 0:
			for x in [-3,3]:
				var chain:=f.joint(n,Vector3(x,3.98,z),"Links")
				_swings.append(chain)
				for i in 5:
					f.hoop(chain,Vector3.DOWN*(.12+.172*i),Vector2(.071 if i%2 else .034,.102),.019, "8c6450" if i%2 else STEEL,false,6)
		elif _level==1 or _level==3:
			for x in [-3.3,0.0,3.3]:
				var trinket:=f.joint(n,Vector3(x,3.92,z),"Bauble")
				_swings.append(trinket)
				_box(trinket,Vector3(0,-.27,0),Vector3(.023,.54,.023),BRASS)
				f.egg(trinket,Vector3(0,-.65,0),Vector3.ONE*.19,GOLD if x==0 else VELVET,8,4)
				f.rod(trinket,Vector3(0,-.665,0),Vector3(0,-.635,0),.201,.201,PAPER,8)
		elif _level == 2:
			var arm:=f.joint(n,Vector3(1.8*float(side),3.9,z),"Assembler")
			_arms.append(arm)
			f.rod(arm,Vector3.FORWARD*.18,Vector3.BACK*.18,.22,.22,STEEL,8)
			_box(arm,Vector3(0,-.32,0),Vector3(.21,.57,.2),BRASS)
			_box(arm,Vector3(0,-.61,0),Vector3(.5,.15,.29),IRON)
			for s in [-1.0,1.0]:
				_box(arm,Vector3(.21*float(s),-.755,0),Vector3(.06,.274,.095),STEEL,.23*float(s))
	for i in [-1.0,1.0]:
		var x:=float(i)*4.2
		f.rod(n,Vector3(x,3.81,-5.87),Vector3(x,3.81,5.87),.123,.123,STEEL,6)
		for j in [-5,-2,2,5]:
			f.rod(n,Vector3(x,3.81,j-.068),Vector3(x,3.81,j+.068),.167,.167,BRASS,6)

func _arrival() -> void:
	# Lift gallery behind the player's initial view, with a wayfinding stripe.
	var gallery:=f.joint(self,Vector3.ZERO,"Landing")
	for s in [-1.0,1.0]:
		var x:=float(s)
		_box(gallery,Vector3(x*3.7,3.43,14.38),Vector3(4.3,.065,.11),BRASS)
		for i in 8:
			var point:=Vector3(x*(1.7+i*.55),3.23,14.4)
			f.rod(gallery,point+Vector3.UP*.23,point,.022,.022,IRON)
			_lamp(gallery,point,.082,PAPER)
		_box(gallery,Vector3(x*4.02,.011,13.57),Vector3(4.52,.012,.045),GOLD)
		for j in [-1.0,1.0]:
			_box(gallery,Vector3(x*6.36,.02,13.48+.15*float(j)),Vector3(.5,.012,.06),GOLD)
		_box(gallery,Vector3(x*6.38,.017,12.54),Vector3(.046,.014,1.49),GOLD)
	for j in 10:
		f.box(gallery,Vector3(-1.11+j*.245,.013,15.23),Vector3(.126,.02,.28),BRASS,Vector3(0,-.44,0))
	_box(gallery,Vector3(0,2.96,13.143),Vector3(3.52,.79,.064),DARK)
	for i in 6:
		var x:float=-1.425+.57*i
		var active:=i==_level
		_box(gallery,Vector3(x,2.96,13.193),Vector3(.38,.39,.042),BRASS if active else STEEL)
		_lamp(gallery,Vector3(x,2.96,13.23),.116,"ffe6a7" if active else "31434a")
	for y in [1.61,1.85,2.09]:
		_box(gallery,Vector3(0,y,13.132),Vector3(3.66,.084,.07),"5c4036")
	for x in [-.81,-.41,.0,.41,.81]:
		f.box(gallery,Vector3(x,1.85,13.198),Vector3(.084,.50,.045),BRASS,Vector3(0,0,-.43))

func _chamber()->void:
	var chamber:=f.joint(self,Vector3.ZERO,"OldStone")
	for i in 5:
		var x:=14.41+i*1.87
		_box(chamber,Vector3(x,2,-12.85),Vector3(.32,3.97,.22),"766252")
		for y in [.2,3.52,3.79]:
			_box(chamber,Vector3(x,y,-12.84),Vector3(.57,.126,.265),BRASS)
		if i<4:
			for s in [-1.0,1.0]:
				_box(chamber,Vector3(x+.93+float(s)*.49,3.25,-12.81),Vector3(1.27,.19,.21),"987e59",-.58*float(s))
	_box(chamber,Vector3(18.5,.01,-7.36),Vector3(4.12,.014,7.5),"64282a")
	for x in [16.58,20.42]:
		_box(chamber,Vector3(x,.021,-7.36),Vector3(.047,.01,7.31),BRASS)
	for z in [-9.6,-8.1,-6.6,-5.1]:
		f.box(chamber,Vector3(18.5,.023,z),Vector3(.77,.012,.77),BRASS,Vector3(0,PI*.25,0))
		f.box(chamber,Vector3(18.5,.032,z),Vector3(.58,.012,.58),WOOD,Vector3(0,PI*.25,0))
	for i in 6:
		var p:=Vector3(19.49,3.71,-.76+i*2.74)
		_box(chamber,p,Vector3(2.97,.24,.21),WOOD)
		_box(chamber,p+Vector3.DOWN*.18,Vector3(.45,.13,.26),"f6aa5d",0,true)

func _cover(n:Node3D,i:int,w:float,d:float)->void:
	# Keep a solid occluding spine, with silhouette details inside the footprint.
	_box(n,Vector3(0,.07,0),Vector3(w,.14,d),DARK)
	if _level==5:
		_rooftop(n,i,w,d)
		return
	if _level==0 and i==0:
		_bunks(n,w,d)
		return
	if _level==3:
		_parcels(n,i,w,d)
		return
	var color:String=[WOOD,"9a4647","375253",VELVET,"467092"][_level]
	_box(n,Vector3(0,.92,0),Vector3(w-.1,1.69,d-.075),color)
	for x in [-1.0,1.0]:
		for z in [-1.0,1.0]:
			_box(n,Vector3(float(x)*(w*.5-.09),1,float(z)*(d*.5-.09)),Vector3(.15,1.94,.155),STEEL)
	for y in [.27,1.15,1.75]:
		_box(n,Vector3(0,y,0),Vector3(w-.018,.097,d-.018),BRASS if _level!=4 else ICE)
	for side in [0,1]:
		var face:=f.joint(n,Vector3(0,0,(d*.5-.045)*(1 if side==0 else -1)),"Face")
		face.rotation.y=side*PI
		_box(face,Vector3(0,.705,0),Vector3(w-.5,.66,.055),DARK)
		for j in 4:
			_box(face,Vector3(0,.506+j*.138,.022),Vector3(w-.65,.062,.036),STEEL)
		var p:=Vector3(0,1.44,.014)
		_box(face,p,Vector3(w-.49,.31,.034),IRON)
		for j in 3:
			var hue:String=(ICE if _level==4 else LAMPS[(i+j)%5])
			_lamp(face,p+Vector3((j-1)*.222,0,.019),.051,hue)
	match _level:
		0:
			_box(n,Vector3(0,1.94,0),Vector3(w-.26,.29,d-.28),BOX)
			for k in 4:
				var x:=float(k-1.5)*(w-.52)/3.0
				_box(n,Vector3(x,2.11,0),Vector3(.093,.063,d-.15),IRON)
			_box(n,Vector3(0,2.15,0),Vector3(w-.16,.049,.12),BRASS)
		1:
			_belt(n,w,d)
			for k in 4:
				var x:=float(k-1.5)*(w-.57)/3.0
				var o:=Vector3(x,2.11,0)
				_box(n,o,Vector3(.343,.48,.57),SWATCHES[(k+i)%6])
				_box(n,o+Vector3.UP*.238,Vector3(.37,.055,.58),PAPER)
				_box(n,o,Vector3(.082,.53,.587),GOLD)
		2:
			_belt(n,w,d)
			for j in 3:
				var toy:=f.joint(n,Vector3((j-1)*.46,1.87,.0),"Toy")
				toy.rotation.y = .68 if j==1 else -.66
				_soldier(toy,i+j)
		4:
			_box(n,Vector3(0,1.98,0),Vector3(w-.09,.4,d-.09),BLUE)
			_box(n,Vector3(0,2.18,0),Vector3(w,.145,d),ICE)
			for j in 4:
				_box(n,Vector3((j%2-.5)*.83,2.27,.49 if j<2 else -.43),Vector3(.58,.12,.41),"eaf7ff",.055*j)
			_icicles(n,Vector3(0,2.15,d*.5-.044),w-.15,6)

func _bunks(n:Node3D,w:float,d:float)->void:
	_box(n,Vector3(0,1.04,0),Vector3(w-.11,2.06,.105),"402633")
	for x in [-1,1]:
		for z in [-1,1]:
			_box(n,Vector3(x*(w*.5-.065),1.12,z*(d*.5-.065)),Vector3(.11,2.24,.105),IRON)
	for y in [.24,1.13,2.03]:
		_box(n,Vector3(0,y,0),Vector3(w,.124,d),BOX)
		_box(n,Vector3(0,y+.133,0),Vector3(w-.16,.14,d-.11),"ba9673")
		for z in [-1,1]:
			_box(n,Vector3(-.625,y+.253,z*.307),Vector3(.366,.12,.43),PAPER)
			_box(n,Vector3(.45,y+.188,z*.327),Vector3(.745,.052,.609),"953e40")
			_box(n,Vector3(.35,y+.232,z*(d*.5-.045)),Vector3(1.27,.094,.081),IRON)
	for j in 7:
		_box(n,Vector3(.13,.25+.282*j,d*.5-.03),Vector3(.47,.042,.062),STEEL)
	for x in [-.093,.357]:
		_box(n,Vector3(x,1.14,d*.5-.031),Vector3(.062,2.26,.062),IRON)

func _belt(n:Node3D,w:float,d:float)->void:
	_box(n,Vector3(0,1.79,0),Vector3(w,.1,d),DARK)
	for j in 11:
		var x:float=(j-5)*(w-.18)/10
		f.rod(n,Vector3(x,1.82,-d*.48),Vector3(x,1.82,d*.48),.066,.066,STEEL,6)

func _soldier(n:Node3D,index:int)->void:
	for dx in [-.079,.079]:
		_box(n,Vector3(dx,.126,0),Vector3(.102,.24,.11),WOOD)
		_box(n,Vector3(dx,.037,.041),Vector3(.123,.074,.193),IRON)
		_box(n,Vector3(float(dx)*2,.37,0),Vector3(.072,.225,.116),BOX)
	_box(n,Vector3(0,.36,0),Vector3(.24,.248,.178),VELVET if index%2 else PINE)
	_box(n,Vector3(0,.368,.092),Vector3(.041,.234,.018),BRASS,.67)
	_box(n,Vector3(0,.556,0),Vector3(.224,.17,.184),PAPER)
	for dx in [-.044,.044]:
		_box(n,Vector3(dx,.567,.094),Vector3(.029,.034,.014),DARK)
	_box(n,Vector3(0,.731,0),Vector3(.25,.193,.208),DARK)
	_box(n,Vector3(0,.672,0),Vector3(.274,.043,.226),GOLD)

func _parcels(n:Node3D,i:int,w:float,d:float)->void:
	for tier in 3:
		for k in 2:
			var tint:String=SWATCHES[(i+2*tier+k)%6]
			var p:=Vector3((k-.5)*w*.5,.45+.687*tier,0)
			var width:=w*.5-.036
			_box(n,p,Vector3(width-.02,.673,d-.15),tint)
			_box(n,p+Vector3.UP*.235,Vector3(width,.106,d-.069),PAPER)
			_box(n,p,Vector3(.139,.7,d-.056),"c1494b" if i%2 else "79a9b1")
			_box(n,p+Vector3.UP*.336,Vector3(width,.027,.144),GOLD)
			if tier==2:
				for s in [-1,1]:
					_box(n,p+Vector3(.114*s,.401,0),Vector3(.238,.065,.112),PAPER,.27*s)

func _rooftop(n:Node3D,i:int,w:float,d:float)->void:
	if i==1 or i==4:
		_box(n,Vector3(0,1,0),Vector3(w-.09,1.93,d-.085),"492f38")
		for row in 8:
			for k in 4:
				var a:=Vector3((k-1.5)*(w-.06)/4,.22+row*.233,0)
				var tint:String=["854038","995442","713430"][(k+row)%3]
				_box(n,a,Vector3((w-.18)/4,.215,d-.048),tint)
		_box(n,Vector3(0,2.02,0),Vector3(w,.16,d),IRON)
		_box(n,Vector3(0,2.19,0),Vector3(w,.18,d),ICE)
		for k in [-1,1]:
			var p:=Vector3(float(k)*.65,2.21,0)
			f.rod(n,p,p+Vector3.UP*.45,.36,.31,WOOD,9)
			f.rod(n,p+Vector3.UP*.45,p+Vector3.UP*.56,.346,.346,ICE,9)
			f.rod(n,p+Vector3.UP*.56,p+Vector3.UP*.57,.266,.266,DARK,9)
	elif i in [2,3]:
		_box(n,Vector3(0,1,0),Vector3(w-.14,2,d-.14),BOX)
		for sign_z in [-1,1]:
			for j in 8:
				_box(n,Vector3((j-3.5)*(w-.16)/8,1,sign_z*(d*.5-.07)),Vector3((w-.26)/8,1.94,.07),"a5673e" if j%2==0 else "b87a53")
			for s in [-1,1]:
				_box(n,Vector3(0,1,sign_z*(d*.5-.023)),Vector3(3.17,.12,.051),WOOD,s*.532)
		for x in [-1,1]:
			for z in [-1,1]:
				_box(n,Vector3(x*(w*.5-.092),1,z*(d*.5-.092)),Vector3(.181,2,.18),WOOD)
		for y in [.16,1.86]:
			_box(n,Vector3(0,y,0),Vector3(w,.176,d),WOOD)
		_box(n,Vector3(0,2.039,0),Vector3(w-.039,.119,d-.013),ICE)
	else:
		_box(n,Vector3(0,1.03,0),Vector3(w-.065,1.96,d-.186),STEEL)
		for k in [-1,1]:
			var p:=Vector3(k*.699,1.05,d*.5-.094)
			f.rod(n,p,p+Vector3.BACK*.032,.607,.607,DARK,14)
			var fan:=f.joint(n,p+Vector3.BACK*.064,"Impeller")
			for j in 5:
				var a:=TAU*j/5
				_box(fan,Vector3(cos(a),sin(a),0)*.293,Vector3(.52,.134,.042),STEEL,a+.17)
			f.rod(n,p,p+Vector3.BACK*.102,.129,.106,BRASS,8)
			_fans.append(fan)
		_box(n,Vector3(0,1.96,0),Vector3(w,.185,d),IRON)
		_box(n,Vector3(0,2.119,0),Vector3(w,.16,d),ICE)

func _skyline()->void:
	var far:=f.joint(self,Vector3.ZERO,"FactoryTown")
	for side in 4:
		var city:=f.joint(far,Vector3.ZERO,"Town")
		city.rotation.y=side*PI*.5
		for i in 10:
			var x:=float(i-5)*6.2
			var z:float=-31.0-1.6*((i+side)%4)
			var roof:float=-1.4+((3*i+side)%7)*.7
			_box(city,Vector3(x,roof-5,z),Vector3(5,10,5),"293c54")
			_box(city,Vector3(x,roof,z),Vector3(5.2,.16,5.2),"aec4d9")
			for k in 4:
				if (i+k+side)%3!=0:
					_box(city,Vector3(x-1.8+k*1.21,roof-.85,z+2.51),Vector3(.48,.8,.04),"d59857",0,true)
			if i%3==0:
				f.rod(city,Vector3(x,roof,z),Vector3(x,roof+4,z),.69,.524,WOOD,8)
				f.rod(city,Vector3(x,roof+3.8,z),Vector3(x,roof+4.2,z),.65,.65,ICE,8)
			else:
				for k in 2:
					var b:=Vector3(x+float(k)*1.35,roof+1.06*k,z)
					f.rod(city,b,b+Vector3.UP*2.64,1.58-.53*k,.024,"b2cedf",4)
