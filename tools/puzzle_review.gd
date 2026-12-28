extends "res://tools/journal_review.gd"
## Stage the search after the timed route, then repeat before any story events.
const LOCKER := Vector3(-2.8, 1.37, -8.17)
const BOX := Vector3(-2.125, 1.105, -8.273)
const TAG := Vector3(-3.2, 0.945, 14.135)
const VENT := Vector3(5.94, 1.51, -1.63)
var search: Node
var wheels: Control
var graphical := DisplayServer.get_name() != "headless"
var measure := "measure" in OS.get_cmdline_user_args()


func start() -> void:
	setup(true)
	shift = scene.get_node("Shift")
	search = shift.search
	wheels = search.wheels
	journal = shift.journal
	ui = shift.hud
	torch = cam.get_node("Flashlight")
	await ticks(28)


func run() -> void:
	root.unfocusable = true
	await start()
	if graphical:
		print(root.size, " Device ", RenderingServer.get_video_adapter_name())
		if measure:
			RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	await discoveries()
	await stand(Vector3(-2.79, 0, -7.03), LOCKER)
	check(ray.target == search.key_lock and not ray.shown_key and ray.shown_action.contains("key"), "locked leaf blocks note")
	await press(KEY_E)
	check(search.locker.locked and search.key_lock.locked, "missing key")
	await stand(Vector3(-1.88, 0, -7.18), shift.pickup.position)
	await press(KEY_E)
	await press(KEY_TAB)
	check(shift.step == Step.LOCKER and ui.task.text.contains("spare key"), "key handoff and recall")
	await stand(Vector3(4.89, 0, -1.6), VENT)
	await press(KEY_E)
	check(search.screws.locked and ray.shown_action.contains("need a screwdriver"), "wrong item")
	await stand(Vector3(-2.8, 0, -7.08), LOCKER)
	await shot("locker")
	await press(KEY_E)
	await ticks(60)
	check(shift.step == Step.CODE and shift.inventory.owns(&"spare_key") and ray.target == search.note
		and search.locker.state == search.locker.State.OPEN, "spare retained, clear swing and note hit")
	await shot("inside")
	await press(KEY_E)
	check(ui.note.visible and Text.Document.MAINTENANCE in shift.documents, "maintenance discovered")
	await shot("rule")
	await press(KEY_ESCAPE)
	check(ui.task.text.contains("yellow") and Text.Clue.PUMP not in shift.clues, "no tag spoiler")
	await stand(Vector3(-2.15, 0, 14.135), TAG)
	await shot("tag")
	await press(KEY_E)
	await press(KEY_E)
	check(shift.step == Step.BOX and shift.clues.count(Text.Clue.PUMP) == 1 and shift.clues.count(Text.Clue.LOCKER) == 1, "two clues once")
	await press(KEY_J)
	await tab(3)
	await shot("evidence")
	await press(KEY_ESCAPE)
	await open_case()
	await press(KEY_J)
	await press(KEY_F)
	await press(KEY_E)
	check(not journal.visible and not torch.visible and not ray.accepts_gameplay_input() and player.controls_suspended and not hud.visible, "modal gates")
	await press(KEY_H)
	var hint: String = wheels.feedback
	await press(KEY_H)
	check(hint != wheels.feedback and wheels.feedback.contains("tag"), "progressive hints")
	await press(KEY_ESCAPE)
	check(not wheels.visible and ray.accepts_gameplay_input() and hud.visible, "cancel restores capture")
	await press(KEY_E)
	await press(KEY_LEFT)
	await press(KEY_DOWN)
	check(wheels.selected == 2 and wheels.digits[2] == 9, "wrap selection and digit")
	await press(KEY_ENTER)
	check(wheels.visible and search.code_lock.locked and not wheels.feedback.is_empty() and not search.tool.visible, "wrong attempt")
	await shot("wrong")
	click(wheels.size / 2 + Vector2(124, -94))
	await ticks(10)
	check(wheels.digits[2] == 0, "mouse wheel button")
	await press(KEY_RIGHT)
	await press(KEY_RIGHT)
	await press(KEY_UP)
	await press(KEY_UP)
	await shot("lock")
	check(root.get_visible_rect().encloses(Rect2(wheels.size / 2 - Vector2(306, 268), Vector2(612, 494))), "lock fits canvas")
	await press(KEY_RIGHT)
	await press(KEY_7)
	click(wheels.size / 2 + wheels.UNLOCK.get_center())
	await ticks(48)
	check(not wheels.visible and ray.accepts_gameplay_input() and shift.step == Step.TOOL, "027 mouse confirm and restore")
	await take_tool()
	await message()
	await press(KEY_TAB)
	check(shift.step == Step.WINDOW and ui.notice.visible, "forecourt handoff after reading")
	await stand(Vector3(-1.52, 0, 3.56), Vector3(-1.52, 1.4, 12.28))
	await ticks(145)
	check(shift.step == Step.RETURN, "window after maintenance")
	await stand(Vector3(-3.3, 0, -3.55), Vector3(-3.3, 1.4, -4.6))
	await ticks(110)
	await press(KEY_TAB)
	check(shift.step == Step.LIMIT and ui.notice.visible, "preview endpoint after returning")
	await press(KEY_J)
	await ticks(15)
	check(journal.content.get_child(-1).get_child_count() == Text.OBJECTIVES.size(),
		"all completed tasks at preview")
	await shot("complete")
	await tab(1)
	var scroll: ScrollContainer = journal.content.get_child(0)
	await shot("items")
	check(scroll.get_child(0).size.y <= scroll.size.y, "both items fit without scrolling")
	await tab(2)
	await shot("papers")
	var last: Button = journal.content.get_child(-1)
	last.grab_focus()
	await press(KEY_ENTER)
	check(ui.note.visible, "review hidden letter")
	await press(KEY_ESCAPE)
	check(last.has_focus(), "return to letter entry")
	await press(KEY_J)
	await release_station()
	await start()
	check(search.screws.locked and search.key_lock.locked and search.locker.locked and search.code_lock.locked
		and wheels.digits == [0,0,0] and not wheels.visible and not search.tool.visible and shift.inventory.items().is_empty()
		and shift.documents.is_empty() and shift.clues.is_empty() and not search.cover.get_node("Message").visible, "full reset")
	await open_case()
	player.sim_focus = false
	click(wheels.size / 2 + wheels.BACK.get_center())
	check(not wheels.visible and player.sim_mode == Input.MOUSE_MODE_VISIBLE, "unfocused mouse cancel")
	player.sim_focus = true
	click(Vector2(640, 360))
	await ticks(6)
	await press(KEY_E)
	for keycode: Key in [KEY_0, KEY_2, KEY_7, KEY_ENTER]:
		await press(keycode)
	await ticks(45)
	check(not search.code_lock.locked and shift.documents.is_empty() and shift.clues.is_empty(), "early solution without discoveries")
	await press(KEY_J)
	check(journal.content.get_child(-1) is GridContainer and journal.content.get_child(-1).get_child_count() == 2,
		"early box and code in completed list before first pickup")
	await press(KEY_J)
	await take_tool()
	await message()
	check(shift.step == Step.READ, "early letter preserves checklist")
	await stand(Vector3(-1.88, 0, -7.18), shift.pickup.position)
	await press(KEY_E)
	await stand(Vector3(-2.8, 0, -7.52), LOCKER)
	await press(KEY_E)
	await ticks(45)
	check(search.locker.obstructed, "player blocks moving door")
	await stand(Vector3(-2.8, 0, -7.01), LOCKER)
	await ticks(55)
	check(search.locker.state == search.locker.State.OPEN, "door resumes")
	shift._enter(Step.FOOTSTEPS)
	shift._timeout()
	check(shift.step == Step.WINDOW and shift.documents.size() == 1, "early progress reconciled after story")
	var lock := ItemLock.new()
	lock.required_item = &"spare_key"
	lock.consume = true
	scene.add_child(lock)
	lock.bind(shift.inventory, player)
	lock.interact(player)
	check(not lock.locked and not shift.inventory.owns(&"spare_key"), "opt-in consumption")
	await release_station()
	print("DONE errors=", failures)
	quit(failures)


