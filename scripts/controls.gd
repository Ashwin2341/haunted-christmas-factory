extends RefCounted

## Device-specific bindings. Only validated primitive values are loaded from disk.
const FILE: String = "user://factory_preferences.json"
const ACTIONS: Array[String] = [
	"forward", "back", "left", "right", "run", "crouch", "interact", "use",
	"throw_prop", "inventory", "pause", "look_left", "look_right", "look_up", "look_down"
]
const TITLES: Array[String] = [
	"Move forward", "Move back", "Move left", "Move right", "Run", "Crouch", "Interact", "Use / fire",
	"Throw", "Inventory & book", "Pause", "Look left", "Look right", "Look up", "Look down"
]
const DEFAULTS: Dictionary = {
	"sensitivity": 0.0025, "pad_sensitivity": 2.6, "fov": 75.0, "brightness": 1.0,
	"shake": true, "flash": true, "captions": true, "music": 0.65, "effects": 0.88, "voice": 0.9
}
const LIMITS: Dictionary = {
	"sensitivity": [0.0005, 0.008, 0.00025], "pad_sensitivity": [0.8, 5.0, 0.2],
	"fov": [55.0, 105.0, 1.0], "brightness": [0.6, 1.8, 0.05],
	"music": [0.0, 1.0, 0.05], "effects": [0.0, 1.0, 0.05], "voice": [0.0, 1.0, 0.05]
}
const KEYBOARD: Array[int] = [
	KEY_W, KEY_S, KEY_A, KEY_D, KEY_SHIFT, KEY_CTRL, KEY_E, -MOUSE_BUTTON_LEFT,
	KEY_G, KEY_TAB, KEY_ESCAPE, 0, 0, 0, 0
]
const PAD: Array[int] = [
	-102, 102, -101, 101, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER,
	JOY_BUTTON_A, 106, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_START, -103, 103, -104, 104
]
const PAD_NAMES: Array[String] = [
	"A", "B", "X", "Y", "Select", "Guide", "Start", "L3", "R3", "LB", "RB", "D-pad up",
	"D-pad down", "D-pad left", "D-pad right", "Share", "Paddle 1", "Paddle 2", "Paddle 3",
	"Paddle 4", "Touchpad"
]
var path: String = FILE
var settings: Dictionary = DEFAULTS.duplicate()
var keyboard: Array[int] = KEYBOARD.duplicate()
var pad: Array[int] = PAD.duplicate()

func setup(file_path: String = FILE) -> void:
	path = file_path
	if FileAccess.file_exists(path):
		var loaded: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if loaded is Dictionary:
			_apply(loaded)
	install()

func _apply(data: Dictionary) -> void:
	for name: String in DEFAULTS:
		if not data.has(name):
			continue
		var field: Variant = data[name]
		if field is bool and DEFAULTS[name] is bool:
			settings[name] = field
		elif LIMITS.has(name) and (field is float or field is int):
			settings[name] = clampf(float(field), float(LIMITS[name][0]), float(LIMITS[name][1]))
	for control: String in ["keyboard", "pad"]:
		var bindings: Variant = data.get(control)
		if not (bindings is Array and bindings.size() == ACTIONS.size()):
			continue
		var validated: Array[int] = []
		for v: Variant in bindings:
			if not (v is float or v is int):
				break
			var code: int = int(v)
			if control == "pad":
				if not ((code >= 0 and code < JOY_BUTTON_MAX) or (absi(code) >= 101 and absi(code) <= 106)):
					break
			elif code == 0:
				if validated.size() < 11:
					break
			elif code < -9 or code > KEY_SPECIAL + 0xffff:
				break
			if code in validated and (control == "pad" or code != 0):
				break
			validated.append(code)
		if validated.size() == ACTIONS.size():
			if control == "keyboard":
				keyboard = validated
			else:
				pad = validated

func save() -> bool:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	var data: Dictionary = settings.duplicate()
	data.keyboard = keyboard
	data.pad = pad
	file.store_string(JSON.stringify(data))
	file.flush()
	var success: bool = file.get_error() == OK
	file.close()
	return success

func reset_bindings() -> void:
	keyboard = KEYBOARD.duplicate()
	pad = PAD.duplicate()
	install()

func install() -> void:
	for i: int in ACTIONS.size():
		var action: String = ACTIONS[i]
		if InputMap.has_action(action):
			InputMap.action_erase_events(action)
		else:
			InputMap.add_action(action, 0.18)
		InputMap.action_set_deadzone(action, 0.18)
		if keyboard[i] > 0:
			var key: InputEventKey = InputEventKey.new()
			key.physical_keycode = keyboard[i] as Key
			InputMap.action_add_event(action, key)
		elif keyboard[i] < 0:
			var mouse: InputEventMouseButton = InputEventMouseButton.new()
			mouse.button_index = -keyboard[i] as MouseButton
			InputMap.action_add_event(action, mouse)
		if absi(pad[i]) > 100:
			var axis: InputEventJoypadMotion = InputEventJoypadMotion.new()
			axis.axis = (absi(pad[i]) - 101) as JoyAxis
			axis.axis_value = float(signi(pad[i]))
			axis.device = -1
			InputMap.action_add_event(action, axis)
		else:
			var button: InputEventJoypadButton = InputEventJoypadButton.new()
			button.button_index = pad[i] as JoyButton
			button.device = -1
			InputMap.action_add_event(action, button)

func label(action: String, gamepad: bool) -> String:
	var i: int = ACTIONS.find(action)
	if i == -1:
		return ""
	if gamepad:
		var k: int = pad[i]
		if absi(k) > 100:
			var names: Array[String] = ["LS left", "LS right", "LS up", "LS down", "RS left", "RS right", "RS up", "RS down", "LT", "LT", "RT", "RT"]
			return names[(absi(k) - 101) * 2 + int(k > 0)]
		return PAD_NAMES[k] if k < PAD_NAMES.size() else "Pad %d" % k
	if keyboard[i] == 0:
		return "Mouse"
	if keyboard[i] < 0:
		return ["", "LMB", "RMB", "MMB", "Wheel up", "Wheel down", "Wheel left", "Wheel right", "Mouse 4", "Mouse 5"][-keyboard[i]]
	return OS.get_keycode_string(keyboard[i] as Key)

func remap(i: int, gamepad: bool, code: int) -> void:
	# Swapping instead of unbinding preserves a complete controller layout.
	var keys: Array[int] = pad if gamepad else keyboard
	if i < 0 or i >= keys.size() or (not gamepad and i >= 11):
		return
	var other: int = keys.find(code)
	if other >= 0:
		keys[other] = keys[i]
	keys[i] = code
	install()

func adjust(name: String, direction: int) -> void:
	if LIMITS.has(name):
		var range_data: Array = LIMITS[name]
		var value: float = float(settings[name]) + direction * float(range_data[2])
		settings[name] = clampf(snappedf(value, float(range_data[2])), float(range_data[0]), float(range_data[1]))
	elif settings.has(name):
		settings[name] = not bool(settings[name])
