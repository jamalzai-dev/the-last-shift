extends CanvasLayer
const FONT := preload("res://assets/fonts/SourceSans3-Semibold.ttf")
const TITLE := preload("res://assets/fonts/BebasNeue-Regular.ttf")
const PREFS := "user://northline_comfort.cfg"
const GOLD := Color("efbf74")
const PAPER := Color("ede8d9")
var game: Node3D
var shade := ColorRect.new()
var failure := VBoxContainer.new()
var settings := VBoxContainer.new()
var retry: Button
var restart: Button
var flash: Button
var quiet: Button
var still: Button
var captions: Button
var volume := HSlider.new()
var message := Label.new()
var duration := 0.0
var prefs := ConfigFile.new()
var original_db: float
var base_fov: float
var persistence := true


func bind(host: Node3D) -> void:
	layer = 40
	game = host
	process_mode = Node.PROCESS_MODE_ALWAYS
	original_db = AudioServer.get_bus_volume_db(0)
	base_fov = game.player.sprint_fov_increase
	var base := Control.new()
	base.theme = preload("res://scenes/ui/gameplay_theme.tres")
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.color = Color("050a0b00")
	for panel: VBoxContainer in [settings,failure]:
		var centre := CenterContainer.new()
		base.add_child(centre)
		centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
		centre.add_child(panel)
		panel.custom_minimum_size.x = 436
		panel.add_theme_constant_override("separation",9)
		panel.hide()
		line(panel,"N O R T H L I N E      /      N I G H T   S H I F T",16,GOLD)
		var rule := ColorRect.new()
		rule.custom_minimum_size.y = 2
		rule.color = GOLD
		panel.add_child(rule)
	line(failure,"Signal lost",82,PAPER,true)
	line(failure,"Last checkpoint     /     Power restored",22)
	space(failure)
	retry = button(failure,"Retry from checkpoint")
	restart = button(failure,"Restart shift")
	retry.pressed.connect(game.retry)
	restart.pressed.connect(game.restart)
	line(settings,"Comfort",58,PAPER,true)
	flash = option("Reduced flashing",game.director.reduced_flashing)
	quiet = option("Quieter scares",game.director.quiet_stings)
	still = option("Reduced camera motion",not game.player.camera_motion_enabled)
	captions = option("Dialogue subtitles",true)
	var level := line(settings,"Game volume",19)
	settings.add_child(volume)
	volume.custom_minimum_size.y = 26
	volume.step = 5
	volume.value_changed.connect(func(value: float) -> void:
		level.text="Game volume       %d%%"%value
		AudioServer.set_bus_volume_db(0,original_db+linear_to_db(maxf(.0001,value*.01))))
	space(settings)
	button(settings,"Resume shift").pressed.connect(close)
	line(settings,"F1    /    Comfort                     Esc    /    Resume",17,GOLD)
	base.add_child(message)
	message.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	message.position = Vector2(-389,-98)
	message.grow_horizontal = Control.GROW_DIRECTION_BOTH
	message.offset_left = -389
	message.offset_right = 389
	message.offset_top = -97
	message.offset_bottom = -53
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message.theme_type_variation = &"Objective"
	message.add_theme_font_override("font",FONT)
	message.add_theme_font_size_override("font_size",22)
	message.add_theme_color_override("font_color",PAPER)
	message.add_theme_color_override("font_outline_color",Color("0b1113e7"))
	message.add_theme_constant_override("outline_size",5)
	if persistence and FileAccess.file_exists(PREFS): prefs.load(PREFS)
	for opt in [flash,quiet,still,captions]:
		opt.button_pressed = prefs.get_value("comfort",opt.name,opt.button_pressed)
	volume.value = prefs.get_value("comfort","volume",100)
	apply()


func space(box: Control) -> void:
	var gap := Control.new()
	gap.custom_minimum_size.y = 12
	box.add_child(gap)


func line(box: Control, words: String, size: int, ink := PAPER, display := false) -> Label:
	var text := Label.new()
	text.text = tr(words)
	text.add_theme_font_override("font",TITLE if display else FONT)
	text.add_theme_font_size_override("font_size",size)
	text.add_theme_color_override("font_color",ink)
	box.add_child(text)
	return text


func button(box: Control, words: String) -> Button:
	var b := Button.new()
	box.add_child(b)
	b.text = tr(words)
	b.custom_minimum_size.y = 49
	b.add_theme_font_override("font",FONT)
	b.add_theme_font_size_override("font_size",22)
	for key: String in ["normal","hover","pressed","focus","hover_pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("162222") if key=="normal" else Color("2c3938")
		style.border_color = GOLD if key!="normal" else Color("46534d")
		style.border_width_left = 4
		if key=="focus":
			style.draw_center = false
			style.set_border_width_all(2)
		b.add_theme_stylebox_override(key,style)
		b.add_theme_color_override("font_"+key+"_color",PAPER if key=="normal" else GOLD)
	return b


func option(words: String, enabled: bool) -> Button:
	var b := button(settings,words)
	b.name = words.replace(" ","_")
	b.toggle_mode = true
	b.toggled.connect(func(value: bool) -> void:
		b.text=tr(words)+("      /      On" if value else "      /      Off")
		if is_instance_valid(captions): apply())
	b.text = tr(words)+"      /      Off"
	b.button_pressed = enabled
	return b


func apply() -> void:
	game.director.reduced_flashing = flash.button_pressed
	game.director.quiet_stings = quiet.button_pressed
	game.player.camera_motion_enabled = not still.button_pressed
	game.player.sprint_fov_increase = 0 if still.button_pressed else base_fov
	game.shift.hud.speech.modulate.a = 1 if captions.button_pressed else 0


func _input(event: InputEvent) -> void:
	var f1: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F1
	if failure.visible or game.failing: return
	if settings.visible:
		if f1 or event.is_action_pressed("ui_cancel"):
			close()
			get_viewport().set_input_as_handled()
	elif f1 and not game.player.controls_suspended and not game.player.seating:
		game.shift._suspend()
		get_tree().paused = true
		shade.color.a = .94
		settings.show()
		message.hide()
		flash.grab_focus()
		get_viewport().set_input_as_handled()


func close() -> void:
	if not settings.visible: return
	settings.hide()
	shade.color.a = 0
	message.show()
	game.shift._restore()
	get_tree().paused = false
	if not persistence: return
	for opt in [flash,quiet,still,captions]:
		prefs.set_value("comfort",opt.name,opt.button_pressed)
	prefs.set_value("comfort","volume",volume.value)
	if prefs.save(PREFS)!=OK: hint("Could not save comfort preferences.")


func hint(words: String, seconds := 3.0) -> void:
	message.text = tr(words) if words else ""
	duration = seconds
	message.modulate.a = 1


func _process(delta: float) -> void:
	if get_tree().paused: return
	duration = maxf(0,duration-delta)
	message.modulate.a = minf(1,duration*3)
	if duration==0 and game.player.shelter and not game.player.seating and not game.failing:
		hint("E    /    Step out",3600)


func _exit_tree() -> void:
	if settings.visible: get_tree().paused = false
	AudioServer.set_bus_volume_db(0,original_db)
