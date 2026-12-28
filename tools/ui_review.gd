extends "res://tools/station_review.gd"
## UI stress cases and preview captures. Full movement and timing live in shift_review.
const Text := preload("res://scripts/narrative/shift_text.gd")
const Step := Text.Step
const OUT := "res://reviews/task010_2/"
var ui: CanvasLayer
var shift: Node
var glyphs := {}
var snapshots := "shots" in OS.get_cmdline_user_args()


func run() -> void:
	root.unfocusable = true
	setup()
	player.set_process_unhandled_input(false)
	shift = scene.get_node("Shift")
	ui = shift.hud
	await ticks(32)
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	print(root.size)
	# With canvas_items stretch the texture reports logical units. Check actual pixels.
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().get_size() == root.size, "native output")
	check(ui.task.get_theme_font("font").font_name == "Source Sans 3", "body font")
	check(ui.get_node("Layout/Notice/Title").get_theme_font("font").base_font.font_name == "Bebas Neue", "heading font")
	await inspect("opening")
	aim(Vector3(4.8, 3, -1.7))
	await ticks(12)
	await inspect("bright")
	aim(Vector3(0, 1.5, 4.6))
	await press(KEY_TAB)
	await ticks(23)
	check(ui.get_node("Layout/Notice/Kind").text == "CURRENT OBJECTIVE", "recall")
	await inspect("current")
	aim(Vector3(4.69, 1.09, 0.098))
	await ticks(16)
	await press(KEY_E)
	await ticks(16)
	check(ui.note.visible and not ray.gameplay_input_enabled and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "note gate")
	await inspect("clipboard")
	await press(KEY_ESCAPE)
	await ticks(24)
	check(not ui.note.visible and ray.accepts_gameplay_input(), "gate restored")
	await inspect("completed")
	check(ui.get_node("Layout/Notice/Foot/Done").visible and not ui.get_node("Layout/Notice/Foot/Done").text.is_empty(), "completion")
	await press(KEY_TAB)
	await ticks(20)
	await inspect("recalled")
	check(not ui.get_node("Layout/Notice/Foot/Done").visible and ui.get_node("Layout/Notice/Foot/Done").text.is_empty(), "no stale completion")
	for step: int in Text.TASKS:
		var chapter := 0 if step < Step.ANSWER else (1 if step < Step.OPEN else 2)
		ui.objective(chapter, Text.TASKS[step][0], Text.TASKS[step][1], "Both deliveries checked", false, step)
		await ticks(2)
		await inspect("task " + str(step), false)
		if step == Step.LOG:
			await ticks(18)
			await inspect("new")
		check(ui.get_node("Layout/Notice/Title").text == Text.TASKS[step][0], "task " + str(step))
	# Direct document previews follow the controller’s modal HUD gate.
	hud.hide()
	ui.show_document(Text.Document.CHECKLIST, Step.LOG)
	await ticks(12)
	await inspect("checked")
	check(ui.get_node("Layout/Note/Sheet").checked == 3, "reopened checklist marks")
	for back: bool in [true, false]:
		ui.show_document(Text.Document.BACK if back else Text.Document.SIDE, Step.CHECK)
		await ticks(13)
		await inspect("delivery" if back else "side")
	ui.close_document()
	hud.show()
	aim(Vector3(0, 1.5, 4.6))
	await ticks(18)
	for words: String in Text.LINES:
		ui.line(words)
		await ticks(6)
		await inspect("phone", words == Text.LINES[2])
	ui.line(Text.LINES[2])
	aim(Vector3(0, 3.6, 4.6))
	await ticks(6)
	await inspect("window_call")
	aim(Vector3(4.8, 3, -1.7))
	await ticks(6)
	await inspect("bright_call")
	aim(Vector3(-3.3, 1.5, -4.6))
	await stand(Vector3(-3.3, 0, -3.55), Vector3(-3.3, 1.5, -4.6))
	var door: Node = scene.get_node("Shop/Shell/StorageDoor")
	door.lock()
	await ticks(16)
	check(not ray.shown_key and not hud.get_node("Layout/Prompt/Row/Key").visible, "locked state hides key")
	await inspect("locked")
	door.unlock()
	ui.line("")
	scene.cut_supply()
	await stand(Vector3(4.21, 0, -5.95), Vector3(4.21, 1.43, -4.754))
	await ticks(15)
	check(not ray.target and not ray.shown_key and hud.action.text == "No power", "outage status")
	await inspect("unavailable")
	await stand(Vector3(3.3, 0, -3.55), Vector3(3.3, 1.5, -4.6))
	await ticks(14)
	check(ray.shown_key and hud.action.text == "Open door", "valid prompt")
	ui.objective(2, Text.TASKS[Step.OPEN][0], Text.TASKS[Step.OPEN][1], "", false, Step.OPEN)
	await ticks(18)
	await inspect("dark")
	ui.line(Text.LINES[2])
	await ticks(6)
	await inspect("dark_call")
	ui.line("")
	ui.objective(0, "Test", "Test", "", false, Step.READ)
	await ticks(550)
	check(not ui.notice.visible, "notice dismissed")
	print("Glyphs checked ", glyphs.size())
	await release_station()
	print("DONE errors=", failures)
	quit(failures)


func inspect(id: String, save := true) -> void:
	await RenderingServer.frame_post_draw
	var boxes: Array[Rect2] = []
	var paths: Array[NodePath] = []
	var bounds := root.get_visible_rect()
	if ui.speech.visible:
		var panel: Rect2 = ui.speech.get_global_rect()
		check(bounds.encloses(panel) and (not hud.prompt.visible or not panel.intersects(hud.prompt.get_global_rect())), "caption safe")
	for layer: CanvasLayer in [hud, ui]:
		for label: Label in layer.find_children("*", "Label", true, false):
			if not layer.visible or not label.is_visible_in_tree() or label.text.is_empty():
				continue
			var font := label.get_theme_font("font")
			for i in label.text.length():
				var code := label.text.unicode_at(i)
				if code < 32 or glyphs.has([font, code]):
					continue
				glyphs[[font, code]] = true
				if not font.has_char(code):
					check(false, "missing glyph " + str(code) + " " + font.font_name)
			var box := label.get_global_rect().grow(-1)
			if not bounds.encloses(box):
				check(false, id + " viewport " + str(label.get_path()) + str(box))
			if label.get_parent().name in [&"Sheet", &"Slip", &"Notice"] and not label.get_parent().get_global_rect().encloses(box):
				check(false, id + " outside paper or objective " + str(label.name) + str(box))
			for j in boxes.size():
				if box.intersects(boxes[j]):
					check(false, id + " overlap " + str(paths[j]) + " / " + str(label.get_path()))
			boxes.append(box)
			paths.append(label.get_path())
	if save and "sizes" in OS.get_cmdline_user_args() and id in ["completed", "clipboard", "locked", "bright", "dark"]:
		var path := "user://cinema-%d-%s.png" % [root.size.x, id]
		check(root.get_texture().get_image().save_png(path) == OK, path)
	if snapshots and save and id in ["opening", "current", "new", "recalled", "bright",
			"completed", "phone", "window_call", "bright_call", "dark", "dark_call", "locked"]:
		check(root.get_texture().get_image().save_png(OUT + id + ".png") == OK, id)
