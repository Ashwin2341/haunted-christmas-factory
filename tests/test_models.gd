extends SceneTree

const Enemy := preload("res://scripts/EnemyModel.gd")
const STATES := ["patrol","idle","investigate","listen","chase","search","return","attack","bait","eat","lure","core","inspect","music","throw","orbit","barrage","dive_warn","dive","pull_up","tracking","crash","normal","strong","recover","trapped","dead"]
func _initialize() -> void:
	call_deferred("exercise")
func exercise() -> void:
	for i in 6:
		var m := Enemy.new()
		root.add_child(m)
		m.setup(i)
		var bounds := AABB()
		var face_count: int = 0
		for piece: MeshInstance3D in m.find_children("*","MeshInstance3D",true,false):
			if piece.is_visible_in_tree():
				var aabb := piece.global_transform * piece.get_aabb()
				bounds = bounds.merge(aabb)
				assert(piece.mesh.get_surface_count() == 1)
				face_count += piece.mesh.surface_get_array_index_len(0)/3
		print("model ",i," bounds ",bounds," faces ",face_count)
		assert(bounds.size.y > 1.6 and bounds.size.y < 3.0)
		assert(bounds.position.y > -0.25)
		assert(face_count>100)
		if i==2:
			m.set_key_visible(false)
			assert(not m._key.visible)
		for state: String in STATES:
			for j in 30:
				m.animate(1.0/30.0,state,j/29.0,3 if j<12 else 0)
				if i==1:
					assert(m._core.visible==(state=="core"))
				if i==0 and j==29:
					assert(m._heads[0].position.y<0.85 if state=="eat" else true)
				if i==5:
					if state=="crash" and j==29:
						assert(m._halves[0].position.x< -0.8)
						m.set_grounded(true)
					if state=="strong":
						assert(not m._sleigh.visible)
		m.free()
	print("PASS models")
	quit()
