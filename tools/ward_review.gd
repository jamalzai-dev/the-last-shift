extends "res://tools/progression_review.gd"
## Developer-only staged sightlines. The ordinary route leaves the scheduler in control.
const Lib := preload("res://scripts/horror/library.gd")
const OUTPUT := "res://reviews/northline_horror/"
const CASES := {
	"turn":[Vector2(-5.85,8.32),"Behind","snap",Vector2(-5.85,6.72)],
	"shelf":[Vector2(-5.06,5.25),"Pantry","peek"],
	"window":[Vector2(-5.85,8.28),"Entry","tilt"],
	"beam":[Vector2(-3.41,-6.08),"Rear","hunch"],
	"cars":[Vector2(12.89,-4.76),"Crossing","hand"],
	"highway":[Vector2(1.2,32.3),"Highway","observer"],
	"glass":[Vector2(-3.45,-2.58),"Depot","tilt"],
	"echo":[Vector2(18.45,23.8),"Bank","cross"],
	"companion":[Vector2(12.06,-11.7),"Electrical","hunch",Vector2(12.06,-10.06)],
	"broadcast":[Vector2(8.83,.35),"Screen","signal"],
	"presence":[Vector2(6.7,2.92),"Checkout","sound"],
	"second":[Vector2(-5.85,7.55),"Pantry","signature"]
}
var args := OS.get_cmdline_user_args()
var selected := ""
var filming_demo := false
var route_seed := 31
var view := ""
var buffer: Dictionary = {}
var mode := ""
var shot_ids := {}
var began := 0


func run() -> void:
	root.unfocusable = true
	station_path = "res://scenes/levels/northline_horror_review.tscn"
	check(ResourceLoader.exists(station_path) and ResourceLoader.exists("res://scenes/levels/northline_survival_review.tscn"),"C and D fallback scenes")
	check(ProjectSettings.get_setting("application/run/main_scene")=="res://scenes/levels/northline_final_review.tscn","approved complete shift on F5")
	for arg in args:
		if arg.begins_with("seed="): route_seed = int(arg.get_slice("=",1))
		if arg.begins_with("only="): selected = arg.get_slice("=",1)
	if selected!="" and not CASES.has(selected):
		printerr("Unknown encounter")
		quit(1)
		return
	await boot()
	director.diagnostics = true
	director.pace.rng.seed = route_seed
	print("Seed ",route_seed," audio ",AudioServer.get_driver_name()," movie ",not Engine.get_write_movie_path().is_empty())
	check(not director.shift.objective_changed.is_connected(director._objective),"no legacy scheduling")
	check(director.pace.events.size()==12 and director.sight.doors.size()==7,"definitions and doors")
	if measure:
		RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
		RenderingServer.frame_post_draw.connect(_measure_demo)
		print("MEM ",Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0," ",Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0)
	if "route" in args:
		mode="route"
		if shots: RenderingServer.frame_post_draw.connect(_route_frame)
		await routine()
		await blackout()
		await evidence()
		await repair()
		await conclusion()
		if shots: RenderingServer.frame_post_draw.disconnect(_route_frame)
		print("UNFORCED ",route_seed," ",director.pace.history," major ",director.pace.majors)
	elif "edges" in args:
		await edges()
	elif "tests" in args:
		await tests()
	else:
		director._manual = true
		mode="show"
		var repeats := 3 if "long" in args else 1
		for loop in repeats:
			for id: String in CASES:
				if selected.is_empty() or selected==id:
					await exhibit(id)
					if failures>5: break
	if measure:
		RenderingServer.frame_post_draw.disconnect(_measure_demo)
		report()
		for label: String in buffer:
			var values: Array = buffer[label]
			values.sort()
			var n := values.size()
			print("SAMPLE ",label," ",n," ",1000*n/values.reduce(func(a:float,b:float)->float:return a+b,0.0)," ",values[ceili(.95*n)-1]," ",values[ceili(.99*n)-1]," ",values.back())
	await release_station()
	await boot()
	check(not visitor.visible and not director.current and director.pace.history.is_empty() and not director.fx.source.playing,"fresh director")
	await release_station()
	print("DONE errors=",failures)
	quit(failures)


