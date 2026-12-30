extends "res://tools/puzzle_review.gd"
## Offline envelope measurement on the live GPU skin, not used at runtime.
func run() -> void:
	root.unfocusable = true
	station_path = "res://scenes/levels/northline_progression_review.tscn"
	await start()
	var actor: Node3D = scene.get_node("Encounters/Visitor")
	var poses := preload("res://scripts/horror/poses.gd").new()
	poses.bind(actor)
	check(poses.rig.get_bone_count()==40 and actor.coat.mesh.surface_get_array_index_len(0)==53400,"V2 rig")
	actor.place(Transform3D.IDENTITY,4)
	var mesh: ArrayMesh
	for style: String in ["signature","observer","hunch","tilt","peek","hand","cross","snap"]:
		var bounds: AABB
		var samples := 25 if style in ["cross","peek","hand","snap"] else 1
		for i in samples:
			var w := i/24.0
			poses.sample(style, w*.7, w)
			await RenderingServer.frame_post_draw
			mesh = actor.coat.bake_mesh_from_current_skeleton_pose(mesh)
			var box: AABB = actor.coat.global_transform * mesh.get_aabb()
			bounds = box if i==0 else bounds.merge(box)
			if i==0:
				print(style," points ",poses.points().slice(0,6))
			if absf(box.position.y)>.009:
				check(false,style+" foot "+str(box.position.y))
		print("BOUNDS ",style," ",bounds.position," ",bounds.end)
		check(bounds.size.x < 1.7 and bounds.end.y < 2.36 and bounds.position.y > -.009,style+" fit")
	await release_station()
	quit(failures)
