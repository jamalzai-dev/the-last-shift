extends "res://tools/station_review.gd"
## Run at real speed for playback and timing. Optional -- shots saves to user://.
const Text := preload("res://scripts/narrative/shift_text.gd")
const Step := Text.Step
var shift: Node
var ui: CanvasLayer
var cue: AudioStreamPlayer3D
var cues: Array[StringName] = []
var live := AudioServer.get_driver_name() != "Dummy"
var graphical := DisplayServer.get_name() != "headless"
var shots := "shots" in OS.get_cmdline_user_args()
var measured := "measure" in OS.get_cmdline_user_args()
var peaks: Dictionary[StringName, float] = {}
var frames: Array[float] = []
var last := 0


func run() -> void:
	root.unfocusable = true
	setup()
	# Aim is scripted. Ignore the desktop mouse during unfocused traversal.
	player.set_process_unhandled_input(false)
	shift = scene.get_node("Shift")
	ui = shift.hud
	cue = scene.get_node("Audio/Cue")
	torch = cam.get_node("Flashlight")
	shift.cue_started.connect(func(id: StringName) -> void: cues.append(id))
	if live:
		process_frame.connect(_meter)
	if graphical:
		print(root.size, " ", RenderingServer.get_video_adapter_name(), " ", AudioServer.get_driver_name())
		if measured:
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	await ticks(70)
	if graphical and not shots:
		RenderingServer.frame_post_draw.connect(_frame)
	await routine()
	if failures == 0:
		await call_and_failure()
	if graphical and not shots:
		RenderingServer.frame_post_draw.disconnect(_frame)
		frames.sort()
		print("Route s=", frames.reduce(func(a: float, b: float) -> float: return a + b, 0.0) / 1000,
			" frames=", frames.size(), " p95=", frames[int(frames.size() * 0.95)],
			" p99=", frames[int(frames.size() * 0.99)], " max=", frames.back())
	if live:
		process_frame.disconnect(_meter)
		print("Horror bus peaks ", peaks)
		for id: StringName in [&"knocks", &"ring", &"strides"]:
			check(peaks.get(id, -200.0) > -70.0, "mixed " + id)
	var old: WeakRef = weakref(shift)
	await release_station()
	setup()
	await ticks(15)
	var fresh: Node = scene.get_node("Shift")
	check(old.get_ref() == null and fresh.step == Step.READ and fresh.carton.visible
		and fresh.inventory.items().is_empty() and fresh.pickup.visible and not fresh.journal.visible
		and fresh.documents.is_empty() and fresh.clues.is_empty() and fresh.clock.is_stopped() and not fresh.hud.note.visible and not fresh.hud.subtitle.visible
		and not fresh.breaker.visible and fresh.dairy.top_row.visible_instance_count == fresh.dairy.top_start
		and not scene.get_node("Audio/Cue").playing and scene.get_node("Storage/Switch").powered, "restart")
	await release_station()
	print("DONE errors=", failures)
	quit(failures)


func _meter() -> void:
	if cues.is_empty() or not cue.playing:
		return
	var id: StringName = cues.back()
	var bus := AudioServer.get_bus_index(&"Horror")
	var peak := maxf(AudioServer.get_bus_peak_volume_left_db(bus, 0), AudioServer.get_bus_peak_volume_right_db(bus, 0))
	peaks[id] = maxf(peak, peaks.get(id, -200.0))


func _frame() -> void:
	var now := Time.get_ticks_usec()
	if last:
		frames.append(float(now - last) / 1000)
	last = now


func snap(label: String) -> void:
	if shots and graphical:
		await RenderingServer.frame_post_draw
		var path := "user://shift-" + label + ".png"
		print(ProjectSettings.globalize_path(path))
		root.get_texture().get_image().save_png(path)


func walk_to(goal: Vector3) -> void:
	await super.walk_to(goal)
	print("Stopped at ", player.position, " error m=", player.position.distance_to(goal),
			" grounded=", player.is_on_floor())


func use(at: Vector3, action: String) -> void:
	aim(at)
	await ticks(8)
	check(ray.shown_action == action, action + " hit " + str(ray.get_collider()))
	await press(KEY_E)


