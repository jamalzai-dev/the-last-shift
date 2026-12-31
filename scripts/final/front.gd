extends Node
## Lightweight front end. Only an active shift owns a world, clocks and actor.
const Campaign := preload("res://scripts/final/campaign.gd")
const Preferences := preload("res://scripts/final/preferences.gd")
const UI := preload("res://scripts/survival/overlay.gd")
const WORLD := "res://scenes/levels/northline_shift.tscn"
const PAGES := {
	"Picture":["Display","Resolution","VSync","Lighting","Render scale"],
	"Sound":["Master","Weather","Effects","Dialogue"],
	"Comfort":["Subtitles","Reduced flashing","Quieter scares","Reduced camera motion"],
	"Controls":["Sensitivity"]}
const MOVES := ["Forward","Left","Back","Right"]
var store := Campaign.new()
var prefs := Preferences.new()
var world: Node3D
var game: Node3D
var finale: Node
var page := ""
var snapshot: Dictionary
var rebinding := -1
var active_button: Button
var footer: Label
var busy := false
var load_mark := 0
var pending: Dictionary
var return_to_failure := false
var callback: Callable
@onready var desk: Control = $UI/Desk
@onready var layout: VBoxContainer = $UI/Desk/Layout


func _ready() -> void:
	prefs.load_options()
	prefs.display(get_window())
	prefs.apply(get_window(),null)
	get_tree().auto_accept_quit = false
	get_window().focus_exited.connect(lost_focus)
	home()


func _notification(what: int) -> void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST and not busy:
		if game and not game.failing and not finale.ending and not game.player.seating:
			get_tree().paused = true
			confirm("Exit game?",exit_game)
		elif not game or game.menu.failure.visible: exit_game()


func exit_game() -> void:
	if busy: return
	busy = true
	$Weather.stop()
	clear_world()
	# Allow the audio thread to retire active streams before the tree exits.
	await get_tree().create_timer(.2).timeout
	get_tree().quit()


func lost_focus() -> void:
	if game and not busy and not get_tree().paused and not game.failing and not finale.ending:
		if not game.player.controls_suspended and not game.player.seating: pause_shift()


func _process(delta: float) -> void:
	if busy or not game or get_tree().paused: return
	var target := 5.5 if game.shift.investigation.voice.playing else 0.0
	var level := move_toward(prefs.duck,target,delta*(22 if target else 6))
	var fade := 42.0*smoothstep(6.5,8.9,finale.elapsed)
	if level!=prefs.duck or fade!=prefs.dim:
		prefs.duck = level
		prefs.dim = fade
		prefs.mix()


func _input(event: InputEvent) -> void:
	if busy:
		get_viewport().set_input_as_handled()
		return
	if rebinding>=0 and event is InputEventMouseButton:
		get_viewport().set_input_as_handled()
		return
	if not event is InputEventKey or not event.pressed or event.echo: return
	if rebinding>=0:
		get_viewport().set_input_as_handled()
		var key: int = event.physical_keycode
		if event.keycode!=KEY_ESCAPE:
			if not prefs.allowed(key) or key in prefs.keys and prefs.keys[rebinding]!=key:
				footer.text = tr("Choose an unused letter. E, F and J are reserved.")
				return
			prefs.keys[rebinding] = key
			apply()
		active_button.text = movement(rebinding)
		rebinding = -1
		footer.text = tr("Select a direction to change its key.")
		return
	if event.keycode not in [KEY_ESCAPE,KEY_F1]: return
	if not desk.visible:
		if not game or game.failing or game.retry_pending or game.player.controls_suspended or game.player.seating or finale.ending: return
		pause_shift()
		if event.keycode==KEY_F1: options("Comfort")
	elif page=="Pause": resume_shift()
	elif page in PAGES: options()
	elif page=="Confirm" and return_to_failure: cancel_confirmation()
	elif page!="Home": back()
	get_viewport().set_input_as_handled()


func canvas(id: String, heading: String, mark := "N O R T H L I N E     /     N I G H T   S H I F T") -> void:
	page = id
	rebinding = -1
	active_button = null
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for child in layout.get_children():
		layout.remove_child(child)
		child.queue_free()
	desk.show()
	$UI/Desk/Station.visible = not game
	var grad := GradientTexture2D.new()
	grad.gradient = Gradient.new()
	grad.gradient.offsets = PackedFloat32Array([0,.34,.75,1])
	var rich := page not in ["Home","Pause"]
	grad.gradient.colors = PackedColorArray([Color("050b0efe"),Color("081014fa" if rich else "081014dd"),Color("0511169b" if rich else "05111633"),Color("050b0e42")])
	$UI/Desk/Shade.texture = grad
	layout.custom_minimum_size = Vector2(520,0)
	line(mark,16,UI.GOLD)
	line(heading,105 if page=="Home" else 68,UI.PAPER,true)
	var rule := ColorRect.new()
	rule.color = Color("bb5b39")
	rule.custom_minimum_size.y = 2
	layout.add_child(rule)
	gap(12)


