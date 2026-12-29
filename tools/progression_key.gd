extends SceneTree
## Render the actual mesh and tag in isolation. Pass an output PNG path after --.
func _initialize() -> void:
	call_deferred("render")

func render() -> void:
	var view := SubViewport.new()
	view.size = Vector2i(640,336)
	view.own_world_3d = true
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.msaa_3d = Viewport.MSAA_4X
	root.add_child(view)
	var site: Node3D = load("res://scenes/levels/northline_progression_review.tscn").instantiate()
	root.add_child(site)
	var prop: Node3D = site.get_node("Crash/ElectricalKey")
	prop.reparent(view,false)
	prop.position = Vector3.ZERO
	prop.rotation = Vector3(0,-.21,0)
	var cam := Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=.121
	cam.near=.01
	cam.position=Vector3(0,.23,.054)
	view.add_child(cam)
	cam.look_at(Vector3.ZERO)
	for angle in [Vector3(-53,-35,0),Vector3(-59,139,0)]:
		var lamp := DirectionalLight3D.new()
		lamp.rotation_degrees = angle
		lamp.light_energy = 1.64 if angle.y<0 else .58
		view.add_child(lamp)
	for i in 8:
		await RenderingServer.frame_post_draw
	var err := view.get_texture().get_image().save_png(OS.get_cmdline_user_args()[-1])
	print("Saved key ",err)
	view.queue_free()
	site.queue_free()
	await create_timer(.3).timeout
	quit(err)
