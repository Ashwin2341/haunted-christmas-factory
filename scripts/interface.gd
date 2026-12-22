extends CanvasLayer

## The UI draws to one virtual page. All input is mapped through the same transform.
signal command(action: String, value: String)
const Controls := preload("res://scripts/controls.gd")
const PAGE := Vector2(1600, 900)
const PAPER := Color("#fff3d6")
const DIM := Color("#c3d5c7")
const GOLD := Color("#f2ce87")
const DARK := Color("#091b18")
const SHADE := Color(0.012, 0.036, 0.035, 0.87)
const PANEL := Color(0.043, 0.125, 0.116, 0.98)
const TRANSLUCENT := Color(0.024, 0.072, 0.069, 0.83)
const RUBY := Color("#92333c")
const SCARLET := Color("#ff9c8b")
const ICE := Color("#9cdcea")
const PALE := Color(0.82,0.90,0.81,0.24)
const SETTINGS: Array[String] = ["sensitivity","pad_sensitivity","fov","brightness","music","effects","voice","captions","flash","shake"]
const SLIDER_LABELS: Array[String] = ["Mouse sensitivity","Stick sensitivity","Field of view","Brightness","Music","Effects","Voice","Directional captions","Flashing lights","Camera shake"]
const CREDITS := "THE HAUNTED CHRISTMAS FACTORY\n\nStory and game design     Shan\nProgramming and production     Shan with Codex\n\nOriginal low-poly models, environments and sound\nMade with Godot Engine  •  godotengine.org/license\n\nTo those who kept a candle burning."
var controls := Controls.new()
var settings: Dictionary = {}
var mode: String = "menu"
var _surface: Control
var _serif := SystemFont.new()
var _sans := SystemFont.new()
var _bold := SystemFont.new()
var _mono := SystemFont.new()
var _gradient := GradientTexture2D.new()
var _zoom: float = 1.0
var _offset := Vector2.ZERO
var _active: int = 0
var _open_time: float = 0.0
var _return_mode: String = "menu"
var _has_save: bool = false
var _pad: bool = false
var _map_pad: bool = false
var _binding: int = -1
var _info: Dictionary = {}
var _state: Dictionary = {}
var _rows: Array[Rect2] = []
var _buttons: Array[String] = []
var _mouse_index: int = -1
var _notice: String = ""
var _notice_time: float = 0.0
var _caption: String = ""
var _caption_time: float = 0.0
var _angles := Vector2i.ZERO
var _analog_wait: float = 0.0
var _digits: Array[int] = []
var _min_value: int = 0
var _max_value: int = 9
var _page: int = 0
var _pages: int = 1
var _cancel_rect := Rect2()
var _reading: PackedStringArray = []
var _reader_font: Font
var _reader_size: int = 24
var _lines: int = 13
var _error: String = ""
var _dragging: bool = false
var _setup_done: bool = false

func setup(file_path: String = Controls.FILE) -> void:
	if _setup_done:
		return
	_setup_done = true
	controls.setup(file_path)
	settings = controls.settings
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	_serif.font_names = PackedStringArray(["Georgia", "Cambria", "Times New Roman", "DejaVu Serif", "serif"])
	_sans.font_names = PackedStringArray(["Avenir Next", "Segoe UI", "Arial", "DejaVu Sans"])
	_bold.font_names = _sans.font_names
	_bold.font_weight = 700
	_mono.font_names = PackedStringArray(["Menlo", "Consolas", "Courier New", "DejaVu Sans Mono"])
	_gradient.width = 512
	_gradient.height = 8
	_gradient.fill_to = Vector2.RIGHT
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.38, 0.83, 1.0])
	grad.colors = PackedColorArray([Color(0.01,0.045,0.043,0.97), Color(0.018,0.064,0.061,0.86), Color(0.01,0.032,0.04,0.10), Color(0.01,0.032,0.04,0.20)])
	_gradient.gradient = grad
	_surface = Control.new()
	_surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_surface)
	_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_surface.draw.connect(_paint)
	_pad = not Input.get_connected_joypads().is_empty()
	show_panel("menu")

