extends "res://tools/station_review.gd"
## Focused UI fixtures. shift_review walks the uninterrupted production route.
const Text := preload("res://scripts/narrative/shift_text.gd")
const Step := Text.Step
var shift: Node
var journal: Control
var ui: CanvasLayer
var acquisitions := 0
var changes := 0


func run() -> void:
	root.unfocusable = true
	setup(true)
	shift = scene.get_node("Shift")
	journal = shift.journal
	ui = shift.hud
	torch = cam.get_node("Flashlight")
	await ticks(24)
	print(root.size)
	if "measure" in OS.get_cmdline_user_args():
		RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	await recall()
	await empty_pages()
	await discoveries()
	await collect()
	await ticks(30)
	await release_station()
	setup(true)
	await ticks(12)
	shift = scene.get_node("Shift")
	check(shift.pickup.visible and not shift.inventory.owns(&"spare_key"), "new shift")
	await stand(Vector3(-2, 0, -7.2), shift.pickup.position)
	await press(KEY_E)
	check(shift.inventory.owns(&"spare_key") and shift.step == Step.READ, "early pickup preserves routine")
	shift._enter(Step.FOOTSTEPS)
	shift._timeout()
	check(shift.step == Step.LOCKER and shift.documents.is_empty(), "no memo prerequisite or second key")
	await create_timer(0.35, true, false, true).timeout
	await release_station()
	print("DONE errors=", failures)
	quit(failures)


func recall() -> void:
	await press(KEY_TAB)
	check(ui.notice.visible and ui.task.text.contains("clipboard"), "opening recall")
	await ticks(550)
	check(not ui.notice.visible, "expired")
	key(true, KEY_TAB)
	await ticks(16)
	var tween: Tween = ui._fade
	for i in 4:
		echo_key(KEY_TAB)
	key(false, KEY_TAB)
	check(ui._fade == tween and ui.notice.visible, "echo ignored")
	await press(KEY_TAB)
	check(ui._fade != tween and not tween.is_valid(), "repeated Tab replaces fade")
	player.sim_focus = false
	player.simulated_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	ui.dismiss_objective()
	await press(KEY_TAB)
	await press(KEY_J)
	check(not ui.notice.visible and not journal.visible, "focus loss")
	player.sim_focus = true
	await press(KEY_TAB)
	check(not ui.notice.visible, "wait for recapture")
	click(Vector2(640, 360))
	await press(KEY_TAB)
	check(ui.notice.visible and ray.accepts_gameplay_input(), "recaptured Tab")


func echo_key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	event.echo = true
	root.push_input(event, true)


func click(point: Vector2) -> void:
	for down: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.pressed = down
		root.push_input(event, true)


func tab(index: int) -> void:
	click(journal.tabs.get_child(index).get_global_rect().get_center())
	await ticks(12)
	check(journal._section == index, "mouse tab " + str(index))


func empty_pages() -> void:
	await press(KEY_J)
	echo_key(KEY_J)
	await ticks(14)
	check(journal.visible and not hud.visible and not ui.notice.visible and not paused
			and player.sim_mode == Input.MOUSE_MODE_VISIBLE, "journal open")
	var before: Vector3 = player.position
	Input.action_press("move_forward")
	await press(KEY_E)
	await press(KEY_F)
	await press(KEY_TAB)
	Input.action_release("move_forward")
	check(not ui.notice.visible and not torch.visible and not ui.note.visible
			and before.distance_to(player.position) < 0.002, "no gameplay leak")
	for index in [1, 2, 3]:
		await tab(index)
		check(journal.content.get_child(1).text.begins_with("No "), "empty section")
	await shot("empty")
	await press(KEY_UP)
	await press(KEY_ENTER)
	check(journal._section == 2, "keyboard navigation")
	await press(KEY_J)
	check(ray.accepts_gameplay_input() and hud.visible and not journal.visible, "J restore")
	await press(KEY_J)
	player.sim_focus = false
	await press(KEY_ESCAPE)
	check(player.sim_mode == Input.MOUSE_MODE_VISIBLE and not journal.visible, "unfocused close")
	player.sim_focus = true
	click(Vector2(640, 360))
	await ticks(4)
	check(ray.accepts_gameplay_input(), "recapture after journal")


func discoveries() -> void:
	await stand(Vector3(4.83, 0, -1.65), Vector3(4.69, 1.09, 0.098))
	await press(KEY_E)
	await press(KEY_J)
	check(ui.note.visible and not journal.visible, "no stacked modals")
	await press(KEY_ESCAPE)
	await press(KEY_TAB)
	check(ui.task.text.contains("top box") and shift.documents.size() == 1, "after checklist")
	# Stage late discoveries. The timed route independently verifies their order.
	shift._enter(Step.CHECK)
	for prop: Interactable in [shift._side, shift._back]:
		prop.interact(player)
		await press(KEY_E)
	shift.audio.stop_cue()
	shift._enter(Step.OPEN)
	shift._enter(Step.RESTORED)
	await press(KEY_J)
	check(not journal.visible and shift.clues.size() == 1, "transition gate")
	shift.clues.append(Text.Clue.WARNING)
	shift.clues.append(Text.Clue.BLACKOUT)
	shift._timeout()
	shift._timeout()
	await stand(Vector3(3.5, 0, -7.56), Vector3(3.77, 1.56, -8.695))
	await shot("wall")
	await press(KEY_E)
	await shot("memo")
	check(ui.note.visible and shift.documents.size() == 4, "memo opens")
	await press(KEY_E)
	await press(KEY_J)
	await shot("objectives")
	await tab(2)
	await shot("documents")
	for i in 4:
		var button: Button = journal.content.get_child(i + 1)
		click(button.get_global_rect().get_center())
		await ticks(12)
		check(ui.note.visible and not journal.get_node("Page").visible, "review " + str(i))
		if i == 0:
			check(ui.get_node("Layout/Note/Sheet").checked == 4, "live marks")
		await press(KEY_ESCAPE)
		check(button.has_focus() and shift.step == Step.FIND and not ray.gameplay_input_enabled,
			"review returns to document")
	await tab(3)
	await shot("clues")
	click(journal.close.get_global_rect().get_center())
	await ticks(5)
	check(not journal.visible and ray.accepts_gameplay_input(), "mouse close")


