extends RefCounted
## Faceted environmental storytellers. Work in the frontal XY plane, then rotate
## the mesh toward the room. Nothing is baked into the interactable's transform.
const Facets := preload("res://scripts/Facets.gd")
const PARCH := "ffedc3"
const INK := "30273a"
const TOMATO := "c64542"
const CRIMSON := "832b35"
const FIR := "166651"
const PINE := "18433f"
const GOLD := "e7ac51"
const SHINE := "ffdc79"
const COPPER := "ae673d"
const WOOD := "875038"
const OAK := "b97145"
const DARK := "4a2c2a"
const BONE := "fff4dc"
const IRON := "485360"
const STEEL := "a3bbc0"
const AQUA := "72ecd8"
const WINE := "632232"

var f:=Facets.new()
var root:Node3D

func height(id:String)->float:
	if id.begins_with("hide"):return 2.07
	match id:
		"draw1","draw2","draw3","draw4","hint","ovenhint","gluenote","diagram","coldnote","notice": return 2.38
		"fridge","part3","part5","oven","cabinet": return 2.19
		"stove":return 2.33
		"candy","music","vat","gift","wrong","wrong2": return 1.96
		"part4":return .68
		"part2","drawer","tiny":return 1.48
	return 1.69

func _orient(id:String)->float:
	match id:
		"draw1","draw2","draw3","dial","fuse","part5","frame","band","pot","remote","ledger": return PI/2.0
		"drawer","fridge","part2","part3","note","bench","candy","oven","vat","music","gift","wrong","wrong2": return -PI/2.0
		"draw4","stove","switch","ovenhint","box","tiny","wires","lever","diagram","gluenote","keypad","coldnote","notice": return PI
	return 0.0

func build(n:Node3D,id:String,index:int)->void:
	root=f.joint(n,Vector3.ZERO,"Artwork")
	root.rotation.y=_orient(id)
	match id:
		"draw1","draw2","draw3","draw4","hint","ovenhint","gluenote","diagram","coldnote","notice":_poster(id)
		"box","drawer","fridge","stove","dial","fuse","switch","lever","remote","wires","keypad":_hardware(id)
		"book","part1","tiny","part2","part3","part4","part5","note","ledger":_relics(id)
		"frame","band","pliers","handle","bench","candy","oven","vial":_candy(id)
		"pot","cabkey","cabinet","vat":_glue(id)
		"ribbon","music","gift","wrong","wrong2":_wrap(id)
		_:
			if id.begins_with("hide"):
				_hide(id,index)
	f.finish()

func hide_spot(n:Node3D,id:String,index:int)->void:
	build(n,id,index)

func _b(x:float,y:float,z:float,w:float,h:float,d:float,c:String,a:float=0.0,glow:bool=false)->void:
	f.box(root,Vector3(x,y,z),Vector3(w,h,d),c,Vector3(0,0,a),glow)

func _v(x:float,y:float,z:float,r:float,h:float,c:String,top:float=-1.0,glow:bool=false)->void:
	f.rod(root,Vector3(x,y-h*.5,z),Vector3(x,y+h*.5,z),r,top if top>=0 else r,c,12,glow)

func _dot(x:float,y:float,z:float,r:float,c:String,glow:bool=false,sides:int=12)->void:
	f.rod(root,Vector3(x,y,z-.022),Vector3(x,y,z),r,r,c,sides,glow)

func _ring(x:float,y:float,z:float,r:float,c:String,w:float=.018,glow:bool=false)->void:
	f.hoop(root,Vector3(x,y,z),Vector2.ONE*r,w,c,glow)

func _ball(x:float,y:float,z:float,r:float,c:String,glow:bool=false)->void:
	f.egg(root,Vector3(x,y,z),Vector3.ONE*r,c,8,5,glow)

func _stroke(ax:float,ay:float,bx:float,by:float,z:float,w:float,c:String,glow:bool=false)->void:
	f.rod(root,Vector3(ax,ay,z),Vector3(bx,by,z),w,w,c,6,glow)