func _measure_demo() -> void:
	var now := Time.get_ticks_usec()
	if last:
		var value := (now-last)/1000.0
		intervals.append(value)
		var label := view
		if mode=="route":
			label = Lib.phase(shift)+" "+("outside" if player.position.x>10 or player.position.z>9.7 else "inside")
		if not buffer.has(label): buffer[label]=[]
		buffer[label].append(value)
		if visitor.visible:
			if not buffer.has("visible"): buffer["visible"]=[]
			buffer["visible"].append(value)
			if began<20:
				print("FIRST ",began," ",value)
				began+=1
		if value>27: print("LONG ",label," ",value," ",director.state)
	last=now
	cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()))
	gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))


func _route_frame() -> void:
	if director.current and director.state==director.State.DETECTED and director.reveal>.075:
		var tag: String = "route_%d_"%route_seed+director.current.id
		if not shot_ids.has(tag):
			save_view(tag)
			shot_ids[tag]=true


func save_view(id: String) -> void:
	check(root.get_texture().get_image().save_png(OUTPUT+id+".png")==OK,id)


func frame(id: String) -> void:
	if not shots: return
	if mode=="route" and id not in ["powered","parking","restored_shop","journal_complete"]: return
	if mode=="show" and not filming_demo: return
	await RenderingServer.frame_post_draw
	save_view("route_"+id if mode=="route" else id)


func verify_handoff() -> void:
	check(shift.step==Step.WINDOW and shift.inventory.items().size()==3,"handoff independent of sightings")


func conclusion() -> void:
	await stand(Vector3(-5.85,0,8.32),Vector3(-4.4,1.5,9.7))
	await ticks(160)
	check(shift.step==Step.RETURN,"forecourt destination")
	await walk_to(Vector3(-5.85,0,3))
	await walk_to(Vector3(-5.85,0,-1.98))
	await walk_to(Vector3(-5.85,0,-3.35))
	await walk_to(Vector3(-4,0,-3.35))
	await press(KEY_J)
	check(shift.step==Step.LIMIT and journal.visible and not visitor.visible,"end without looking for actor")
	await still("journal_complete")
	await press(KEY_J)


func stage(id: String) -> void:
	if director.current: director.finish("between cases",true)
	director.fx.stop()
	var powered := id in ["turn","shelf","window","glass","second","broadcast","presence"]
	if powered:
		if inquiry.outage and not inquiry.restored:
			scene.restore_supply()
			inquiry.restarted()
		inquiry.restored=true
		inquiry.outage=true
		shift._enter(Step.RETURN,"",false)
	else:
		inquiry.restored=false
		inquiry.outage=false
		shift._enter(Step.LISTEN,"",false)
		inquiry.disconnect_call()
		shift._enter(Step.BRING if id=="companion" else Step.HUNT,"",false)
	var data: Array = CASES[id]
	var stand_point := Vector3(data[0].x,0,data[0].y)
	var target: Vector3 = director.pace.slots[data[1]]
	if data.size()==4: target = Vector3(data[3].x,0,data[3].y)
	view = id
	shift.hud.dismiss_objective()
	torch.visible = id in ["cars","echo","companion"]
	var look := (stand_point-target).normalized()
	await stand(stand_point,stand_point+look*3+Vector3.UP*1.52)
	director.protection = 0
	director._gate = false
	if id=="second":
		aim(target+Vector3.UP*1.45)
		for i in 6: director.pace.remember()
		await ticks(12)
		aim(stand_point+look*3+Vector3.UP*1.52)
		await ticks(5)
	check(player.position.distance_to(stand_point)<.11,id+" standing clearance")


func summon(id: String) -> bool:
	var data: Array = CASES[id]
	var point := Vector3.INF
	if data.size()==4: point = Vector3(data[3].x,0,data[3].y)
	var site: String = data[1]
	var style: String = data[2]
	for arg in args:
		if arg.begins_with("anchor="):
			site = arg.trim_prefix("anchor=")
			point = Vector3.INF
		if arg.begins_with("pose="): style = arg.trim_prefix("pose=")
	return director.schedule(director.pace.events[id],site,style,point)


