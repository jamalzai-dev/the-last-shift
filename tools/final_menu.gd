extends SceneTree
## Run after final_review story. Reopen its checkpoints in independent processes.
const Campaign := preload("res://scripts/final/campaign.gd")
const Step := Campaign.Step
const OUT := "res://reviews/final_release_candidate/"
var front: Node
var args := OS.get_cmdline_user_args()
var errors := 0
var book := Campaign.new()
var width := 1280


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, label: String) -> void:
	if ok: print("PASS ",label)
	else:
		errors+=1
		printerr("FAIL ",label)


func wait_frames(n: int) -> void:
	for i in n: await process_frame


func press(code: Key) -> void:
	for down in [true,false]:
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.keycode = code
		e.pressed = down
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await process_frame


func capture(id: String) -> void:
	await wait_frames(4)
	if front.desk.visible:
		var rect: Rect2 = front.layout.get_global_rect()
		check(rect.position.y>=0 and rect.end.y<=root.get_visible_rect().size.y and root.gui_get_focus_owner()!=null,id+" fits and focused")
	if DisplayServer.get_name()!="headless" and "shots" in args:
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(OUT+str(width)+"_"+id+".png")==OK,id)


func run() -> void:
	root.unfocusable = true
	width = root.size.x
	var mode := "menu" if args.is_empty() else args[0]
	book.path = "user://test_front.shift"
	if mode=="safe":
		safety()
		quit(errors)
		return
	front = load("res://scenes/levels/northline_final_review.tscn").instantiate()
	front.store = book
	front.prefs.path = "user://test_front.cfg"
	var resume := mode not in ["menu","prefs"]
	if resume: book.path = "user://qa_"+mode+".shift"
	root.add_child(front)
	current_scene = front
	if width in [960,1280,1920,1600]: root.size = Vector2i(width,720 if "wide" in args else roundi(width*.5625))
	await wait_frames(8)
	if mode=="menu":
		await menu()
	elif mode=="prefs":
		check(front.prefs.settings.Sensitivity==14 and front.prefs.keys[0]==KEY_R,"independent preference reload")
	else:
		await restore(mode)
	front.clear_world()
	front.queue_free()
	await wait_frames(12)
	await create_timer(.35).timeout
	print("DONE errors=",errors)
	quit(errors)


func loading() -> void:
	while front.busy: await process_frame
	print("READY ms ",(Time.get_ticks_usec()-front.load_mark)/1000.0)


func menu() -> void:
	await capture("menu")
	front.options()
	await capture("settings")
	for id: String in front.PAGES:
		front.options(id)
		await capture(id)
		if id=="Controls":
			front.prefs.settings.Sensitivity = 14
			front.rebind(0)
			await press(KEY_R)
			check(front.prefs.keys[0]==KEY_R,"rebind")
		if id=="Comfort":
			await press(KEY_RIGHT)
			await press(KEY_LEFT)
		front.options()
	front.home()
	front.new_game()
	if front.page=="Confirm": await press(KEY_ESCAPE)
	front.launch({})
	await loading()
	await wait_frames(16)
	if DisplayServer.get_name()!="headless": await journal_time(front.game.shift)
	check(front.game!=null and book.latest().get("step")==Step.READ,"new save")
	await press(KEY_ESCAPE)
	check(paused and front.page=="Pause","Esc pauses")
	await capture("pause")
	await press(KEY_ESCAPE)
	check(not paused and not front.desk.visible,"resume")
	await press(KEY_F1)
	check(paused and front.page=="Comfort","single F1 screen")
	for option: String in ["Quieter scares","Reduced flashing","Reduced camera motion","Subtitles","Lighting","Render scale","Weather"]:
		front.adjust(option,-1)
	var g: Node3D = front.game
	check(g.director.reduced_flashing and g.director.quiet_stings and not g.player.camera_motion_enabled and g.shift.hud.speech.modulate.a==0,"comfort gates")
	check(not g.get_parent().glow and root.scaling_3d_scale<1 and g.get_node("../Crash/HazardTimer").paused,"graphics and steady hazards")
	for option: String in ["Quieter scares","Reduced flashing","Reduced camera motion","Subtitles","Lighting","Render scale","Weather"]:
		front.adjust(option,1)
	front.pause_shift()
	front.confirm("Restart the shift?",front.launch.bind({}))
	await capture("confirm")
	await press(KEY_ESCAPE)
	check(paused and front.page=="Pause","cancel discard")
	front.launch({})
	await wait_frames(16)
	check(not is_instance_valid(g) and front.game.shift.step==Step.READ,"restart releases old scene")
	front.home()
	await capture("continue")
	front.continue_game()
	await wait_frames(20)
	check(front.game.shift.step==Step.READ,"continue")
	front.credits()
	await capture("credits")
	await press(KEY_ENTER)
	check(front.page=="Home" and not front.world,"credits return")


