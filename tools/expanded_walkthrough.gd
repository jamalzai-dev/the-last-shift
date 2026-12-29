extends "res://tools/puzzle_review.gd"
## Run graphically at fixed 24 fps. Silent edit made from the actual player camera.
var serial := 0

func run() -> void:
	root.unfocusable = true
	station_path = "res://scenes/levels/northline_expanded_review.tscn"
	await start()
	player.set_process_unhandled_input(false)
	shift.hud.dismiss_objective()
	await ticks(30)
	await take(Vector3(-5.85,0,8.72),Vector3(-5.85,1.49,-3.5),94)
	await take(Vector3(5.75,0,5.82),Vector3(8.8,1.57,.56),25)
	await take(Vector3(-4,0,-2.92),Vector3(-4.47,1.4,-4.6),0,35)
	await take(Vector3(-4,0,-3.02),Vector3(-3.77,1.44,-10.8),70)
	await take(Vector3(6.33,0,-5.64),Vector3(8.61,1.48,-8.29),16)
	await take(Vector3(8.64,0,-6.25),Vector3(10.1,1.37,-6.25),0,35)
	await take(Vector3(8.64,0,-6.25),Vector3(15.5,1.3,-6.25),32)
	await take(Vector3(19.73,0,9.54),Vector3(19.19,1,-6.2),75)
	await take(Vector3(1,0,28.4),Vector3(.91,2,10.2),93)
	await take(Vector3(10.28,0,34.74),Vector3(22,1.15,26),61)
	await take(Vector3(19.2,0,25.53),Vector3(23,.9,21.96),21)
	await press(KEY_F)
	await take(Vector3(20.31,0,19.5),Vector3(23.19,1,21.19),13)
	print("FRAMES ",serial)
	await release_station()
	quit(failures)

func take(pos: Vector3, point: Vector3, steps: int, door_frames := 0) -> void:
	await stand(pos,point)
	for i in 7:
		await save()
	if door_frames:
		check(ray.target != null, "walkthrough door")
		key(true,KEY_E)
		for i in door_frames:
			if i==2:
				key(false,KEY_E)
			await save()
	if steps:
		Input.action_press("move_forward")
		for i in steps:
			await save()
		Input.action_release("move_forward")
		for i in 9:
			await save()

func save() -> void:
	await RenderingServer.frame_post_draw
	var path := OS.get_cmdline_user_args()[-1].path_join("north_%04d.jpg"%serial)
	var result := root.get_texture().get_image().save_jpg(path,.96)
	if result!=OK:
		printerr("capture ",result)
		quit(1)
	serial+=1