func show_panel(next: String, info: Dictionary = {}) -> void:
	if next in ["settings","credits"] and mode in ["menu","pause"]:
		_return_mode = mode
	if next == "credits" and mode == "end":
		_return_mode = "menu"
	if next in ["menu","over","end","retry"]:
		_caption_time = 0
		_notice_time = 0
	if next in ["over","end"]:
		_has_save = false
	if next == "menu":
		_has_save = info.get("has_save", _has_save)
	mode = next
	_info = info
	_active = 0
	_mouse_index = -1
	_open_time = 0
	_angles = Vector2i.ZERO
	_error = ""
	_binding = -1
	_dragging = false
	_page = 0
	_pages = 1
	_rows.clear()
	_buttons.clear()
	_cancel_rect = Rect2()
	if mode == "play":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	match mode:
		"menu":
			_buttons = ["New game", "Settings", "Credits", "Quit"]
			if _has_save:
				_buttons.push_front("Continue")
		"replace":
			_buttons = ["Keep my save", "Start over"]
		"pause":
			_buttons = ["Resume", "Settings", "Main menu"]
		"retry":
			_buttons = ["Return to the entrance", "Main menu"]
		"over":
			_buttons = ["Start again", "Main menu"]
		"end":
			_buttons = ["Credits"]
		"credits":
			_buttons = ["Back"]
		"inventory", "note":
			_pages_for_text(str(info.get("text", "")))
			if _pages > 1:
				_buttons = ["Next page", "Previous page", "Close"]
			else:
				_buttons = ["Close"]
		"code", "symbols", "wiring":
			if mode == "wiring":
				_digits = [1, 1, 1]
			else:
				_digits = [0, 0, 0, 0]
			_min_value = 1 if mode == "wiring" else 0
			_max_value = 9 if mode == "code" else 3
			for i: int in _digits.size():
				_buttons.append("Dial %d" % i)
			_buttons.append("Confirm")
		"settings":
			_buttons = SLIDER_LABELS.duplicate()
			_buttons.append_array(["Keyboard & mouse", "Controller", "Back"])
		"bindings":
			_buttons = controls.TITLES.duplicate()
			if not _map_pad:
				_buttons.resize(11)
			_buttons.append_array(["Reset all bindings", "Back"])
	if _surface:
		_surface.queue_redraw()

func hint(action: String) -> String:
	return controls.label(action, _pad)

func hud(info: Dictionary) -> void:
	_state = info
	if _surface:
		_surface.queue_redraw()

func toast(text: String) -> void:
	_notice = text
	_notice_time = 3.5

func caption(text: String) -> void:
	_caption = text
	_caption_time = 2.5

func _pages_for_text(text: String) -> void:
	_reader_font = _mono if mode == "inventory" or "\n " in text or "    " in text else _sans
	_reader_size = 21 if _reader_font == _mono else 25
	_lines = 14 if _reader_font == _mono else 12
	_reading = _wrap(text, _reader_size, 916, _reader_font)
	_pages = maxi(1, ceili(float(_reading.size())/_lines))

func _process(delta: float) -> void:
	if not _setup_done:
		return
	_open_time += delta
	if mode == "play":
		_notice_time = maxf(_notice_time - delta, 0.0)
		_caption_time = maxf(_caption_time - delta, 0.0)
	if mode != "play" and _binding == -1 and _angles != Vector2i.ZERO:
		_analog_wait -= delta
		if _analog_wait <= 0:
			_go(_angles.x, _angles.y)
			_analog_wait = 0.15
	_surface.queue_redraw()


func _emit(action: String, value: String = "") -> void:
	command.emit(action, value)

func _back() -> void:
	match mode:
		"bindings":
			if _binding >= 0:
				_binding = -1
				return
			show_panel("settings")
			_active = 11 if _map_pad else 10
		"settings":
			var selected_from: String = _return_mode
			show_panel(selected_from)
			_active = _buttons.find("Settings")
		"credits":
			if _return_mode == "menu":
				_emit("menu")
			else:
				show_panel("pause")
		"replace":
			show_panel("menu")
		"pause","inventory","note","symbols","code","wiring":
			_emit("resume")
		"film":
			if _info.get("skip", false):
				_emit("skip")
		"retry", "over":
			_emit("menu")
		"end":
			_emit("credits")

func _settings_saved() -> void:
	_error = "" if controls.save() else "Settings apply now. Could not save preferences on this device."
	_emit("settings_changed")

func _select() -> void:
	if mode == "film":
		_back()
		return
	if _active < 0 or _active >= _buttons.size():
		return
	var chosen: String = _buttons[_active]
	match mode:
		"code", "symbols", "wiring":
			if _active < _digits.size():
				_cycle(1)
			else:
				var solution: String = ""
				for d: int in _digits:
					solution += str(d)
				_emit("submit", solution)
		"bindings":
			if chosen == "Back":
				_back()
			elif chosen == "Reset all bindings":
				controls.reset_bindings()
				_settings_saved()
			else:
				_binding = _active
				_angles = Vector2i.ZERO
		"settings":
			if _active < SETTINGS.size():
				_change(1)
			elif chosen == "Back":
				_back()
			else:
				_map_pad = chosen == "Controller"
				show_panel("bindings")
		_:
			match chosen:
				"New game":
					if _has_save:
						show_panel("replace")
					else:
						_emit("new")
				"Start again","Start over": _emit("new")
				"Continue": _emit("continue")
				"Settings": show_panel("settings")
				"Credits": _emit("credits")
				"Quit": _emit("quit")
				"Back","Close","Keep my save": _back()
				"Resume": _emit("resume")
				"Main menu": _emit("menu")
				"Return to the entrance": _emit("retry")
				"Next page": _page = (_page + 1) % _pages
				"Previous page": _page = posmod(_page - 1, _pages)

