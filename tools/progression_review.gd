extends "res://tools/expanded_shift.gd"
## Input-driven progression through the real first-hit ray. Standing points isolate prop reach.
const Doc := Text.Document
const POWER := Vector3(10.1,1.3,-11.7)
const BREAKER := Vector3(7.29,1.51,-13.85)
var inquiry: Node
var resets := 0
var visits: Array[int] = []
var filming := "film" in OS.get_cmdline_user_args()
var recording := false
var serial := 0
var load_point := 0
var step_peak: Dictionary = {}
var prior := 0
var voice_peak := -200.0

func boot() -> void:
	load_point = Time.get_ticks_usec()
	await start()
	print("ready_ms ",(Time.get_ticks_usec()-load_point)/1000.0)
	player.set_process_unhandled_input(false)
	inquiry = shift.investigation
	visits.clear()
	shift.objective_changed.connect(func(task: int) -> void: visits.append(task))
	director = scene.get_node("Encounters")
	visitor = director.actor
	cue = scene.get_node("Audio/Cue")
	check(shift.step==Step.READ and inquiry.power_door.locked and shift.inventory.items().is_empty(),"new shift locked")
	check(shift.documents.is_empty() and inquiry.field.key.visible and not inquiry.outage and not visitor.visible,"evidence reset")
	check(not shift._panel.enabled and not search.code_lock.enabled,"no early repair")

func run() -> void:
	root.unfocusable = true
	station_path = "res://scenes/levels/northline_progression_review.tscn"
	check(ResourceLoader.exists(station_path), "approved progression fallback")
	await boot()
	if "edges" in OS.get_cmdline_user_args():
		await edges()
	else:
		if measure and graphical:
			RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
			RenderingServer.frame_post_draw.connect(_frame)
			RenderingServer.frame_post_draw.connect(_stalls)
		if filming:
			RenderingServer.frame_post_draw.connect(_film)
		await routine()
		await blackout()
		await evidence()
		await repair()
		await conclusion()
		if measure and graphical:
			RenderingServer.frame_post_draw.disconnect(_frame)
			RenderingServer.frame_post_draw.disconnect(_stalls)
			print("Peak by task ms ",step_peak," Voice dB ",voice_peak)
			report()
		if filming:
			RenderingServer.frame_post_draw.disconnect(_film)
			print("FRAMES ",serial)
	await release_station()
	await boot()
	await release_station()
	print("DONE errors=",failures)
	quit(failures)

func _stalls() -> void:
	var now := Time.get_ticks_usec()
	var label: String = Step.keys()[shift.step]
	if ui.note.visible:
		label = "Record"
	if journal.visible:
		label = "Journal"
	if prior:
		step_peak[label] = maxf(step_peak.get(label,0.0),(now-prior)/1000.0)
	prior = now
	voice_peak = maxf(voice_peak,AudioServer.get_bus_peak_volume_left_db(AudioServer.get_bus_index("Voice"),0))

func frame(id: String) -> void:
	if filming:
		print("EDIT ",id," ",serial)
		if shots:
			await RenderingServer.frame_post_draw
			var path := "res://reviews/northline_progression/"+id+".png"
			check(root.get_texture().get_image().save_png(path)==OK,id)
	else:
		await super(id)

func _film() -> void:
	if recording:
		var path := OS.get_cmdline_user_args()[-1].path_join("north_%04d.jpg"%serial)
		if root.get_texture().get_image().save_jpg(path,.96)!=OK:
			quit(1)
		serial+=1

func still(id: String, delay := 22) -> void:
	await ticks(delay)
	await frame(id)

func routine() -> void:
	await stand(Vector3(-5.85,0,8.42), Vector3(1,1.37,2))
	recording=true
	await still("powered",80)
	recording=false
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
	await stand(Vector3(8.83,0,.35),Vector3(8.24,1.15,2.09))
	recording=true
	await still("ring",51)
	await press(KEY_E)
	check(shift.step==Step.LISTEN and not visitor.visible,"call with no actor")
	await ticks(57)
	recording=false
	if AudioServer.get_driver_name()!="Dummy":
		check(inquiry.voice.playing,"audible caller source")
	await stand(Vector3(6.22,0,3.36),Vector3(8,1.52,-.02))
	await ticks(245)
	await frame("caller")
	check(not ui.subtitle.text.is_empty(),"live caption")
	await ticks(620)
	recording=true
	await still("warning",157)
	if filming:
		await ticks(180)
		await frame("last_words")
	await until(Step.PROBE,470)
	check(inquiry.outage and not inquiry.voice.playing and not ui.speech.visible,"disconnect cuts feed")
	await still("blackout",84)
	recording=false

