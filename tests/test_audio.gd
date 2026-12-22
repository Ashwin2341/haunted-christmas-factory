extends SceneTree

func _init() -> void:
	call_deferred("_test_audio")

func _test_audio() -> void:
	var s := preload("res://scripts/sound.gd").new()
	var buses := AudioServer.bus_count
	root.add_child(s)
	s.setup()
	s.setup()
	assert(AudioServer.bus_count == buses + s.CHANNEL_COUNT)
	for floor_id in range(-1,6):
		s.ambience(floor_id,false,false)
		s._process(1.0)
		assert(s._last_score == s.SCORES[floor_id+1])
		assert(s._last_room == s.ROOMS[floor_id+1])
	s.ambience(3,true,false)
	assert(is_equal_approx(s._stream("carol").get_length(), 30.0))
	assert(s._stream("carol").loop_end == 661500)
	s.ambience(4,false,true)
	assert(s._last_room == "embers")
	s.ambience(5,false,true)
	assert(s._last_score == "peace" and s._last_room == "hush")
	for cue: String in s.GAIN:
		s.play(cue,-0.7)
		assert(s._stream(cue).get_length() > 0)
	assert(s._cache.size() == 53)
	s.volumes({"voice":0.0,"effects":0.0,"music":0.0})
	for player: AudioStreamPlayer in s._pool + s._tracks:
		assert(player.volume_db == -100.0)
	s.volumes({"voice":1.0,"effects":0.3,"music":0.5})
	s.play("warm",0.65)
	var last := (s._slot + s.CHANNEL_COUNT - 1) % s.CHANNEL_COUNT
	assert(is_equal_approx(s._panners[last].pan,0.65))
	assert(is_equal_approx(db_to_linear(s._pool[last].volume_db),s.GAIN.warm))
	s.free()
	assert(AudioServer.bus_count == buses)
	print("PASS 53 original audio streams, room transitions, panning, controls and 30 s carol")
	quit()

