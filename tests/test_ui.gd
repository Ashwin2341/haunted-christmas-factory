extends SceneTree
const Interface := preload("res://scripts/interface.gd")
var ui: Interface
var events: Array[String] = []
var errors: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _check(value: bool, title: String) -> void:
	if not value:
		push_error(title)
		errors += 1

func _key(code: int) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code as Key
	ev.physical_keycode = code as Key
	ev.pressed = true
	ui._input(ev)

func _joy(code: int) -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = code as JoyButton
	ev.pressed = true
	ui._input(ev)

func _run() -> void:
	var filename: String = "user://interface_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(filename))
	ui = Interface.new()
	root.add_child(ui)
	ui.setup(filename)
	ui.command.connect(func(action: String, value: String) -> void:
		events.append(action+" "+value))
	await process_frame
	ui.show_panel("menu",{"has_save":true})
	_key(KEY_ENTER)
	_check(events.pop_back()=="continue ", "continue")
	_key(KEY_DOWN)
	_key(KEY_ENTER)
	_check(ui.mode=="replace","replace confirmation")
	_key(KEY_ESCAPE)
	_check(ui.mode=="menu","cancel confirmation")
	ui.show_panel("pause")
	_joy(JOY_BUTTON_DPAD_DOWN)
	_joy(JOY_BUTTON_A)
	_check(ui.mode=="settings","gamepad settings")
	var mouse_before: float = ui.settings.sensitivity
	_joy(JOY_BUTTON_DPAD_RIGHT)
	_check(ui.settings.sensitivity > mouse_before and events.pop_back()=="settings_changed ", "setting changed")
	for i: int in 10:
		_key(KEY_DOWN)
	_key(KEY_ENTER)
	_check(ui.mode=="bindings","open keyboard bindings")
	_key(KEY_ENTER)
	_key(KEY_S)
	_check(ui.controls.label("forward",false)=="S" and ui.controls.label("back",false)=="W","swapped duplicate")
	_key(KEY_ESCAPE)
	_key(KEY_ESCAPE)
	_check(ui.mode=="pause","return to pause")
	ui.show_panel("code")
	for n: int in [3,7,2,5]:
		_key(KEY_0+n)
	_key(KEY_ENTER)
	_check(events.pop_back()=="submit 3725","4-digit box")
	ui.show_panel("code")
	for n: int in [0,0,0,3]:
		_key(KEY_0+n)
	_key(KEY_ENTER)
	_check(events.pop_back()=="submit 0003","leading zero code")
	ui.show_panel("wiring")
	for n: int in [3,1,2]:
		_key(KEY_0+n)
	_key(KEY_ENTER)
	_check(events.pop_back()=="submit 312","wiring")
	ui.show_panel("symbols")
	for n: int in 4:
		for i: int in n:
			_joy(JOY_BUTTON_DPAD_UP)
		_joy(JOY_BUTTON_DPAD_RIGHT)
	_joy(JOY_BUTTON_A)
	_check(events.pop_back()=="submit 0123","controller symbols")
	ui.show_panel("inventory",{"text":"Long note text. ".repeat(500)})
	_key(KEY_RIGHT)
	_check(ui._pages > 1 and ui._page == 1, "inventory paging")
	_key(KEY_ESCAPE)
	_check(events.pop_back()=="resume ", "back resumes")
	ui.show_panel("film",{"skip":true})
	_key(KEY_SPACE)
	_check(events.pop_back()=="skip ", "film skip")
	for mode: String in ["play","pause","menu","replace","settings","bindings","end","credits","code","wiring","symbols","retry","over","note","inventory","film"]:
		ui.show_panel(mode,{"has_save":true,"lives":2,"reason":"Too cold","title":"Factory","text":"A very long note. ".repeat(20),"skip":true})
		ui.hud({"title":"The icy floor", "warmth":29, "lives":2, "objective":"Exit the workshop", "prompt":"[E] Read the book", "debug":"State test","hidden":false,"ammo":"5 / 5","hp":65,"cross":true})
		ui.toast("Pickup")
		ui.caption("Ahead")
		await process_frame
		await process_frame
	_check(ui.controls.label("look_up",true)=="RS up", "controller hint")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(filename))
	if errors==0:print("PASS panels, controller navigation, locks, paging and remapping")
	quit(int(errors>0))