func circuits(on: bool) -> void:
	for control: ElectricalSwitch in [scene.get_node("Storage/Switch"),scene.get_node("Utility/Switch")]:
		check(control.powered==on and control.component.enabled==on,"local switch "+str(control.get_path()))
		for lamp: Light3D in control.lights:
			check(lamp.visible==on,"local lamp "+str(lamp.name))
	for group: StringName in scene.CIRCUITS:
		for node in get_nodes_in_group(group):
			if node is Light3D:
				check(node.visible == on,"light "+str(node.name))
			elif node is MeshInstance3D and not on:
				check(not node.get_active_material(0).emission_enabled,"unlit "+str(node.name))
			elif node is Label3D:
				check(node.shaded != on,"display "+str(node.name))
	for fixture: MeshInstance3D in inquiry.fixtures:
		check(fixture.get_active_material(0).emission_enabled==on,"model LED "+str(fixture.get_path()))
	var tv := scene.get_node("Shop/Television")
	check(tv.is_processing()==on and bool(tv.screen.get_shader_parameter("power"))==on,"CRT supply")
	if AudioServer.get_driver_name()!="Dummy":
		for id in ["Shop","Checkout","Cooler","Storage","Cabinet"]:
			check(scene.get_node("Audio/"+id).playing==on,"supply sound "+id)
		check(tv.playing==on and scene.get_node("Audio/Exterior").playing,"storm independent")
	check(scene.get_node("Rain").visible and float(scene.wet.get_shader_parameter("canopy"))==float(on),"rain and reflections")

func blackout() -> void:
	circuits(false)
	inquiry.disconnect_call()
	check(visits.count(Step.PROBE)==1 and not inquiry.can_repair(),"single outage")
	await press(KEY_F)
	check(torch.visible,"independent beam")
	await use_at(6.3,-3.4,Vector3(6.3,1.27,-4.6))
	await ticks(60)
	await walk_to(Vector3(6.3,0,-6.25))
	await walk_to(Vector3(8.68,0,-6.25))
	await press(KEY_E)
	await ticks(60)
	await walk_to(Vector3(10.88,0,-6.25))
	await blocked(Vector3(10.88,0,-6.25),Vector3.LEFT)
	await walk_to(Vector3(11.65,0,-6.25))
	await ticks(56)
	check(scene.get_node("Staff/SideExit").state==0,"push bar one way")
	await walk_to(Vector3(11.65,0,-11.7))
	await stand(Vector3(11.65,0,-11.7),POWER)
	recording=true
	await still("door",48)
	await press(KEY_E)
	await still("locked",106)
	recording=false
	await press(KEY_E)
	check(inquiry.power_door.locked and shift.step==Step.HUNT and visits.count(Step.HUNT)==1,"locked once")
	await press(KEY_J)
	await still("hunt")
	check(journal.visible and journal.content.get_child(1).text=="Find the Power Room Key","journal hunt")
	await press(KEY_ESCAPE)
	await use_at(0,11,Vector3(-.45,1.3,9.6))
	await ticks(60)
	await walk_to(Vector3(0,0,7.75))
	check(scene.get_node("Storefront/EntranceRight").state==2,"paired reentry")

func inspect_record(doc: int, pos: Vector3, id: String, vehicle := false) -> void:
	var node: StaticBody3D = inquiry.field.evidence[doc]
	var target: Vector3 = node.global_position
	if vehicle:
		target = node.get_child(0).global_position if node.get_child(0) is CollisionShape3D else node.find_children("*","CollisionShape3D",true,false)[0].global_position
	await stand(pos,target)
	var component := node.get_node("Interactable")
	print("PROBE ",id," ",pos," -> ",target," actual=",ray.get_collider()," ",ray.shown_action)
	check(ray.target==component,"reachable "+id)
	if ray.target!=component:
		return
	recording = id in ["register","van","badge","dashcam"]
	await still(id+"_target",27)
	await press(KEY_E)
	if vehicle:
		await press(KEY_E)
		await ticks(61)
		check(node.opened and not node.moving and ray.target==component,"clear lid "+id)
		await still(id+"_open",48)
		await press(KEY_E)
	await still(id,115 if recording else 22)
	if id=="dashcam" and filming:
		check(inquiry.voice.playing,"cam playback before end")
		await ticks(287)
	recording=false
	check(ui.note.visible and doc in shift.documents,"read "+id)
	var slip: Control = ui.note.get_node("Slip")
	check(slip.get_node("Message").get_rect().end.y<=slip.get_node("Sign").position.y+2,"body fits "+id)
	if doc==Doc.RECORDING and not filming and AudioServer.get_driver_name()!="Dummy":
		check(inquiry.voice.playing,"dashcam voice")
	await press(KEY_ESCAPE)
	if vehicle:
		await ticks(54)
		check(not node.opened and not node.moving and player.position.distance_to(pos)<.1,"no trap "+id)
	check(not ui.note.visible and shift.ray.accepts_gameplay_input(),"controls "+id)