func restore(mode: String) -> void:
	var d := book.latest()
	check(d.get("step")==(Step.FIND if mode=="early" else Step.get(mode)),"found "+mode)
	if d.is_empty(): return
	await capture("continue_"+mode)
	front.continue_game()
	await loading()
	await wait_frames(85)
	var game: Node3D = front.game
	var s: Node = game.shift
	var inv: Node = s.investigation
	check(s.step==d.step and s.documents==d.docs and s.clues==d.clues and inv.finished==d.done,"journal restore")
	check(inv.has_key()==d.elec and inv.field.key.visible!=d.elec and s.pickup.visible!=d.brass,"unique pickups")
	check(s.search.tool.visible==(d.box and not d.driver) and s.search.screws.locked!=d.vent,"tool and vent")
	check(game.resolved==d.escaped and not game.failing and game.player.is_on_floor(),"safe spawn")
	check(inv.power_door.locked==(d.step in [Step.PROBE,Step.HUNT,Step.BRING,Step.ANSWER]),"electrical lock")
	check(inv.restored==s.breaker.powered and s.station._supply_snapshot.is_empty()==(not inv.outage or inv.restored),"circuits")
	check(game.director.pace.history==d.events,"encounter memory")
	if mode=="early":
		check(inv.restored and not inv.can_repair() and s.search.next_step()==Step.FIND,"power survives out-of-order restore")
	await capture("restored_"+mode)
	if DisplayServer.get_name()!="headless": await journal_time(s)
	if "repeat" in args:
		for i in 4:
			front.home()
			await wait_frames(35)
			print("FREE ",i," ",Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0," MiB, nodes ",get_node_count()," orphans ",Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
			front.continue_game()
			await loading()
			await wait_frames(60)
			check(front.game.shift.step==d.step,"repeat checkpoint")
			print("LIVE ",i," ",Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0," MiB, nodes ",get_node_count()," orphans ",Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))


func journal_time(s: Node) -> void:
		for i in 2:
			await RenderingServer.frame_post_draw
			var begin := Time.get_ticks_usec()
			s.journal.open(s)
			var sync := Time.get_ticks_usec()-begin
			var worst := 0
			for j in 18:
				await RenderingServer.frame_post_draw
				var now := Time.get_ticks_usec()
				worst=maxi(worst,now-begin)
				begin=now
			print("JOURNAL ",i," sync_us=",sync," max_us=",worst)
			s.journal.hide()
			await wait_frames(20)


func safety() -> void:
	book.path="user://qa_corrupt.shift"
	var source := Campaign.new()
	source.path = "user://qa_LEAVE.shift"
	var d := source.latest()
	check(not d.is_empty() and book.write(d) and book.write(d),"rotate")
	if d.is_empty(): return
	var bad := d.duplicate(true)
	bad.version=19
	check(not book.write(bad) and book.latest()==d,"reject version")
	bad=d.duplicate(true)
	bad.elec=false
	check(not book.write(bad) and book.latest()==d,"reject conflicting key")
	var f := FileAccess.open(book.path,FileAccess.WRITE)
	f.store_string("damaged")
	f.close()
	check(book.latest()==d and book.notice.contains("Recovered"),"recover backup")
	f = FileAccess.open(book.path+".bak",FileAccess.WRITE)
	f.store_string("truncated")
	f.close()
	check(book.latest().is_empty() and book.notice!="","unrecoverable feedback")
	check(book.write(d),"rebuild")
	var path := ProjectSettings.globalize_path(book.path)
	DirAccess.rename_absolute(path,path+".tmp")
	check(book.latest()==d and book.write(d),"recover interrupted write")
