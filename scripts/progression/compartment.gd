extends StaticBody3D
## The fixed ray target covers the opening. Motion stays within the parked body's footprint.
const Kit := preload("res://scripts/expanded/kit.gd")
const Doc := preload("res://scripts/narrative/shift_text.gd").Document
var lid: Node3D
var handle := Interactable.new()
var hinge := true
var open_amount := 1.23
var rest := 0.0
var opened := false
var moving := false
var sound := AudioStreamPlayer3D.new()
var document: int
var chapter: Node
var verb: String
var read_action: String


func build(car: StaticBody3D, story: Node, doc: int) -> void:
	name = "Search"
	chapter = story
	document = doc
	collision_layer = 4
	collision_mask = 0
	car.add_child(self)
	var k := Kit.new(self,16)
	var rear: float = car.get_node("Cargo").position.z
	var trunk := car.get_node("Vehicle").find_child("Trunk*",true,false) as Node3D
	lid = Node3D.new()
	lid.name = "Lid"
	add_child(lid)
	match doc:
		Doc.ROTA:
			verb = "Lower window"
			read_action = "Search door pocket"
			handle.display_name = "Employee hatchback"
			hinge = false
			open_amount = -.54
			var driver := car.get_node("Vehicle").find_child("DriverDoor*",true,false) as MeshInstance3D
			for i in driver.mesh.get_surface_count():
				var surface := driver.get_active_material(i) as StandardMaterial3D
				if surface and "Smoked" in surface.resource_name:
					# Keep the frame, mirror and handle on their existing pivots.
					var glass := ArrayMesh.new()
					glass.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,driver.mesh.surface_get_arrays(i))
					var pane := MeshInstance3D.new()
					pane.mesh = glass
					pane.material_override = surface
					pane.layers = 16
					lid.add_child(pane)
					pane.global_transform = driver.global_transform
					var clear := surface.duplicate() as StandardMaterial3D
					clear.albedo_color = Color.TRANSPARENT
					driver.set_surface_override_material(i,clear)
			k.solid(Vector3(.89,1.03,.26),Vector3(.14,.54,.9))
			k.box(Vector3(.672,.788,.243),Vector3(.195,.21,.62),"rubber")
			k.box(Vector3(.672,.896,.243),Vector3(.169,.015,.59),"trim")
			k.box(Vector3(.674,.916,.311),Vector3(.147,.03,.22),"#e4d1ae",false,.09)
			k.box(Vector3(.685,.934,.29),Vector3(.112,.005,.021),"red",false,.09)
			k.rod(Vector3(.669,.903,.042),Vector3(.669,1.04,.042),.04,"red")
		Doc.CARGO:
			handle.display_name = "Delivery van"
			verb = "Lift cargo shutter"
			read_action = "Check manifest"
			trunk.hide()
			hinge = false
			open_amount = 1.48
			var roll := Kit.new(lid,16)
			roll.body.free()
			lid.position = Vector3(0,2.117,rear-.055)
			for i in 16:
				roll.box(Vector3(0,-.053-i*.101,0),Vector3(1.69,.097,.042),"cladding")
			roll.box(Vector3(0,-1.51,-.048),Vector3(.36,.043,.062),"rubber")
			roll.label("NORTHLINE    /    18",Vector3(0,-.53,-.026),.102,PI,"193636")
			roll.flush()
			for side in [-1,1]:
				k.box(Vector3(side*.912,1.33,rear-.05),Vector3(.148,1.64,.132),"trim")
				k.box(Vector3(side*.92,1.08,rear-.133),Vector3(.083,.37,.037),"red")
			k.box(Vector3(0,.48,rear-.057),Vector3(1.93,.14,.258),"rubber")
			k.box(Vector3(0,1.28,rear+.69),Vector3(1.79,1.63,.05),"rubber")
			for i in 3:
				for row in (1 if i==0 else 2):
					var p := Vector3(-.53+i*.53,.736+.42*row,rear+.31)
					k.box(p,Vector3(.515,.409,.568),"#c39664")
					k.box(p,Vector3(.084,.414,.58),"#dcb780")
			k.box(Vector3(.06,1.13,rear-.004),Vector3(.28,.275,.026),"#ede6ca")
			k.label("NL   /   2049",Vector3(.06,1.16,rear-.02),.031,PI,"202928")
			k.solid(Vector3(0,1.22,rear-.088),Vector3(1.73,1.49,.159))
		Doc.ROAD_BAG:
			handle.display_name = "Abandoned sedan"
			verb = "Open trunk"
			read_action = "Search travel bag"
			lid = trunk
			k.solid(Vector3(0,.86,rear-.023),Vector3(1.62,.37,.24))
			k.box(Vector3(0,.604,rear+.345),Vector3(1.48,.073,.59),"rubber")
			k.box(Vector3(-.237,.755,rear+.335),Vector3(.68,.225,.395),"#78604a")
			for x in [-.49,.02]:
				k.box(Vector3(x,.76,rear+.335),Vector3(.052,.23,.41),"trim")
			k.box(Vector3(-.23,.877,rear+.334),Vector3(.196,.012,.114),"#eee2c8",false,.24)
			k.rod(Vector3(.26,.748,rear+.155),Vector3(.559,.748,rear+.466),.099,"petrol")
		Doc.SERVICE:
			handle.display_name = "Maintenance pickup"
			verb = "Open tool chest"
			read_action = "Read work ticket"
			lid.position = Vector3(0,1.285,rear+.696)
			var cover := Kit.new(lid,16)
			cover.body.free()
			cover.box(Vector3(0,0,-.295),Vector3(1.496,.058,.615),"red")
			cover.box(Vector3(0,-.021,-.605),Vector3(.234,.063,.046),"steel")
			cover.flush()
			k.box(Vector3(0,.917,rear+.399),Vector3(1.45,.317,.591),"trim")
			for side in [-1,1]:
				k.box(Vector3(.707*side,1.159,rear+.399),Vector3(.041,.19,.588),"red")
				k.box(Vector3(0,1.159,rear+.399+.273*side),Vector3(1.408,.19,.041),"red")
			k.box(Vector3(0,1.143,rear+.4),Vector3(1.35,.105,.48),"rubber")
			k.box(Vector3(-.27,1.214,rear+.477),Vector3(.36,.034,.239),"#f5e6bb",false,-.07)
			k.box(Vector3(-.27,1.233,rear+.53),Vector3(.278,.003,.026),"red",false,-.07)
			for i in 5:
				k.rod(Vector3(.06+i*.113,1.222,rear+.225),Vector3(.06+i*.113,1.222,rear+.55),.028,"steel")
			k.solid(Vector3(0,1.18,rear+.04),Vector3(1.49,.45,.24))
	if story.shift.station.has_node("Finale"):
		match doc:
			Doc.ROAD_BAG:
				for side in [-1,1]:
					k.rod(Vector3(.665*side,.636,rear+.15),Vector3(.665*side,.813,rear+.59),.014,"steel")
					k.box(Vector3(.682*side,.7,rear+.34),Vector3(.082,.16,.52),"trim")
				k.rod(Vector3(-.47,.85,rear+.25),Vector3(.01,.85,rear+.25),.012,"steel")
				k.box(Vector3(-.23,.889,rear+.345),Vector3(.116,.006,.009),"petrol",false,.24)
			Doc.CARGO:
				for j in 3:
					k.box(Vector3(-.53+j*.53,.82,rear+.021),Vector3(.134,.086,.008),"#ede6ca")
					k.box(Vector3(-.53+j*.53,.84,rear+.015),Vector3(.115,.02,.008),"red")
			Doc.SERVICE:
				for i in 5:
					k.rod(Vector3(.06+i*.113,1.222,rear+.225),Vector3(.06+i*.113,1.222,rear+.34),.041,"red" if i%2 else "safety")
	rest = lid.rotation.x if hinge else (lid.scale.y if document == Doc.CARGO else lid.position.y)
	handle.name = "Interactable"
	handle.action_text = tr(verb)
	add_child(handle)
	handle.interacted.connect(_use)
	chapter.field.targets.append(handle)
	sound.stream = preload("res://assets/audio/investigation/hatch_latch.wav")
	sound.bus = &"Interactions"
	sound.position = (find_children("*","CollisionShape3D",true,false)[0] as CollisionShape3D).position
	sound.volume_db = -5
	sound.pitch_scale = [.9,.78,1.08,1.21][doc-Doc.ROTA]
	add_child(sound)
	k.flush()


func _use(actor: CharacterBody3D) -> void:
	if moving or actor != chapter.shift.player:
		return
	if opened:
		chapter.examining = self
		chapter.inspect(actor,document)
	else:
		move_panel(true)


func move_panel(value: bool) -> void:
	if moving or value == opened:
		return
	moving = true
	handle.show_key = false
	handle.action_text = tr("Opening…") if value else tr("Closing…")
	sound.play()
	var path := "rotation:x" if hinge else ("scale:y" if document == Doc.CARGO else "position:y")
	var end := .092 if document == Doc.CARGO else rest+open_amount
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(lid,path,end if value else rest,.72)
	tween.tween_callback(func() -> void:
		moving = false
		opened = value
		handle.show_key = true
		handle.action_text = tr(read_action if value else verb)
	)