func routine() -> void:
	var paper := Vector3(4.69, 1.09, 0.098)
	await snap("start")
	await use(Vector3(4.24, 1.15, 0.09), "")
	check(shift.step == Step.READ and not cue.playing, "early phone")
	await use(paper, "Read checklist")
	await press(KEY_F)
	Input.action_press("move_forward")
	await ticks(18)
	Input.action_release("move_forward")
	check(ui.note.visible and not hud.visible and not torch.visible and player.ground_speed == 0
		and not ray.gameplay_input_enabled, "modal blocks walk, torch and reticle")
	await snap("note")
	await press(KEY_ESCAPE)
	check(shift.step == Step.COLLECT and hud.visible and ray.accepts_gameplay_input(), "close and restore")
	await use(paper, "Read checklist")
	await press(KEY_E)
	ui.notice.hide()
	await press(KEY_TAB)
	check(shift.step == Step.COLLECT and ui.notice.visible, "reread and Tab")
	await walk_to(Vector3(4.83, 0, -3.85))
	await walk_to(Vector3(0, 0, -3.85))
	await walk_to(Vector3(-3.3, 0, -3.85))
	await use(Vector3(-3.3, 1.5, -4.6), "Open door")
	await ticks(64)
	await walk_to(Vector3(-3.3, 0, -6.9))
	await use(Vector3(-4.166, 1.3, -8.39), "")
	await use(Vector3(-4.86, 0.53, -7.52), "Take milk box")
	check(shift.step == Step.STOCK and not shift.carton.visible and
			shift.carton.get_node("CollisionShape3D").disabled, "single box")
	await walk_to(Vector3(-3.3, 0, -3.85))
	await walk_to(Vector3(2.23, 0, -3.85))
	await walk_to(Vector3(2.23, 0, -0.36))
	var bay := Vector3(1.45, 1.37, -0.33)
	aim(bay)
	await ticks(15)
	await snap("empty")
	await use(bay, "Restock milk")
	await press(KEY_E)
	await ticks(90)
	var batch: MultiMesh = shift.dairy.top_row
	check(shift.step == Step.CHECK and batch.visible_instance_count == batch.instance_count
			and shift.dairy.top_start < batch.instance_count, "milk restored once")
	await snap("stock")
	await walk_to(Vector3(2.23, 0, -3.85))
	await walk_to(Vector3(-3.3, 0, -3.85))
	await walk_to(Vector3(-3.3, 0, -6.9))
	await use(Vector3(-4.166, 1.3, -8.39), "Check delivery")
	check(ui.note.visible and ui.get_node("Layout/Note/Slip").visible, "back delivery slip")
	await snap("slip")
	await press(KEY_E)
	await press(KEY_E)
	check(shift.step == Step.CHECK and cues.is_empty(), "distinct cartons required")
	await walk_to(Vector3(-2.42, 0, -6.9))
	await use(Vector3(-1.125, 0.79, -7.25), "Check delivery")
	check(ui.note.visible and cues.is_empty(), "knock waits for inspection")
	await press(KEY_ESCAPE)
	check(shift.step == Step.LOG and cues.count(&"knocks") == 1 and cue.position.z > 4, "storefront knock")
	await walk_to(Vector3(-2.42, 0, -5.98))
	await use(Vector3(-2.39, 1.43, -4.754), "Turn light off")
	await walk_to(Vector3(-3.3, 0, -5.98))
	await walk_to(Vector3(-3.3, 0, -3.85))
	await walk_to(Vector3(0, 0, -3.85))
	await walk_to(Vector3(4.83, 0, -3.85))
	await walk_to(Vector3(4.83, 0, -1.65))
	await use(Vector3(3.34, 1.35, -1.43), "Record deliveries")
	check(shift.step == Step.WAIT and shift.documents.size() == 3
			and shift.clues == [Text.Clue.KNOCK], "till and discoveries")