func _wire(points:Array,width:float,c:String,glow:bool=false)->void:
	f.chain(root,points,width,c,glow)

func _poster(id:String)->void:
	for s in [-1,1]:
		_b(.49*s,.46,0,.071,.92,.074,DARK)
		_b(.49*s,.047,0,.13,.094,.49,IRON)
	_b(0,1.42,0,1.39,1.58,.096,WOOD)
	_b(0,1.42,.061,1.31,1.49,.027,PARCH,.016)
	for j in [-1,1]:
		_b(.54*j,2.087,.078,.26,.073,.028,"d7b27f",j*.31)
		_dot(.54*j,2.086,.115,.03,TOMATO)
	_b(0,.79,.078,1.12,.016,.012,"af7762")
	for i in 4:
		_b(-.45+i*.065,.839,.086,.036,.016,.01,COPPER)
	match id:
		"draw1":
			_b(0,1.035,.083,.12,.24,.023,WOOD)
			for t in 3:
				var h:=1.036+t*.252
				var r:=.53-t*.12
				for i in 9:
					_b(.01*cos(i*2.6),h+i*.049,.102+t*.009,2*r*(1.0-i*.1),.067,.02,FIR if t!=1 else PINE,.034*sin(i))
			for v:Vector2 in [Vector2(0,1.917),Vector2(-.094,1.644),Vector2(.15,1.524),Vector2(-.24,1.391),Vector2(.003,1.292),Vector2(-.37,1.141),Vector2(.30,1.146)]:
				_dot(v.x,v.y,.152,.091,"822535")
				_dot(v.x,v.y,.165,.068,"f05b45",true)
				_dot(v.x-.023,v.y+.016,.187,.02,SHINE,true)
		"draw2":
			for pt:Vector2 in [Vector2(0,1.66),Vector2(-.304,1.12),Vector2(.304,1.12)]:
				var x:=pt.x
				var y:=pt.y
				_ring(x,y+.274,.10,.056,WOOD)
				_dot(x,y+.077,.101,.16,COPPER)
				_dot(x,y-.136,.122,.053,WOOD)
				_b(x,y,.135,.301,.225,.025,GOLD)
				_dot(x,y+.077,.152,.139,GOLD)
				_b(x,y-.08,.163,.437,.078,.027,COPPER)
				_b(x-.067,y+.101,.179,.037,.121,.012,SHINE,-.15,true)
		"draw3":
			for pt:Vector2 in [Vector2(-.233,1.68),Vector2(.233,1.68),Vector2(-.394,1.096),Vector2(0,1.096),Vector2(.394,1.096)]:
				_b(pt.x,pt.y,.103,.31,.27,.038,FIR)
				_b(pt.x,pt.y+.095,.124,.333,.049,.02,PINE)
				_b(pt.x,pt.y,.144,.046,.273,.021,GOLD)
				for s in [-1,1]:
					_b(pt.x+.073*s,pt.y+.191,.165,.147,.104,.028,TOMATO,s*.48)
				_dot(pt.x,pt.y+.177,.197,.055,CRIMSON)
		"draw4":
			for x:float in [-.286,.286]:
				for v:Vector2 in [Vector2(1.153,.245),Vector2(1.453,.204),Vector2(1.738,.16)]:
					_dot(x,v.x,.111,v.y,"639da7")
					_dot(x,v.x,.138,v.y-.022,"f6faff",true)
				_b(x,1.925,.153,.235,.117,.026,INK)
				_b(x,1.865,.166,.394,.041,.025,INK)
				_b(x,1.576,.168,.35,.067,.024,TOMATO)
				_b(x+.14,1.49,.168,.061,.153,.024,TOMATO,.16)
				for d in [-1,1]:
					_dot(x+.061*d,1.776,.174,.025,INK)
				for k in 3:_dot(x,1.139+.137*k,.174,.025,INK)
				_b(x+.038,1.704,.177,.13,.031,.026,"e57523",.12)
		"diagram":
			for j in 3:
				var y:=1.844-j*.372
				if j==1:_b(-.39,y,.119,.19,.19,.027,INK)
				else:_dot(-.39,y,.127,.115,INK,false,[12,4,3][j])
				_stroke(-.16,y,.121,y,.119,.018,COPPER)
				for signum in [-1,1]:_stroke(.051,y+.051*signum,.126,y,.119,.016,COPPER)
				for i in [3,1,2][j]:_b(.28+i*.10,y,.12,.049,.191,.025,INK,.04)
		"hint":
			for x:float in [-.35,0,.35]:
				for s in [-1,1]:
					_b(x+.095*s,1.798,.118,.093,.245,.027,DARK,.27*s)
					_b(x+.068*s,1.614,.16,.075,.056,.012,TOMATO,.27*s,true)
				_dot(x,1.613,.131,.158,INK,false,7)
				_dot(x,1.53,.168,.076,WOOD)
			_b(.0,1.129,.13,.65,.212,.061,CRIMSON,.039)
			_b(.0,1.025,.18,.87,.048,.032,IRON)
		"ovenhint":
			_b(0,1.536,.111,.412,.498,.03,WOOD)
			for s in [-1,1]:
				_stroke(.199*s,1.656,.453*s,1.497,.122,.08,WOOD)
				_stroke(.1*s,1.363,.166*s,1.04,.122,.08,WOOD)
			_dot(0,1.809,.152,.188,OAK)
			_ring(0,1.523,.183,.118,TOMATO)
			_dot(0,1.52,.171,.065,TOMATO,true)
		"gluenote":
			for x:float in [-.16,.16]:
				_b(x,1.607,.13,.18,.566,.038,PINE)
				_b(x+.059,1.263,.14,.275,.132,.033,INK)
			_b(.0,1.145,.157,.91,.142,.03,GOLD)
			for s in [-1,1]:_b(.27*s,1.249,.15,.065,.238,.035,GOLD,-s*.61)
		"coldnote":
			_b(0,1.223,.125,.191,.48,.024,GOLD)
			_b(0,1.502,.13,.028,.141,.023,INK)
			_dot(.0,1.664,.143,.132,TOMATO)
			_dot(.0,1.649,.172,.08,SHINE,true)
			for x:float in [-.389,.389]:
				for j in 3:_b(x,1.457,.123,.318,.035,.036,"508baa",PI*j/3)
		"notice":
			_b(0,1.467,.104,.894,.647,.04,WOOD)
			_b(0,1.469,.125,.834,.583,.031,OAK)
			for i in [-1,1]:_b(0,1.473,.15,.94,.052,.028,PARCH,.57*i)
			_dot(.0,1.44,.181,.114,CRIMSON)
			_ring(.0,1.44,.191,.077,GOLD,.012)

