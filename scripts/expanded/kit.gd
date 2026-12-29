extends RefCounted
## Local metre-space batches. A kit lives only during construction.
var parent: Node3D
var layer: int
var batches: Dictionary = {}
var materials: Dictionary[String, StandardMaterial3D] = {}
var body: StaticBody3D
var glass := StandardMaterial3D.new()

func _init(root: Node3D, mask: int) -> void:
	parent = root
	layer = mask
	if root is StaticBody3D:
		body = root
	else:
		body = StaticBody3D.new()
		body.name = "Structure"
		root.add_child(body)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(0.23,0.42,0.48,0.13)
	glass.roughness = 0.18
	glass.cull_mode = BaseMaterial3D.CULL_BACK

func material(key: String) -> StandardMaterial3D:
	if key == "glass":
		return glass
	if not materials.has(key):
		if key.begins_with("#"):
			var custom := StandardMaterial3D.new()
			custom.albedo_color = Color(key)
			custom.roughness = 0.68
			if key in ["#ae8553","#c39664","#b99460","#88603f","#947347","#c2b484","#b7af94"]:
				custom.albedo_texture = preload("res://assets/textures/expanded/patina.png")
				custom.uv1_triplanar = true
				custom.uv1_world_triplanar = true
				custom.uv1_scale = Vector3.ONE*1.7
			materials[key] = custom
		else:
			var path := "" if key in ["concrete","asphalt","ceramic_tile"] else "station/"
			var mat: StandardMaterial3D = load("res://assets/materials/"+path+key+".tres")
			if key=="ceramic_tile":
				mat = mat.duplicate()
				mat.ao_texture = preload("res://assets/textures/expanded/contact.png")
				mat.uv2_scale = Vector3(.05,1,1.0/14)
				mat.uv2_offset = Vector3(.5,0,9.5/14)
			elif key in ["steel","paint","ceiling","cladding","enamel","safety","petrol","trim"]:
				mat = mat.duplicate()
				mat.albedo_texture = preload("res://assets/textures/expanded/patina.png")
				mat.normal_enabled = true
				mat.normal_texture = preload("res://assets/textures/expanded/relief.png")
				mat.normal_scale = 0.21
				mat.uv1_triplanar = true
				mat.uv1_world_triplanar = true
				mat.uv1_scale = Vector3.ONE * 0.71
			materials[key] = mat
	return materials[key]

func solid(p: Vector3, size: Vector3, yaw := 0.0, id := "", target: StaticBody3D = null) -> CollisionShape3D:
	var c := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	c.shape = shape
	c.position = p
	c.rotation.y = yaw
	if id:
		c.name = id
	(target if target else body).add_child(c)
	return c

func box(p: Vector3, size: Vector3, key: String, block := false, yaw := 0.0) -> void:
	part(Transform3D(Basis(Vector3.UP,yaw).scaled_local(size),p),key)
	if block:
		solid(p,size,yaw)

func rod(a: Vector3,b: Vector3,r: float,key: String) -> void:
	var axis := (b-a).normalized()
	var side := axis.cross(Vector3.RIGHT if absf(axis.x)<0.95 else Vector3.BACK).normalized()
	part(Transform3D(Basis(side*r,b-a,side.cross(axis)*r),(a+b)*0.5),key,true)

func part(transform: Transform3D, key: String, round_part := false) -> void:
	var name := ("o" if round_part else "b")+key
	if not batches.has(name):
		batches[name] = []
	batches[name].append(transform)

func flush() -> void:
	for name: String in batches:
		var mesh: PrimitiveMesh
		if name[0]=="o":
			var pipe := CylinderMesh.new()
			pipe.height = 1
			pipe.radial_segments = 12
			pipe.rings = 0
			pipe.top_radius = 1
			pipe.bottom_radius = 1
			mesh = pipe
		else:
			mesh = BoxMesh.new()
		mesh.material = material(name.substr(1))
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = mesh
		batch.instance_count = batches[name].size()
		for i in batch.instance_count:
			batch.set_instance_transform(i,batches[name][i])
		var unit := MultiMeshInstance3D.new()
		unit.multimesh = batch
		unit.layers = layer
		parent.add_child(unit)
	batches.clear()

func prop(path: String, id: String,p: Vector3,yaw := 0.0) -> Node3D:
	var node: Node3D = load("res://scenes/"+path+".tscn").instantiate()
	node.position = p
	node.rotation.y = yaw
	node.name = id
	parent.add_child(node)
	return node

func label(words: String, p: Vector3,h: float,yaw := 0.0,color := "f6efd5",circuit := "") -> Label3D:
	var sign := Label3D.new()
	sign.font = preload("res://assets/fonts/BarlowCondensed-Bold.ttf")
	sign.font_size = 64
	sign.outline_size = 0
	sign.pixel_size = h/46
	sign.text = words
	sign.modulate = Color(color)
	sign.position = p
	sign.rotation.y = yaw
	sign.double_sided = false
	sign.layers = layer
	sign.shaded = circuit.is_empty()
	sign.visibility_range_end = clampf(h*140,4,60)
	if circuit:
		sign.add_to_group(circuit)
	parent.add_child(sign)
	return sign

func panel(id: String,p: Vector3,size: Vector3,circuit: String,finish := "tube") -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material(finish)
	node.mesh = mesh
	node.layers = layer
	node.name = id
	node.position = p
	if circuit:
		node.add_to_group(circuit)
	parent.add_child(node)
	return node

func lamp(id: String,p: Vector3,reach: float,energy: float,circuit: String,tone := "d8f4ff",spot := false) -> Light3D:
	var l: Light3D
	if spot:
		var cone := SpotLight3D.new()
		cone.spot_angle = 67
		cone.spot_range = reach
		cone.spot_attenuation = 0.86
		cone.rotation.x = -PI/2
		l = cone
	else:
		var bulb := OmniLight3D.new()
		bulb.omni_range = reach
		bulb.omni_attenuation = 0.72
		l = bulb
	l.name = id
	l.light_energy = energy
	l.light_specular = 0.42 if spot else 0.1
	l.light_color = Color(tone)
	l.light_cull_mask = layer
	l.position = p
	if circuit:
		l.add_to_group(circuit)
	parent.add_child(l)
	return l

func marker(id: String,p: Vector3) -> void:
	var mark := Marker3D.new()
	mark.position = p
	mark.name = id
	parent.add_child(mark)
