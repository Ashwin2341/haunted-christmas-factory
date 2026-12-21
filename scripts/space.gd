extends RefCounted

var tune: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/tuning.json"))
var plan: Dictionary
var index: int
var items: Dictionary
var labels: Dictionary
var hides: Array[Vector2]
var route: Array[Vector2]
var blocks: Array[Rect2]
var walls: Array[Rect2]
var doors: Dictionary
var obstacles: Array[Rect2]
var cells: Dictionary
var candles: Array[Vector2]
var speaker := Vector2(10,-8)
var oven := Vector2(9,7)
var start: Vector2

func setup(i: int, flags: Dictionary) -> void:
	index = i
	plan = JSON.parse_string(FileAccess.get_file_as_string("res://data/plans.json"))[i]
	start = vec(plan.start)
	for row: Array in plan.items:
		var pt := Vector2(row[1],row[2])
		items[row[0]] = pt
		labels[row[0]] = row[3]
		if row[0].begins_with("hide"):
			hides.append(pt)
	for v: Array in plan.patrol:
		route.append(vec(v))
	for area: Array in plan.areas:
		for x in range(int(area[0]),int(area[2])):
			for z in range(int(area[1]),int(area[3])):
				cells[Vector2i(x,z)] = true
	var edges := {}
	for cell: Vector2i in cells:
		for dir: Vector2i in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			if cells.has(cell+dir):
				continue
			var vertical := dir.x!=0
			var off := cell.x+maxi(0,dir.x) if vertical else cell.y+maxi(0,dir.y)
			var key := Vector2i(1 if vertical else 0,off)
			if not edges.has(key):
				edges[key]=[]
			edges[key].append(cell.y if vertical else cell.x)
	for key: Vector2i in edges:
		var ar: Array = edges[key]
		ar.sort()
		var first: int = ar[0]
		var prev := first
		ar.append(999)
		for k: int in ar:
			if k>prev+1:
				var length := prev-first+1
				var edge := Rect2(key.y-0.07,first,0.14,length) if key.x else Rect2(first,key.y-0.07,length,0.14)
				walls.append(edge)
				first=k
			prev=k
	for b: Array in plan.blocks:
		var sz := Vector2(b[2],b[3])
		var r := Rect2(vec(b)-sz*0.5,sz)
		if r.size.y<0.2:
			walls.append(r)
		else:
			blocks.append(r)
	update(flags)

func vec(a: Array) -> Vector2:
	return Vector2(a[0],a[1])

func update(flags: Dictionary) -> void:
	grid=null
	doors.clear()
	candles.clear()
	if index==0:
		if not flags.has("kitchen"):
			doors.kitchen=Rect2(-.12,5,.24,3)
			doors.kitchen2=Rect2(5,-.12,3,.24)
			doors.kitchen3=Rect2(5,12.88,3,.24)
		if not flags.has("door"):
			doors.door=Rect2(13.38,-8,.24,3)
		if not flags.has("return"):
			doors["return"]=Rect2(18,-2.12,3,.24)
	if index==4:
		for k in 7:
			if k in [0,3,6] or flags.has("wick"+str(k)):
				candles.append(items["wick"+str(k)])
	obstacles=walls.duplicate()
	obstacles.append_array(blocks)
	for r: Rect2 in doors.values():
		obstacles.append(r)

func territory(a: Vector2) -> bool:
	return a.x<=13.2 and a.distance_to(Vector2(13,-7))<=float(tune.territory)

func safe(a: Vector2) -> bool:
	for c in candles:
		if c.distance_to(a)<=float(tune.candle):
			return true
	return false

func clear(a: Vector2,b: Vector2,margin:float=0.0,ignore:Rect2=Rect2()) -> bool:
	for r in obstacles:
		if r!=ignore and AABB(Vector3(r.position.x-margin,-1,r.position.y-margin),Vector3(r.size.x+margin*2,2,r.size.y+margin*2)).intersects_segment(Vector3(a.x,0,a.y),Vector3(b.x,0,b.y))!=null:
			return false
	return true

func walkable(p: Vector2,margin:float=.31) -> bool:
	if not cells.has(Vector2i(p.floor())):
		return false
	for r in obstacles:
		if r.grow(margin).has_point(p):
			return false
	return true

func slide(p: Vector2,change: Vector2) -> Vector2:
	var next := p
	var count := maxi(1,ceili(change.length()/.18))
	for i in count:
		var v := change/count
		if walkable(next+Vector2(v.x,0),tune.radius):
			next.x+=v.x
		if walkable(next+Vector2(0,v.y),tune.radius):
			next.y+=v.y
	return next

func nearby(p:Vector2,d:Vector2,active:Array) -> String:
	var best := -10.0
	var found := ""
	for id:String in active:
		var to: Vector2 = items[id]-p
		var length := to.length()
		if length>float(tune.reach):
			continue
		var alignment := d.dot(to.normalized())
		if length>.82 and alignment<float(tune.pick_angle):
			continue
		if not clear(p,items[id],0,doors.get(id,Rect2())):
			continue
		var score := alignment*1.4 - length if length>.55 else 2.0-length
		if score>best:
			best=score
			found=id
	return found

func landing(p:Vector2,d:Vector2,length:float) -> Vector2:
	var last:=p
	for n in range(1,int(length*10)+1):
		var pt:=p+d*(n*.1)
		if not walkable(pt,.36):
			break
		last=pt
	return last

var grid:AStarGrid2D
func bake() -> void:
	grid=AStarGrid2D.new()
	grid.region=Rect2i(-40,-40,87,80)
	grid.cell_size=Vector2(.5,.5)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for x in range(-40,47):
		for z in range(-40,40):
			var pt:=Vector2(x,z)*.5
			if not walkable(pt,.34) or safe(pt):
				grid.set_point_solid(Vector2i(x,z))

func nearest(pt:Vector2) -> Vector2i:
	var origin:=Vector2i((pt*2).round())
	for r in 16:
		for x in range(-r,r+1):
			for y in range(-r,r+1):
				var q:=origin+Vector2i(x,y)
				if grid.is_in_boundsv(q) and not grid.is_point_solid(q):
					return q
	return Vector2i.ZERO

func navigate(a:Vector2,b:Vector2,distance:float) -> Vector2:
	if grid==null:
		bake()
	var direct:=clear(a,b,.34) and walkable(b,.34)
	for c in candles:
		if Geometry2D.get_closest_point_to_segment(c,a,b).distance_to(c)<=float(tune.candle):
			direct=false
	if direct:
		return a.move_toward(b,distance)
	var path:=grid.get_point_path(nearest(a),nearest(b),true)
	var to:=a
	for k in range(mini(5,path.size()-1),-1,-1):
		var pt:=path[k]
		if not clear(a,pt,.3):
			continue
		var valid:=true
		for c in candles:
			if Geometry2D.get_closest_point_to_segment(c,a,pt).distance_to(c)<=float(tune.candle) and not safe(a):
				valid=false
		if valid:
			to=pt
			break
	return a.move_toward(to,distance)
