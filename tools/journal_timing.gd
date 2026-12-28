extends "res://tools/visitor_review.gd"
## Separate input cost from the following completed draws. Use a fresh process per variant.


func run() -> void:
	root.unfocusable = true
	if "startup" in OS.get_cmdline_user_args():
		var page: Control = load("res://scenes/ui/journal.tscn").instantiate()
		var script := GDScript.new()
		script.source_code = page.get_script().source_code.replace(
			"\t\t_prepare_type()", "\t\tvar start_us := Time.get_ticks_usec()\n\t\t_prepare_type()\n\t\tprint('Prime us=', Time.get_ticks_usec()-start_us)")
		check(script.reload() == OK, "instrumented journal")
		page.set_script(script)
		root.add_child(page)
		page.queue_free()
		await process_frame
		quit(failures)
		return
	await prepare()
	if "views" in OS.get_cmdline_user_args():
		for id: String in ["bright", "dark"]:
			if id == "dark":
				scene.cut_supply()
			await stand(Vector3(3.3, 0, -3.55), Vector3(3.3, 1.5, -4.6))
			await press(KEY_J)
			await ticks(16)
			await RenderingServer.frame_post_draw
			var file := "%s/%d-%s.png" % [OS.get_cmdline_user_args()[-1], root.size.x, id]
			check(journal.visible and journal.content.get_global_rect().end.y <= journal.get_node("Page/Desk/Footer").global_position.y, "page fit")
			check(root.get_texture().get_image().save_png(file) == OK, id)
			await press(KEY_ESCAPE)
		await release_station()
		quit(failures)
		return
	var grain: ColorRect = journal.get_node("Page/Desk/Grain")
	if "plain" in OS.get_cmdline_user_args():
		grain.material = null
	if "no_mark" in OS.get_cmdline_user_args():
		journal.get_node("Page/Desk/Mark").hide()
	await ticks(70)
	for i in 3:
		await RenderingServer.frame_post_draw
		var then := Time.get_ticks_usec()
		var compiles := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS)
		key(true, KEY_J)
		var cost := Time.get_ticks_usec() - then
		key(false, KEY_J)
		var times: Array[float] = []
		for j in 18:
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			times.append((now - then) * .001)
			then = now
		check(journal.visible, "open")
		print("Sample ", i, " key_us=", cost, " canvas_pipelines=",
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS) - compiles,
			" max_ms=", times.max(), " frames=", times.slice(0,6))
		await press(KEY_ESCAPE)
		await ticks(22)
	await release_station()
	quit(failures)
