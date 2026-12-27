extends "res://tools/station_review.gd"
## Real-time review. Use a mixing audio driver. Optional -- record writes a local WAV.
var mix: Node3D
var steps: AudioStreamPlayer
var surfaces: Array[StringName] = []
var clips: Array[AudioStream] = []
var frames: Array[int] = []
var peaks: Dictionary[StringName, float] = {}


func run() -> void:
	root.unfocusable = true
	if AudioServer.get_driver_name() == "Dummy":
		printerr("Use the graphical driver or --headless --audio-driver WASAPI")
		quit(1)
		return
	setup()
	mix = scene.get_node("Audio")
	steps = player.get_node("Footsteps")
	steps.stepped.connect(_on_step)
	torch = cam.get_node("Flashlight")
	for bus: StringName in [&"Master", &"Ambience", &"Environment", &"Footsteps",
			&"Interactions", &"Horror", &"Voice", &"Music", &"UI"]:
		var i := AudioServer.get_bus_index(bus)
		check(i >= 0 and (i == 0 or AudioServer.get_bus_send(i) == &"Master"), str(bus))
		peaks[bus] = -200.0
	check(AudioServer.get_bus_effect(0, 0) is AudioEffectHardLimiter, "Master protection")
	process_frame.connect(_meter)
	await ticks(36)
	await _route()
	await _systems()
	print("Peak dB ", peaks)
	for bus: StringName in [&"Ambience", &"Environment", &"Footsteps", &"Interactions", &"Horror"]:
		check(peaks[bus] > -70.0 and peaks[bus] < 0.0, str(bus) + " signal")
	check(peaks[&"Master"] < -1.0 and peaks[&"Master"] > -50.0, "mixed headroom")
	process_frame.disconnect(_meter)
	var previous: WeakRef = weakref(mix)
	await release_station()
	check(previous.get_ref() == null, "old mix released")
	setup()
	await ticks(20)
	check(scene.get_node("Audio/Interior").playing and not scene.get_node("Audio/Cue").playing,
			"fresh station starts independently")
	await release_station()
	print("DONE errors=", failures)
	quit(failures)


func _meter() -> void:
	for bus in peaks:
		var i := AudioServer.get_bus_index(bus)
		peaks[bus] = maxf(peaks[bus], maxf(AudioServer.get_bus_peak_volume_left_db(i, 0),
				AudioServer.get_bus_peak_volume_right_db(i, 0)))


func _on_step(surface: StringName, clip: AudioStream) -> void:
	surfaces.append(surface)
	clips.append(clip)
	frames.append(Engine.get_physics_frames())


func _route() -> void:
	var door := scene.get_node("Storefront/Entrance")
	var outside := mix.get_node("Exterior") as AudioStreamPlayer
	var inside := mix.get_node("Interior") as AudioStreamPlayer
	check(inside.volume_linear > 0.1 and outside.volume_linear < 0.001, "muffled at checkout")
	check(not mix.get_node("Cue").playing and not torch.switch_sound.playing, "silent cues and torch")
	for id: String in ["Interior", "Exterior", "Wind", "Roof", "Shop", "Checkout", "Cooler", "Storage", "Cabinet"]:
		var speaker := mix.get_node(id)
		check(speaker.playing and speaker.stream.loop and speaker.stream.get_length() > 8,
				id + " looping")
	await stand(Vector3(0, 0, -3.6), Vector3(0, 1.45, 4.6))
	var recorder := AudioEffectRecord.new()
	var slot := AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0, recorder)
	recorder.set_recording_active(true)
	await ticks(60)
	check(surfaces.is_empty(), "stationary")
	await press(KEY_F)
	check(torch.switch_sound.playing and torch.switch_sound.stream == torch.on_sound, "torch on")
	Input.action_press("move_forward")
	await ticks(148)
	Input.action_release("move_forward")
	await ticks(18)
	check(frames.size() >= 4 and frames[3] - frames[1] in [66, 67], "walk cadence")
	check(surfaces.count(&"tile") == frames.size(), "tile")
	aim(door.position + Vector3.UP * 1.45)
	await press(KEY_E)
	check(door.sound.playing and door.sound.stream == door.open_sound, "unlatch")
	await ticks(63)
	Input.action_press("move_forward")
	var partial := false
	for i in 222:
		await physics_frame
		partial = partial or (outside.volume_linear > 0.05 and inside.volume_linear > 0.05)
	Input.action_release("move_forward")
	await ticks(32)
	check(partial and outside.volume_linear > 0.3 and inside.volume_linear < 0.001, "door crossfade")
	check(surfaces.count(&"wet") >= 4, "wet exterior")
	await press(KEY_F)
	check(torch.switch_sound.playing and torch.switch_sound.stream == torch.off_sound, "torch off")
	await ticks(42)
	aim(Vector3(0, 1.5, -4))
	var start := frames.size()
	Input.action_press("sprint")
	Input.action_press("move_forward")
	await ticks(157)
	Input.action_release("move_forward")
	Input.action_release("sprint")
	await ticks(65)
	check(frames.size() > start + 4 and frames[start + 4] - frames[start + 2] == 48, "sprint cadence")
	check(inside.volume_linear > 0.1 and outside.volume_linear < 0.001, "back inside")
	check(mix.get_node("Wind").get_playback_position() < 10.99 and mix.get_node("Wind").playing,
			"wind survives loop")
	recorder.set_recording_active(false)
	var wav := recorder.get_recording()
	AudioServer.remove_bus_effect(0, slot)
	check(wav != null and wav.get_length() > 11.0, "recorded stereo mix")
	if "record" in OS.get_cmdline_user_args():
		var path := OS.get_environment("NORTHLINE_SAMPLE")
		check(path.is_absolute_path() and wav.save_to_wav(path) == OK, "review WAV")
	for i in range(1, clips.size()):
		if clips[i] == clips[i - 1]:
			check(false, "repeated sample")
	print("Route ", surfaces, " frames ", frames)


