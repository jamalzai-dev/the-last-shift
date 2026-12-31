extends "res://tools/survival_review.gd"
const Campaign := preload("res://scripts/final/campaign.gd")
const OUTPUT_E := "res://reviews/final_release_candidate/"
var book := Campaign.new()
var finale: Node
var finished := false


func setup(modals := false) -> void:
	super(modals)
	finale = scene.get_node("Finale")
	book.path = "user://qa_route.shift"
	finale.store = book
	finale.completed.connect(func() -> void: finished = true)
	shift = scene.get_node("Shift")
	if "views" in args or "bank" in args or "departure" in args or "ending_only" in args:
		finale.restoring = true
	else:
		shift.objective_changed.connect(stash)


func stash(step: int) -> void:
	if not finale.restoring and step in Campaign.STOPS and step!=Step.READ and "sequence" not in args:
		var data := book.latest()
		check(data.get("step")==step,"recorded "+Step.keys()[step])
		if not data.is_empty():
			var copy := Campaign.new()
			copy.path = "user://qa_"+Step.keys()[step]+".shift"
			check(copy.write(data),"checkpoint copy")


func run() -> void:
	root.unfocusable = true
	station_path = "res://scenes/levels/northline_shift.tscn"
	await boot()
	game = scene.get_node("Survival")
	ai = game.hunter
	ai.rng.seed = 19
	director.pace.rng.seed = 92
	unit = game.shelters[0]
	if measure:
		RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
		RenderingServer.frame_post_draw.connect(meter)
	if "ending_only" in args:
		book.path = "user://qa_CALLBACK.shift"
		book.restore(game,book.latest())
		await ticks(90)
		check(shift.step==Step.CALLBACK and game.resolved,"restored callback")
		await answer_and_leave()
	elif "departure" in args:
		await departure()
	elif "sequence" in args:
		await out_of_order()
	elif "views" in args:
		await gallery()
	elif "bank" in args:
		await bank()
	else:
		await routine()
		section = "blackout"
		if "short" in args:
			await collect_power_key()
		else:
			await blackout()
			await evidence()
		await repair()
		print("PSYCHOLOGICAL ",director.pace.history)
		if game.active:
			await letter()
			await failure_loop()
			if not game.failing: await evade()
			if game.resolved: await last_call()
	if measure:
		RenderingServer.frame_post_draw.disconnect(meter)
		numbers()
	print("COST ",ai.cost_us," / ",ai.ticks," nav ",game.motor.nav.setup_ms)
	for speaker: Node in scene.find_children("*","AudioStreamPlayer3D",true,false)+scene.find_children("*","AudioStreamPlayer",true,false):
		speaker.stop()
	await ticks(18)
	await release_station()
	print("DONE errors=",failures)
	quit(failures)


# Reach the same breaker using a remembered combination, before locker 7.
func out_of_order() -> void:
	var prior := Campaign.new()
	prior.path = "user://qa_BRING.shift"
	finale.restoring = true
	prior.restore(game,prior.latest())
	await ticks(70)
	finale.restoring = false
	await use_at(11.55,-11.7,POWER)
	await ticks(80)
	await use_at(-2.13,-12.71,Vector3(-2.125,1.105,-13.473))
	for code: Key in [KEY_0,KEY_2,KEY_7,KEY_ENTER]: await press(code)
	await ticks(55)
	await press(KEY_E)
	await use_at(7.29,-12.84,BREAKER,"Unscrew cabinet")
	await ticks(75)
	await press(KEY_E)
	await until(Step.FIND,720)
	var early := book.latest()
	check(early.get("restored",false) and early.get("driver",false) and not early.get("brass",true),"power before locker")
	var copy := Campaign.new()
	copy.path = "user://qa_early.shift"
	check(copy.write(early),"early power fixture")


func departure() -> void:
	book.path = "user://qa_LEAVE.shift"
	book.restore(game,book.latest())
	shift.hud.dismiss_objective()
	game.menu.hint("")
	await stand(Vector3(0,0,23.8),Vector3(0,1.2,34))
	await ticks(60)
	Input.action_press("move_forward")
	for i in 340:
		if player.position.z>=32.1: break
		await physics_frame
	Input.action_release("move_forward")
	await ticks(34)
	for i in 106:
		player.rotation.y = PI*(1.0-smoothstep(0,105,i))
		await physics_frame
	Input.action_press("move_back")
	await ticks(60)
	Input.action_release("move_back")
	await ticks(558)
	check(finished,"departure on foot")


