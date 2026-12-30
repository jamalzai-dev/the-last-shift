extends "res://tools/ward_review.gd"
## Standpoints and fixed seeds are confined to this SceneTree driver.
const State := preload("res://scripts/survival/hunter.gd").Mode
const DEST := "res://reviews/northline_survival/"
const DESK := Vector3(8.83,0,.35)
var game: Node3D
var ai: RefCounted
var unit: Node3D
var segments: Dictionary = {}
var section := "powered"
var peak_mem := 0.0
var begun := 0
var count := 0
var stamp := 0


func run() -> void:
	root.unfocusable = true
	station_path = "res://scenes/levels/northline_survival_review.tscn"
	if shots: DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST))
	await boot()
	current_scene = scene
	game = scene.get_node("Survival")
	ai = game.hunter
	game.menu.persistence = false
	ai.rng.seed = 19
	director.pace.rng.seed = 92
	unit = game.shelters[0]
	print("START ",root.size," ",RenderingServer.get_video_adapter_name()," nav_ms ",game.motor.nav.setup_ms)
	check(game.motor.nav.enabled and game.compartments.size()==4,"doors and cargo online")
	if measure:
		RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
		RenderingServer.frame_post_draw.connect(meter)
	if "story" in args:
		await routine()
		section = "blackout"
		await blackout()
		await evidence()
		await repair()
		print("DIRECTOR ",director.pace.history)
		if game.active:
			await letter()
			if "clip" in args:
				await ticks(94)
			else:
				await failure_loop()
				if not game.failing: await evade()
				if game.resolved: await conclusion()
	else:
		director._manual = true
		if "detail" in args: await detail()
		elif "cover" in args: await cover()
		elif "hide" in args: await hidden()
		elif "seen" in args: await witnessed()
		elif "chase" in args: await chase()
		elif "stock" in args: await stock_run()
		elif "sense" in args: await senses()
		else:
			await mock()
			await letter()
			await failure_loop()
			if "restart" in args:
				if game.failing:
					game.menu.restart.pressed.emit()
					await ticks(90)
					check(current_scene!=scene and current_scene.get_node("Shift").step==Step.READ,"full scene restart")
				quit(failures)
				return
			if not game.failing: await evade()
	if measure:
		RenderingServer.frame_post_draw.disconnect(meter)
		numbers()
	print("HISTORY ",ai.history)
	print("COST ",ai.cost_us," / ",ai.ticks," ticks, peak ",ai.worst_us," us. Routing ",game.motor.nav.cost_us," / ",game.motor.nav.plans)
	ai.cancel()
	for speaker: Node in scene.find_children("*","AudioStreamPlayer3D",true,false)+scene.find_children("*","AudioStreamPlayer",true,false):
		speaker.stop()
	await ticks(12)
	await release_station()
	await create_timer(.3).timeout
	print("DONE errors=",failures)
	quit(failures)


func meter() -> void:
	var now := Time.get_ticks_usec()
	var vp := root.get_viewport_rid()
	var draw := RenderingServer.viewport_get_measured_render_time_cpu(vp)
	var device := RenderingServer.viewport_get_measured_render_time_gpu(vp)
	var mem := Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0
	peak_mem=maxf(peak_mem,mem)
	var label := section
	if game.active: label = State.keys()[ai.state]
	if game.failing and game.menu.failure.visible: label="failure"
	if game.resolved: label="escape"
	if not game.active and visitor.visible: label="apparition"
	if game.active and player.shelter and ai.state!=State.INSPECT and ai.state!=State.CAPTURE: label="enclosure"
	if game.active and game.motor.nav.entering: label="threshold"
	if label=="PURSUE": label+=("_lot" if ai.exterior(player.position) else ("_stock" if player.position.z< -4.6 else "_shop"))
	if game.retries and ai.now<1.2: label="retry"
	if last:
		for tag: String in [label,"total"]:
			if not segments.has(tag): segments[tag]=[[],[],[]]
			segments[tag][0].append((now-last)/1000.0)
			segments[tag][1].append(draw)
			segments[tag][2].append(device)
	last=now