func evidence() -> void:
	await inspect_record(Doc.HANDOVER,Vector3(7.98,0,-7.52),"handover")
	await inspect_record(Doc.REGISTER,Vector3(8.19,0,-7.49),"register")
	await stand(Vector3(20.6,0,10.6),Vector3(20,1,-4))
	recording=true
	await still("parking")
	await walk_to(Vector3(20.6,0,7.22))
	recording=false
	await inspect_record(Doc.ROTA,Vector3(15.1,0,-1.3),"hatch",true)
	await inspect_record(Doc.CARGO,Vector3(21.31,0,-6),"van",true)
	await inspect_record(Doc.ROAD_BAG,Vector3(28.03,0,3),"trunk",true)
	await inspect_record(Doc.SERVICE,Vector3(11.96,0,6),"pickup",true)
	await stand(Vector3(10.28,0,34.74),Vector3(20,.32,25.4))
	recording=true
	await still("skid")
	await walk_to(Vector3(13.6,0,34.74))
	recording=false
	await stand(Vector3(18.66,0,25.48),Vector3(23,.92,21.96))
	var hazards := scene.get_node("Crash/Hazards")
	var was: bool = hazards.visible
	for i in 40:
		if hazards.visible!=was:
			break
		await physics_frame
	check(hazards.visible!=was,"independent hazards")
	recording=true
	for i in 46:
		if hazards.visible:
			break
		await physics_frame
	await frame("wreck")
	await ticks(38)
	await walk_to(Vector3(20,0,23.6))
	recording=false
	var wreck := scene.get_node("Crash/Wreck") as Node3D
	await inspect_record(Doc.BADGE,wreck.to_global(Vector3(1.63,0,-.76)),"badge")
	await inspect_record(Doc.WALLET,wreck.to_global(Vector3(1.54,0,-.45)),"wallet")
	await inspect_record(Doc.RECORDING,wreck.to_global(Vector3(1.54,0,-.33)),"dashcam")
	await inspect_record(Doc.TRACKS,Vector3(20.82,0,22.61),"prints")
	await collect_power_key()

func collect_power_key() -> void:
	var key_node := inquiry.field.key as StaticBody3D
	await stand(Vector3(18.31,0,21.7),key_node.global_position)
	recording=true
	await still("key",69)
	check(ray.target==key_node.component,"key in reach")
	await press(KEY_E)
	await still("pickup_feedback",86)
	recording=false
	check(inquiry.has_key() and not key_node.visible and key_node.get_node("CollisionShape3D").disabled,"key retired")
	check(not shift.inventory.acquire(key_node.item),"no duplicate")
	if inquiry.outage:
		check(shift.step==Step.BRING,"return instruction")