func _change(direction: int) -> void:
	if mode == "settings" and _active >= 0 and _active < SETTINGS.size():
		controls.adjust(SETTINGS[_active], direction)
		_settings_saved()

func _cycle(step: int) -> void:
	if _active >= 0 and _active < _digits.size():
		_digits[_active] = _min_value + posmod(_digits[_active] - _min_value + step, _max_value - _min_value + 1)

func _go(x: int, y: int) -> void:
	if _buttons.is_empty():
		return
	if mode in ["code","symbols","wiring"]:
		if y != 0 and _active < _digits.size():
			_cycle(-y)
			return
	elif mode == "settings" and x != 0:
		_change(x)
		return
	elif mode in ["inventory","note"] and x != 0:
		_page = posmod(_page + x, _pages)
		return
	_active = posmod(_active + (x if x != 0 else y), _buttons.size())

func _read_binding(event: InputEvent) -> void:
	var code: int = 0
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_binding = -1
			return
		if _map_pad:
			return
		code = event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
		if code == KEY_F3:
			_error = "F3 is reserved for diagnostics."
			return
	elif event is InputEventMouseButton and event.pressed:
		var pt: Vector2 = (event.position - _offset) / _zoom
		if _cancel_rect.has_point(pt):
			_binding = -1
			return
		if _map_pad:
			return
		code = -int(event.button_index)
	elif event is InputEventJoypadButton and event.pressed:
		if not _map_pad:
			if event.button_index == JOY_BUTTON_B:
				_binding = -1
			return
		code = event.button_index
	elif event is InputEventJoypadMotion and _map_pad and absf(event.axis_value) >= 0.72:
		code = (101 + int(event.axis)) * signi(int(signf(event.axis_value)))
	else:
		return
	controls.remap(_binding, _map_pad, code)
	_binding = -1
	_settings_saved()

func _over(point: Vector2) -> int:
	for i: int in _rows.size():
		if _rows[i].has_point(point):
			return i
	return -1

func _slide(x: float) -> void:
	var key: String = SETTINGS[_active]
	var limits: Array = controls.LIMITS[key]
	var pct: float = clampf((x - 795.0) / 300.0, 0.0, 1.0)
	var target: float = lerpf(float(limits[0]), float(limits[1]), pct)
	var change: int = roundi((target - float(settings[key])) / float(limits[2]))
	if change != 0:
		_change(change)

func _input(event: InputEvent) -> void:
	if not _setup_done:
		return
	if event is InputEventKey or event is InputEventMouseButton or (event is InputEventMouseMotion and event.relative.length() > 1):
		_pad = false
	elif event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.40):
		_pad = true
	if mode == "play":
		_angles = Vector2i.ZERO
		return
	get_viewport().set_input_as_handled()
	if _binding != -1:
		_read_binding(event)
		return
	if event is InputEventJoypadMotion:
		if event.axis != JOY_AXIS_LEFT_X and event.axis != JOY_AXIS_LEFT_Y:
			return
		var v: int = int(signf(event.axis_value)) if absf(event.axis_value) > 0.56 else 0
		var was: Vector2i = _angles
		if event.axis == JOY_AXIS_LEFT_X:
			_angles.x = v
		else:
			_angles.y = v
		if _angles != was and v != 0:
			_analog_wait = 0.38
			_go(_angles.x, _angles.y)
		return
	if event is InputEventMouseMotion:
		var cursor: Vector2 = (event.position - _offset) / _zoom
		if _dragging and mode == "settings":
			_slide(cursor.x)
			return
		_mouse_index = _over(cursor)
		if _mouse_index >= 0:
			_active = _mouse_index
		return
	if event is InputEventMouseButton:
		if not event.pressed:
			_dragging = false
			return
		if event.button_index == MOUSE_BUTTON_RIGHT:
			_back()
			return
		var cursor: Vector2 = (event.position - _offset) / _zoom
		if event.button_index == MOUSE_BUTTON_LEFT and (_cancel_rect.has_point(cursor) or mode == "film"):
			_back()
			return
		var at: int = _over(cursor)
		if at >= 0:
			_active = at
		if event.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]:
			var delta: int = 1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1
			if mode in ["note","inventory"]:
				_page = posmod(_page + delta,_pages)
			else:
				_go(0,delta)
			return
		if at < 0 or event.button_index != MOUSE_BUTTON_LEFT:
			return
		if mode == "settings" and _active < SETTINGS.size() and controls.LIMITS.has(SETTINGS[_active]) and cursor.x >= 755:
			_dragging = true
			_slide(cursor.x)
		elif mode in ["code","wiring","symbols"] and at < _digits.size():
			_cycle(-1 if cursor.y > _rows[at].get_center().y + 22 else 1)
		else:
			_select()
		return
	if event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_A: _select()
			JOY_BUTTON_B: _back()
			JOY_BUTTON_START:
				if mode in ["pause","film","end","inventory","note"]:
					_back()
				elif mode in ["code","symbols","wiring"]:
					_active = _digits.size()
					_select()
			JOY_BUTTON_Y:
				if mode == "inventory":
					_back()
			JOY_BUTTON_DPAD_UP: _go(0,-1)
			JOY_BUTTON_DPAD_DOWN: _go(0,1)
			JOY_BUTTON_DPAD_LEFT: _go(-1,0)
			JOY_BUTTON_DPAD_RIGHT: _go(1,0)
		return
	if event is InputEventKey and event.pressed:
		if event.echo and event.keycode not in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]:
			return
		if mode in ["code","symbols","wiring"]:
			var n: int = -1
			if event.keycode >= KEY_0 and event.keycode <= KEY_9:
				n = event.keycode - KEY_0
			if event.keycode >= KEY_KP_0 and event.keycode <= KEY_KP_9:
				n = event.keycode - KEY_KP_0
			if n >= _min_value and n <= _max_value and mode != "symbols":
				if _active >= _digits.size():
					_active = 0
				_digits[_active] = n
				_active += 1
				return
			if event.keycode == KEY_BACKSPACE:
				_active = maxi(0, _active - 1)
				_digits[_active] = _min_value
				return
			if event.keycode in [KEY_ENTER,KEY_KP_ENTER]:
				_active = _digits.size()
				_select()
				return
		if mode == "inventory" and event.is_action_pressed("inventory"):
			_back()
			return
		match event.keycode:
			KEY_ESCAPE: _back()
			KEY_UP, KEY_W: _go(0,-1)
			KEY_DOWN, KEY_S: _go(0,1)
			KEY_LEFT, KEY_A: _go(-1,0)
			KEY_RIGHT, KEY_D: _go(1,0)
			KEY_TAB: _go(1,0)
			KEY_PAGEUP: _page = posmod(_page-1,_pages)
			KEY_PAGEDOWN: _page = posmod(_page+1,_pages)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_E: _select()