func numbers() -> void:
	for label: String in segments:
		var series: Array = segments[label]
		for a: Array in series: a.sort()
		var values: Array = series[0]
		var n := values.size()
		var median := floori(n*.5)
		print("DSTAT %s %d %.2f %.2f %.2f %.2f %.2f %.2f"%[label,n,1000*n/values.reduce(func(a:float,b:float)->float:return a+b,0.0),values[ceili(.95*n)-1],values[ceili(.99*n)-1],values.back(),series[1][median],series[2][median]])
	print("MEM peak_MB ",peak_mem," static_MB ",Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0)


func frame(id: String) -> void:
	if id in ["letter","journal_complete","restored_shop"]: await snap(id)


func snap(id: String) -> void:
	if not shots or not graphical: return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(DEST+id+".png")==OK,id)


func verify_handoff() -> void:
	check(shift.step==Step.WINDOW and shift.inventory.items().size()==3 and game.active,"power and letter handoff")


func mock() -> void:
	if "retry" in args:
		search.screws.locked=false
		search._remove_cover()
		await ticks(43)
	await stand(DESK,Vector3(9.94,1.51,.37))
	inquiry.outage=true
	inquiry.restored=true
	inquiry.power_door.unlock()
	shift.documents.append(Doc.MESSAGE)
	shift._enter(Step.WINDOW)
	await ticks(4)


func letter() -> void:
	await ticks(8)
	print("SPAWN ",game.body.position," ",ai.state," ",player.position)
	check(game.active and not director.is_physics_processing() and visitor.visible and not director.current,"exclusive physical body")
	await ticks(25)
	aim(game.body.position+Vector3.UP*1.34)
	await ticks(57)
	await snap("manifest")
	await ticks(132)
	aim(game.body.position+Vector3.UP*1.34)
	await snap("stalk")
	await ticks(35)
	await snap("arrival")
	check(ai.state==State.STALK and not ai.can_strike(),"warning grace")


func failure_loop() -> void:
	for loop in (2 if "twice" in args else 1):
		var previous_docs: Array = shift.documents.duplicate()
		var previous_items: Array = shift.inventory.items()
		var previous_clues: Array = shift.clues.duplicate()
		var prev_stock: bool = game.stock.powered
		game.stock.set_power(not prev_stock)
		for i in 1260:
			if not game.failing: aim(game.body.position+Vector3.UP*1.48)
			if ai.state==State.PURSUE and ai.age>.19 and not shot_ids.has("indoor"):
				await snap("indoor")
				shot_ids["indoor"]=true
			if game.failing: break
			await physics_frame
		print("CHASE ",game.body.position," ",ai.history," player ",player.position," exposure ",ai.exposure())
		check(game.failing and ai.state==State.CAPTURE,"unobstructed physical capture")
		if not game.failing: return
		stamp=Time.get_ticks_usec()
		await ticks(11)
		await snap("capture")
		while not game.menu.failure.visible: await physics_frame
		print("FAILURE ms ",(Time.get_ticks_usec()-stamp)/1000.0)
		check(game.menu.retry.has_focus() and player.controls_suspended,"failure focus and control lock")
		await ticks(80)
		await snap("failure")
		if "restart" in args: return
		stamp = Time.get_ticks_usec()
		await press(KEY_ENTER)
		print("RETRY ms ",(Time.get_ticks_usec()-stamp)/1000.0)
		check(not game.failing and game.retries==loop+1 and ai.state==State.MANIFEST,"single retry")
		if game.failing: return
		check(shift.step==Step.WINDOW and inquiry.restored and not inquiry.power_door.locked and game.stock.powered==prev_stock,"checkpoint circuits and lock")
		check(shift.documents==previous_docs and shift.clues==previous_clues and shift.inventory.items()==previous_items,"evidence items clues unchanged")
		check(player.position.distance_to(DESK)<.08 and player.reserve==1 and not player.low and not player.shelter and ray.accepts_gameplay_input(),"safe movement restored")
		check(game.body.position.distance_to(player.position)>5.8 and ai.grace>7 and ai.last_seen==Vector3.INF,"grace and knowledge reset")
		if "story" in args:
			check(not inquiry.field.key.visible and shift.breaker.powered and not inquiry.can_repair() and visits.count(Step.RESTORED)==1,"retired key and repair preserved")
		await ticks(20)
		aim(Vector3(6.3,1.36,-3.5))
		await ticks(12)
		await snap("retry")


func evade() -> void:
	await shelter_run()
	await wait_out()
	if game.resolved and player.shelter: await leave()