func _desk(w:float=1.01,h:float=.89,metal:bool=false)->void:
	for s in [-1,1]:
		for t in [-1,1]:
			_b(s*(w*.5-.11),h*.49,t*.246,.09,h*.98,.09,IRON if metal else DARK)
			_b(s*(w*.5-.11),.088,t*.246,.109,.104,.109,COPPER)
		_b(s*(w*.5-.11),.257,0,.063,.071,.496,STEEL if metal else WOOD)
	_b(0,h-.111,0,w-.125,.157,.55,PINE if metal else WOOD)
	_b(0,h,0,w,.093,.728,STEEL if metal else OAK)
	_b(0,h+.044,0,w-.026,.018,.669,IRON if metal else WOOD)

func _pull(y:float,z:float)->void:
	_b(.0,y,z+.068,.36,.046,.047,GOLD)
	for j in [-1,1]:_b(.154*j,y,z+.032,.045,.054,.071,COPPER)

func _key(x:float,y:float,z:float,tint:String=SHINE)->void:
	_ring(x-.104,y+.099,z,.09,tint,.02,true)
	_stroke(x-.044,y+.043,x+.166,y-.15,z,.025,tint,true)
	for j in 2:
		var u:=x+.104+.059*j
		var v:=y-.092-.058*j
		_stroke(u,v,u+.048,v+.056,z,.021,tint,true)