func repair() -> void:
	await stand(Vector3(11.55,0,-11.7),POWER)
	recording=true
	await ticks(34)
	await press(KEY_E)
	await still("unlock",81)
	recording=false
	check(shift.step==Step.FIND and not inquiry.power_door.locked and inquiry.power_door.state==2,"mechanical access")
	await walk_to(Vector3(7.29,0,-11.7))
	await stand(Vector3(7.29,0,-12.84),BREAKER)
	await press(KEY_E)
	check(not shift._panel.enabled and not inquiry.restored,"cabinet needs tool")
	await use_at(7.29,-12.84,Vector3(7.77,1.56,-13.995),"Read memo")
	await press(KEY_ESCAPE)
	await use_at(3.46,-5.88,shift.pickup.position)
	await use_at(-2.8,-12.28,Vector3(-2.8,1.37,-13.37))
	await ticks(66)
	check(ray.target==search.note,"locker open")
	await press(KEY_E)
	await press(KEY_ESCAPE)
	await use_at(-3.62,18,Vector3(-4.67,.945,18),"Inspect service tag")
	await use_at(-2.13,-12.71,Vector3(-2.125,1.105,-13.473))
	check(wheels.visible,"combination")
	recording=true
	await still("puzzle",54)
	for digit: Key in [KEY_1,KEY_1,KEY_1,KEY_ENTER]:
		await press(digit)
	await ticks(32)
	recording=false
	check(wheels.visible and not inquiry.restored and search.code_lock.locked,"incorrect combination")
	await press(KEY_ESCAPE)
	await press(KEY_E)
	for code: Key in [KEY_0,KEY_2,KEY_7,KEY_ENTER]:
		await press(code)
	await ticks(55)
	check(ray.target==search.tool.component,"visible tool")
	await press(KEY_E)
	check(shift.step==Step.OPEN and search.screws.locked,"tool before letter")
	await use_at(7.29,-12.84,BREAKER,"Unscrew cabinet")
	await ticks(66)
	check(shift.step==Step.RESET and inquiry.can_repair(),"breaker enabled")
	await stand(Vector3(12,0,-11.7),POWER)
	check(not inquiry.power_door.locked and shift.step==Step.RESET,"return path")
	await stand(Vector3(7.29,0,-12.84),BREAKER)
	recording=true
	await still("breaker",44)
	await press(KEY_E)
	await still("restored",83)
	recording=false
	await press(KEY_E)
	check(inquiry.restored and visits.count(Step.RESTORED)==1 and not inquiry.can_repair(),"one restoration")
	circuits(true)
	await until(Step.MESSAGE,720)
	await press(KEY_F)
	await stand(Vector3(6.22,0,3.36),Vector3(8,1.52,-.02))
	recording=true
	await still("restored_shop",63)
	recording=false
	await use_at(8.94,.37,Vector3(9.94,1.51,.37),"Use screwdriver")
	await ticks(48)
	await press(KEY_E)
	check(ui.note.visible and Doc.MESSAGE in shift.documents,"letter")
	await press(KEY_ESCAPE)
	verify_handoff()

func verify_handoff() -> void:
	check(shift.step==Step.WINDOW and visitor.visible and shift.inventory.items().size()==3,"Visitor V2 handoff")

func conclusion() -> void:
	await press(KEY_J)
	journal._select(2)
	await still("records")
	check(journal.content.get_rect().end.y<536,"document grid fits")
	journal._select(1)
	await still("inventory")
	journal._select(3)
	await still("clues")
	await press(KEY_ESCAPE)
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
	check(shift.step==Step.LIMIT and journal.visible and journal.content.get_child(-1).get_child_count()==inquiry.finished.size(),"journal complete")
	recording=true
	await still("journal_complete",97)
	recording=false
	check(journal.content.get_rect().end.y<536,"summary fits")
	await press(KEY_J)

func edges() -> void:
	await use_at(11.6,-11.7,POWER)
	check(inquiry.power_door.locked and shift.step==Step.READ,"locked from start")
	await collect_power_key()
	await use_at(11.6,-11.7,POWER)
	check(inquiry.power_door.locked and shift.step==Step.READ,"early key waits")
	shift._enter(Step.ANSWER)
	await use_at(8.83,.35,Vector3(8.24,1.15,2.09))
	await press(KEY_SPACE)
	check(shift.step==Step.BRING and not Step.HUNT in visits and shift.documents.is_empty(),"early key and skip")
	await use_at(11.55,-11.7,POWER)
	check(not inquiry.power_door.locked and not shift._panel.enabled and shift.step==Step.FIND,"no optional clues required")
	await release_station()
	await boot()
	inquiry.voice_enabled=false
	shift._enter(Step.ANSWER)
	await use_at(8.83,.35,Vector3(8.24,1.15,2.09))
	check(ui.speech.visible and not inquiry.voice.playing,"caption without playback")
	await until(Step.PROBE,1400)
	await collect_power_key()
	check(not Step.HUNT in visits and shift.step==Step.BRING,"skip door probe and all evidence")
	for task in [Step.ANSWER,Step.LISTEN,Step.HUNT,Step.RESET,Step.RESTORED,Step.WINDOW]:
		await release_station()
		await boot()
		shift._enter(task)
		if task==Step.LISTEN:
			inquiry.call_start()
		await ticks(9)