func collect() -> void:
	var pickup: StaticBody3D = shift.pickup
	var bag: KeyInventory = shift.inventory
	bag.acquired.connect(func(_item: KeyItem) -> void: acquisitions += 1)
	bag.changed.connect(func() -> void: changes += 1)
	await stand(Vector3(-3.7, 0, -7.2), pickup.position)
	check(not ray.target, "out of range")
	await stand(Vector3(-1.94, 0, -7.18), pickup.position)
	var block := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3.ONE * 0.23
	collider.shape = box
	block.add_child(collider)
	block.position = cam.global_position.lerp(pickup.position, 0.5)
	scene.add_child(block)
	await ticks(5)
	await press(KEY_E)
	check(ray.get_collider() == block and bag.items().is_empty(), "intervening solid")
	block.queue_free()
	await ticks(3)
	await stand(Vector3(-1.74, 0, -7.18), pickup.position)
	var mesh: MeshInstance3D = pickup.find_children("*", "MeshInstance3D", true, false)[0]
	check(mesh.is_visible_in_tree() and mesh.get_aabb().size.x > 0.11, "visible full-size key")
	var rack: MeshInstance3D = scene.get_node("Storage/SideRack2").find_children("*", "MeshInstance3D", true, false)[0]
	var faces := rack.mesh.get_faces()
	var top := 0.0
	for i in range(0, faces.size(), 3):
		var hit: Variant = Geometry3D.ray_intersects_triangle(pickup.position + Vector3.UP * 0.2, Vector3.DOWN,
				rack.to_global(faces[i]), rack.to_global(faces[i+1]), rack.to_global(faces[i+2]))
		if hit != null:
			top = maxf(top, hit.y)
	var gap := pickup.position.y + mesh.get_aabb().position.y - top
	check(gap >= 0 and gap < 0.001, "rests on rack " + str(gap))
	player.sim_focus = false
	await press(KEY_E)
	check(not ray.target and bag.items().is_empty(), "focus gate on key")
	player.sim_focus = true
	await shot("shelf")
	await press(KEY_F)
	await shot("key")
	check(ray.target == pickup.component, "first hit key")
	key(true, KEY_E)
	aim(Vector3(-4, 2, -7))
	await ticks(3)
	key(false, KEY_E)
	check(not bag.owns(pickup.item.id), "stale target")
	aim(pickup.position)
	await ticks(12)
	await press(KEY_J)
	await press(KEY_E)
	check(not bag.owns(pickup.item.id), "modal blocks key")
	await press(KEY_ESCAPE)
	await ticks(5)
	await press(KEY_E)
	await press(KEY_E)
	await shot("pickup")
	check(ui.get_node("Layout/Notice/Kind").text == "ITEM FOUND", "pickup notice")
	check(bag.owns(&"spare_key") and acquisitions == 1 and changes == 1
			and pickup.get_node("CollisionShape3D").disabled and not pickup.visible, "single pickup")
	check(not bag.acquire(pickup.item.duplicate()) and not bag.acquire(KeyItem.new()), "duplicate and empty ID")
	await press(KEY_J)
	await tab(1)
	await shot("items")
	var matches := 0
	for image: TextureRect in journal.content.find_children("*", "TextureRect", true, false):
		if image.is_visible_in_tree() and image.texture == pickup.item.preview and image.size.x > 300:
			matches += 1
	check(matches == 1, "one visible preview with owned texture")
	await press(KEY_ESCAPE)
	check(bag.remove(&"spare_key") and not bag.remove(&"spare_key") and changes == 2
			and bag.items().is_empty() and acquisitions == 1, "removal and signals")
	for i in 6:
		var fixture := KeyItem.new()
		fixture.id = StringName("test_%d" % i)
		fixture.display_name = "Test"
		bag.acquire(fixture)
	await press(KEY_J)
	await tab(1)
	var list: ScrollContainer = journal.content.get_child(0)
	list.scroll_vertical = 500
	await ticks(5)
	check(list.scroll_vertical > 0 and list.get_child(0).get_child_count() == 6, "scrollable unbounded inventory")
	await press(KEY_ESCAPE)


func shot(id: String) -> void:
	await ticks(17)
	if DisplayServer.get_name() == "headless":
		return
	if "measure" in OS.get_cmdline_user_args() and id in ["key", "items"]:
		await sample(id)
	await RenderingServer.frame_post_draw
	if journal.visible:
		var panel: Rect2 = journal.content.get_global_rect()
		check(panel.end.y <= journal.get_node("Page/Desk/Footer").global_position.y,
				"content clear " + id + str(panel))
		for control: Control in journal.find_children("*", "Control", true, false):
			if control.is_visible_in_tree():
				check(root.get_visible_rect().encloses(control.get_global_rect()), "bounds " + control.name)
	if "shots" in OS.get_cmdline_user_args():
		var path := "res://reviews/task011/" if root.size.x == 1280 else "user://%d-" % root.size.x
		var frame := root.get_texture().get_image()
		check(frame.get_size() == root.size and frame.save_png(path + id + ".png") == OK, id)