func _lock(x:float,y:float,z:float)->void:
	f.hoop(root,Vector3(x,y+.068,z),Vector2(.061,.081),.017,STEEL)
	_b(x,y,z,.198,.148,.073,GOLD)
	_dot(x,y+.019,z+.051,.027,DARK)
	_b(x,y-.015,z+.044,.023,.046,.018,DARK)

func _hardware(id:String)->void:
	match id:
		"fridge","cabinet":
			var cold:=id=="fridge"
			_b(0,.921,0,1.032,1.842,.75,IRON)
			_b(0,1.53,.404,.974,.504,.114,"d1c5a6" if cold else FIR)
			_b(0,.686,.407,.974,1.115,.114,"d1c5a6" if cold else PINE)
			_b(0,1.693,.466,.41,.078,.015,CRIMSON)
			_b(-.34,.92,.542,.059,.396,.08,STEEL)
			for t in [.763,1.075]:_b(-.34,t,.492,.077,.054,.111,INK)
			for i in 4:_b(.18,.274+i*.061,.467,.409,.027,.023,IRON)
			_lock(.205,1.249,.492)
			if not cold:
				_dot(0,.811,.49,.19,GOLD,false,4)
				_b(.0,.861,.502,.032,.127,.024,INK)
				_dot(0,.744,.508,.023,INK)
		"drawer":
			_desk(1.263,1.025)
			for y:float in [.3,.59,.88]:
				_b(0,y,0,1.07,.28,.66,WOOD)
				_b(0,y,.342,.97,.231,.044,OAK)
				_pull(y,.365)
			for i in 3:
				_v(.263*i-.289,1.186,.04,.092,.208,["5b9681","934240",PARCH][i])
				_v(.263*i-.289,1.30,.04,.099,.04,GOLD)
		"stove":
			_b(0,.55,0,1.082,1.1,.76,IRON)
			_b(0,.55,.40,.888,.616,.058,INK)
			_b(0,.575,.443,.719,.365,.032,WINE)
			for j in 8:_b(-.289+j*.082,.575,.468,.027,.346,.018,"ff7c38",0,true)
			_pull(.884,.426)
			for s in [-1,1]:
				_v(s*.247,1.131,0,.19,.054,INK)
				_dot(s*.37,.996,.436,.063,COPPER)
			_v(.351,1.626,-.257,.147,1.06,IRON)
			_v(.351,2.127,-.257,.171,.08,INK)
			_key(0,.836,-.405)
		"box":
			_desk(.968,.774)
			_b(0,1.037,0,.785,.431,.469,WINE)
			_b(0,1.261,0,.816,.105,.491,CRIMSON)
			for d in [-1,1]:_b(.333*d,1.074,0,.049,.491,.499,GOLD)
			for k in 4:
				_b(-.218+.145*k,1.072,.256,.113,.165,.063,GOLD)
				_dot(-.218+.145*k,1.072,.303,.046,INK)
				_b(-.218+.145*k,1.108,.311,.019,.043,.018,SHINE,k*.63,true)
		"dial":
			_b(0,.705,0,1.338,1.41,.654,INK)
			_b(0,1.049,.343,1.268,.592,.061,"753635")
			for d in [-1,1]:
				_b(.623*d,.714,0,.119,1.455,.709,COPPER)
				for k in 5:_dot(.621*d,.166+k*.266,.388,.027,GOLD)
			for j in 4:
				var x:float=-.4275+j*.285
				_dot(x,1.049,.408,.134,GOLD)
				_dot(x,1.049,.431,.098,DARK)
				_b(x,1.049,.45,.033,.158,.031,PARCH,.47*j)
				_dot(x,1.283,.402,.024,SHINE,true)
			for j in 5:_b(0,.232+j*.085,.344,.853,.046,.048,IRON)
		"fuse","switch","lever","keypad","wires","remote":
			_b(0,.707,0,.145,1.413,.135,IRON)
			_b(0,.047,0,.685,.096,.404,DARK)
			_b(0,1.013,0,.83,.889,.35,"345454")
			_b(0,1.013,.177,.766,.804,.038,STEEL)
			_b(0,1.016,.209,.692,.725,.035,INK)
			for s in [-1,1]:
				for d in [-1,1]:_dot(.358*s,1.013+.365*d,.232,.013,IRON)
			if id=="fuse":
				_v(0,1.009,.296,.082,.384,AQUA,-1,true)
				for d in [-1,1]:_v(0,1.009+.197*d,.296,.109,.114,COPPER)
				_lock(.206,1.047,.274)
			elif id=="wires":
				for j in 3:
					var x:float=-.226+j*.226
					var col:String=[GOLD,AQUA,"ff705f"][j]
					if j==1:_b(x,1.241,.257,.123,.123,.036,col,0,true)
					else:_dot(x,1.241,.269,.072,col,true,[12,4,3][j])
					_wire([Vector3(x,.755,.224),Vector3(x,.849,.39),Vector3(x*.69,1.018,.331)],.024,col)
					_ball(x*.69,1.018,.331,.04,STEEL)
			elif id=="keypad":
				_b(0,1.243,.24,.48,.102,.034,AQUA,.0,true)
				for i in 3:
					for j in 3:
						_b((j-1)*.165,.788+i*.142,.263,.123,.106,.071,PARCH)
			elif id=="remote":
				_dot(0,1.071,.268,.185,GOLD)
				_dot(0,1.071,.297,.152,TOMATO,true)
				for j in 5:_b(-.159+j*.079,.779,.244,.051,.036,.044,AQUA)
			else:
				_dot(.0,.958,.266,.159,COPPER)
				for d in [-1,1]:
					_wire([Vector3(.153*d,.961,.27),Vector3(.153*d,1.199,.528)],.033,STEEL)
				_b(0,1.207,.523,.465,.076,.088,TOMATO)
				_dot(0,.758,.26,.033,SHINE,true)