func exhibit(id: String) -> void:
	await stage(id)
	var before := player.position
	var previous: Transform3D
	var energy: float = scene.get_node("Shop/Lighting/WestCenter").light_energy
	var tv: AudioStreamPlayer3D = scene.get_node("Shop/Television")
	filming_demo = true
	print("EDIT ",id," ",Engine.get_frames_drawn())
	await ticks(16)
	await frame(id+"_setup")
	previous = cam.global_transform
	if not summon(id):
		check(false,id+" placement")
		filming_demo = false
		return
	var visual := id not in ["broadcast","presence"]
	check(visitor.visible==visual and cam.global_transform.is_equal_approx(previous),id+" agency")
	check(not summon(id),id+" exclusive")
	var target: Vector3 = director.location.origin+Vector3.UP*1.49
	if id=="broadcast": target=tv.global_position
	if id=="turn" or id=="companion": target.y=1.55
	await ticks(19)
	var origin := player.rotation.y
	aim(target)
	var desired := player.rotation.y
	player.rotation.y = origin
	var sweep := 19 if id in ["turn","companion"] else 30
	for i in sweep:
		player.rotation.y = lerp_angle(origin,desired,smoothstep(0,sweep,i+1))
		await ticks(1)
	if id=="beam":
		check(director.first_seen<0,"no light")
		torch.visible = true
	if visual:
		await ticks(5)
		check(director.first_seen>=0,id+" detected")
		if id in ["shelf","cars","glass"]: check(director.exposed<10,id+" partial")
	else:
		check(not visitor.visible and director.current!=null,id+" no body")
		if id=="broadcast": check(director.fx.panel.material_override!=tv.screen,"receiver substituted")
	await frame(id)
	if id=="turn" or id=="companion": await frame(id+"_hold")
	for i in 200:
		if not director.current: break
		await ticks(1)
	check(not visitor.visible and not director.current and not visitor.animation.is_playing(),id+" retired")
	if id in ["turn","companion"]: check(director.reveal>=.15 and director.reveal<=.45,id+" short")
	check(player.position.distance_to(before)<.03 and tv.screen==director.fx.panel.material_override and is_equal_approx(energy,scene.get_node("Shop/Lighting/WestCenter").light_energy),id+" restored")
	await ticks(27)
	await frame(id+"_gone")
	await ticks(18)
	filming_demo = false


