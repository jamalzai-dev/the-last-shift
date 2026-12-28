extends "res://tools/puzzle_review.gd"
## Real station, real collision and WASAPI. Stage the post-search handoff.
const Beat := preload("res://scripts/narrative/encounters.gd").Beat
var director: Node3D
var visitor: Node3D
var shots := "shots" in OS.get_cmdline_user_args()
var intervals: Array[float] = []
var cpu: Array[float] = []
var gpu: Array[float] = []
var last := 0
var peak := -200.0
var cue: AudioStreamPlayer3D
var candidate := "v1" not in OS.get_cmdline_user_args()
var samples: Dictionary = {}


func prepare() -> void:
	await start()
	player.set_process_unhandled_input(false)
	director = scene.get_node("Encounters")
	check(scene.has_method("cut_supply") and scene.has_method("restore_supply"), "station circuits retained")
	visitor = director.actor
	var expected := "res://assets/models/visitor_v2.glb" if candidate else "res://assets/models/visitor.glb"
	check(visitor.get_node("Model").scene_file_path == expected, "loaded visual " + expected)
	if candidate and "v2" not in OS.get_cmdline_user_args():
		check(scene.scene_file_path == "res://scenes/levels/northline.tscn", "V2 production station")
	cue = scene.get_node("Audio/Cue")
	check(not visitor.visible and director.beat == Beat.WAITING and not director.is_physics_processing(),
		"dormant on fresh shift")
	check(shift.step == Step.READ and not cue.playing and not torch.visible, "reset input, cue and story")
	scene.get_node("Shop/Shell/StorageDoor").open_door()
	scene.get_node("Storefront/Entrance").open_door()
	await ticks(66)
	shift.chapter = Text.Chapter.FAILURE
	shift._enter(Step.WINDOW)


func run() -> void:
	root.unfocusable = true
	await prepare()
	print(root.size, " ", RenderingServer.get_video_adapter_name(), " ", AudioServer.get_driver_name())
	check(visitor.visible and visitor.coat.layers == 16 and visitor.coat.skin != null, "skinned canopy placement")
	check(visitor.get_node("Model/Visitor/Skeleton3D").get_bone_count() == (40 if candidate else 19), "imported skeleton")
	if candidate:
		var clips := {"Idle":4.0, "Turn":1.25, "Walk":2.0, "HeadSnap":1.0, "Twitch":1.0, "Observation":2.0}
		for k: String in clips:
			check(visitor.animation.has_animation(k) and is_equal_approx(visitor.animation.get_animation(k).length, clips[k]), k + " duration")
	for clip: StringName in [&"Idle", &"Turn", &"Walk"]:
		check(visitor.animation.has_animation(clip) and visitor.animation.get_animation(clip).length > 1, clip)
	if graphical and measure:
		RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
		RenderingServer.frame_post_draw.connect(_frame)
	process_frame.connect(_meter)
	await route()
	process_frame.disconnect(_meter)
	if graphical and measure:
		RenderingServer.frame_post_draw.disconnect(_frame)
		report()
	await release_station()
	await missed()
	await release_station()
	print("DONE errors=", failures)
	quit(failures)


func route() -> void:
	await walk_to(Vector3(4.83, 0, -3.85))
	await walk_to(Vector3(2.23, 0, -3.85))
	await walk_to(Vector3(2.23, 0, 0))
	await walk_to(Vector3(2.23, 0, 2.5))
	await walk_to(Vector3(-1.52, 0, 2.5))
	await walk_to(Vector3(-1.52, 0, 3.63))
	var outside := Vector3(-1.52, 1.34, 12.28)
	aim(outside)
	await ticks(45)
	check(director._seen and visitor.visible and director.beat == Beat.OUTSIDE, "through glazing")
	check(visitor.animation.is_playing() and visitor.animation.current_animation_position == 0, "still in rain")
	await frame("outside")
	await press(KEY_J)
	var time: float = director._elapsed
	await ticks(18)
	check(journal.visible and director._elapsed == time, "journal pauses sight")
	await press(KEY_ESCAPE)
	await ticks(135)
	check(shift.step == Step.RETURN and visitor.visible, "window reached without breaking gaze")
	var source := Vector3(-2.15, 1, -3.07 if candidate else -2.91)
	check(cue.stream == shift.audio.CUES[&"bearing"] and cue.position.distance_to(source) < 0.01,
		"spatial cue at aisle")
	aim(Vector3(5, 1.6, 3.63))
	await ticks(10)
	check(director.beat == Beat.AISLE, "left view")
	aim(outside)
	await ticks(24)
	await frame("gone")
	check(visitor.position.z < 0 and not director._seen, "empty on return")
	await walk_to(Vector3(-2.15, 0, 3.63))
	aim(source + Vector3.UP * .32)
	await ticks(34)
	check(director.beat == Beat.AISLE and director._seen, "aisle sight")
	await frame("aisle")
	await ticks(67)
	check(director.beat == Beat.CROSSING and visitor.animation.current_animation == "Turn", "turn leads")
	await frame("turn")
	await ticks(91)
	check(visitor.animation.current_animation == "Walk" and visitor.position.x > -2.1, "walk behind Grocery")
	await frame("walk")
	await ticks(105)
	check(director.beat == Beat.DOOR and not director._seen, "door staged out of sight")
	print("Horror bus peak dB ", peak)
	if AudioServer.get_driver_name() != "Dummy":
		check(peak > -70 and peak < 0, "bearing mixed")
	await walk_to(Vector3(-2.15, 0, 0.12))
	await walk_to(Vector3(-2.15, 0, -2.51))
	aim(Vector3(-4.04, 1.39, -4.04))
	await ticks(6)
	await frame("close")
	var lamp: Light3D = director.lamps[0]
	var before := lamp.light_energy
	await press(KEY_F)
	await ticks(6)
	check(torch.visible and visitor.visible and visitor.coat.layers == 4, "flashlight close")
	await frame("beam")
	await ticks(59)
	check(director.beat == Beat.DIP and lamp.light_energy < before * 0.4, "local dip")
	await frame("dip")
	await ticks(65)
	check(director.beat == Beat.DONE and lamp.light_energy == before and torch.visible
		and not visitor.visible and not visitor.animation.is_playing(), "lights restored, independent beam and stopped skin")
	await frame("empty")
	await walk_to(Vector3(-3.3, 0, -3.66))
	check(shift.step == Step.LIMIT and not director.is_physics_processing(), "destination after close sight")
	await press(KEY_TAB)
	await press(KEY_J)
	check(journal.visible and not player.sim_mode == Input.MOUSE_MODE_CAPTURED, "journal after end")
	await press(KEY_J)
	# The dummy driver has no real listener to retire 3D streams. Verify
	# natural completion on WASAPI and check for new starts on either driver.
	if AudioServer.get_driver_name() == "Dummy":
		cue.stop()
		await ticks(3)
	else:
		check(not cue.playing, "one-shot ended")
	await stand(Vector3(-1.52,0,3.63), outside)
	shift.progress_search()
	await ticks(155)
	check(not visitor.visible and not cue.playing and shift.step == Step.LIMIT, "no repeats")