func _width(text: String, px: int, face: Font) -> float:
	return face.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x

func _text(x: float, y: float, text: String, px: int = 22, color: Color = PAPER, face: Font = null, align: int = 0, max_width: float = 0) -> void:
	if text.is_empty():
		return
	var family: Font = _sans if face == null else face
	var w: float = _width(text, px, family)
	if max_width > 0 and w > max_width:
		px = maxi(10, floori(px * max_width / w))
		w = _width(text, px, family)
	var pos := Vector2(x - w * 0.5 * align, y)
	_surface.draw_string(family, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)

func _wrap(text: String, px: int, max_width: float, face: Font) -> PackedStringArray:
	var lines: PackedStringArray = []
	for line: String in text.split("\n"):
		if _width(line, px, face) <= max_width:
			lines.push_back(line)
			continue
		var current: String = ""
		for word: String in line.split(" "):
			var chunk: String = current + " " + word if current else word
			if _width(chunk, px, face) > max_width:
				if current:
					lines.append(current)
				current = word
			else:
				current = chunk
		lines.append(current)
	return lines

func _para(x: float, y: float, text: String, px: int, color: Color, max_width: int, face: Font = null, align: int = 0, limit: int = 5) -> void:
	var family: Font = _sans if face == null else face
	var lines: PackedStringArray = _wrap(text, px, max_width, family)
	if lines.size() > limit:
		px = maxi(13, roundi(px * sqrt(float(limit)/lines.size()) * 0.93))
		lines = _wrap(text,px,max_width,family)
	for i: int in mini(limit, lines.size()):
		_text(x,y+px*1.33*i,lines[i],px,color,family,align,max_width)

func _box(x: float, y: float, w: float, h: float, color: Color, border: float = 0.0) -> void:
	_surface.draw_rect(Rect2(x,y,w,h),color,border<=0, border if border>0 else -1.0)

func _line(x: float, y: float, dx: float, dy: float, tint: Color, w: float = 1.0) -> void:
	_surface.draw_line(Vector2(x,y),Vector2(x+dx,y+dy),tint,w,true)

func _disc(x: float, y: float, radius: float, tint: Color) -> void:
	_surface.draw_circle(Vector2(x,y),radius,tint,true,-1,true)

func _gem(x: float, y: float, radius: float, tint: Color) -> void:
	var d: float = radius*0.56
	_surface.draw_colored_polygon(PackedVector2Array([Vector2(x,y-radius),Vector2(x+d,y),Vector2(x,y+radius),Vector2(x-d,y)]),tint)

func _flake(x: float, y: float, radius: float, tint: Color) -> void:
	for i: int in 6:
		var v: Vector2 = Vector2.UP.rotated(i * PI / 3)
		var t: Vector2 = Vector2(x,y)
		var p: Vector2 = t + v*radius
		var q: Vector2 = t + v*radius*0.5
		_surface.draw_line(t,p,tint,1.8,true)
		for j: int in [-1,1]:
			_surface.draw_line(q, q+v.rotated(j*PI/4)*radius*0.39, tint,1.5,true)

