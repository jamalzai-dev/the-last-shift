extends "res://tools/puzzle_review.gd"
## Matching camera sweeps at player height. Collision and interaction tested separately.
var expanded := "base" not in OS.get_cmdline_user_args()
var metrics: Array[Array] = []
var previous := 0
var start_time := 0
var total := 0
var frames := 0

func run() -> void:
	root.unfocusable = true
	if expanded:
		station_path = "res://scenes/levels/northline_expanded_review.tscn"
	if "progression" in OS.get_cmdline_user_args():
		station_path = "res://scenes/levels/northline_progression_review.tscn"
	if "horror" in OS.get_cmdline_user_args():
		station_path = "res://scenes/levels/northline_horror_review.tscn"
	if "survival" in OS.get_cmdline_user_args():
		station_path = "res://scenes/levels/northline_survival_review.tscn"
	if "final" in OS.get_cmdline_user_args():
		station_path = "res://scenes/levels/northline_shift.tscn"
	print(root.size, " ", RenderingServer.get_video_adapter_name(), " ", station_path)
	start_time = Time.get_ticks_usec()
	setup(true)
	if "unculled" in OS.get_cmdline_user_args():
		root.use_occlusion_culling = false
	shift = scene.get_node("Shift")
	journal = shift.journal
	torch = cam.get_node("Flashlight")
	print("load+setup_ms ", (Time.get_ticks_usec()-start_time)/1000.0)
	player.set_physics_process(false)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	await ticks(100)
	print("static_MB ",Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0,
		" render_MB ", Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0)
	for pass_number in (2 if "long" in OS.get_cmdline_user_args() else 1):
		await sweep("shop",Vector2(-5.85,8) if expanded else Vector2(-2.15,3.6),Vector2(-5.85,-3) if expanded else Vector2(-2.15,-3),0,0.6)
		for opening in 2:
			begin()
			key(true, KEY_J)
			for i in 20:
				await measure_frame()
				if i == 2:
					key(false, KEY_J)
			end("journal"+str(opening))
			check(journal.visible, "journal")
			await press(KEY_ESCAPE)
		await sweep("stock",Vector2(-3,-5.3),Vector2(-3,-12.5) if expanded else Vector2(-3,-7.5),0,-1.1)
		if expanded:
			await sweep("staff",Vector2(6.3,-5.4),Vector2(8.5,-7),0,-2.6)
			await sweep("service",Vector2(12,5),Vector2(12,-12),0,1.6)
		await press(KEY_F)
		check(torch.visible, "torch")
		await sweep("breaker",Vector2(7,-10) if expanded else Vector2(3,-5.3),Vector2(7,-12.5) if expanded else Vector2(3,-7.5),-1,0.5)
		await press(KEY_F)
		await sweep("rain",Vector2(0,28) if expanded else Vector2(0,18),Vector2(0,11) if expanded else Vector2(0,6),-0.6,0.6)
		if expanded:
			await sweep("parking",Vector2(20,-12),Vector2(20,9),1.3,5)
			await sweep("road",Vector2(-39,34),Vector2(39,34),-1.57,-0.9,420)
			await sweep("wreck",Vector2(20,29),Vector2(20,19),0,-1.6)
		await press(KEY_F)
		await sweep("beam",Vector2(0,11) if expanded else Vector2(0,6),Vector2(0,23) if expanded else Vector2(0,16),2,4)
		await press(KEY_F)
		print("elapsed_s ",total/1e6," frames ",frames)
	await release_station()
	start_time = Time.get_ticks_usec()
	setup(true)
	print("restart_ms ",(Time.get_ticks_usec()-start_time)/1000.0)
	await ticks(60)
	await release_station()
	quit(failures)

func begin() -> void:
	metrics = [[],[],[],[],[]]
	previous = Time.get_ticks_usec()

func measure_frame() -> void:
	await RenderingServer.frame_post_draw
	var now := Time.get_ticks_usec()
	metrics[0].append((now-previous)/1000.0)
	total += now-previous
	frames += 1
	previous = now
	var rid := root.get_viewport_rid()
	metrics[1].append(RenderingServer.viewport_get_measured_render_time_cpu(rid))
	metrics[2].append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
	metrics[3].append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	metrics[4].append(int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))

func end(label: String) -> void:
	var intervals: Array = metrics[0]
	var n := intervals.size()
	for series in metrics:
		series.sort()
	print("DATA %s %.2f %.2f %.2f %.2f %.2f %.2f %d %d" % [label,1000.0*n/intervals.reduce(func(a:float,b:float)->float:return a+b),intervals[ceili(n*0.95)-1],intervals[ceili(n*0.99)-1],intervals.back(),metrics[1][n>>1],metrics[2][n>>1],metrics[3][n>>1],metrics[4][n>>1]])

func sweep(label: String,a: Vector2,b: Vector2,r: float,s: float,n := 180) -> void:
	for i in range(-25,n):
		var fraction := maxf(0.0,float(i)/n)
		var point := a.lerp(b,fraction)
		player.position = Vector3(point.x,0,point.y)
		player.rotation.y = lerpf(r,s,fraction)
		player.get_node("Head").rotation.x = -0.12
		if i < 0:
			await RenderingServer.frame_post_draw
		else:
			if i == 0:
				begin()
			await measure_frame()
	end(label)