func gap(height: int) -> void:
	var space := Control.new()
	space.custom_minimum_size.y = height
	layout.add_child(space)


func line(words: String, pixels := 20, color := UI.PAPER, title := false) -> Label:
	var label := Label.new()
	label.text = tr(words) if words else ""
	label.add_theme_font_override("font",UI.TITLE if title else UI.FONT)
	label.add_theme_font_size_override("font_size",pixels)
	label.add_theme_color_override("font_color",color)
	layout.add_child(label)
	return label


func action(words: String, method: Callable) -> Button:
	var b := Button.new()
	b.text = tr(words)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size.y = 44
	b.add_theme_font_override("font",UI.FONT)
	b.add_theme_font_size_override("font_size",23)
	for state: String in ["normal","focus","hover","pressed"]:
		var style := StyleBoxFlat.new()
		style.content_margin_left = 17
		style.bg_color = Color.TRANSPARENT if state=="normal" else Color("243333c0")
		style.border_width_left = 3
		style.border_color = Color.TRANSPARENT if state=="normal" else UI.GOLD
		b.add_theme_stylebox_override(state,style)
		b.add_theme_color_override("font_"+state+"_color",UI.PAPER if state=="normal" else UI.GOLD)
	b.pressed.connect(method)
	layout.add_child(b)
	if not active_button:
		active_button = b
		b.grab_focus()
	return b


func home() -> void:
	clear_world()
	canvas("Home","The Last Shift","N O R T H L I N E     /     2 3 : 5 9")
	snapshot = store.latest()
	if not snapshot.is_empty(): action("Continue",continue_game)
	action("New game",new_game)
	action("Settings",options)
	action("Credits",credits)
	action("Exit game",exit_game)
	gap(18)
	var label := store.notice
	if not label and not snapshot.is_empty():
		label = tr("Last checkpoint    /    ")+tr(Campaign.Text.TASKS[snapshot.step][0])
		if snapshot.step==Campaign.Step.WINDOW and not snapshot.escaped: label = tr("Last checkpoint    /    Power restored")
	footer = line(label,18,UI.GOLD)
	if not $Weather.playing and AudioServer.get_driver_name()!="Dummy": $Weather.play()


func clear_world() -> void:
	get_tree().paused = false
	if world:
		remove_child(world)
		world.queue_free()
		world = null
		game = null
		finale = null
	prefs.dim = 0
	prefs.duck = 0
	prefs.mix()


func credits() -> void:
	clear_world()
	canvas("Credits","The Last Shift","N O R T H L I N E     /     E N D   O F   S H I F T")
	line("A private NORTHLINE production",24)
	line("Development and technical art   /   Codex")
	line("Telephone performance   /   OpenAI Sound")
	gap(12)
	line("Built with Godot Engine   ·   Blender")
	line("Field recordings   /   SoundBible contributors")
	line("Materials and models   /   ambientCG and Poly Haven")
	line("Full credits and licenses in the private build folder.",18,UI.GOLD)
	gap(22)
	action("Main menu",home)
	if not $Weather.playing and AudioServer.get_driver_name()!="Dummy": $Weather.play()


func pause_shift() -> void:
	get_tree().paused = true
	game.shift.hud.hide()
	game.menu.hide()
	game.player.get_node("GameplayHUD").hide()
	canvas("Pause","Shift paused")
	action("Resume",resume_shift)
	action("Settings",options)
	if not store.latest().is_empty(): action("Restart from checkpoint",confirm.bind("Return to the checkpoint?",continue_game))
	action("Restart shift",confirm.bind("Restart the shift?",launch.bind({})))
	action("Main menu",confirm.bind("Leave the station?",home))
	action("Exit game",confirm.bind("Exit game?",exit_game))
	gap(12)
	line("Esc    /    Resume",17,UI.GOLD)


func resume_shift() -> void:
	desk.hide()
	game.shift.hud.show()
	game.menu.show()
	game.player.get_node("GameplayHUD").visible = not game.player.shelter
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func back() -> void:
	if game: pause_shift()
	else: home()


func confirm(heading: String, method: Callable) -> void:
	return_to_failure = game!=null and game.failing
	canvas("Confirm",heading)
	callback = method
	line("A new shift replaces your saved progress." if heading in ["Restart the shift?","Start a new game?"] else "Changes since the last checkpoint will be lost.")
	gap(20)
	action("Cancel",cancel_confirmation)
	action("Confirm",callback)