func _relics(id:String)->void:
	match id:
		"book","ledger":
			_desk(1.302)
			_b(0,.972,0,.783,.057,.496,WINE if id=="book" else PINE)
			for s in [-1,1]:
				_b(.189*s,1.02,0,.352,.071,.449,PARCH,.046*s)
				for i in 6:
					_b(.179*s,1.067,.124-i*.059,.238-.018*(i%3),.009,.013,WOOD,.046*s)
			_b(0,1.052,.086,.038,.023,.469,TOMATO)
			_v(-.476,1.056,-.159,.064,.218,BONE)
			f.egg(root,Vector3(-.476,1.226,-.159),Vector3(.04,.082,.04),SHINE,7,5,true)
		"note":
			_desk(.85)
			_b(0,.965,0,.433,.043,.278,PARCH)
			for s in [-1,1]:
				_wire([Vector3(s*.21,.997,-.138),Vector3(0,.997,.012)],.01,WOOD)
			_v(0,1.006,0,.054,.018,CRIMSON)
		"part1":
			_desk(1.18)
			_v(0,1.008,0,.21,.094,DARK)
			for j in 3:
				_b(-.169+j*.166,1.17+.052*j,0,.162,.341+.093*j,.17,["748896","bdc7c5","82949c"][j],.101)
				_b(-.169+j*.166,1.18,.088,.079,.077,.012,SHINE,PI*.25,true)
		"tiny":
			_desk(1.26,.901)
			_b(0,.771,.297,.21,.127,.012,"cbb492",-.11)
			_key(.0,.681,.319)
		"part2":
			_desk(1.14)
			for j in 2:
				var y:float=.351+j*.34
				_b(0,y,0,.967,.338,.54,DARK)
				_b(0,y,.298,.881,.285,.076,OAK)
				_pull(y,.345)
			_lock(.0,.696,.4)
			_dot(0,1.136,.06,.211,GOLD)
			_dot(0,1.136,.083,.167,COPPER)
			_ring(0,1.136,.086,.141,SHINE,.014,true)
			for j in 4:_b(0,1.136,.097,.228,.014,.022,GOLD,j*PI*.25)
		"part3","part5":
			for j in 4:_b(0,.109+.556*j,0,1.14,.079,.442,OAK)
			for s in [-1,1]:_b(.545*s,.917,0,.082,1.82,.431,WOOD)
			_b(0,.927,-.197,1.078,1.707,.053,DARK)
			for j in 11:
				var x:float=-.432+.086*j
				var h:float=.26+(j%3)*.077
				var y:=.151+h*.5
				_b(x,y,0,.074,h,.276,[WINE,PINE,IRON,OAK][j%4])
				_b(x,y+.048,.139,.068,.032,.014,GOLD)
			if id=="part3":
				_b(0,.817,.08,.74,.209,.322,COPPER)
				_b(0,.997,-.056,.745,.283,.071,WOOD)
				_dot(.0,1.004,.145,.13,STEEL)
				_dot(.0,1.004,.154,.052,INK)
				for j in 9:
					var a:=j*TAU/9
					_b(.139*sin(a),1.004+.139*cos(a),.119,.044,.072,.082,SHINE,-a,true)
			else:
				for j in 3:
					_b(0,1.344,.028,.58,.108,.245,GOLD,j*PI/3)
				_dot(0,1.344,.171,.093,AQUA,true)
		"part4":
			for i in [-2,-1,1,2]:
				_b(i*.213,.046,.0,.199,.087,.91,WOOD if absi(i)==1 else DARK)
			f.box(root,Vector3(-.036,.137,-.101),Vector3(.205,.065,.884),OAK,Vector3(-.263,.196,.037))
			_v(.081,.207,.196,.099,.335,AQUA,0,true)
			_v(.081,.048,.196,.113,.042,GOLD)

