extends "res://tools/visitor_review.gd"
## Use physical key events with deterministic standing points at the new props.
func run() -> void:
	root.unfocusable = true
	station_path = "res://scenes/levels/northline_expanded_review.tscn"
	await start()
	player.set_process_unhandled_input(false)
	director = scene.get_node("Encounters")
	visitor = director.actor
	cue = scene.get_node("Audio/Cue")
	if graphical and measure:
		RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
		RenderingServer.frame_post_draw.connect(_frame)
	await supply()
	await closing()
	await maintenance()
	await sightings()
	if graphical and measure:
		RenderingServer.frame_post_draw.disconnect(_frame)
		report()
	await release_station()
	await start()
	check(not scene.get_node("Encounters/Visitor").visible and shift.step==Step.READ and shift.inventory.items().is_empty(),"clean return")
	await release_station()
	print("DONE errors=",failures)
	quit(failures)

func supply() -> void:
	var tv := scene.get_node("Shop/Television")
	var lamp := scene.get_node("Crash/Hazards")
	var storm := scene.get_node("Rain")
	check(storm.visible and storm.get_child_count()==12,"zoned rain")
	check(shift.step==Step.READ and tv.is_processing(),"CRT ready")
	scene.cut_supply()
	await ticks(9)
	var old: bool = lamp.visible
	for group: StringName in scene.CIRCUITS:
		for item in get_nodes_in_group(group):
			if item is Light3D:
				check(not item.visible,"off "+str(item.name))
			if item is MeshInstance3D:
				check(not item.get_active_material(0).emission_enabled,"dark "+str(item.name))
	await ticks(33)
	check(lamp.visible!=old and storm.visible and shift.step==Step.READ,"independent hazards and storm")
	check(not tv.playing and not tv.is_processing() and tv.screen.get_shader_parameter("power")==0,"CRT off")
	scene.restore_supply()
	await ticks(9)
	if AudioServer.get_driver_name()!="Dummy":
		check(tv.playing and scene.get_node("Audio/Cooler").playing,"powered ambience")
	check(shift.step==Step.READ,"isolated power test")

func use_at(x: float,z: float,p: Vector3, action := "") -> void:
	await stand(Vector3(x,0,z),p)
	check(ray.target!=null and (not action or ray.shown_action==action),"target "+str(p)+" "+ray.shown_action+" "+str(ray.get_collider()))
	await press(KEY_E)

func until(next: int,limit: int) -> void:
	for j in limit:
		if shift.step==next:
			break
		await physics_frame
	check(shift.step==next,"step "+str(Step.keys()[next])+" actual "+str(Step.keys()[shift.step]))

func closing() -> void:
	await use_at(8.83,.35,Vector3(8.69,1.09,2.098),"Read checklist")
	await press(KEY_ESCAPE)
	await press(KEY_TAB)
	check(ui.notice.visible and shift.step==Step.COLLECT,"recall")
	await use_at(-4,-3.3,Vector3(-4.4,1.3,-4.6))
	await ticks(59)
	await use_at(-4.52,-6,Vector3(-5.75,.53,-6),"Take milk box")
	await use_at(-1.27,-.19,Vector3(-2.05,1.37,-.19),"Restock milk")
	await ticks(90)
	check(shift.dairy.top_row.visible_instance_count==shift.dairy.top_row.instance_count,"visible restock")
	await use_at(-4.59,-12.22,Vector3(-4.586,1.3,-13.59),"Check delivery")
	await press(KEY_ESCAPE)
	await use_at(3.26,-5.95,Vector3(4.21,.79,-5.95),"Check delivery")
	await press(KEY_ESCAPE)
	check(shift.step==Step.LOG and cue.position.z>9,"window knocks")
	await use_at(8.83,.35,Vector3(7.34,1.35,.57),"Record deliveries")
	await until(Step.ANSWER,440)
	check(cue.position.is_equal_approx(shift.phone.position),"phone position")
	await use_at(8.83,.35,Vector3(8.24,1.15,2.09),"Answer phone")
	await until(Step.LISTEN,20)
	await until(Step.SILENCE,2250)
	await until(Step.OPEN,600)
	check(not scene.get_node("Shop/Lighting/EastFront").visible and "parking" in shift.current_instruction(),"existing outage directions")
	await press(KEY_F)
	await use_at(11.6,-11.7,Vector3(10.1,1.3,-11.7))
	await ticks(60)
	await use_at(7.29,-12.84,Vector3(7.29,1.51,-13.85),"Open cabinet")
	await ticks(55)
	await press(KEY_E)
	await until(Step.RESTORED,60)
	check(scene.get_node("Shop/Lighting/EastFront").visible,"restored lights")
	await press(KEY_F)
	await until(Step.FIND,720)
	await use_at(7.29,-12.84,Vector3(7.77,1.56,-13.995),"Read memo")
	await press(KEY_ESCAPE)