func wait_out() -> void:
	for i in 3100:
		if game.resolved or game.failing: break
		await physics_frame
	print("ESCAPE ",game.body.position," ",ai.history)
	check(game.resolved and not visitor.visible and director.is_physics_processing() and director.pace.next>director.pace.now+89,"withdraw and restore director")
	await ticks(40)
	await snap("lot_escape" if "chase" in args else "escape")


func cover() -> void:
	await press(KEY_F1)
	check(paused and game.menu.settings.visible,"comfort pause")
	await snap("comfort")
	await press(KEY_ESCAPE)
	check(not paused and ray.accepts_gameplay_input(),"comfort resume")
	for item: Node3D in game.shelters:
		unit=item
		await front()
		await snap(str(unit.name).to_lower())
		await enter()
		await snap("inside_"+str(unit.name))
		await leave()
		await front()
		await enter()
		await leave()
	await stand(DESK,Vector3(6,1,3))
	Input.action_press("crouch")
	await ticks(28)
	check(player.low and player.head.position.y<.9,"Ctrl stance")
	await snap("checkout")
	await stand(Vector3(17.37,0,-3.6),Vector3(13,1,-2))
	await snap("outdoor_cover")
	Input.action_release("crouch")
	await ticks(28)
	print("STAND ",player.position," ",player.low," ",player.head.position.y)
	check(not player.low and player.head.position.y>1.6,"headroom")


func front() -> void:
	await stand(unit.approach,unit.position+Vector3.UP*1.36)
	print("HANDLE ",unit.name," target ",ray.target," ",ray.shown_action," pos ",player.position," clear ",unit.clear_path(player.position,unit.position))
	check(ray.target==unit.handle,"refuge first hit")


func enter() -> void:
	await press(KEY_E)
	await ticks(25)
	check(player.seating and unit.open>.93,"lift")
	await ticks(63)
	print("INSIDE ",player.position," expected ",unit.position," ",game.hiding.time)
	check(player.shelter==unit and not player.seating and player.position.distance_to(unit.position)<.02 and unit.open==0,"seated and shutter closed")


func leave() -> void:
	await press(KEY_E)
	await ticks(90)
	check(not player.shelter and player.position.distance_to(unit.approach)<.03 and ray.accepts_gameplay_input(),"exit and controls")


func sprint(goal: Vector3) -> void:
	aim(goal+Vector3.UP*1.6)
	Input.action_press("move_forward")
	Input.action_press("sprint")
	for i in 200:
		if player.position.distance_to(goal)<.49: break
		await physics_frame
	Input.action_release("sprint")
	Input.action_release("move_forward")
	await ticks(13)
	check(player.position.distance_to(goal)<.18,"sprint "+str(goal))


func shelter_run() -> void:
	await sprint(Vector3(8.83,0,-2.62))
	await sprint(Vector3(6.3,0,-3.27))
	aim(Vector3(6.3,1.4,-4.6))
	await ticks(6)
	if scene.get_node("Shop/StaffDoor").state==0:
		await press(KEY_E)
		await ticks(57)
	await sprint(Vector3(6.3,0,-6.45))
	await walk_to(unit.approach)
	aim(unit.position+Vector3.UP*1.45)
	await ticks(9)
	print("ENTRY ",player.position," ",ai.history," ",game.body.position)
	await enter()


func hidden() -> void:
	scene.get_node("Shop/StaffDoor").open_door()
	await ticks(60)
	await mock()
	await shelter_run()
	check(ai.known==null,"unseen entry private")
	for i in 950:
		if ai.state==State.SEARCH: break
		await physics_frame
	print("SEARCH ",game.body.position," ",ai.history)
	await ticks(51)
	await snap("search")
	await wait_out()
	if game.resolved: await leave()


func place_actor(p: Vector3, target: Vector3) -> void:
	ai.cancel()
	ai.begin(p,false)
	game.motor.start(p,target)
	ai.grace=0
	ai.investigate(target)


func witnessed() -> void:
	await mock()
	unit=game.shelters[1]
	await front()
	place_actor(Vector3(-4.4,0,-6.03),player.position)
	await ticks(11)
	print("SIGHT ",ai.exposure()," ",ai.attention)
	await enter()
	print("KNOWN ",ai.known," ",ai.history," ",game.body.position)
	check(ai.known==unit,"saw entry")
	for i in 550:
		if ai.state==State.INSPECT and ai.wait>.82:
			await snap("inspect")
			break
		await physics_frame
	check(ai.state==State.INSPECT and not ai.can_strike(),"listen before opening")
	for i in 265:
		if game.failing: break
		await physics_frame
	print("OPEN ",unit.open," ",ai.history," ",game.body.position," ",ai.can_strike())
	check(game.failing and unit.open>.99,"verified discovery")