func missed() -> void:
	await prepare()
	await stand(Vector3(-1.5,0,3.6), Vector3(-5,1,3))
	await ticks(145)
	check(shift.step == Step.RETURN, "missed window")
	await stand(Vector3(2.2,0,-3.25),Vector3(5,1,-3))
	await ticks(65)
	await stand(Vector3(-3.35,0,-3.3), Vector3(3,1,-3))
	await ticks(100)
	check(shift.step == Step.LIMIT and not visitor.visible and not director.is_physics_processing(),
		"missed all, free exit")
	await release_station()
	await prepare()
	await stand(Vector3(-1.52,0,3.6), Vector3(-1.52,1.4,12))
	await ticks(145)
	aim(Vector3(-2.15,1.4,-2.91))
	await ticks(120)
	check(director.beat == Beat.CROSSING, "restart during turn")
	await release_station()
	await start()
	check(not scene.get_node("Encounters/Visitor").visible and shift.step == Step.READ
		and not scene.get_node("Audio/Cue").playing, "no stale callbacks")


func frame(id: String) -> void:
	if shots and graphical:
		await RenderingServer.frame_post_draw
		var dest := "res://reviews/task013/" if root.size.x == 1280 else "user://visitor-%d-" % root.size.x
		if candidate:
			dest = "res://reviews/visitor_v2_runtime/" if "v2" in OS.get_cmdline_user_args() else "user://v24-"
		if "out" in OS.get_cmdline_user_args():
			dest = OS.get_cmdline_user_args()[-1] + "/"
		check(root.get_texture().get_image().save_png(dest + id + ".png") == OK, id)


func _meter() -> void:
	var bus := AudioServer.get_bus_index(&"Horror")
	peak = maxf(peak, maxf(AudioServer.get_bus_peak_volume_left_db(bus, 0), AudioServer.get_bus_peak_volume_right_db(bus, 0)))


func _frame() -> void:
	var now := Time.get_ticks_usec()
	if last:
		intervals.append(float(now - last) / 1000.0)
		var phase := str(Beat.keys()[director.beat])
		if not visitor.visible:
			phase = "hidden"
		elif journal.visible:
			phase = "journal"
		elif director.beat == Beat.CROSSING:
			phase = visitor.animation.current_animation
		elif torch.visible:
			phase = "beam"
		if not samples.has(phase):
			samples[phase] = []
		samples[phase].append(intervals.back())
		if intervals.back() > 30:
			print("Long frame ms=", intervals.back(), " beat=", Beat.keys()[director.beat],
				" seconds=", director._elapsed, " position=", player.position)
	last = now
	cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()))
	gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))


func report() -> void:
	for phase: String in samples:
		var times: Array = samples[phase]
		times.sort()
		var sum_ms: float = times.reduce(func(a: float, b: float) -> float: return a + b, 0.0)
		print("Segment ", phase, " n=", times.size(), " fps=", times.size()*1000/sum_ms,
			" p95=", times[int(times.size()*.95)], " max=", times.back())
	intervals.sort()
	cpu.sort()
	gpu.sort()
	var total: float = intervals.reduce(func(a: float, b: float) -> float: return a + b, 0.0)
	var n := intervals.size()
	print("Route frames=", n, " seconds=", total/1000, " fps=", n*1000/total,
		" p95=", intervals[int(n*.95)], " p99=", intervals[int(n*.99)], " max=", intervals.back(),
		" CPU=", cpu[n>>1], " GPU=", gpu[n>>1])
