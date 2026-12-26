extends SceneTree

const TARGET_PATH := "res://reviews/task007/"

var scene: Node3D
var player: CharacterBody3D
var cam: Camera3D
var ray: RayCast3D
var hud: CanvasLayer
var torch: SpotLight3D
var failures: int = 0


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL ", label)
	else:
		print("PASS ", label)


func setup() -> void:
	scene = load("res://scenes/levels/gas_station.tscn").instantiate()
	player = scene.get_node("Player")
	cam = player.get_node("Head/CameraEffects/Camera3D")
	ray = cam.get_node("PlayerInteractor")
	hud = player.get_node("GameplayHUD")
	# Simulate only the OS mouse and focus gates in memory. Preserve physical key mapping.
	var controller := GDScript.new()
	controller.source_code = player.get_script().source_code.replace("Input.mouse_mode", "sim_mode") + "\nvar sim_mode: int = 0\n"
	controller.source_code = controller.source_code.replace("func _notification(", "func simulated_notification(")
	check(controller.reload() == OK, "simulate OS mouse mode")
	player.set_script(controller)
	var script := GDScript.new()
	script.source_code = ray.get_script().source_code.replace("Input.mouse_mode", "player.sim_mode")
	script.source_code = script.source_code.replace("get_window().has_focus()", "true")
	check(script.reload() == OK, "simulate focus")
	ray.set_script(script)
	ray.set("player", player)
	root.add_child(scene)
	player.set("sim_mode", Input.MOUSE_MODE_CAPTURED)


func aim(at: Vector3) -> void:
	var dir := (at - cam.global_position).normalized()
	player.rotation.y = atan2(-dir.x, -dir.z)
	player.get_node("Head").rotation.x = asin(dir.y)


func ticks(n: int) -> void:
	for i in n:
		await physics_frame


func key(pressed: bool, code: Key) -> void:
	var evt := InputEventKey.new()
	evt.physical_keycode = code
	evt.keycode = code
	evt.pressed = pressed
	Input.parse_input_event(evt)
	Input.flush_buffered_events()


func capture(filename: String) -> void:
	await ticks(20)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img.save_png(TARGET_PATH + filename + ".png") == OK, filename)
	print(filename, " ", img.get_size())


func sample(label: String, duration_usec: int = 5000000) -> void:
	check(root.get_texture().get_size() == Vector2(1280, 720), label + " output size")
	var intervals: Array[float] = []
	var cpu: Array[float] = []
	var gpu: Array[float] = []
	var total_usec: int = 0
	var previous: int = Time.get_ticks_usec()
	var viewport_rid := root.get_viewport_rid()
	while total_usec < duration_usec:
		await RenderingServer.frame_post_draw
		var now: int = Time.get_ticks_usec()
		var time: int = now - previous
		previous = now
		total_usec += time
		intervals.append(time / 1000.0)
		cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(viewport_rid))
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport_rid))
	intervals.sort()
	gpu.sort()
	cpu.sort()
	print(label, " avg FPS=", snappedf(intervals.size() * 1000000.0 / total_usec, 0.01),
		" frame p95=", snappedf(intervals[int(intervals.size() * 0.95)], 0.01), " p99=", snappedf(intervals[int(intervals.size() * 0.99)], 0.01), " max=", snappedf(intervals.back(), 0.01),
		" ms, GPU median=", snappedf(gpu[gpu.size() >> 1], 0.01), " CPU median=", snappedf(cpu[cpu.size() >> 1], 0.01), " ms")