func chase() -> void:
	await mock()
	await stand(Vector3(-.42,0,11.45),Vector3(0,1.45,7))
	place_actor(Vector3(-.42,0,6.84),player.position)
	await ticks(72)
	print("CROSS ",ai.history," ",game.body.position)
	check(ai.state==State.PURSUE,"sight through glazing")
	await ticks(15)
	aim(game.body.position+Vector3.UP*1.41)
	await snap("door")
	aim(player.position+Vector3(0,1.56,-5))
	Input.action_press("move_right")
	Input.action_press("sprint")
	for i in 152:
		if player.position.x>10.86: break
		if i==37:
			Input.action_release("move_right")
			Input.action_press("move_back")
		if i>=37:
			aim(player.position+Vector3(-5,1.47,0))
		if i==72: await snap("outside")
		await physics_frame
	Input.action_release("move_right")
	Input.action_release("move_back")
	Input.action_release("sprint")
	await ticks(14)
	await sprint(Vector3(12.32,0,.22))
	await sprint(Vector3(12.32,0,-5.45))
	Input.action_press("crouch")
	aim(Vector3(15.6,.88,-5.45))
	Input.action_press("move_forward")
	await ticks(140)
	Input.action_release("move_forward")
	await ticks(10)
	check(absf(player.position.x-15.6)<.19,"quiet lot approach")
	aim(Vector3(12,1,-1.5))
	print("RUN ",ai.history," ",game.body.position," ",player.position)
	await wait_out()
	Input.action_release("crouch")
	await ticks(85)


func senses() -> void:
	await mock()
	await stand(Vector3(6.3,0,-6.42),Vector3(6.3,1.3,-3))
	place_actor(Vector3(6.3,0,-3.28),player.position)
	ai.change(State.STALK)
	check(ai.exposure()==0,"staff door blocks samples")
	ai.hear(player.position,1.65,"soft")
	check(ai.heard==Vector3.INF,"no remote crouch detection")
	ai.hear(player.position,12,"door")
	var memory: Vector3 = ai.heard
	check(memory.distance_to(player.position)>.28 and memory.distance_to(player.position)<1.2,"imperfect hearing")
	await ticks(7)
	check(ai.state==State.INVESTIGATE and ai.goal==memory,"noise alone starts investigation")
	await stand(Vector3(-5.85,0,3),Vector3(-5.85,1.4,-2))
	place_actor(Vector3(-5.85,0,-2),player.position)
	await ticks(16)
	check(ai.state!=State.PURSUE and ai.attention>0,"sustained sight required")
	await ticks(31)
	print("EYES ",ai.history," ",ai.exposure()," ",ai.attention)
	check(ai.state==State.PURSUE,"recognition")
	var remembered: Vector3 = ai.last_seen
	await stand(Vector3(-3.52,0,3.6),Vector3(-4,1.4,-1))
	await ticks(42)
	check(ai.state!=State.PURSUE and ai.last_seen==remembered and ai.goal!=player.position,"aisle loss holds last sight")
	await stand(Vector3(-5.85,0,5.3),Vector3(-5.85,1.4,1))
	# Allow the listener to turn at the remembered corner.
	for i in 100:
		if ai.state==State.PURSUE: break
		await physics_frame
	print("REACQUIRE ",game.body.position," ",ai.history," ",ai.exposure())
	check(ai.state==State.PURSUE,"reacquisition")
	await press(KEY_J)
	var frozen: float = ai.now
	await ticks(86)
	check(journal.visible and not game.failing and ai.now==frozen,"journal protection")
	ai.cancel()
	game.active=false
	await press(KEY_ESCAPE)
	var staff: Node3D = scene.get_node("Shop/StaffDoor")
	await ticks(60)
	if staff.state==2:
		staff.close_door()
		await ticks(60)
	check(staff.state==0,"contact door closed")
	await stand(Vector3(6.3,0,-5.03),Vector3(6.3,1.4,-4))
	place_actor(Vector3(6.3,0,-4.16),player.position)
	ai.last_seen=player.position
	ai.change(State.PURSUE)
	check(not ai.can_strike(),"clearance required at contact")
	ai.cancel()
	game.active=false
	await front()
	player.rotation.y+=PI
	check(not game.hiding.begin(unit,true),"wrong angle rejected")
	await front()
	await enter()
	check(not game.hiding.begin(unit,true),"no duplicate occupancy")
	game.motor.start(unit.approach,unit.position)
	await ticks(4)
	await press(KEY_E)
	check(player.shelter==unit and not player.seating,"occupied exit blocked")
	game.motor.stop()
	await ticks(4)
	await leave()
	await stand(Vector3(-34,0,34),Vector3(12,1.64,34))
	Input.action_press("sprint")
	Input.action_press("move_forward")
	await ticks(620)
	check(player.spent and not player.sprinting and player.ground_speed>2,"exhausted still moving")
	Input.action_release("move_forward")
	Input.action_release("sprint")
	await ticks(284)
	check(not player.spent and player.reserve>.43,"sprint recovered")