func cancel_confirmation() -> void:
	if return_to_failure:
		desk.hide()
		game.menu.retry.grab_focus()
	else: back()


func new_game() -> void:
	if not snapshot.is_empty(): confirm("Start a new game?",launch.bind({}))
	else: launch({})


func continue_game() -> void:
	var data := store.latest()
	if data.is_empty():
		back()
		line("No intact checkpoint could be loaded.",18,UI.GOLD)
		return
	launch(data)


func launch(data: Dictionary) -> void:
	if busy: return
	busy = true
	pending = data
	canvas("Loading","Northline")
	line("Opening the station…" if data.is_empty() else "Restoring checkpoint…",21,UI.GOLD)
	await get_tree().process_frame
	await get_tree().process_frame
	clear_world()
	$Weather.stop()
	load_mark = Time.get_ticks_usec()
	var packed := load(WORLD) as PackedScene
	if not packed:
		busy = false
		home()
		footer.text = tr("Could not load station data.")
		return
	world = packed.instantiate()
	game = world.get_node("Survival")
	finale = world.get_node("Finale")
	finale.store = store
	finale.resume = pending
	finale.completed.connect(credits,CONNECT_DEFERRED)
	add_child(world)
	game.menu.restart.pressed.disconnect(game.restart)
	game.menu.restart.pressed.connect(confirm.bind("Restart the shift?",launch.bind({})))
	prefs.apply(get_window(),game)
	# Submit the first real journal layout behind the opaque loading image.
	# The world stays paused so a restored pursuit cannot advance during warmup.
	if DisplayServer.get_name()!="headless":
		get_tree().paused = true
		var journal: Control = game.shift.journal
		journal.open(game.shift)
		journal._entrance.kill()
		journal._fade.kill()
		journal.modulate.a = 1
		journal.content.modulate.a = 1
		await RenderingServer.frame_post_draw
		journal.hide()
		get_tree().paused = false
	if data.is_empty(): finale.save_point()
	desk.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	busy = false


func options(section := "") -> void:
	if section.is_empty():
		canvas("Settings","Settings")
		for id: String in PAGES: action(id,options.bind(id))
		action("Back",back)
		footer = line("Changes save automatically.",18,UI.GOLD)
		return
	canvas(section,section)
	for option: String in PAGES[section]:
		var b := action(value_text(option),adjust.bind(option,1))
		b.gui_input.connect(arrows.bind(option,b))
		b.pressed.connect(refresh.bind(option,b))
	if section=="Controls":
		for i in 4: action(movement(i),rebind.bind(i))
		line("Shift   Sprint       Ctrl   Crouch       E   Interact / hide",19)
		line("F   Flashlight       J   Journal       Tab   Objective",19)
		line("Esc   Pause / close       F1   Settings       Space   Hang up",19)
	action("Back",options)
	footer = line("Left / Right    Adjust        Enter    Next value",17,UI.GOLD)
	if section=="Controls": footer.text = tr("Select a direction to change its key.")
	if section=="Picture": line("Resolution applies in windowed mode.",17)


func movement(i: int) -> String:
	return tr(MOVES[i])+"     /     "+OS.get_keycode_string(prefs.keys[i])


func rebind(i: int) -> void:
	rebinding = i
	active_button = layout.get_child(5+i)
	active_button.text = tr("Press a letter…")
	footer.text = tr("Esc    Cancel")


func value_text(option: String) -> String:
	var value: int = prefs.settings[option]
	var words := "%d%%"%value
	if option in Preferences.CHOICES: words = tr(Preferences.CHOICES[option][value])
	elif option=="Sensitivity": words = "%.2f° / px"%(value*.01)
	return tr(option)+"     /     "+words


func arrows(event: InputEvent, option: String, b: Button) -> void:
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		b.accept_event()
		adjust(option,-1 if event.is_action_pressed("ui_left") else 1)
		refresh(option,b)


func refresh(option: String, b: Button) -> void:
	b.text = value_text(option)


func adjust(option: String, direction: int) -> void:
	var low := 1 if option=="Sensitivity" else 0
	var inc := 5 if prefs.maximum(option)==100 else 1
	var value: int = prefs.settings[option]+inc*direction
	if value>prefs.maximum(option): value = low
	elif value<low: value = prefs.maximum(option)
	prefs.settings[option] = value
	if option in ["Resolution","Display","VSync"]: prefs.display(get_window())
	apply()


func apply() -> void:
	prefs.apply(get_window(),game)
	if not prefs.save(): footer.text = tr("Could not save settings.")