func _rule(cx: float, y: float, width: float) -> void:
	_line(cx-width/2,y,width/2-12,0,Color(GOLD,0.6))
	_line(cx+12,y,width/2-12,0,Color(GOLD,0.6))
	_gem(cx,y,7,GOLD)

func _plaque(x: float, y: float, w: float, h: float, color: Color = PANEL) -> void:
	_box(x+6,y+12,w,h,Color(0,0,0,0.23))
	_box(x,y,w,h,color)
	_box(x+1,y+1,w-2,h-2,Color(GOLD,0.65),1.3)
	_box(x+8,y+8,w-16,h-16,Color(GOLD,0.24),1.0)
	for mx: int in [-1,1]:
		for my: int in [-1,1]:
			var cx: float = x+w/2+(w/2-8)*mx
			var cy: float = y+h/2+(h/2-8)*my
			_gem(cx,cy,5,GOLD)

func _button(i: int, x: float, y: float, w: float, h: float = 58, flush_left: bool = false) -> void:
	var r: Rect2 = Rect2(x,y,w,h)
	_rows.append(r)
	var selected: bool = i == _active
	if selected:
		_box(x,y,w,h,RUBY)
		_box(x,y,w,h,Color(GOLD,0.76),1)
		_gem(x+17,y+h/2,7,GOLD)
		if not flush_left:
			_gem(x+w-17,y+h/2,7,GOLD)
		else:
			_text(x+w-18,y+h/2+6,"›",27,GOLD,_serif,2)
	else:
		_box(x,y,w,h,Color(0.08,0.17,0.16,0.84))
		_line(x,y+h,w,0,PALE)
	_text(x+36 if flush_left else r.get_center().x, y+h/2+8, _buttons[i], 24 if h>=54 else 21, PAPER if selected else DIM, _bold if selected else _sans, 0 if flush_left else 1, w-58)

func _cancel() -> void:
	_cancel_rect = Rect2(1327, 803, 208, 57)
	_box(1327,803,208,57,TRANSLUCENT)
	_box(1327,803,208,57,PALE,1.0)
	_text(1431,839,"B    Back" if _pad else "Esc    Back",20,GOLD,_bold,1)

func _draw_menu() -> void:
	_surface.draw_texture_rect(_gradient,Rect2(-_offset/_zoom,_surface.size/_zoom),false)
	_box(0,0,1600,5,Color(0.39,0.09,0.12,0.8))
	_text(115,110,"V A L E    T O Y    F A C T O R Y",16,GOLD,_bold)
	_line(390,104,198,0,Color(GOLD,0.6),1.3)
	_flake(623,104,21,GOLD)
	_text(108,206,"The Haunted",88,PAPER,_serif,0,653)
	_text(105,312,"Christmas",110,PAPER,_serif,0,653)
	_text(106,403,"Factory",104,PAPER,_serif,0,540)
	_gem(485,371,13,GOLD)
	_line(502,371,104,0,Color(GOLD,0.8),1.4)
	for i: int in _buttons.size():
		_button(i,117,462+i*65,386,56,true)
	_text(118,854,"D-pad    Choose      •      A    Select" if _pad else "↑ ↓    Choose      •      Enter    Select",19,DIM)
	_box(1272,803,271,50,TRANSLUCENT)
	_text(1408,835,"CHRISTMAS EVE    /    23.59",16,GOLD,_bold,1)
	_gem(1289,828,5,GOLD)
	_gem(1526,828,5,GOLD)

func _draw_center() -> void:
	var title: String = ""
	var kicker: String = ""
	var body: String = ""
	match mode:
		"pause":
			title = "Paused"
			kicker = "V A L E   /   D E L I V E R I E S"
			body = str(_state.get("title","The Haunted Christmas Factory"))
		"retry":
			title = "Try again"
			kicker = "%d   LIVES LEFT" % int(_info.get("lives",2)) if int(_info.get("lives",2)) > 1 else "1   LIFE LEFT"
			body = str(_info.get("reason", "You were caught."))
		"over":
			title = "GAME OVER"
			kicker = "D E L I V E R Y    F A I L E D"
			body = "Three lives lost. Your next run begins in the Basement."
		"end":
			title = "YOU ESCAPED!"
			kicker = "C H R I S T M A S    M O R N I N G"
			body = "At last, the sound of laughter fills the factory."
		"credits":
			title = "Credits"
			kicker = "V A L E    T O Y    F A C T O R Y"
			body = str(_info.get("text",CREDITS))
		"replace":
			title = "Start a new run?"
			kicker = "U N F I N I S H E D    D E L I V E R Y"
			body = "Starting over will replace your saved run."
	if mode == "end":
		_box(0,0,1600,900,Color("#040e0d"))
		if _open_time < 0.28:
			return
	_plaque(364,114,872,672)
	_flake(800,182,26,GOLD)
	_text(800,242,kicker,17,GOLD,_bold,1)
	_text(800,335,title,65,PAPER,_serif,1,763)
	_rule(800,370,470)
	_para(800,423,body,22,DIM,723,_sans,1,11 if mode=="credits" else 3)
	var start: int = 665 - (_buttons.size() - 1) * 67
	for i: int in _buttons.size():
		_button(i,552,start+67*i,496)

