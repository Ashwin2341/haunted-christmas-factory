extends RefCounted

const Space:=preload("res://scripts/space.gd")
var list:Array[Dictionary]=[]

func clear()->void:
	for shot in list:
		if is_instance_valid(shot.node):shot.node.queue_free()
	list.clear()

func add(node:MeshInstance3D,at:Vector3,velocity:Vector3,kind:String,finish:Vector3=Vector3.INF)->void:
	list.append({"node":node,"at":at,"velocity":velocity,"kind":kind,"goal":finish,"age":0.0})

func tick(dt:float,w:Space,hero:Vector3,target:Vector3)->Array[String]:
	var result:Array[String]=[]
	for n in range(list.size()-1,-1,-1):
		var s:=list[n]
		var a:Vector3=s.at
		var b:Vector3=a+Vector3(s.velocity)*dt
		var kind:String=s.kind
		var high:=w.index==5 and minf(a.y,b.y)>2.15
		var remove:bool=(not high and not w.clear(Vector2(a.x,a.z),Vector2(b.x,b.z))) or b.y<0 or s.age>6.0
		if not remove:
			if kind in ["candy","cannon"]:
				var delta:=Geometry3D.get_closest_point_to_segment(target,a,b)-target
				if kind=="candy":
					if delta.length()<=float(w.tune.core):
						result.append("core")
						remove=true
					elif absf(delta.y)<1.12 and Vector2(delta.x,delta.z).length()<.61:
						# A frame can stop inside the outer body just short of the core.
						# Wait for actual intersection if this ray is still approaching it.
						var along:Vector3=(b-a).normalized()
						var remaining:float=(target-b).dot(along)
						if remaining<=0 or target.distance_to(b+along*remaining)>float(w.tune.core):
							result.append("body")
							remove=true
				elif (delta/Vector3(.92,1.42,.92)).length()<=1:
					result.append("cannon")
					remove=true
			else:
				var closest:=Geometry3D.get_closest_point_to_segment(hero,a,b)
				var direct:bool=closest.distance_to(hero)<float(w.tune.normal_splash)
				var landed:bool=Vector3(s.goal).distance_to(a)<=Vector3(s.velocity).length()*dt
				if direct or landed:
					remove=true
					if direct or (kind=="strong" and hero.distance_to(s.goal)<=float(w.tune.splash) and w.clear(Vector2(hero.x,hero.z),Vector2(s.goal.x,s.goal.z))):
						result.append(kind)
		if remove:
			s.node.queue_free()
			list.remove_at(n)
		else:
			s.at=b
			s.age+=dt
			s.node.position=b
	return result
