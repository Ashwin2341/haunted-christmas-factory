extends RefCounted

## Flat-coloured facets. Coalesce all static parts of each bone into a single
## vertex-coloured mesh so the number of rivets never affects the draw count.
var _pending: Dictionary = {}
var _materials: Dictionary = {}
var _active: SurfaceTool
var _pigment: Color
var _center: Vector3

func joint(parent: Node3D, origin: Vector3, label: String = "Joint") -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	n.name = label
	n.position = origin
	return n

func _batch(parent: Node3D, center: Vector3, color: String, light: bool) -> void:
	if not _pending.has(parent):
		_pending[parent] = {}
	var groups: Dictionary = _pending[parent]
	if not groups.has(light):
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		groups[light] = surface
	_active = groups[light] as SurfaceTool
	_pigment = Color.from_string(color, Color.WHITE)
	_center = center

func _face(a: Vector3, b: Vector3, c: Vector3) -> void:
	var normal := (b - a).cross(c - a)
	if normal.length_squared() < 0.00000000000001:
		return
	var flip := normal.dot(a - _center) > 0.0
	_active.set_normal(normal.normalized() if flip else -normal.normalized())
	_active.set_color(_pigment)
	_active.add_vertex(a)
	_active.add_vertex(c if flip else b)
	_active.add_vertex(b if flip else c)

func _panel(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_face(a, b, c)
	_face(c, d, a)

func box(parent: Node3D, center: Vector3, size: Vector3, color: String, angles: Vector3 = Vector3.ZERO, light: bool = false) -> void:
	_batch(parent, center, color, light)
	var ax := Basis.from_euler(angles).scaled_local(size * 0.5)
	var x := ax.x
	var y := ax.y
	var z := ax.z
	var a := center-x-y-z
	var b := center+x-y-z
	var c := center+x-y+z
	var d := center-x-y+z
	var e := center-x+y-z
	var f := center+x+y-z
	var g := center+x+y+z
	var h := center-x+y+z
	_panel(a,b,c,d)
	_panel(e,f,g,h)
	_panel(a,b,f,e)
	_panel(b,c,g,f)
	_panel(c,d,h,g)
	_panel(d,a,e,h)

func rod(parent: Node3D, start: Vector3, end: Vector3, r0: float, r1: float, color: String, sides: int = 7, light: bool = false) -> void:
	_batch(parent, (start+end)*0.5, color, light)
	var y := (end-start).normalized()
	var x := y.cross(Vector3.FORWARD if absf(y.z)<0.92 else Vector3.UP).normalized()
	var z := y.cross(x)
	var previous := x
	for i in range(1,sides+1):
		var radians := TAU*i/sides
		var next := x*cos(radians) + z*sin(radians)
		var a := start+previous*r0
		var b := start+next*r0
		var c := end+next*r1
		var d := end+previous*r1
		_panel(a,b,c,d)
		_face(a,b,start)
		_face(c,d,end)
		previous = next

func egg(parent: Node3D, center: Vector3, radii: Vector3, color: String, sides: int = 9, rows: int = 6, light: bool = false, angles: Vector3 = Vector3.ZERO) -> void:
	_batch(parent, center, color, light)
	var ax := Basis.from_euler(angles).scaled_local(radii)
	var previous := PackedVector3Array()
	for i in range(rows+1):
		var pitch := PI*i/rows - PI*0.5
		var strip := PackedVector3Array()
		for j in range(sides):
			var yaw := TAU*j/sides
			var offset := Vector3(cos(pitch)*sin(yaw), sin(pitch), cos(pitch)*cos(yaw))
			strip.append(center + ax*offset)
		if i > 0:
			for j in range(sides):
				var n := (j+1)%sides
				_panel(previous[j],strip[j],strip[n],previous[n])
		previous = strip

func chain(parent: Node3D, points: Array, width: float, color: String, light: bool = false) -> void:
	for j in range(points.size()-1):
		rod(parent,points[j],points[j+1],width,width,color,5,light)

func hoop(parent: Node3D, center: Vector3, radii: Vector2, width: float, color: String, light: bool = false, sides: int = 12) -> void:
	var path: Array[Vector3] = []
	for i in range(sides+1):
		var a := TAU*i/sides
		path.append(center+Vector3(sin(a)*radii.x,cos(a)*radii.y,0.0))
	chain(parent,path,width,color,light)

func finish() -> void:
	for parent: Node3D in _pending:
		var groups: Dictionary = _pending[parent]
		for light: bool in groups:
			if not _materials.has(light):
				var mat := StandardMaterial3D.new()
				mat.vertex_color_use_as_albedo = true
				mat.vertex_color_is_srgb = true
				mat.roughness = 0.8
				if light:
					mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				_materials[light] = mat
			var mesh_node := MeshInstance3D.new()
			var st := groups[light] as SurfaceTool
			st.index()
			mesh_node.mesh = st.commit()
			mesh_node.material_override = _materials[light]
			if light:
				mesh_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			parent.add_child(mesh_node)
	_pending.clear()
	_active = null