func _draw_reader() -> void:
	_plaque(238,70,1124,760)
	_text(319,142,"COURIER’S SATCHEL" if mode == "inventory" else "VALE ARCHIVE     /     FOUND NOTE",16,GOLD,_bold)
	_text(1288,142,"%02d   /   %02d" % [_page + 1, _pages],18,GOLD,_mono,2)
	_text(317,211,str(_info.get("title","Inventory" if mode=="inventory" else "Field note")),47,PAPER,_serif,0,947)
	_line(318,238,966,0,PALE)
	for i: int in _lines:
		var j: int = i + _page * _lines
		if j >= _reading.size():
			break
		_text(320,284+i*(31 if _reader_font==_mono else 35),_reading[j],_reader_size,PAPER,_reader_font,0,941)
	var x: int = 800 - 148*_buttons.size()
	for i: int in _buttons.size():
		_button(i,x+296*i,731,278,54)

func _draw_film() -> void:
	_box(0,0,1600,75,Color.BLACK)
	_box(0,738,1600,162,Color.BLACK)
	var title: String = str(_info.get("title",""))
	var text: String = str(_info.get("text",""))
	if title:
		_text(800,787,title,30,GOLD,_serif,1,1140)
	_para(800,833 if title else 808,text,24,PAPER,1240,_sans,1,2)
	if _info.get("skip",false):
		_text(1532,47,"A    Skip" if _pad else "Space    Skip",19,DIM,_bold,2)


func _draw_settings() -> void:
	_plaque(270,50,1060,790)
	_text(340,123,"Settings",46,PAPER,_serif)
	_text(1260,120,"Changes save immediately",19,DIM,_sans,2)
	_line(340,149,920,0,Color(GOLD,0.45))
	for i: int in SETTINGS.size():
		var key: String = SETTINGS[i]
		var y: int = 166 + i*45
		var r := Rect2(329,y,942,43)
		_rows.append(r)
		if i == _active:
			_surface.draw_rect(r,RUBY)
			_gem(348,y+22,6,GOLD)
		_text(370,y+29,SLIDER_LABELS[i],22,PAPER,_bold if i==_active else _sans)
		var value: String = ""
		if controls.LIMITS.has(key):
			var vals: Array = controls.LIMITS[key]
			var ratio: float = inverse_lerp(vals[0],vals[1],float(settings[key]))
			_box(795,y+20,300,5,PALE)
			_box(795,y+20,300*ratio,5,GOLD)
			_disc(795+300*ratio,y+22,7,PAPER)
			match key:
				"sensitivity": value = "%.2f×" % (float(settings[key])/0.0025)
				"pad_sensitivity": value = "%.1f" % float(settings[key])
				"fov": value = "%d°" % int(settings[key])
				_: value = "%d%%" % roundi(float(settings[key])*100)
		else:
			value = "On" if bool(settings[key]) else "Off"
		_text(1230,y+29,value,21,GOLD,_bold,2)
	_line(340,640,920,0,PALE)
	_text(340,678,"Rebind controls",20,DIM,_bold)
	for i: int in 3:
		_button(i+10,340+i*310,695,300,50)
	var tips: String = "D-pad    Select & adjust      •      B    Back" if _pad else "↑ ↓    Select      •      ← →    Adjust      •      Esc    Back"
	_text(800,792,tips if not _error else _error,18,DIM if not _error else SCARLET,_sans,1,920)

func _draw_bindings() -> void:
	_plaque(284,36,1032,830)
	_text(340,103,"Controller" if _map_pad else "Keyboard & mouse",43,PAPER,_serif)
	_text(1260,100,"Select a row to change it",18,DIM,_sans,2)
	var count: int = _buttons.size()-2
	var height: int = 37 if _map_pad else 49
	for i: int in count:
		var y: int = 129+i*height
		var r := Rect2(329,y,942,height-1)
		_rows.append(r)
		if i == _active:
			_surface.draw_rect(r,RUBY)
			_gem(348,r.get_center().y,6,GOLD)
		else:
			_line(340,y,918,0,PALE)
		var cy: float = r.get_center().y+7
		_text(370,cy,_buttons[i],20,PAPER,_bold if _active==i else _sans)
		_text(1230,cy,controls.label(controls.ACTIONS[i],_map_pad),20,GOLD,_bold,2)
	for i: int in 2:
		_button(i+count,340+i*475,707,446,51)
	var tips: String = "Duplicate controls swap places. Menu navigation stays fixed."
	_text(800,816,tips if not _error else _error,18,DIM if not _error else SCARLET,_sans,1,880)
	if _binding != -1:
		_box(0,0,1600,900,SHADE)
		_plaque(376,269,848,362)
		_text(800,349,"Rebind   /   " + _buttons[_binding],35,GOLD,_serif,1)
		_text(800,417,"Press a button or move a stick." if _map_pad else "Press a key or click a mouse button.",26,PAPER,_sans,1)
		_cancel_rect = Rect2(655,479,290,60)
		_surface.draw_rect(_cancel_rect,RUBY)
		_text(800,518,"Cancel   /   Esc",21,PAPER,_bold,1)