func stock_run() -> void:
	await mock()
	var door: Node3D = scene.get_node("Shop/StorageDoor")
	door.open_door()
	door.mate.open_door()
	await stand(Vector3(-4,0,-6.12),Vector3(-4,1.45,-2))
	await ticks(64)
	place_actor(Vector3(-4,0,-2.86),player.position)
	await ticks(54)
	await snap("stock_door")
	await sprint(Vector3(-3.16,0,-11.99))
	aim(game.body.position+Vector3.UP*1.44)
	for i in 150:
		if game.body.position.z< -5.94: break
		if i%24==0:
			var nav: RefCounted = game.motor.nav
			print("THRESHOLD ",game.body.position," ",ai.state," ",door.state," ",nav.index,"/",nav.path.size()," ",nav.entering," ",nav.stuck," goal ",nav.last_goal)
		await physics_frame
	aim(game.body.position+Vector3.UP*1.42)
	await ticks(4)
	await snap("stock_chase")
	print("STOCK ",ai.history," ",game.body.position)
	check(ai.state==State.PURSUE and game.body.position.z< -4.9,"pursuit across receiving threshold")


func detail() -> void:
	await press(KEY_F1)
	var panel: CanvasLayer = game.menu
	panel.still.button_pressed=true
	panel.flash.button_pressed=true
	panel.captions.button_pressed=false
	panel.quiet.button_pressed=true
	panel.volume.value=65
	check(not player.camera_motion_enabled and director.quiet_stings and director.reduced_flashing,"comfort effects")
	check(ui.speech.modulate.a==0 and AudioServer.get_bus_volume_db(0)<panel.original_db,"captions and game gain")
	await press(KEY_ESCAPE)
	check(not paused and ray.accepts_gameplay_input(),"resume comfort")
	await stand(Vector3(-5.85,0,7.35),Vector3(0,1,7.35))
	Input.action_press("crouch")
	await ticks(20)
	var roof := StaticBody3D.new()
	var slab := BoxShape3D.new()
	slab.size=Vector3(1.3,.08,1.3)
	var block := CollisionShape3D.new()
	block.shape=slab
	roof.add_child(block)
	roof.position=player.position+Vector3.UP*1.24
	scene.add_child(roof)
	await ticks(3)
	Input.action_release("crouch")
	await ticks(15)
	check(player.low and player.head.position.y<1,"low clearance prevents standing")
	roof.queue_free()
	await ticks(25)
	check(not player.low and player.head.position.y>1.64,"stand after clearance")
	await mock()
	await stand(Vector3(18.62,0,10.52),Vector3(12.4,1.35,9.2))
	place_actor(Vector3(12.4,0,9.2),player.position)
	await press(KEY_F)
	await ticks(45)
	check(ai.state==State.PURSUE and torch.visible,"lot pursuit in beam")
	await snap("rain")
	await press(KEY_F1)
	var before: float = ai.now
	await ticks(27)
	check(paused and ai.now==before,"pause hostile")
	await press(KEY_ESCAPE)
	player.sim_focus=false
	before=ai.now
	await ticks(32)
	check(not game.failing and ai.now==before,"focus protection")
	player.sim_focus=true
	await ticks(80)
	check(game.failing and game.motor.gait.cue.volume_db<=-14,"quiet capture")