func call_and_failure() -> void:
	await ticks(409)
	check(shift.step == Step.ANSWER and cue.position.is_equal_approx(shift.phone.position)
			and (not live or cue.playing), "ring at checkout")
	await ticks(312)
	check(not live or cues.count(&"ring") == 2, "ring repeats")
	await use(Vector3(4.24, 1.15, 0.09), "Answer phone")
	await press(KEY_E)
	check(not cue.playing and shift.step == Step.LISTEN, "answer once")
	key(true, KEY_J)
	key(false, KEY_J)
	check(not shift.journal.visible and Text.Clue.WARNING not in shift.clues, "call gate")
	aim(Vector3(0, 1.5, 4.6))
	for i in Text.LINES.size():
		await ticks(roundi(Text.PAUSES[i] * 60) - 24)
		check(not ui.subtitle.visible, "pause " + str(i))
		await ticks(24)
		check(ui.subtitle.visible and ui.subtitle.text == Text.LINES[i], "line " + str(i))
		if i == 2:
			await snap("call")
		if i == Text.LINES.size() - 1:
			await press(KEY_TAB)
			check(ui.notice.visible, "recall during final line")
			await ticks(roundi(Text.DURATIONS[i] * 60) - 4)
		else:
			await ticks(roundi(Text.DURATIONS[i] * 60))
	check(not ui.notice.visible, "no stale call objective")
	check(shift.step == Step.SILENCE and not ui.subtitle.visible and scene.get_node("Shop/Lighting/EastFront").visible, "silence before trip")
	check(Text.Clue.WARNING in shift.clues and Text.Clue.BLACKOUT not in shift.clues, "warning recorded after call")
	await ticks(510)
	await press(KEY_TAB)
	check(ui.task.text.contains("flashlight") and Text.Clue.BLACKOUT in shift.clues, "blackout Tab")
	check(shift.step == Step.OPEN and scene.rain.visible, "blackout and rain")
	for circuit in scene.CIRCUITS:
		scene.set_power(circuit, true)
		for item in get_nodes_in_group(circuit):
			if item is Light3D:
				check(not item.visible, str(item.name) + " off")
			elif item is MeshInstance3D:
				check(not item.get_active_material(0).emission_enabled, str(item.name) + " dark")
	check(scene.wet.get_shader_parameter("signage") == 0 and scene.wet.get_shader_parameter("canopy") == 0, "reflections")
	if live:
		for id: String in ["Shop", "Cooler", "Checkout", "Storage", "Cabinet"]:
			check(not scene.get_node("Audio/" + id).playing, id + " stopped")
		check(scene.get_node("Audio/Interior").playing and scene.get_node("Audio/Wind").playing, "weather")
	await snap("outage")
	await press(KEY_F)
	check(torch.visible, "torch available")
	await walk_to(Vector3(4.83, 0, -3.85))
	await walk_to(Vector3(3.3, 0, -3.85))
	await use(Vector3(3.3, 1.5, -4.6), "Open door")
	await ticks(64)
	await walk_to(Vector3(3.3, 0, -6.1))
	await use(Vector3(4.21, 1.43, -4.754), "No power")
	check(not scene.get_node("Utility/Switch").powered, "no switch bypass")
	await walk_to(Vector3(3.3, 0, -7.54))
	var panel := Vector3(3.29, 1.51, -8.55)
	await use(panel, "Open cabinet")
	await press(KEY_E)
	check(shift.step == Step.OPEN, "ignore E during swing")
	await ticks(55)
	check(shift.step == Step.RESET and shift.door.rotation.y < -1.6, "hinged mesh")
	await snap("breaker")
	if measured and graphical:
		await sample("cabinet")
	await use(panel, "Reset main breaker")
	await press(KEY_E)
	await ticks(145)
	check(shift.step == Step.RESTORED and not shift.breaker.visible and is_zero_approx(shift.door.rotation.y)
			and scene.get_node("Utility/Switch").powered and not scene.get_node("Storage/Switch").powered
			and scene.wet.get_shader_parameter("canopy") == 1 and scene.wet.get_shader_parameter("signage") == 1, "restore previous states")
	if live:
		for id: String in ["Shop", "Cooler", "Checkout", "Cabinet"]:
			check(scene.get_node("Audio/" + id).playing, id + " resumed")
		check(not scene.get_node("Audio/Storage").playing, "storage stays silent")
	await ticks(150)
	check(shift.step == Step.FOOTSTEPS and cues.count(&"strides") == 1, "footsteps once")
	check(shift.clues.size() == 4 and shift.clues.back() == Text.Clue.STEPS, "footsteps recorded")
	await ticks(380)
	check(shift.step == Step.FIND and shift.inventory.items().is_empty(), "discovery begins")
	await use(Vector3(3.77, 1.56, -8.695), "Read memo")
	check(ui.note.visible and Text.Document.MEMO in shift.documents, "memo discovered")
	await press(KEY_ESCAPE)
	await press(KEY_TAB)
	check(ui.task.text.contains("delivery box"), "memo updates Tab")
	await walk_to(Vector3(3.3, 0, -3.85))
	await walk_to(Vector3(-3.3, 0, -3.85))
	await walk_to(Vector3(-3.3, 0, -6.5))
	await walk_to(Vector3(-2.18, 0, -7.2))
	await use(shift.pickup.position, "Pick up key")
	await press(KEY_E)
	check(shift.inventory.owns(&"spare_key") and shift.inventory.items().size() == 1
			and not shift.pickup.visible and ray.target == null, "key collected once")
	await ticks(245)
	check(ui.get_node("Layout/Notice/Title").text == "Open the staff locker", "toast gives way to locker")
	await press(KEY_J)
	check(shift.journal.visible and not ui.notice.visible, "journal after pickup")
	await press(KEY_ESCAPE)
	await press(KEY_TAB)
	await ticks(25)
	await snap("locker-task")
	check(shift.step == Step.LOCKER and ui.notice.visible and shift.clock.is_stopped()
			and cues.count(&"knocks") == 1 and cues.count(&"strides") == 1, "maintenance handoff")
	if measured and graphical:
		aim(Vector3(3.3, 1.6, -3.5))
		await sample("restored")