func _draw_symbol(x: float, y: float, id: int, color: Color) -> void:
	# Every dial uses a unique silhouette and a text label.
	match id:
		0:
			for j: int in 3:
				var top: float = y - 24 + j*11
				var w: float = 14 + 4*j
				_surface.draw_colored_polygon(PackedVector2Array([Vector2(x,top), Vector2(x+w,top+20), Vector2(x-w,top+20)]),color)
			_box(x-3,y+16,6,8,color)
		1:
			_disc(x,y-21,5,color)
			_disc(x,y-5,16,color)
			_surface.draw_colored_polygon(PackedVector2Array([Vector2(x-16,y-5),Vector2(x+16,y-5),Vector2(x+21,y+14),Vector2(x-21,y+14)]),color)
			_box(x-24,y+13,48,3,color)
			_disc(x,y+21,4,color)
		2:
			_box(x-21,y-6,42,29,color,3.0)
			_box(x-24,y-13,48,8,color,3.0)
			_box(x-3,y-12,6,34,color)
			for side: int in [-1,1]:
				_surface.draw_arc(Vector2(x+side*7,y-19),7,0,TAU,20,color,2,true)
		3:
			_flake(x,y,25,color)
		4:
			_surface.draw_arc(Vector2(x,y),21,0,TAU,30,color,3,true)
		5:
			_box(x-20,y-20,40,40,color,3.0)
		6:
			_line(x,y-24,23,42,color,3)
			_line(x,y-24,-23,42,color,3)
			_line(x-23,y+18,46,0,color,3)

func _draw_puzzle() -> void:
	_plaque(245,100,1110,700)
	_text(800,175,"V A L E    /    A C C E S S   C O N T R O L",17,GOLD,_bold,1)
	_text(800,245,str(_info.get("title","Lock")),50,PAPER,_serif,1,1000)
	_para(800,300,str(_info.get("text","")),23,DIM,975,_sans,1,3)
	var labels: Array[String] = ["Tree", "Bell", "Gift", "Snow", "Circle", "Square", "Triangle"]
	var cell: int = 220 if mode == "wiring" else 178
	var start: float = 800.0-cell*_digits.size()/2.0
	for i: int in _digits.size():
		var x: float = start+i*cell+cell*0.5
		var r := Rect2(x-cell*0.5+8,390,cell-16,196)
		_rows.append(r)
		_surface.draw_rect(r,RUBY if i==_active else DARK)
		_surface.draw_rect(r,GOLD if i==_active else PALE,false,2)
		if mode == "symbols":
			_draw_symbol(x,467,_digits[i],GOLD)
			_text(x,532,labels[_digits[i]],28,PAPER,_serif,1)
		else:
			if mode=="code" and _info.get("text","").begins_with("Count the"):
				var symbol:int=[1,0,3,2][i]
				_draw_symbol(x-43,449,symbol,GOLD)
				_text(x+15,457,labels[symbol],20,GOLD,_bold,1)
			if mode == "wiring":
				_draw_symbol(x-43,449,4+i,GOLD)
				_text(x+15,457,labels[4+i],20,GOLD,_bold,1)
			_text(x,534 if mode=="wiring" or _info.get("text","").begins_with("Count the") else 510,str(_digits[i]),54 if mode=="wiring" or _info.get("text","").begins_with("Count the") else 72,PAPER,_mono,1)
		for side: int in [-1,1]:
			_line(x-9,488+side*71,9,side*7,GOLD,2)
			_line(x+9,488+side*71,-9,side*7,GOLD,2)
	_button(_digits.size(),601,632,398,60)
	var tip: String = "D-pad left / right   Select       •       Up / down   Rotate       •       Start   Confirm" if _pad else "← →   Select      •      ↑ ↓   Rotate      •      Enter   Confirm"
	if mode != "symbols" and not _pad:
		tip = "Type numbers or click the dials     •     Enter   Confirm     •     Backspace   Correct"
	_text(800,748,tip,19,DIM,_sans,1,998)
	_cancel()


func _callout(y: float, text: String, color: Color, face: Font, px: int, max_width: int = 900) -> void:
	var lines: PackedStringArray = _wrap(text,px,max_width,face)
	var w: float = 0
	for line: String in lines:
		w = maxf(w,_width(line,px,face))
	w = minf(w,max_width)
	var h: float = lines.size()*px*1.25 + 23
	_box(800-w/2-25,y-h/2,w+50,h,SHADE)
	_box(800-w/2-25,y-h/2,3,h,color)
	for i: int in lines.size():
		_text(800,y-h/2+11+px+px*1.25*i,lines[i],px,color,face,1,max_width)

