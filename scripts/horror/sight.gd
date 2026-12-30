extends RefCounted
## Physics queries run on the physics tick. Full clip envelopes are measured by ward_fit.
var camera: Camera3D
var player: CharacterBody3D
var beam: SpotLight3D
var front: StaticBody3D
var doors: Array[Node3D] = []
var space: PhysicsDirectSpaceState3D
var hull := BoxShape3D.new()
var query := PhysicsShapeQueryParameters3D.new()
var ray := PhysicsRayQueryParameters3D.new()
var through := ""
var rejection := ""


func bind(shift: Node) -> void:
	player = shift.player
	camera = shift.ray.camera
	beam = camera.get_node("Flashlight")
	front = shift.station.get_node("Storefront")
	space = player.get_world_3d().direct_space_state
	query.shape = hull
	query.collision_mask = 7
	ray.collision_mask = 3
	for item: Node in shift.station.find_children("Hinge","AnimatableBody3D",true,false):
		if item.get_parent().has_method("build"):
			doors.append(item.get_parent())


static func bounds(style: String) -> AABB:
	var lo := -.75
	var hi := .55
	var depth := .78
	var back := -.26
	match style:
		"observer","hunch": lo = -.51
		"hand": lo = -.82
		"peek":
			lo = -.54
			hi = .70
		"cross":
			back = -.33
			depth = 1.06 # 0.7 seconds at 0.52 m/s plus skin and clearance
			lo = -.55
	return AABB(Vector3(lo,.029,back),Vector3(hi-lo,2.02,depth-back))


func overlaps(at: Transform3D, style: String) -> bool:
	var box := bounds(style)
	var closest := (at.affine_inverse()*player.global_position).clamp(box.position,box.end)
	return (at*closest).distance_to(player.global_position)<.37


func clear(at: Transform3D, style: String) -> bool:
	rejection = ""
	var box := bounds(style)
	var mid := at * box.get_center()
	if overlaps(at,style):
		rejection = "capsule"
		return false
	for door in doors:
		# Include both possible leaf positions in the reserved swing area.
		var pivot: Vector3 = door.hinge.global_position
		var local := at.affine_inverse()*pivot
		if local.distance_to(local.clamp(box.position,box.end))<1.09:
			rejection = "door sweep"
			return false
	hull.size = box.size
	query.transform = Transform3D(at.basis,mid)
	if not space.intersect_shape(query,1).is_empty():
		rejection = "solid or compartment"
		return false
	ray.exclude = [player.get_rid()]
	for foot: Vector3 in [Vector3.ZERO,Vector3(.41,0,.05),Vector3(-.35,0,-.15),Vector3(.31,0,.43)]:
		var p := at*foot
		ray.from = p + Vector3.UP*.18
		ray.to = p - Vector3.UP*.1
		var hit := space.intersect_ray(ray)
		if hit.is_empty() or absf(hit.position.y-p.y)>.024 or hit.normal.y<.98:
			rejection = "uneven floor"
			return false
	return true


func outside(at: Transform3D, style: String) -> bool:
	# Conservative separating plane against all eight corners, including the hands.
	var box := bounds(style).grow(.035)
	for plane in camera.get_frustum():
		var beyond := true
		for i in 8:
			if plane.distance_to(at*box.get_endpoint(i)) <= 0:
				beyond = false
				break
		if beyond: return true
	return false


func visible(point: Vector3) -> bool:
	if not camera.is_position_in_frustum(point): return false
	return camera.get_viewport().get_visible_rect().has_point(camera.unproject_position(point))


func path(start: Vector3, point: Vector3) -> bool:
	through = ""
	ray.from = start
	ray.to = point
	ray.exclude = [player.get_rid()]
	var hit := space.intersect_ray(ray)
	if hit.is_empty(): return true
	var body: CollisionObject3D = hit.collider
	if body==front:
		var owner := body.shape_find_owner(hit.shape)
		if body.shape_owner_get_owner(owner).name in [&"LeftPaneCollision",&"RightPaneCollision"]:
			through = "pane"
	elif body is AnimatableBody3D and body.get_parent() in doors:
		var p := (body as Node3D).to_local(hit.position)
		var door: Node3D = body.get_parent()
		if door.display_name=="Stockroom" and absf(p.x-.5025)<.19 and p.y>1.26 and p.y<1.81 and door.state==0:
			through = "port"
		elif door.display_name=="Main entrance" and absf(p.x-.5025)<.411 and p.y>.24 and p.y<2.02 and absf(p.y-1.02)>.055:
			through = "entrance"
	if through.is_empty(): return false
	ray.exclude = [player.get_rid(),body.get_rid()]
	return space.intersect_ray(ray).is_empty()


func illuminated(p: Vector3) -> bool:
	if not beam.is_visible_in_tree() or beam.light_energy<=0: return false
	var v := p-beam.global_position
	return v.length()<beam.spot_range*.95 and -beam.global_basis.z.dot(v.normalized())>cos(deg_to_rad(beam.spot_angle*.87)) and path(beam.global_position,p)


func inspect(points: PackedVector3Array, mode: String) -> Dictionary:
	var count := 0
	var exposed := 0
	var lit := false
	var center := false
	var upper := false
	var screen := camera.get_viewport().get_visible_rect()
	for i in points.size():
		var p := points[i]
		var on_screen := visible(p)
		if not on_screen and mode!="partial": continue
		if not path(camera.global_position,p): continue
		if mode in ["port","pane"] and through!=mode: continue
		exposed += 1
		if not on_screen: continue
		count += 1
		var uv := (camera.unproject_position(p)-screen.position)/screen.size
		if i<8:
			upper = true
			center = center or (absf(uv.x-.5)<.37 and absf(uv.y-.5)<.42)
			if mode=="beam" and not lit: lit = illuminated(p)
	return {"count":count,"exposed":exposed,"lit":lit,"center":center,"upper":upper}
