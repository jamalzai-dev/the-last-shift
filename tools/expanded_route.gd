extends "res://tools/puzzle_review.gd"

func run() -> void:
	root.unfocusable = true
	station_path = "res://scenes/levels/northline_expanded_review.tscn"
	await start()
	check(scene.scene_file_path == ProjectSettings.get_setting("application/run/main_scene"), "expanded station is F5")
	await route()
	await release_station()
	await start()
	check(shift.step == Step.READ and scene.get_node("Staff/SideExit").state==0,"restart")
	await release_station()
	print("DONE errors=",failures)
	quit(failures)

func go(x: float,z: float) -> void:
	await walk_to(Vector3(x,0,z))
	if player.position.distance_to(Vector3(x,0,z))>0.2:
		print("stopped at ",player.position)

func door(path:String,offset:float=0) -> void:
	var node:Node3D = scene.get_node(path)
	aim(node.global_position+Vector3(offset,1.3,0))
	await ticks(5)
	check(ray.target==node.component,path+" target")
	await press(KEY_E)
	await ticks(65)
	check(node.state==2 and (not node.mate or node.mate.state==2),path+" swing")

func route() -> void:
	await go(8.8,-3.35)
	await go(6.3,-3.35)
	await door("Shop/StaffDoor")
	await go(6.3,-6.25)
	await go(8.8,-6.25)
	await door("Staff/SideExit")
	await go(10.8,-6.25)
	await blocked(Vector3(10.8,0,-6.25),Vector3.LEFT)
	await ticks(65)
	var side := scene.get_node("Staff/SideExit")
	check(side.escaped and not side.component.can_interact(player),"one way even during return")
	await go(11.65,-6.25)
	await ticks(60)
	await press(KEY_E)
	await ticks(60)
	check(side.state==0,"outside cannot reopen")
	await go(11.55,-11.7)
	await door("Utility/PowerDoor")
	await go(7.3,-11.7)
	await go(12.44,-11.7)
	for z in [-6,-1,4,9,11]:
		await go(12.44,z)
	for x in [6,1,0]:
		await go(x,11)
	await door("Storefront/Entrance",-0.48)
	await go(0,7.35)
	await go(-5.85,7.35)
	await go(-5.85,2)
	await go(-5.85,-3.25)
	await go(-4,-3.25)
	await door("Shop/StorageDoor",-0.42)
	await go(-4,-7)
	await go(-3,-12.2)
	await go(-3,-7)
	await go(-4,-3.45)
	for x in [6.0,7.2,8.5,9.4]:
		await blocked(Vector3(x,0,-8.05),Vector3.FORWARD)
	for z in [-10.0,-11.6,-13.1]:
		await blocked(Vector3(3.65,0,z),Vector3.RIGHT)
	await blocked(Vector3(-5.85,0,3.3),Vector3.LEFT)
	await blocked(Vector3(21.5,0,3),Vector3.RIGHT)
	await stand(Vector3(0,0,11),Vector3(0,1,20))
	for z in [17,23,29,34]:
		await go(0,z)
	for x in [6,12,18,20]:
		await go(x,34)
	await go(20,29)
	await go(20,24)
	await go(20,19)
	await go(20,14)
	await go(24,14)
	await go(25.23,14)
	aim(Vector3(31,1.65,14))
	Input.action_press("move_forward")
	await ticks(100)
	Input.action_release("move_forward")
	await ticks(15)
	check(player.position.y>.85 and player.is_on_floor(),"bank ascent")
	aim(Vector3(22,player.position.y+1.65,14))
	Input.action_press("move_forward")
	await ticks(100)
	Input.action_release("move_forward")
	await ticks(15)
	check(player.position.y<.08 and player.is_on_floor(),"bank descent")
	await go(20,14)
	await go(20,9)
	await stand(Vector3(-39,0,34),Vector3(1,1,34))
	for i in 13:
		await go(-33+6*i,34)