func tests() -> void:
	director._manual = true
	var pace: RefCounted = director.pace
	var sight: RefCounted = director.sight
	check(Lib.phase(shift)=="open" and not pace.permitted(pace.events.turn),"quiet routine")
	for step: int in [Step.ANSWER,Step.LISTEN,Step.RESET,Step.RESTORED,Step.FOOTSTEPS,Step.LIMIT]:
		shift._enter(step,"",false)
		check(Lib.phase(shift)=="protected","protect "+Step.keys()[step])
	await stage("turn")
	var at := Vector3(-5.85,0,6.72)
	var eye := cam.global_position
	check(not sight.visible(at+Vector3.UP*1.5) and sight.outside(Transform3D(Basis.IDENTITY,at),"snap"),"whole body behind camera")
	check(not sight.clear(Transform3D(Basis.IDENTITY,player.position),"snap") and sight.rejection=="capsule","capsule rejected")
	check(not sight.clear(Transform3D(Basis.IDENTITY,Vector3(-7,0,0)),"snap"),"shelf rejection")
	check(not sight.clear(Transform3D(Basis.IDENTITY,Vector3(-4,0,-4.6)),"observer"),"door swing")
	check(not sight.clear(Transform3D(Basis.IDENTITY,Vector3(15.4,0,-3)),"snap"),"car rejection")
	check(not sight.clear(Transform3D(Basis.IDENTITY,Vector3(0,.32,32)),"snap"),"no floating")
	check(not sight.path(Vector3(9,1.6,0),Vector3(13,1.6,0)),"solid side wall")
	check(not sight.path(Vector3(-5.9,1.42,0),Vector3(-8.1,1.42,0)),"stocked shelf blocks")
	check(not sight.path(Vector3(15.4,1,-5),Vector3(15.4,1,-1)),"hood blocks")
	check(sight.path(eye,Vector3(-5.85,1.4,13.84)) and sight.through=="pane","storefront glass")
	check(not sight.path(Vector3(-5,.31,9),Vector3(-5,.31,11)),"storefront sill")
	check(sight.path(Vector3(-3.5,1.53,-3),Vector3(-3.5,1.53,-6.5)) and sight.through=="port","porthole")
	check(not sight.path(Vector3(-3.5,.6,-3),Vector3(-3.5,.6,-6.5)),"opaque leaf")
	aim(at+Vector3.UP*1.6)
	check(sight.visible(at+Vector3.UP*1.6) and not summon("turn"),"no pop-in")
	aim(eye+Vector3.BACK)
	check(summon("turn"),"rear wait")
	var original: Vector3 = player.position
	await ticks(556)
	check(not director.current and director.first_seen<0 and not director.fx.source.playing and director.fx.tail==0,"unseen timeout without sting")
	check(not pace.permitted(pace.events.turn) and pace.next>pace.now and pace.major_next>pace.now,"major cooldown")
	check(original.distance_to(player.position)<.01,"no teleport")
	await stage("turn")
	director.quiet_stings=true
	check(summon("turn"),"fast turn")
	aim(at+Vector3.UP*1.6)
	await ticks(4)
	check(director.first_seen>=0 and visitor.visible and director.fx.source.volume_db<=-14,"recognized rapidly and reduced sting")
	await ticks(25)
	check(not visitor.visible and director.reveal>=.15 and director.reveal<.45,"major hold range")
	check(pace.majors>=director.major_limit,"budget spent")
	await stage("turn")
	check(summon("turn"),"walk away")
	player.position += Vector3(4.75,0,0)
	await ticks(3)
	check(not visitor.visible and director.first_seen<0,"moved away")
	await stage("beam")
	check(summon("beam"),"dark waiting")
	var face: Vector3 = director.poses.points()[0]
	aim(face)
	await ticks(12)
	check(director.first_seen<0 and not sight.illuminated(face),"beam required")
	torch.visible=true
	check(sight.illuminated(face),"face in cone")
	check(not sight.illuminated(cam.global_position+Vector3.RIGHT*3),"off axis")
	check(not sight.illuminated(cam.global_position-cam.global_basis.z*16),"out of range")
	aim(Vector3(-7.2,1.52,-8.5))
	check(not sight.illuminated(Vector3(-7.2,1.52,-8.5)),"shelving shadows")
	aim(face)
	await ticks(6)
	check(director.first_seen>0,"beam reaction")
	await ticks(60)
	check(not visitor.visible,"beam retired")
	await stage("beam")
	check(summon("beam"),"second dark waiting")
	aim(face)
	await ticks(62)
	check(director.first_seen<0 and not director.current,"flashlight off fallback")
	await stage("glass")
	check(summon("glass"),"closed port")
	scene.get_node("Shop/StorageDoor").open_door()
	await ticks(3)
	check(not visitor.visible and not director.current,"clear door on open")
	await stage("window")
	check(summon("window"),"window standby")
	await press(KEY_J)
	check(journal.visible and not visitor.visible and not director.current,"journal cancellation")
	await press(KEY_ESCAPE)
	await stage("presence")
	check(summon("presence"),"false presence")
	paused = true
	await process_frame
	check(not director.current and not director.fx.source.playing,"pause stops sound")
	paused = false
	await ticks(2)
	await stage("broadcast")
	var tv: AudioStreamPlayer3D = scene.get_node("Shop/Television")
	var db := tv.volume_db
	director.reduced_flashing = true
	check(summon("broadcast"),"reduced broadcast")
	await ticks(8)
	check(director.fx.interference.get_shader_parameter("phase")<8.58,"restrained interference")
	shift._enter(Step.LISTEN,"",false)
	check(tv.volume_db==db and director.fx.panel.material_override==tv.screen and not director.fx.caption and not director.fx.source.playing,"dialogue restores receiver")
	await stage("second")
	director.pace.looked.clear()
	check(not summon("second"),"empty location must have been seen")
	director.fx.dip(Vector3(-6,1.6,2))
	check(director.fx.lamp==null,"reduced dip")
	director.reduced_flashing=false
	director.fx.dip(Vector3(-6,1.6,2))
	var lamp: Light3D = director.fx.lamp
	var level := lamp.light_energy
	director.fx.update_dip(.5)
	check(lamp.light_energy<level,"local dip")
	director.fx.stop()
	check(lamp.light_energy==level,"cancel restores light")
	await stage("turn")
	check(summon("turn"),"critical cancel")
	wheels.visible = true
	await ticks(2)
	check(not visitor.visible and not director.current,"puzzle suppression")
	wheels.visible = false
	await stage("turn")
	check(summon("turn"),"focus case")
	player.sim_focus = false
	await ticks(3)
	check(not visitor.visible,"lost focus")
	player.sim_focus=true
	await stage("presence")
	check(summon("presence"),"inspection case")
	shift.read_paper(Doc.CHECKLIST)
	await ticks(4)
	check(not director.current and not director.fx.source.playing,"paper protects")
	await press(KEY_ESCAPE)
	await ticks(5)
	var one := await replay(31)
	var same := await replay(31)
	var other := await replay(92)
	check(one==same and one.size()>0,"seeded replay")
	check(other!=one and other.size()>0,"varied seed")
	check(director.ledger.size()<=100,"bounded diagnostics")
	await stage("turn")
	check(summon("turn"),"restart mid-manifestation")