func enter() -> void:
	await super()
	await snap("hiding")


func bank() -> void:
	await mock()
	await stand(Vector3(28,1.1,21),Vector3(35,2,21))
	game.motor.start(Vector3(24,0,24),player.position)
	ai.grace = 0
	ai.last_seen = player.position
	ai.change(State.PURSUE)
	await wait_out()
	check(not game.failing and game.resolved,"bank withdrawal")


func last_call() -> void:
	section = "departure"
	check(book.latest().get("escaped",false),"survival stored")
	await stand(Vector3(-5.85,0,8.32),Vector3(-4.4,1.5,9.7))
	await ticks(160)
	check(shift.step==Step.RETURN,"Pantry destination")
	await walk_to(Vector3(-5.85,0,3))
	await walk_to(Vector3(-5.85,0,-1.98))
	await walk_to(Vector3(-5.85,0,-3.35))
	await walk_to(Vector3(-4,0,-3.35))
	check(shift.step==Step.CALLBACK and not visitor.visible,"ring after stockroom")
	await answer_and_leave()


func answer_and_leave() -> void:
	await use_at(8.83,.35,Vector3(8.24,1.15,2.09),"Answer the phone")
	await ticks(25)
	check(ui.note.visible and Doc.SLIP in shift.documents,"return slip")
	await snap("return_slip")
	await press(KEY_ESCAPE)
	check(shift.step==Step.LEAVE,"last instruction")
	await press(KEY_J)
	await ticks(20)
	print("JOURNAL ",journal.content.get_rect())
	check(journal.visible and journal.content.get_child(-1).get_global_rect().end.y<journal.get_node("Page/Desk/Footer").global_position.y,"final journal fits")
	await snap("journal")
	journal._select(2)
	await ticks(15)
	print("RECORDS ",journal.content.get_rect())
	check(journal.content.get_child(-1).get_global_rect().end.y<journal.get_node("Page/Desk/Footer").global_position.y,"records fit")
	await snap("records")
	await press(KEY_J)
	# The stand helper skips the walk from checkout to the highway. Allow the
	# 3.5 s callback to hang up before triggering the separate highway take.
	await ticks(240)
	check(not inquiry.voice.playing,"checkout receiver stopped before highway")
	await stand(Vector3(0,0,32.3),Vector3(0,1.36,20))
	await stand(Vector3(0,0,34.3),Vector3(0,1.36,20 if "short" not in args else 39))
	await ticks(134)
	check(visitor.visible and finale.ending and ui.speech.visible and (inquiry.voice.playing or AudioServer.get_driver_name()=="Dummy"),"canopy and voice")
	await snap("ending" if "short" not in args else "missed")
	await ticks(460)
	check(finished and game.menu.shade.color.a==1,"credits transition")


func gallery() -> void:
	shift.hud.dismiss_objective()
	game.menu.hint("")
	for view_data: Array in [["mart",-5.85,8.42,1,1.37,2],["stockroom",-3.5,-5.4,-2.7,1.25,-10],["staff",6.27,-5.34,7.62,1.43,-8.37],["forecourt",-6.9,29.8,1.25,2.36,18],["parking",20.6,10.6,20,1,-4],["highway",-11.45,35.75,1,1.37,33],["crash",19.5,20.29,23,.89,22],["counter",5.8,4.55,8.47,1.44,.6]]:
		await stand(Vector3(view_data[1],0,view_data[2]),Vector3(view_data[3],view_data[4],view_data[5]))
		await snap(view_data[0])
	await stand(Vector3(6.22,0,3.36),Vector3(8,1.52,-.02))
	inquiry.darken()
	await ticks(20)
	await snap("outage")
	await press(KEY_F)
	await ticks(20)
	await snap("beam")
	scene.restore_supply()
	inquiry.restarted()
	director._manual = true
	await exhibit("shelf")


func frame(id: String) -> void:
	if id in ["shelf","powered","caller","blackout","wreck","restored_shop","hatch_open","trunk_open","letter","pickup_open","dashcam"]: await snap(id)


func snap(id: String) -> void:
	if not shots or not graphical: return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(OUTPUT_E+id+".png")==OK,id)
