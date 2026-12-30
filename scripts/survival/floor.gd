extends Resource
## Cell values store a floor flag and four undirected edges. Door links are added at runtime.
const STRIDE := 201
const ROWS := 136
const STEP := .4
const START := Vector3(-40,0,-14)
const NEIGHBOURS := [1, STRIDE, STRIDE+1, STRIDE-1]
@export var cells := PackedByteArray()


static func point(id: int) -> Vector3:
	return START+Vector3(id%STRIDE,0,floori(float(id)/STRIDE))*STEP


func bake(scene: Node3D) -> void:
	var space := scene.get_world_3d().direct_space_state
	var shape := CylinderShape3D.new()
	shape.radius = .415
	shape.height = 1.94
	var q := PhysicsShapeQueryParameters3D.new()
	q.collision_mask = 1
	q.exclude = [scene.get_node("Player").get_rid()]
	q.shape = shape
	var ray := PhysicsRayQueryParameters3D.new()
	ray.collision_mask = 1
	ray.exclude = q.exclude
	cells.resize(STRIDE*ROWS)
	cells.fill(0)
	for i in cells.size():
		var p := point(i)
		if p.x< -9.55 and p.z<10.4: continue
		if p.z< -13.5 or absf(p.x)>39.5 or p.z>39.5: continue
		ray.from = p+Vector3.UP*.41
		ray.to = p-Vector3.UP*.05
		var hit := space.intersect_ray(ray)
		if hit.is_empty() or absf(hit.position.y)>.022 or hit.normal.y<.99: continue
		q.transform = Transform3D(Basis.IDENTITY,p+Vector3.UP*1.0)
		if space.intersect_shape(q,1).is_empty(): cells[i] = 16
	# Only swept neighbours. A closed portal and both jambs are solid during the bake.
	for i in cells.size():
		if not cells[i]: continue
		var p := point(i)
		q.transform = Transform3D(Basis.IDENTITY,p+Vector3.UP*1.0)
		for j in 4:
			var other: int = i+NEIGHBOURS[j]
			if other>=cells.size() or not cells[other]: continue
			if j>=2 and (not cells[i+STRIDE] or not cells[other-STRIDE]): continue
			q.motion = point(other)-p
			if space.cast_motion(q)[0]>=.999: cells[i] |= 1<<j
	print("WALKABLE ",cells.size()-cells.count(0))
