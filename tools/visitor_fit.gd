extends "res://tools/visitor_review.gd"
## Private graphical check. Sample skinned vertices in world space at the actual marks.
var boxes: Array[CollisionShape3D] = []
var baked: ArrayMesh
var hits := {}
var radius := 0.0
var widest := 0.0
var bottom := 1.0
var highest_sole := -1.0
var captures := 0


func run() -> void:
	root.unfocusable = true
	if not candidate:
		printerr("Visitor fit checks require the V2 rig.")
		quit(1)
		return
	await prepare()
	director.set_physics_process(false)
	var coat: MeshInstance3D = visitor.coat
	var mat: StandardMaterial3D = coat.get_active_material(0)
	check(coat.mesh.surface_get_array_index_len(0) == 53400, "17800 triangles")
	check(mat.normal_enabled and mat.ao_enabled and mat.roughness_texture != null
		and mat.metallic_texture != null and mat.albedo_texture.get_width() == 2048, "PBR maps")
	check(coat.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "shadow policy")
	if "preview" in OS.get_cmdline_user_args():
		await preview()
	else:
		for node: CollisionShape3D in scene.find_children("*", "CollisionShape3D", true, false):
			if node.shape is BoxShape3D and not node.disabled and node.get_parent() is StaticBody3D:
				boxes.append(node)
		print("Station static boxes ", boxes.size())
		for label: String in ["Canopy", "Doorway", "Aisle"]:
			var marker: Marker3D = director.get_node(label)
			visitor.place(marker.global_transform, 16 if label == "Canopy" else 4)
			var probe := BoxShape3D.new()
			probe.size = Vector3(2.144, 2.13, 0.9)
			var query := PhysicsShapeQueryParameters3D.new()
			query.shape = probe
			query.transform = marker.global_transform.translated(Vector3.UP * 1.075)
			var blocks: Array[String] = []
			for result in scene.get_world_3d().direct_space_state.intersect_shape(query):
				if result.collider is StaticBody3D:
					blocks.append(str(result.collider.name))
			print(label, " broad A-pose envelope ", blocks)
			hits.clear()
			await inspect_surface()
			if label == "Aisle":
				for clip: StringName in [&"Observation", &"Idle", &"HeadSnap", &"Twitch"]:
					var duration: float = visitor.animation.get_animation(clip).length
					for i in 9:
						visitor.pose(clip, duration*i/8.0)
						await inspect_surface()
				for i in 81:
					visitor.depart(i/24.0)
					await inspect_surface()
			print(label, " vertex contacts ", hits)
			check(hits.is_empty(), label + " pose clearance")
		print("Width ", widest, " sphere ", radius, " floor min/max ", bottom, " ", highest_sole)
		check(radius < 1.2 and bottom > -.005 and highest_sole < .005, "frustum and floor")
	await release_station()
	print("DONE errors=", failures)
	quit(failures)


func inspect_surface() -> void:
	await RenderingServer.frame_post_draw
	var coat: MeshInstance3D = visitor.coat
	baked = coat.bake_mesh_from_current_skeleton_pose(baked)
	var pts: PackedVector3Array = baked.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var bounds := baked.get_aabb()
	widest = maxf(widest, bounds.size.x)
	bottom = minf(bottom, bounds.position.y)
	highest_sole = maxf(highest_sole, bounds.position.y)
	for point in pts:
		radius = maxf(radius, point.distance_to(Vector3.UP))
	var world_bounds := coat.global_transform * bounds
	for box in boxes:
		var size: Vector3 = box.shape.size
		var interior := AABB(-size * .5, size).grow(-.002)
		if not (box.global_transform * interior).intersects(world_bounds):
			continue
		var local := box.global_transform.affine_inverse() * coat.global_transform
		for point in pts:
			if interior.has_point(local * point):
				hits[str(box.get_path())] = visitor.position
				break


func preview() -> void:
	visitor.place(director.get_node("Aisle").global_transform, 4)
	await stand(Vector3(-2.15, 0, -.33), Vector3(-2.06, 1.04, -2.91))
	shift.hud.dismiss_objective()
	await ticks(25)
	for clip: StringName in [&"Observation", &"Idle", &"HeadSnap", &"Twitch", &"Turn"]:
		var duration: float = visitor.animation.get_animation(clip).length
		if clip == &"Turn":
			duration = 3.25
		for i in roundi(duration*12):
			if clip == &"Turn":
				visitor.depart(i/12.0)
			else:
				visitor.pose(clip, i/12.0)
			await RenderingServer.frame_post_draw
			var path := OS.get_cmdline_user_args()[-1].path_join("%03d.png" % captures)
			if root.get_texture().get_image().save_png(path) != OK:
				check(false, "frame " + path)
				return
			captures += 1
	print("Preview frames ", captures)