func _draw_play() -> void:
	var hp: int = int(_state.get("hp",-1))
	var warmth: float = float(_state.get("warmth",-1))
	var lives: int = int(_state.get("lives",3))
	var ammo: String = str(_state.get("ammo",""))
	var message: String = str(_state.get("prompt",""))
	var debug: String = str(_state.get("debug",""))
	var cross: bool = bool(_state.get("cross",false))
	var hidden: bool = bool(_state.get("hidden",false))
	_box(33,33,454,139,TRANSLUCENT)
	_box(33,33,3,139,GOLD)
	_text(57,70,str(_state.get("title","")),24,GOLD,_bold,0,344)
	_text(459,69,str(_state.get("heading","")),19,PAPER,_mono,2)
	_line(58,86,400,0,PALE)
	_para(57,117,str(_state.get("objective","")),20,PAPER,403,_sans,0,3)
	_box(1352,33,215,59,TRANSLUCENT)
	_text(1374,70,"LIVES",17,DIM,_bold)
	for i: int in 3:
		var cx: int = 1465+i*35
		_gem(cx,62,16,GOLD if i < lives else Color(DIM,0.45))
		_gem(cx,62,12,RUBY if i < lives else DARK)
		if i < lives:
			_gem(cx,62,4,PAPER)
	if hp >= 0:
		_box(542,33,516,79,TRANSLUCENT)
		_text(562,67,"Evil Santa",24,PAPER,_serif)
		_text(1038,67,"%d   /   120" % hp,18,GOLD,_bold,2)
		_box(563,82,474,10,PALE)
		_box(563,82,474*clampf(float(hp)/120.0,0,1),10,SCARLET)
		for i: int in [1,2,3]:
			_line(563+i*118.5,82,0,10,DARK,2)
	if warmth >= 0:
		var tint: Color = ICE if warmth > 30 else SCARLET
		_box(1225,110,342,81,TRANSLUCENT)
		_flake(1256,139,13,tint)
		_text(1280,146,"WARMTH" if warmth>30 else "FREEZING",19,tint,_bold)
		_text(1545,146,"%d / 100" % ceili(warmth),19,PAPER,_bold,2)
		_box(1248,162,296,10,PALE)
		_box(1248,162,296*clampf(warmth/100,0,1),10,tint)
		_line(1337,160,0,14,DARK,2)
		if warmth <= 30:
			_callout(238,"Find a lit candle",SCARLET,_bold,21)
	if hidden:
		_callout(339,"IN HIDING",ICE,_bold,18)
	elif cross:
		_disc(800,450,4.6,Color(0,0,0,0.7))
		_disc(800,450,2.6,GOLD if message else PAPER)
		for s: int in [-1,1]:
			_line(800+s*9,450,s*8,0,Color.BLACK,3.3)
			_line(800+s*9,450,s*8,0,PAPER,1.4)
			_line(800,450+s*9,0,s*8,Color.BLACK,3.3)
			_line(800,450+s*9,0,s*8,PAPER,1.4)
	else:
		_disc(800,450,4,Color(0,0,0,0.7))
		_disc(800,450,2.4,PAPER)
	if message:
		_callout(569,message,GOLD,_bold,23)
	if _caption_time > 0 and _caption and bool(settings.get("captions",true)):
		_callout(747,_caption,DIM,_sans,20)
	if _notice_time > 0 and _notice:
		_callout(658,_notice,PAPER,_sans,22)
	var tip: String = hint("inventory")+"   Journal       "+hint("pause")+"   Pause"
	var w: float = _width(tip,18,_bold) + 40
	_box(33,819,w,48,TRANSLUCENT)
	_text(53,850,tip,18,DIM,_bold)
	if ammo:
		var width: float = minf(500,_width(ammo,21,_bold)+42)
		_box(1567-width,813,width,54,TRANSLUCENT)
		_text(1546,848,ammo,21,GOLD,_bold,2,454)
	if OS.is_debug_build() and debug:
		var info: PackedStringArray = _wrap(debug,17,568,_mono)
		_box(33,179,604,31+info.size()*23,SHADE)
		for i: int in info.size():
			_text(50,209+i*23,info[i],17,ICE,_mono,0,568)

func _paint() -> void:
	var available: Vector2 = _surface.size
	_zoom = maxf(minf(available.x/PAGE.x, available.y/PAGE.y),0.01)
	_offset = (available-PAGE*_zoom)*0.5
	_surface.draw_set_transform(_offset,0,Vector2.ONE*_zoom)
	_rows.clear()
	_cancel_rect = Rect2()
	if mode not in ["play","menu","film"]:
		_surface.draw_rect(Rect2(-_offset/_zoom,available/_zoom),Color(0.006,0.024,0.019,0.67))
	match mode:
		"play": _draw_play()
		"menu": _draw_menu()
		"settings": _draw_settings()
		"bindings": _draw_bindings()
		"inventory","note": _draw_reader()
		"code","symbols","wiring": _draw_puzzle()
		"film": _draw_film()
		_: _draw_center()