func _systems() -> void:
	var door := scene.get_node("Storefront/Entrance")
	await stand(Vector3(0, 0, 5.02), Vector3(0, 1, 4))
	door.close_door()
	await ticks(58)
	check(door.obstructed and not door.sound.playing, "no impact while obstructed")
	await stand(Vector3(0, 0, 3.25), Vector3(0, 1, 4.6))
	await ticks(40)
	check(door.state == 0 and door.sound.playing and door.sound.stream == door.close_sound, "closed impact")
	await ticks(54)
	door.lock()
	await press(KEY_E)
	check(door.sound.playing and door.sound.stream == door.locked_sound, "locked")
	Input.action_press("move_forward")
	await ticks(55)
	var count := frames.size()
	await ticks(54)
	check(player.is_on_wall() and frames.size() == count, "no blocked steps")
	Input.action_release("move_forward")
	await ticks(18)
	player.position = Vector3(0, 1.1, 0)
	Input.action_press("move_forward")
	await ticks(22)
	check(not player.is_on_floor() and frames.size() == count, "no airborne steps")
	Input.action_release("move_forward")
	for room: String in ["Storage", "Utility"]:
		var control: ElectricalSwitch = scene.get_node(room + "/Switch")
		var sound := mix.get_node("Storage" if room == "Storage" else "Cabinet")
		await stand(control.position + Vector3(0, -1.43, -1.15), control.position)
		await press(KEY_E)
		check(control.sound.playing and not sound.playing, room + " switch and hum off")
		control.set_power(true)
		await ticks(3)
		check(sound.playing, room + " restored")
		count = frames.size()
		Input.action_press("move_back")
		await ticks(26)
		Input.action_release("move_back")
		check(frames.size() > count and surfaces.back() == &"concrete", room + " concrete")
	for circuit in scene.CIRCUITS:
		scene.set_power(circuit, false)
	await ticks(10)
	for id: String in ["Shop", "Checkout", "Storage", "Cooler", "Cabinet"]:
		check(not mix.get_node(id).playing, id + " power cutoff")
	check(mix.get_node("Interior").playing and mix.get_node("Roof").playing, "rain independent")
	for circuit in scene.CIRCUITS:
		scene.set_power(circuit, true)
	var weather := scene.get_node("Rain")
	var interior := mix.get_node("Interior")
	var level: float = interior.volume_linear
	weather.amount = 0.0
	await ticks(3)
	check(interior.volume_linear == level, "particle budget independent")
	weather.enabled = false
	await ticks(30)
	check(interior.volume_linear < 0.001 and mix.get_node("Roof").volume_linear < 0.001, "dry")
	weather.enabled = true
	await ticks(30)
	mix._thunder()
	await ticks(10)
	check(mix.get_node("Thunder").playing and interior.volume_linear > 0.1, "weather restored and thunder")
	mix.set_level(&"Music", -22.0, 0.1)
	mix.set_muted(&"Music", true)
	await ticks(15)
	var bus := AudioServer.get_bus_index(&"Music")
	check(AudioServer.is_bus_mute(bus) and is_equal_approx(AudioServer.get_bus_volume_db(bus), -22.0), "mute and fade")
	mix.set_muted(&"Music", false)
	mix.set_level(&"Music", -6.0)
	for pair in [["Shop", "Shop/Lighting/EastFrontDiffuser"], ["Checkout", "Shop/Lighting/EastBackDiffuser"],
			["Cabinet", "Utility/Cabinet"], ["Cooler", "Retail/Cooler"], ["Storage", "Storage/WorkLight"]]:
		check(mix.get_node(pair[0]).position.distance_to(scene.get_node(pair[1]).position) < 0.5, pair[0] + " position")
	check(mix.get_node("Roof").position.distance_to(Vector3(0, 4.45, 13.5)) < 0.1, "over canopy lane")
	var pos: Vector3 = scene.get_node("Workstation/Telephone").global_position
	await stand(Vector3(4.83, 0, -1.65), pos)
	for id in mix.CUES:
		check(mix.play_cue(id, pos) and not mix.play_cue(id, pos), str(id) + " single voice")
		await ticks(12)
		check(mix.get_node("Cue").playing and mix.get_node("Cue").global_position == pos, "positioned cue")
		mix.stop_cue()
		await ticks(3)
		check(not mix.get_node("Cue").playing, "stopped")