func maintenance() -> void:
	await use_at(3.46,-5.88,shift.pickup.position)
	await use_at(-2.8,-12.28,Vector3(-2.8,1.37,-13.37))
	await ticks(66)
	check(ray.target==search.note,"locker open")
	await press(KEY_E)
	await press(KEY_ESCAPE)
	await use_at(-3.62,18,Vector3(-4.67,.945,18),"Inspect service tag")
	await use_at(-2.13,-12.71,Vector3(-2.125,1.105,-13.473))
	check(wheels.visible,"combination")
	for code: Key in [KEY_0,KEY_2,KEY_7,KEY_ENTER]:
		await press(code)
	await ticks(55)
	check(ray.target==search.tool.component,"visible tool")
	await press(KEY_E)
	await use_at(8.94,.37,Vector3(9.94,1.51,.37),"Use screwdriver")
	await ticks(48)
	await press(KEY_E)
	check(ui.note.visible and Text.Document.MESSAGE in shift.documents,"letter")
	await press(KEY_ESCAPE)
	check(shift.step==Step.WINDOW and visitor.visible and shift.inventory.items().size()==2,"Visitor V2 handoff")

func sightings() -> void:
	await stand(Vector3(-5.85,0,8.32),Vector3(-5.85,1.4,15))
	await ticks(24)
	check(director._seen and visitor.visible,"through expanded front glass")
	await frame("visitor_window")
	await press(KEY_J)
	var t: float = director._elapsed
	await ticks(18)
	check(journal.visible and director._elapsed==t,"journal pauses encounter")
	await press(KEY_ESCAPE)
	await ticks(129)
	aim(Vector3(-5.85,1.35,-3.07))
	await ticks(48)
	check(shift.step==Step.RETURN and director._seen and director.beat==Beat.AISLE,"aisle staged")
	await frame("visitor_aisle")
	await ticks(73)
	check(visitor.animation.current_animation=="Turn","turn")
	await frame("visitor_turn")
	await ticks(74)
	check(visitor.animation.current_animation=="Walk","walk")
	await frame("visitor_walk")
	await ticks(115)
	check(director.beat==Beat.DOOR,"next sighting")
	await walk_to(Vector3(-5.85,0,3))
	await walk_to(Vector3(-5.85,0,-1.98))
	aim(Vector3(-4.55,1.44,-3.87))
	await press(KEY_F)
	await ticks(15)
	await frame("visitor_close")
	check(visitor.visible and torch.visible,"near sight with flashlight")
	await ticks(112)
	check(not visitor.visible and director.beat==Beat.DONE,"disappeared")
	await walk_to(Vector3(-5.85,0,-3.35))
	await walk_to(Vector3(-4,0,-3.35))
	await press(KEY_J)
	check(shift.step==Step.LIMIT and journal.visible and journal.content.get_child(-1).get_child_count()==17,"journal complete")
	await frame("journal_complete")
	await press(KEY_J)
