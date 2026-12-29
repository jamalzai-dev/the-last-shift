extends "res://tools/puzzle_review.gd"
const OUT := "res://reviews/northline_expanded/"

func run() -> void:
	root.unfocusable = true
	station_path = "res://scenes/levels/northline_expanded_review.tscn"
	await start()
	shift.hud.dismiss_objective()
	await ticks(30)
	if "outside" not in OS.get_cmdline_user_args():
		await view("entrance",0,8.85,-2.4,1.43,1)
		await view("runs",-8.85,8.74,1,1.5,4.6)
		await view("counter",5.8,4.55,8.47,1.44,.6)
		await view("crt",7.89,.67,9.55,2.2,1.05)
		await view("cold",-8.11,6.92,-9,1.34,2)
		await view("coffee",7.37,6.46,9.44,1.53,6.43)
		await view("corner",1.09,1.12,-1.4,1.36,-.32)
		await view("double",-3.62,-1.44,-4,1.5,-4.6)
		await view("receiving",-3.5,-5.4,-2.7,1.25,-10)
		await view("stock",-3.18,-10.16,-4.8,1.35,-13.4)
		await view("staff_door",6.04,-1.43,6.29,1.37,-4.6)
		await view("staff",6.27,-5.34,7.62,1.43,-8.37)
		await view("exit",7.14,-6.41,10,1.32,-6.57)
		await view("power",8.51,-10.2,7.32,1.42,-13.87)
		await view("lit",6.22,3.36,8,1.52,-.02)
		scene.cut_supply()
		await view("blackout",6.22,3.36,8,1.52,-.02)
		check(shift.step==Step.READ and not scene.get_node("Shop/Television").playing,"isolated blackout")
		await press(KEY_F)
		await view("flashlight",6.22,3.36,8,1.52,-.02)
		await press(KEY_F)
		scene.restore_supply()
	if "inside" not in OS.get_cmdline_user_args():
		await view("front",4,14,0,1.91,9.65)
		await view("canopy",-6.9,29.8,1.25,2.36,18)
		await view("island",-.2,21,-5,1.47,18)
		await view("wet",1.2,24,0,0,20.5)
		await view("parking",20.6,10.6,20,1,-4)
		await view("hatch",19.08,.49,15.4,.81,-3)
		await view("van",20,-3.5,25,1,-6)
		await view("sedan",21,-.46,25,1,3)
		await view("pickup",19.26,9.28,15.4,.9,6)
		await view("bicycle",13,4.88,10.63,.87,4.35)
		await view("service",14.8,1.81,11,.74,0)
		await view("exterior_power",13.5,-10.6,10.1,1.53,-11.7)
		await view("highway",-11.45,35.75,1,1.37,33)
		await view("skid",14.58,35,19,.31,30.5)
		await view("embankment",19,28.45,23,1,21.95)
		await view("wreck",19.5,20.29,23,.89,22)
		await press(KEY_F)
		await view("damage",22.3,17.9,23.6,1,20.5)
		await press(KEY_F)
		await view("hazard",20.14,25.9,22.88,.8,22)
	await release_station()
	print("DONE errors=",failures)
	quit(failures)

func view(id: String,x: float,z: float,tx: float,ty: float,tz: float) -> void:
	await stand(Vector3(x,0,z),Vector3(tx,ty,tz))
	if id=="hazard":
		for i in 80:
			if scene.get_node("Crash/Hazards").visible:
				break
			await ticks(1)
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(OUT+id+".png")==OK,id)
