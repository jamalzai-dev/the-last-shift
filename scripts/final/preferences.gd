extends RefCounted
const RES := [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]
const ACTIONS := ["move_forward","move_left","move_back","move_right"]
const MIX := {"Master":"Master","Ambience":"Weather","Environment":"Weather",
	"Footsteps":"Effects","Interactions":"Effects","Horror":"Effects","Voice":"Dialogue","UI":"Effects"}
const CHOICES := {
	"Resolution":["960 × 540","1280 × 720","1920 × 1080"],
	"Display":["Windowed","Fullscreen"],"VSync":["Off","On"],
	"Lighting":["Economy","Full"],"Render scale":["75%","85%","100%"],
	"Subtitles":["Off","On"],"Reduced flashing":["Off","On"],
	"Quieter scares":["Off","On"],"Reduced camera motion":["Off","On"]}
const LEGACY := {"Subtitles":"Dialogue_subtitles","Reduced flashing":"Reduced_flashing",
	"Quieter scares":"Quieter_scares","Reduced camera motion":"Reduced_camera_motion","Master":"volume"}
var path := "user://after_hours.cfg"
var settings := {"Resolution":1,"Display":0,"VSync":1,"Lighting":1,"Render scale":2,
	"Subtitles":1,"Reduced flashing":0,"Quieter scares":0,"Reduced camera motion":0,
	"Master":100,"Weather":100,"Effects":100,"Dialogue":100,"Sensitivity":10}
var keys: Array[int] = [KEY_W,KEY_A,KEY_S,KEY_D]
var levels: Dictionary = {}
var duck := 0.0
var dim := 0.0


func load_options() -> void:
	for bus: String in MIX:
		levels[bus] = AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus))
	var cfg := ConfigFile.new()
	if FileAccess.file_exists(path):
		if cfg.load(path)!=OK: return
	elif FileAccess.file_exists("user://northline_comfort.cfg") and cfg.load("user://northline_comfort.cfg")==OK:
		for name: String in LEGACY:
			cfg.set_value("options",name,cfg.get_value("comfort",LEGACY[name],settings[name]))
	for name: String in settings:
		var v: Variant = cfg.get_value("options",name,settings[name])
		if typeof(v) in [TYPE_INT,TYPE_BOOL,TYPE_FLOAT]:
			settings[name] = clampi(int(v),1 if name=="Sensitivity" else 0,maximum(name))
	var stored: Variant = cfg.get_value("options","movement",[])
	if stored is Array and stored.size()==4:
		for i in 4:
			if typeof(stored[i])!=TYPE_INT or not allowed(stored[i]) or stored.count(stored[i])!=1: return
		keys.assign(stored)


func maximum(option: String) -> int:
	if option in CHOICES: return CHOICES[option].size()-1
	return 40 if option=="Sensitivity" else 100


func allowed(code: int) -> bool:
	return code>=KEY_A and code<=KEY_Z and code not in [KEY_E,KEY_F,KEY_J]


func save() -> bool:
	var cfg := ConfigFile.new()
	for name: String in settings: cfg.set_value("options",name,settings[name])
	cfg.set_value("options","movement",keys)
	return cfg.save(path)==OK


func display(window: Window) -> void:
	if DisplayServer.get_name()=="headless" or window.is_embedded(): return
	var mode := Window.MODE_FULLSCREEN if settings.Display else Window.MODE_WINDOWED
	if window.mode!=mode: window.mode = mode
	if not settings.Display:
		var desired: Vector2i = RES[settings.Resolution]
		if window.size!=desired:
			window.size = desired
			window.move_to_center()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if settings.VSync else DisplayServer.VSYNC_DISABLED)


func mix() -> void:
	for bus: String in MIX:
		var volume := float(settings[MIX[bus]])/100.0
		var db := float(levels[bus])+linear_to_db(maxf(.00001,volume))
		if bus in ["Ambience","Environment"]: db -= duck
		if bus=="Master": db -= dim
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus),db)


func apply(window: Window, game: Node3D) -> void:
	mix()
	for i in 4:
		var event := InputEventKey.new()
		event.physical_keycode = keys[i]
		InputMap.action_erase_events(ACTIONS[i])
		InputMap.action_add_event(ACTIONS[i],event)
	window.scaling_3d_scale = [0.75,0.85,1.0][settings["Render scale"]]
	if not game: return
	var world: Node3D = game.get_parent()
	world.fixture_shadows = settings.Lighting==1
	world.glow = settings.Lighting==1
	game.player.mouse_sensitivity = settings.Sensitivity*.01
	var menu: CanvasLayer = game.menu
	menu.still.button_pressed = bool(settings["Reduced camera motion"])
	menu.flash.button_pressed = bool(settings["Reduced flashing"])
	menu.quiet.button_pressed = bool(settings["Quieter scares"])
	menu.captions.button_pressed = bool(settings.Subtitles)
	menu.apply()
	world.get_node("Crash/HazardTimer").paused = menu.flash.button_pressed
	if menu.flash.button_pressed: world.get_node("Crash/Hazards").show()