func review(measure: bool) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)

	var wall_switch := scene.get_node("Utility/Switch")
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	print(root.size, " Device ", RenderingServer.get_video_adapter_name(), " VSync ", DisplayServer.window_get_vsync_mode())
	await ticks(35)

	for view in [
		["checkout", player.position, Vector3(-0.1, 1.13, 3.9)],
		["aisles", Vector3(-2.08, 0, 3.87), Vector3(-1.55, 1.04, 0.2)],
		["stock", Vector3(-2.15, 0, 0.82), Vector3(-1.51, 1.22, -0.27)],
		["cooler", Vector3(-4.13, 0, 2.89), Vector3(-5.34, 1.18, 0.59)],
		["counter", Vector3(4.86, 0, -1.57), Vector3(3.79, 1.19, -0.64)],
		["phone", Vector3(4.53, 0, -0.82), Vector3(4.45, 1.12, 0.14)],
		["pump", Vector3(-0.96, 0, 15.51), Vector3(-3.53, 1.25, 13.77)],
		["storage", Vector3(-2.34, 0, -5.33), Vector3(-3.62, 1.09, -8.28)],
		["utility", Vector3(2.57, 0, -5.48), Vector3(3.33, 1.41, -8.66)],
		["flashlight", Vector3(2.96, 0, -6.11), Vector3(3.29, 1.49, -8.65)],
		["exterior", Vector3(-8.12, 0, 19.02), Vector3(-1.0, 3.22, 10.82)],
		["rear", Vector3(0.0, 0, -2.91), Vector3(0, 1.34, 3.65)],
		["windows", Vector3(-2.49, 0, 2.68), Vector3(0.2, 1.22, 13.51)]
	]:
		var label: String = view[0]
		wall_switch.set_power(label != "flashlight")
		torch.set_power(label == "flashlight")
		player.position = view[1]
		aim(view[2])
		if measure and label in ["rear", "phone", "counter", "pump", "utility"]:
			continue
		if measure:
			await ticks(65)
			await sample(label)
		elif label != "windows":
			await capture(label)
	if measure:
		player.position = Vector3(0, 0, -3.7)
		aim(Vector3(0, 1.65, 16))
		scene.get_node("Storefront/Entrance").open_door()
		await ticks(70)
		Input.action_press("move_forward")
		await sample("walk")
		check(player.position.z > 9.0, "walked onto forecourt " + str(player.position))
		Input.action_release("move_forward")
		player.velocity = Vector3.ZERO
		player.position = Vector3(0, 0, 18.8)
		aim(Vector3(0, 1.65, -4))
		await ticks(65)
		Input.action_press("sprint")
		Input.action_press("move_forward")
		await sample("sprint", 4800000)
		Input.action_release("move_forward")
		Input.action_release("sprint")
		check(player.position.z < -1.0, "sprinted back inside " + str(player.position))


func run() -> void:
	root.unfocusable = true
	setup()
	torch = cam.get_node("Flashlight")
	var args := OS.get_cmdline_user_args()
	if "measure" in args or "capture" in args or "placement" in args:
		if DisplayServer.get_name() == "headless":
			printerr("Capture and measurement require a graphical display.")
			quit(1)
			return
		if "placement" in args:
			await RenderingServer.frame_post_draw
			check_furnishings()
		else:
			await review("measure" in args)
	else:
		await tests()
	print("DONE errors=", failures)
	quit(failures)