func _candy(id:String)->void:
	match id:
		"frame","handle","band","pliers":
			_desk(.93,.867,true)
			_b(0,.938,0,.629,.033,.394,PINE)
			match id:
				"frame":
					for s in [-1,1]:
						_stroke(0,1.14,.173*s,1.341,0,.049,OAK)
						_v(.173*s,1.393,.0,.051,.164,OAK)
						_v(.173*s,1.412,.0,.06,.053,CRIMSON)
					_v(.0,1.054,.0,.061,.195,WOOD)
					_v(.0,1.147,.0,.069,.049,GOLD)
				"handle":
					_b(0,1.145,0,.151,.396,.109,WOOD,.113)
					for j in 4:_b(.018-j*.006,1.05+j*.06,0,.156,.036,.117,DARK,.113)
					_ring(.116,1.242,.0,.088,GOLD,.021)
					_b(.082,1.347,0,.295,.083,.14,GOLD)
				"band":
					for j in 3:
						f.hoop(root,Vector3(0,1.118,.042*j),Vector2(.227,.139),.021,["dc8052","fad482","c46148"][j])
					_b(0,1.258,.055,.125,.069,.158,PARCH)
				"pliers":
					for s in [-1,1]:
						_stroke(.099*s,.978,.015*s,1.237,.015*s,.035,TOMATO)
						_stroke(.015*s,1.216,-.061*s,1.433,.015*s,.022,STEEL)
					_dot(0,1.247,.063,.055,GOLD)
		"bench":
			_desk(1.79,.914,true)
			_b(0,1.216,-.295,1.596,.51,.078,DARK)
			for i in 6:
				var x:float=-.585+i*.223
				_b(x,1.263,-.226,.051,.245,.063,STEEL)
				_b(x,1.156,-.226,.076,.133,.079,[TOMATO,FIR,GOLD][i%3])
			_b(.465,1.056,.179,.318,.173,.258,IRON)
			_b(.469,1.172,.178,.353,.063,.274,STEEL)
			_b(-.235,.981,.054,.673,.021,.34,"4798ac")
			for s in [-1,1]:_wire([Vector3(-.256,.999,.093),Vector3(-.156,.999,-.023*s)],.016,PARCH)
		"candy":
			_v(.0,.169,0,.408,.326,CRIMSON,.331)
			_v(.0,.519,0,.316,.407,TOMATO)
			_v(.0,.742,0,.352,.065,GOLD)
			_dot(0,.478,.352,.141,INK)
			_b(0,.37,.369,.33,.062,.155,STEEL)
			for i in 5:
				for j in 8:
					var a:=j*TAU/8+i*.3
					var size:=.341-absf(i-2)*.057
					_ball(size*sin(a),.853+i*.15,size*cos(a),.121,[PARCH,TOMATO,AQUA,SHINE,"d999ca"][(j+i*3)%5])
			_v(0,1.576,0,.333,.151,CRIMSON,.202)
			_ball(0,1.716,0,.091,GOLD)
		"oven":
			_b(0,.663,0,1.599,1.312,.983,IRON)
			for i in 5:
				var y:=1.285+i*.13
				_b(0,y,0,1.632-i*.231,.137,.917-i*.138,CRIMSON if i%2==0 else TOMATO)
			_b(0,.758,.524,1.294,.757,.126,INK)
			_b(0,.725,.596,1.115,.594,.053,"ff6626",.0,true)
			for j in 9:
				var x:float=(j-4)*.12
				_v(x,.58,.644,.086,.296+.09*(j%3),SHINE,0,true)
				_b(x,.729,.727,.036,.591,.043,INK)
			_b(0,.421,.691,1.311,.079,.451,IRON)
			for j in 3:_dot(-.366+j*.366,1.225,.591,.064,GOLD)
			_dot(0,1.505,.493,.121,PARCH)
			_stroke(.0,1.505,.045,1.561,.511,.011,TOMATO)
		"vial":
			_v(0,.437,0,.212,.869,IRON,.126)
			_v(0,.88,0,.212,.076,GOLD)
			f.egg(root,Vector3(0,1.162,0),Vector3(.146,.226,.146),"89eedc",10,6,true)
			_v(0,1.343,0,.075,.186,AQUA,-1,true)
			_v(0,1.419,0,.089,.058,GOLD)
			_v(0,1.471,0,.063,.072,CRIMSON)
			_v(0,1.129,0,.159,.059,GOLD)