func replay(seed_value: int) -> Array:
	var scheduler := preload("res://scripts/horror/pacing.gd").new()
	director.pace = scheduler
	scheduler.bind(director)
	scheduler.rng.seed=seed_value
	director.protection=0
	var quiet := 0
	for i in 28:
		var data: Array = CASES[["turn","cars","beam","echo","shelf","presence","window"][i%7]]
		var p := Vector3(data[0].x,0,data[0].y)
		player.position=p
		player.velocity=Vector3.ZERO
		aim(p+Vector3.UP*1.5+Vector3.FORWARD.rotated(Vector3.UP,i*1.6))
		scheduler.update(23.0)
		scheduler.travelled=9
		scheduler.select()
		if director.current:
			check(director.current.id in scheduler.events and not (scheduler.history.has(director.current.id) and not director.current.repeatable),"eligible nonduplicate")
			director.finish("seed test",true)
		else: quiet+=1
	var before := scheduler.history.duplicate()
	scheduler.travelled=0
	scheduler.update(180)
	scheduler.select()
	check(scheduler.history==before and quiet>0,"idle silence")
	check(scheduler.majors<=director.major_limit and scheduler.visible_count<=director.appearance_limit,"bounded intensity")
	print("SEED ",seed_value," ",before)
	await ticks(1)
	return before


# Optional exploratory detours use the same fixed movement/look script for every seed.
# No encounter state is queried by the route and there are no schedule calls.
func inspect_record(doc: int, pos: Vector3, id: String, vehicle := false) -> void:
	await super(doc,pos,id,vehicle)
	if "explore" not in args or doc not in [Doc.REGISTER,Doc.ROTA,Doc.CARGO,Doc.SERVICE,Doc.BADGE,Doc.RECORDING]:
		return
	await ticks(87)
	await pan_room()


func pan_room() -> void:
	var initial := player.rotation.y
	player.get_node("Head").rotation.x = -.07
	for step in [1,-1]:
		for i in 83:
			var angle := smoothstep(0,83,i+1)
			player.rotation.y = initial + (angle if step==1 else 1.0-angle)*PI
			await ticks(1)
		await ticks(33)


func collect_power_key() -> void:
	await super()
	if "explore" not in args: return
	await walk_to(Vector3(19.6,0,18.5))
	await walk_to(Vector3(19.6,0,13.6))
	await walk_to(Vector3(19.6,0,8.9))
	await pan_room()
	await walk_to(Vector3(19.6,0,3.86))
	await walk_to(Vector3(19.6,0,-1.2))
	await walk_to(Vector3(19.6,0,-6.25))
	await pan_room()
	await walk_to(Vector3(19.6,0,-10.94))
	await walk_to(Vector3(15.55,0,-10.94))
	await pan_room()
	await walk_to(Vector3(11.75,0,-11.7))