func tests() -> void:
	await ticks(12)
	check(player.is_on_floor() and player.position.distance_to(Vector3(4.83, 0, -1.65)) < 0.01, "checkout spawn")
	check(cam.current and not torch.visible and hud.dot.visible, "camera, flashlight and reticle")
	check(scene.get_node("Storage").find_children("*Carton", "StaticBody3D").size() == 4, "cartons")
	for surface: String in ["Shop/Shell/Tiles", "Storage/Floor", "Utility/Floor", "Forecourt/Paving/Asphalt"]:
		var material: StandardMaterial3D = scene.get_node(surface).get_active_material(0)
		check(material.normal_enabled and material.uv1_world_triplanar, surface + " normal and scale")
		var expected := Vector2(2048, 1475 if surface.ends_with("Asphalt") else 2048)
		for map: Texture2D in [material.albedo_texture, material.normal_texture, material.roughness_texture]:
			check(map.get_size() == expected and map.get_image().has_mipmaps(), map.resource_path)
	var carton: MeshInstance3D = scene.get_node("Storage/LowerCarton").find_children("*", "MeshInstance3D")[0]
	var cardboard: StandardMaterial3D = carton.get_active_material(0)
	check(cardboard.albedo_texture and cardboard.normal_texture and cardboard.roughness_texture, "carton PBR")
	var bounds: AABB = carton.global_transform * carton.get_aabb()
	check(absf(bounds.position.y) < 0.002 and absf(bounds.size.y - 0.342) < 0.002, "carton floor contact")
	check(ProjectSettings.get_setting("application/run/main_scene") == scene.scene_file_path, "station is F5")
	check_furnishings()
	await walk_to(Vector3(4.83, 0, -3.85))
	await walk_to(Vector3(0, 0, -3.85))
	await walk_to(Vector3(0, 0, 0))
	for x: float in [-4.31, -2.15, 0.0, 2.24]:
		await stand(Vector3(x, 0, -3.05), Vector3(x, 1.65, 3))
		await walk_to(Vector3(x, 0, 2.38))
		aim(Vector3(x, 1.65, -3))
		Input.action_press("sprint")
		Input.action_press("move_forward")
		await ticks(76)
		check(player.position.z < -2.38 and player.is_on_floor() and player.sprinting, "sprint aisle " + str(x))
		Input.action_release("sprint")
		Input.action_release("move_forward")
	for path: String in ["Shop/Shell/UtilityDoor", "Shop/Shell/StorageDoor", "Storefront/Entrance"]:
		await test_door(scene.get_node(path))
	for room: String in ["Storage", "Utility"]:
		var switch: ElectricalSwitch = scene.get_node(room + "/Switch")
		await stand(switch.position + Vector3(0, -1.43, 1.0), switch.position)
		check(ray.get("target") == null, room + " wall blocks targeting")
		await stand(switch.position + Vector3(0, -1.43, -1.15), switch.position)
		check(ray.get("target") == switch.component and hud.action.text == "Turn light off", room + " switch prompt")
		await press(KEY_E)
		check(not switch.powered and not switch.lights[0].visible and not switch.lights[1].visible, room + " circuit off")
		var other := "Utility" if room == "Storage" else "Storage"
		check(scene.get_node(other + "/WorkLight").visible and scene.get_node("Shop/Lighting/EastBack").visible, "independent circuits")
		await press(KEY_F)
		check(torch.visible and torch.global_basis.is_equal_approx(cam.global_basis), room + " flashlight")
		await press(KEY_E)
		await press(KEY_F)
		check(switch.powered and switch.lights[0].visible and switch.lights[1].visible and not torch.visible, "restored")
	for probe in [
		[Vector3(4.8, 1, -1), Vector3(2, 1, -1), "Shop/Checkout"],
		[Vector3(0, 1, -3), Vector3(-7, 1, -3), "Shop/Shell"],
		[Vector3(0, 1, 0), Vector3(0, 4, 0), "Shop/Shell"],
		[Vector3(2, 1, 3), Vector3(2, 1, 6), "Storefront"],
		[Vector3(-4.86, 0.2, -6.5), Vector3(-4.86, 0.2, -8), "Storage/LowerCarton"],
		[Vector3(-3.56, 1, -6.5), Vector3(-3.56, 1, -8.6), "Storage/Rack4"],
		[Vector3(3.29, 1.51, -7), Vector3(3.29, 1.51, -9), "Utility/Cabinet"],
		[Vector3(2, 1, 12.97), Vector3(4, 1, 12.97), "Forecourt/Canopy"],
		[Vector3(-4.3, 1, 0), Vector3(-6, 1, 0), "Retail/Cooler"],
		[Vector3(0, 1, 0), Vector3(-2, 1, 0), "Retail/Bay22"],
		[Vector3(4.83, 1.65, -1.65), Vector3(4.24, 1.14, 0.09), "Workstation/Telephone"],
		[Vector3(4.83, 1.65, -1.65), Vector3(3.34, 1.35, -1.43), "Workstation/Register"],
		[Vector3(2, 1, 14.135), Vector3(4, 1, 14.135), "Dispensers/EastPump"],
		[Vector3(-2, 1, 14.135), Vector3(-4, 1, 14.135), "Dispensers/WestPump"]
	]:
		var query := PhysicsRayQueryParameters3D.create(probe[0], probe[1])
		var hit := player.get_world_3d().direct_space_state.intersect_ray(query)
		check(hit.get("collider") == scene.get_node(probe[2]), "first hit " + probe[2])
	for side in [-1, 1]:
		await blocked(Vector3(side * 7.6, 0, 12), Vector3(side, 0, 0))
		await blocked(Vector3(side * 7.6, 0, 6), Vector3.FORWARD)
	await blocked(Vector3(0, 0, 18), Vector3.BACK)