func _glue(id:String)->void:
	match id:
		"pot","cabkey":
			_desk(.968,.824,true)
			if id=="pot":
				_v(0,1.044,0,.129,.318,"b7aa8e",.179)
				_v(0,1.206,0,.188,.049,GOLD)
				_v(0,1.237,0,.159,.018,INK)
				_wire([Vector3(-.156,1.175,0),Vector3(-.142,1.394,0),Vector3(.14,1.394,0),Vector3(.156,1.175,0)],.019,STEEL)
				_b(0,1.06,.168,.137,.096,.018,CRIMSON)
			else:
				_key(0,1.061,0)
		"cabinet":_hardware(id)
		"vat":
			_v(0,.598,0,.435,1.192,FIR,.511)
			for y:float in [.12,.82,1.163]:_v(0,y,0,.511,.063,STEEL)
			_v(0,1.203,.0,.449,.018,GOLD,-1,true)
			for j in 6:_ball(.29*cos(float(j)),1.207,.25*sin(float(j)),.05,SHINE)
			_wire([Vector3(.0,.756,.422),Vector3(.0,.756,.656),Vector3(0,.6,.656)],.063,COPPER)
			_ring(0,.935,.6,.137,TOMATO,.024)
			_b(0,.929,.582,.041,.303,.063,TOMATO)
			_wire([Vector3(-.357,.8,-.25),Vector3(-.357,1.624,-.25),Vector3(.035,1.624,-.25),Vector3(.035,1.373,-.25)],.067,STEEL)
			_v(.035,1.311,-.25,.028,.22,SHINE,-1,true)

