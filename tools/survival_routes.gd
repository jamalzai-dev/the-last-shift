extends "res://tools/puzzle_review.gd"
var game: Node3D
var nav: RefCounted
var body: CharacterBody3D
var gates_opened: Dictionary = {}


func run() -> void:
	root.unfocusable = true
	station_path = "res://scenes/levels/northline_survival_review.tscn"
	await start()
	game=scene.get_node("Survival")
	game.director.set_physics_process(false)
	game.set_physics_process(false)
	nav=game.motor.nav
	body=game.body
	print("NAV ",nav.setup_ms," ms points ",nav.graph.get_point_count()," links ",nav.pairs.size())
	check(nav.enabled and nav.pairs.size()==5,"ready")
	if not nav.enabled: quit(1);return
	check(InputMap.action_has_event("crouch",key_event(KEY_CTRL)),"Ctrl")
	for id: int in nav.pairs:
		var door: Node3D = nav.gates[id]
		print("LINK ",door.name," ",nav.graph.get_point_position(id)," ",nav.graph.get_point_position(id+1))
		check(nav.graph.are_points_connected(id,id+1,false)==(not door.locked),"gate "+door.name)
		if door.exit_only: check(not nav.graph.are_points_connected(id+1,id,false),"no reverse")
	check(nav.route(Vector3(12,0,-11.7),Vector3(7,0,-12)).is_empty(),"locked utility disconnected")
	check(nav.route(Vector3(11.8,0,-6.25),Vector3(7,0,-6.25)).size()>45,"side exit requires detour")
	game.motor.start(Vector3(-5.85,0,6.8),Vector3(-5.85,0,-4))
	for at: Vector2 in [Vector2(-5.85,-3.05),Vector2(-3.6,-11.7),Vector2(1.1,-10),Vector2(7.1,-6.55),Vector2(12.1,-6.25),Vector2(12,-11.7)]:
		await leg(at)
	game.shift.investigation.power_door.unlock()
	for at: Vector2 in [Vector2(7.4,-12.4),Vector2(18,-3),Vector2(19,7.9),Vector2(24,26),Vector2(-18,32),Vector2(0,12),Vector2(6.26,3.3)]:
		await leg(at)
	check(gates_opened.size()==5,"all doors")
	print("PATH plans ",nav.plans," us ",nav.cost_us)
	game.motor.stop()
	await obstruction()
	await release_station()
	quit(failures)


func key_event(code: Key) -> InputEventKey:
	var k := InputEventKey.new()
	k.physical_keycode = code
	return k


func leg(target: Vector2) -> void:
	var goal := Vector3(target.x,0,target.y)
	nav.reset()
	for frame in 1200:
		game.motor.drive(goal,3.88,1.0/60.0,"pursue",frame/60.0)
		if nav.entering:
			gates_opened[nav.entering.name]=true
		if nav.failed or nav.arrived: break
		await physics_frame
	print("AT ",body.position," wanted ",goal," retries ",nav.attempts," failed ",nav.failed," path ",nav.path.size())
	check(body.position.distance_to(goal)<.53 and not nav.failed,"route "+str(target))

func obstruction() -> void:
	var at := Vector3(-5.85,0,2)
	var target := Vector3(-5.85,0,-2)
	game.motor.start(at,target)
	var obstacle := StaticBody3D.new()
	var part := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size=Vector3(1.38,2,.22)
	part.shape=shape
	obstacle.position=Vector3(-5.85,1,0)
	obstacle.add_child(part)
	scene.add_child(obstacle)
	await ticks(4)
	for i in 500:
		game.motor.drive(target,3.8,1.0/60,"pursue",0)
		if nav.failed: break
		await physics_frame
	print("BLOCKED ",body.position," attempts ",nav.attempts)
	check(nav.failed and nav.attempts==3 and body.position.z>.35,"bounded recovery, no wall traversal")
	obstacle.queue_free()
	await ticks(4)
	await leg(Vector2(-5.85,-2))
	if "map" not in OS.get_cmdline_user_args():
		game.motor.stop()
		return
	var floor_data := load("res://scenes/levels/northline_floor.res") as Resource
	var trace := PackedStringArray()
	for i in floor_data.cells.size():
		if floor_data.cells[i]:
			var p: Vector3 = floor_data.point(i)
			trace.append("%.1f %.1f"%[p.x,p.z])
	var file := FileAccess.open("res://build/milestone_d/survival_cells.txt",FileAccess.WRITE)
	if file:
		file.store_string("\n".join(trace))
		print("CELL LIST ",file.get_path_absolute())
	game.motor.stop()