func open_case() -> void:
	await stand(Vector3(-2.13, 0, -7.51), BOX)
	check(ray.target == search.code_lock and search.tool.get_node("CollisionShape3D").disabled, "lid blocks tool")
	await shot("toolbox")
	await press(KEY_E)
	check(wheels.visible and player.sim_mode == Input.MOUSE_MODE_VISIBLE, "dial opens")


func take_tool() -> void:
	check(ray.target == search.tool.component and search.toolbox.get_node("Lid").rotation.x < -1.5, "lid and pickup collision")
	await shot("driver")
	await press(KEY_F)
	await shot("beam")
	await press(KEY_F)
	await press(KEY_E)
	await press(KEY_E)
	check(shift.inventory.owns(&"screwdriver") and not search.tool.visible and not search.tool.component.enabled
		and not shift.inventory.acquire(search.tool.item), "one screwdriver")


func message() -> void:
	await stand(Vector3(4.94, 0, -1.63), VENT)
	check(ray.shown_action == "Use screwdriver", "contextual use")
	await press(KEY_TAB)
	await shot("cover")
	await press(KEY_F)
	await press(KEY_E)
	await ticks(43)
	check(shift.inventory.owns(&"screwdriver") and ray.shown_action == "Read message"
		and Text.Document.MESSAGE not in shift.documents, "reusable tool and reveal before reading")
	await shot("revealed")
	await press(KEY_F)
	await press(KEY_E)
	check(shift.documents.count(Text.Document.MESSAGE) == 1 and ui.note.visible
		and ui.get_node("Layout/Note/Letter/Ink").text == Text.MESSAGE, "exact letter once")
	await shot("letter")
	await press(KEY_ESCAPE)


func shot(id: String) -> void:
	await ticks(17)
	if journal.visible:
		check(journal.content.get_global_rect().end.y <= journal.get_node("Page/Desk/Footer").global_position.y, "journal fit " + id)
		if id == "complete" and graphical and "endpoint" in OS.get_cmdline_user_args():
			await RenderingServer.frame_post_draw
			var output := "res://reviews/task013/journal.png" if root.size.x == 1280 else "user://endpoint-%d.png" % root.size.x
			check(root.get_texture().get_image().save_png(output) == OK, "capture all objectives")
	if not graphical or shift.step == Step.READ or id in ["wall", "memo", "objectives", "documents", "clues"]:
		return
	if measure and id in ["lock", "inside"]:
		await sample(id)
	if "shots" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		var dest := "res://reviews/task012/" if root.size.x == 1280 else "user://puzzle-%d-" % root.size.x
		check(root.get_texture().get_image().save_png(dest + id + ".png") == OK, id)