func _parcel(x:float,y:float,z:float,size:float,c:String,rib:String,tagged:bool)->void:
	var m:=size
	_b(x,y+.5*m,z,m,.987*m,m,c)
	_b(x,y+.902*m,z,1.055*m,.203*m,1.055*m,c)
	for j in 2:
		_b(x,y+.51*m,z,(.148 if j==0 else 1.059)*m,1.034*m,(1.059 if j==0 else .148)*m,rib)
	for s in [-1,1]:
		_b(x+.164*s*m,y+1.132*m,z,.361*m,.174*m,.21*m,rib,s*.407)
	_ball(x,y+1.094*m,z,.124*m,rib)
	if tagged:
		_b(x+.229*m,y+.62*m,z+.544*m,.254*m,.309*m,.036*m,PARCH,-.211)
		_dot(x+.245*m,y+.694*m,z+.57*m,.021*m,DARK)
		_b(x+.224*m,y+.59*m,z+.57*m,.152*m,.027*m,.018*m,WOOD,-.211)

func _wrap(id:String)->void:
	match id:
		"ribbon":
			_desk(.89)
			_key(0,1.123,.039)
			for s in [-1,1]:_b(-.109+.073*s,1.349,.048,.176,.084,.083,TOMATO,.41*s)
			_ball(-.109,1.349,.065,.046,GOLD)
		"music":
			_desk(1.194,.727)
			_b(0,.891,0,.879,.24,.594,DARK)
			_b(0,.898,.313,.746,.173,.046,OAK)
			_dot(.251,.887,.363,.057,GOLD)
			_b(-.124,.895,.356,.357,.052,.044,AQUA,0,true)
			_v(0,1.041,0,.286,.059,INK)
			_v(0,1.079,0,.087,.023,TOMATO)
			_wire([Vector3(.341,1.024,.129),Vector3(.34,1.133,.159),Vector3(.097,1.108,.139)],.019,STEEL)
			_wire([Vector3(-.267,.973,-.178),Vector3(-.267,1.404,-.178),Vector3(-.181,1.437,-.096)],.053,COPPER)
			var a:=Vector3(-.181,1.437,-.096)
			var b:=Vector3(.091,1.58,.166)
			f.rod(root,a,b,.058,.293,GOLD,12)
			var along:=(b-a).normalized()
			f.rod(root,b,b+along*.012,.264,.268,COPPER,12)
			f.rod(root,b+along*.013,b+along*.02,.112,.093,DARK,12)
		_:
			_parcel(0,.018,0,.675,WINE, "cc8952",false)
			_parcel(.0,.727,.0,.839,FIR if id!="wrong2" else TOMATO,GOLD if id!="wrong2" else "d0e5e4",id=="wrong")
			if id!="wrong2":
				for s in [-1,1]:_b(.213*s,1.021,.455,.108,.108,.023,SHINE,PI*.25)
			else:
				for s in [-1,1]:_dot(.213*s,1.021,.455,.066,PARCH)

func _hide(id:String,index:int)->void:
	var pt:=Vector2(root.get_parent().position.x,root.get_parent().position.z)
	if pt.length()>0:
		root.rotation.y=atan2(-pt.x,-pt.y)
	var kind:=int(id.trim_prefix("hide"))%3
	match kind:
		0:
			_b(0,.833,0,1.129,1.671,.677,PINE if index else DARK)
			_b(0,1.677,0,1.216,.122,.77,COPPER)
			var carcass:=root
			for s in [-1,1]:
				root=f.joint(carcass,Vector3(.53*s,0,.347),"Leaf"+str(s))
				_b(-.261*s,.848,0,.511,1.496,.054,"437067" if index else "815649")
				_b(-.438*s,.873,.064,.038,.278,.075,GOLD)
				for j in 4:
					_b(-.25*s,1.182+j*.076,.033,.305,.037,.025,INK)
					_b(-.25*s,1.161+j*.076,.046,.322,.012,.036,STEEL)
			root=carcass
		1:
			_desk(1.48,1.034)
			_parcel(.308,1.108,-.037,.387,PINE,SHINE,true)
			_b(-.298,1.107,0,.509,.067,.428,PARCH)
		2:
			for j in [-1,1]:_parcel(.32*j,0,0,.622,WOOD if j==1 else COPPER,PARCH,j==1)
			_parcel(.042,.697,-.031,.755,DARK,WOOD,true)