func check_furnishings() -> void:
	# The dummy renderer returns identity for every MultiMesh transform.
	var graphical := DisplayServer.get_name() != "headless"
	var items := 0
	var triangles := 0
	var batches := 0
	var bays := scene.get_node("Retail").find_children("Bay*", "StaticBody3D")
	check(bays.size() == 8, "retail runs")
	for bay: StaticBody3D in bays:
		var placed := 0
		var seated := true
		for goods: MultiMeshInstance3D in bay.find_children("*", "MultiMeshInstance3D", true, false):
			var batch := goods.multimesh
			batches += 1
			placed += batch.instance_count
			triangles += batch.mesh.get_faces().size() / 3 * batch.instance_count
			if not graphical:
				continue
			for i in batch.instance_count:
				var box: AABB = batch.get_instance_transform(i) * batch.mesh.get_aabb()
				var on_shelf := false
				for y: float in [0.14, 0.52, 0.9, 1.28]:
					var lift := box.position.y - y
					if absf(lift) < 0.001 or (goods.name == "sardines" and lift >= 0 and lift < 0.084):
						on_shelf = true
				seated = seated and on_shelf and absf(box.get_center().x) + box.size.x / 2 < 0.59
		check(placed > 35, str(bay.name) + " stocked")
		if graphical:
			check(seated, str(bay.name) + " stock placement")
		items += placed
	print(items, " products in ", batches, " batches, ", triangles, " full-detail triangles")
	for path: String in ["Retail/Cooler", "Retail/Bay11", "Workstation/Register",
			"Workstation/Telephone", "Dispensers/EastPump", "Dispensers/WestPump"]:
		var prop: StaticBody3D = scene.get_node(path)
		var collider: CollisionShape3D = prop.get_node("CollisionShape3D")
		var size: Vector3 = collider.shape.size
		var bounds := AABB()
		for mesh: MeshInstance3D in prop.get_node("Model").find_children("*", "MeshInstance3D", true, false):
			var relative := prop.global_transform.affine_inverse() * mesh.global_transform
			var box := relative * mesh.get_aabb()
			bounds = bounds.merge(box) if bounds.has_volume() else box
			check(mesh.get_active_material(0) != null, path + " material " + str(mesh.name))
		check(bounds.size.distance_to(size) < 0.003 and bounds.get_center().distance_to(collider.position) < 0.002,
				path + " aligned bounds")
		var height := 1.075 if path.begins_with("Workstation") else (0.196 if path.begins_with("Dispensers") else 0.0)
		check(absf(prop.global_position.y + bounds.position.y - height) < 0.001, path + " base contact")


func press(code: Key) -> void:
	key(true, code)
	await ticks(2)
	key(false, code)
	await ticks(2)


func stand(at: Vector3, target: Vector3) -> void:
	player.position = at
	player.velocity = Vector3.ZERO
	await ticks(5)
	aim(target)
	await ticks(12)


func walk_to(goal: Vector3) -> void:
	aim(goal + Vector3.UP * 1.65)
	Input.action_press("move_forward")
	for i in 180:
		await physics_frame
		if player.position.distance_to(goal) < 0.21:
			break
	Input.action_release("move_forward")
	await ticks(12)
	check(player.position.distance_to(goal) < 0.1 and player.is_on_floor(), "route " + str(goal))


func blocked(start: Vector3, direction: Vector3) -> void:
	await stand(start, start + direction + Vector3.UP * 1.65)
	Input.action_press("move_forward")
	Input.action_press("sprint")
	await ticks(44)
	check(player.is_on_wall() and player.is_on_floor() and player.position.distance_to(start) < 1.7, "limit " + str(player.position))
	Input.action_release("move_forward")
	Input.action_release("sprint")


func test_door(door: Node3D) -> void:
	var label := str(door.name)
	var outside := door.global_basis.z
	var center := door.global_position
	var eye := center + Vector3.UP * 1.5
	var leaf: MeshInstance3D = door.get_node("Hinge/Visuals/Leaf")
	await stand(center + outside * 0.77, eye)
	check(ray.get("target") == door.component and hud.object_name.text == door.display_name.to_upper()
			and hud.action.text == "Open door", label + " targeted HUD")
	Input.action_press("move_forward")
	await ticks(20)
	check(player.is_on_wall() and player.is_on_floor(), label + " closed collision")
	Input.action_release("move_forward")
	await ticks(8)
	await press(KEY_E)
	await ticks(5)
	check(door.obstructed, label + " clearance guard at direct contact")
	Input.action_press("move_back")
	await ticks(10)
	Input.action_release("move_back")
	await ticks(55)
	check(door.state == 2 and not door.obstructed, label + " full opening")
	await walk_to(center - outside * 1.8)
	await stand(center - outside * 0.42, leaf.global_position)
	check(ray.get("target") == door.component and hud.action.text == "Close door", label + " close prompt")
	await press(KEY_E)
	await ticks(52)
	check(door.obstructed and door.component.action_text == "Obstructed", label + " pauses")
	aim(eye)
	Input.action_press("move_back")
	await ticks(26)
	Input.action_release("move_back")
	await ticks(60)
	check(not door.obstructed and door.state == 0, label + " resumes after retreat")
	await stand(center - outside * 1.7, eye)
	await press(KEY_E)
	await ticks(56)
	check(door.state == 2, label + " opens from opposite side at normal range")
	await walk_to(center + outside * 0.77)
