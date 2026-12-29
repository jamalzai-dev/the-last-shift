extends "res://scripts/entities/visitor_candidate.gd"
## F6-only layout. All components are installed before the station binds its children.
const Kit := preload("res://scripts/expanded/kit.gd")
const Portal := preload("res://scripts/expanded/portal.gd")
const HALF := PI/2
const RUNS := [-7.0,-4.7,-2.4,-0.1,2.2,4.5]
const RACKS := [-8.2,-5.65,-0.35,2.35]
const CARS := [Vector3(15.4,0,-3),Vector3(25,0,-6),Vector3(25,0,3),Vector3(15.4,0,6),Vector3(23,0,22)]
@export var use_wall_occluders := true
var prior_occlusion := false
var built := false
const Step := preload("res://scripts/narrative/shift_text.gd").Step

func _enter_tree() -> void:
	if built:
		return
	built = true
	$Player.collision_mask |= 2
	$Rain.areas = $Rain.areas.duplicate()
	$Rain.areas.clear() # Replace the station footprint before Rain enters.
	$Rain.areas.append_array([Rect2(-14,10.2,48,4.8),Rect2(-14,15,5,10),Rect2(9,15,25,10),Rect2(10.25,-15,23.75,25.2)])
	for x in range(-48,48,12):
		$Rain.areas.append(Rect2(x,25,12,18))
	$Rain.density = 9.0
	$Encounters/Canopy.position = Vector3(-5.85,0,15)
	$Encounters/Aisle.position = Vector3(-5.85,0,-2.91)
	$Encounters/Doorway.position = Vector3(-4.55,0,-3.87)
	$Encounters/Doorway.rotation.y = -0.68
	super()
	$Shift.directions = {
		Step.COLLECT:"Through STOCKROOM at the back. Take the top floor box left of the doors.",
		Step.STOCK:"Aisle 03, Dairy. Fill the top shelf under MILK near the stockroom.",
		Step.OPEN:"Press F. Exit through STAFF or the front. Follow the parking wall to ELECTRICAL.",
		Step.RETURN:"Walk between Pantry and Grocery to the double stockroom doors."
	}
	$Shift.knocks_at = Vector3(-5.85,1.5,9.6)
	$Audio.east_wall = 10.1
	var sources := {"Roof":Vector3(0,4.5,20),"Shop":Vector3(2,3,5),"Checkout":Vector3(8,3,0),"Storage":Vector3(-3,3,-8),"Cabinet":Vector3(7.29,1.51,-13.95),"Cooler":Vector3(-9,1,2)}
	for id: String in sources:
		$Audio.get_node(id).position = sources[id]
	for item: Node3D in $Workstation.get_children():
		item.position += Vector3(4,0,2)
	_rooms()
	_merchandise()
	_exterior()
	_lights()
	_detail()

func _door(k: Kit,id: String,title: String,p: Vector3, yaw := 0.0, pair := false) -> void:
	var first: Portal
	for i in (2 if pair else 1):
		var leaf: Node3D = preload("res://scenes/props/interactive_door.tscn").instantiate()
		var sounds: Array = [leaf.open_sound,leaf.close_sound,leaf.locked_sound]
		leaf.set_script(Portal)
		leaf.open_sound = sounds[0]
		leaf.close_sound = sounds[1]
		leaf.locked_sound = sounds[2]
		leaf.name = id+("Right" if i else "")
		leaf.position = p
		leaf.rotation.y = yaw
		leaf.build(title,k.layer,bool(i))
		k.parent.add_child(leaf)
		if i:
			leaf.mate = first
			first.mate = leaf
		else:
			first = leaf
	var w := 1.1 if pair else 0.56
	for x in [-w,w]:
		k.box(p+Vector3(x,1.1,0).rotated(Vector3.UP,yaw),Vector3(0.07,2.2,0.24),"trim",true,yaw)
	# Recessed stops seal the sightline without intersecting the leaf sweep.
	var back := -1 if title in ["Main entrance","Emergency exit"] else 1
	for x in [-w,w]:
		var reveal := Vector3(x-signf(x)*.047,1.1,.095*back).rotated(Vector3.UP,yaw)
		k.box(p+reveal,Vector3(.106,2.2,.037),"trim",false,yaw)
	k.box(p+Vector3(0,2.18,0),Vector3(w*2,.045,.17),"trim",false,yaw)
	k.box(p+Vector3(0,2.25,0),Vector3(2*w+0.065,0.08,0.24),"trim",true,yaw)
	k.box(p+Vector3(0,2.74,0),Vector3(2*w+0.1,0.92,0.2),"paint",true,yaw)

func _rooms() -> void:
	var k := Kit.new($Shop,4)
	k.prop("levels/expanded/checkout","Checkout",Vector3(4,0,2))
	k.box(Vector3(0,-0.1,2.5),Vector3(20.4,0.2,14.4),"ceramic_tile",true)
	k.box(Vector3(0,3.3,2.5),Vector3(20.4,0.2,14.4),"ceiling",true)
	for x in [-10.1,10.1]:
		k.box(Vector3(x,1.6,2.5),Vector3(0.2,3.2,14.4),"paint",true)
	for span: Vector2 in [Vector2(-10,-5.12),Vector2(-2.88,5.72),Vector2(6.88,10)]:
		k.box(Vector3((span.x+span.y)/2,1.6,-4.6),Vector3(span.y-span.x,3.2,0.2),"paint",true)
	_door(k,"StorageDoor","Stockroom",Vector3(-4,0,-4.6),0,true)
	_door(k,"StaffDoor","Staff",Vector3(6.3,0,-4.6))
	k.flush()
	k = Kit.new($Storefront,4)
	_door(k,"Entrance","Main entrance",Vector3(0,0,9.6),0,true)
	k.label("EXIT",Vector3(0,2.47,9.47),0.16,PI,"b4ff99","main_shop").name = "Exit"
	for side in [-1,1]:
		var x: float = side*5.55
		k.box(Vector3(x,0.29,9.6),Vector3(8.86,0.58,0.2),"cladding",true)
		k.box(Vector3(x,2.94,9.6),Vector3(8.86,0.52,0.2),"cladding",true)
		k.box(Vector3(x,1.63,9.6),Vector3(8.86,2.1,0.035),"glass")
		k.solid(Vector3(x,1.63,9.6),Vector3(8.86,2.1,0.04),0,"LeftPaneCollision" if side<0 else "RightPaneCollision")
	k.flush()
	k = Kit.new($Storage,8)
	k.box(Vector3(-2.55,-0.1,-9.45),Vector3(15.3,0.2,9.5),"concrete",true)
	k.box(Vector3(-2.55,3.3,-9.45),Vector3(15.3,0.2,9.5),"ceiling",true)
	for x in [-10.1,4.9]:
		k.box(Vector3(x,1.6,-9.4),Vector3(0.2,3.2,9.4),"concrete",true)
	k.box(Vector3(-2.6,1.6,-14.1),Vector3(15.2,3.2,0.2),"concrete",true)
	for x in RACKS:
		k.solid(Vector3(x,1.14,-9.23),Vector3(1,2.28,4.1))
	k.flush()
	for staff in [true,false]:
		k = Kit.new($Staff if staff else $Utility,128 if staff else 2)
		var z := -6.9 if staff else -11.65
		var d := 4.4 if staff else 4.7
		var finish := "paint" if staff else "concrete"
		var center := -6.25 if staff else -11.7
		k.box(Vector3(7.6,-0.1,z-0.1),Vector3(5.2,0.2,d+0.2),"concrete",true)
		k.box(Vector3(7.6,3.3,z-0.1),Vector3(5.2,0.2,d+0.2),"ceiling",true)
		k.box(Vector3(7.6,1.6,z-d/2-0.1),Vector3(5.2,3.2,0.2),finish,true)
		for span: Vector2 in [Vector2(z-d/2,center-0.58),Vector2(center+0.58,z+d/2)]:
			k.box(Vector3(10.1,1.6,(span.x+span.y)/2),Vector3(0.2,3.2,span.y-span.x),finish,true)
		_door(k,"SideExit" if staff else "PowerDoor","Emergency exit" if staff else "Electrical",Vector3(10.1,0,center),HALF)
		k.flush()

func _merchandise() -> void:
	var k := Kit.new($Retail,4)
	k.prop("props/beverage_cooler","Cooler",Vector3(-9.43,0,3.5),HALF)
	var shared := {}
	for i in RUNS.size():
		for j in 5:
			var z := -1.5+j*1.31+(1.56 if j>=2 else 0.0)
			if j==4 and i in [1,4]:
				continue
			var bay := k.prop("props/gondola","Bay%d%d"%[i+1,j+1],Vector3(RUNS[i],0,z),HALF)
			if bay.name!="Bay32" and (i+j)%4!=0:
				bay.set_script(preload("res://scripts/expanded/products.gd"))
				bay.assortment = i*5+j
				bay.cache = shared
			bay.layout = 7 if bay.name=="Bay32" else (i+j)%7

func _exterior() -> void:
	var k := Kit.new($Forecourt,48)
	k.body.name = "Paving"
	k.body.add_to_group("wet")
	k.panel("Asphalt",Vector3(0,-0.104,20),Vector3(20,0.2,20),"","asphalt").reparent(k.body,false)
	k.solid(Vector3(0,-0.12,24.85),Vector3(80,0.24,30.3))
	k.solid(Vector3(20.6,-0.12,-2.25),Vector3(20.8,0.24,23.9))
	for x in [-5,5]:
		k.box(Vector3(x,0.096,20),Vector3(1.4,0.192,7.6),"concrete",true)
		var pump: Node3D = $Dispensers/WestPump if x<0 else $Dispensers/EastPump
		pump.position = Vector3(x,0.196,18)
		k.prop("props/fuel_dispenser","Pump"+str(x),Vector3(x,0.196,22),pump.rotation.y)
	$Dispensers/ServiceTag.position = Vector3(-4.722,0.945,18)
	for x in [-6,-2,2,6]:
		for z in [17,23]:
			k.box(Vector3(x,4.436,z),Vector3(1.59,.038,.72),"trim")
	k.flush()
	k = Kit.new($Parking,16)
	for spec: Vector4 in [Vector4(-12,20,0.3,21),Vector4(-11,9.7,2,0.3),Vector4(31,8,0.3,45),Vector4(20.5,-14.2,21,0.3),Vector4(-26,30.4,28,0.3),Vector4(35.5,30.4,9,0.3),Vector4(0,39,80,0.3),Vector4(40,35,0.3,9),Vector4(-40,35,0.3,9)]:
		k.box(Vector3(spec.x,0.46,spec.y),Vector3(spec.z,0.92,spec.w),"concrete",true)
	# Retaining fence rises above the playable bank along the east edge.
	for z in range(12,31,2):
		k.rod(Vector3(30.92,0,z),Vector3(30.92,2.38,z),.058,"steel")
	for y in [1.15,1.55,2.06]:
		k.box(Vector3(30.92,y,21),Vector3(.119,.193,18.4),"trim")
	k.solid(Vector3(30.93,1.58,21),Vector3(.174,1.33,18.32))
	k.flush()

func _lights() -> void:
	var k := Kit.new($Shop/Lighting,4)
	for i in 4:
		for j in 3:
			var id: String = ["West","Mid","East","Till"][i]+["Back","Center","Front"][j]
			var circuit := "checkout" if i==3 and j<2 else "main_shop"
			var p := Vector3(-7.5+5*i,3.1,-2.4+4.9*j)
			k.box(p+Vector3.UP*0.06,Vector3(2.25,0.08,0.48),"steel")
			k.panel(id+"Diffuser",p,Vector3(2.14,0.04,0.34),circuit)
			k.lamp(id,p-Vector3.UP*0.07,7.5,2.45,circuit,"defaff",true)
	k.lamp("WestFill",Vector3(-5,1.9,1),6,0.5,"main_shop")
	k.lamp("RearBounce",Vector3(-3,2,-3.4),6,0.4,"main_shop")
	k.lamp("CoolerSpill",Vector3(-8.5,1.5,3),4,0.45,"main_shop")
	k.flush()
	k = Kit.new($Staff,128)
	k.lamp("Office",Vector3(7.5,2.95,-7),6,2.4,"checkout","ffe7b6",true)
	k.panel("OfficeStrip",Vector3(7.5,3.1,-7),Vector3(1.5,0.1,0.3),"checkout")
	k = Kit.new($Forecourt,48)
	for x in [-6,-2,2,6]:
		for z in [17,23]:
			k.panel("Bank",Vector3(x,4.426,z),Vector3(1.5,0.06,0.6),"canopy")
			k.lamp("Pool",Vector3(x,4.35,z),9,2.9,"canopy","c2ecff",true)

func _ready() -> void:
	super()
	for readout: Label3D in find_children("Readout","Label3D",true,false):
		readout.shaded = false
	_paving()
	if use_wall_occluders:
		_occlusion()
	wet.set_shader_parameter("canopy_center",Vector2(0,20))
	wet.set_shader_parameter("canopy_span",Vector2(9,5))
	wet.set_shader_parameter("lamp_offset",Vector2(2,3))
	wet.set_shader_parameter("fascia",Vector2(10.2,10))
	wet.set_shader_parameter("expanded",true)
	rain.material.set_shader_parameter("entry_center",Vector3(4.5,2.3,10))
	rain.material.set_shader_parameter("fuel_center",Vector3(5,3.5,20))

func _paving() -> void:
	# Each section has a separate light list on Mobile.
	for area: Rect2 in [Rect2(-16,9.7,32,.3),Rect2(-16,10,6,20),Rect2(10,10,24,20),
			Rect2(10.2,-15,11.8,13),Rect2(10.2,-2,11.8,11.7),Rect2(22,-15,12,24.7)]:
		_patch(area)
	for x in range(-72,72,12):
		_patch(Rect2(x,30,12,15))

func _patch(area: Rect2) -> void:
	var piece := MeshInstance3D.new()
	var slab := PlaneMesh.new()
	slab.size = area.size
	slab.material = wet
	piece.mesh = slab
	piece.position = Vector3(area.get_center().x,-.004,area.get_center().y)
	piece.layers = 32
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground.get_parent().add_child(piece)

func _occlusion() -> void:
	prior_occlusion = get_viewport().use_occlusion_culling
	get_viewport().use_occlusion_culling = true
	for c: CollisionShape3D in find_children("*","CollisionShape3D",true,false):
		if c.get_parent() is not StaticBody3D or not c.shape is BoxShape3D:
			continue
		var size: Vector3 = c.shape.size
		if size.y<3.1 or maxf(size.x,size.z)<1.1:
			continue
		var occ := OccluderInstance3D.new()
		var bounds := BoxOccluder3D.new()
		bounds.size = size-Vector3.ONE*.03
		occ.occluder = bounds
		c.add_child(occ)

func _exit_tree() -> void:
	if use_wall_occluders:
		get_viewport().use_occlusion_culling = prior_occlusion

func _detail() -> void:
	preload("res://scripts/expanded/interior.gd").new().furnish(self)
	preload("res://scripts/expanded/outside.gd").new().furnish(self)
	var marks := Kit.new($Anchors,4)
	var zones := {
		"Blind":Vector2(1.05,1.25),"AisleEnd":Vector2(2.2,5.86),"Behind":Vector2(-3.52,3.74),
		"Refrigeration":Vector2(-8.18,1.6),"Window":Vector2(3.17,10.68),
		"Checkout":Vector2(6.38,.29),"Screen":Vector2(8.49,1.01),
		"Porthole":Vector2(-4,-6.41),"Warehouse":Vector2(1,-9),"Desk":Vector2(7.82,-7.27),
		"Emergency":Vector2(11.96,-6.25),"Electrical":Vector2(11.82,-11.7),
		"Van":Vector2(22,-6.66),"Waste":Vector2(12.64,-1.76),
		"Highway":Vector2(-19,32),"Bank":Vector2(21,18.32)
	}
	for id: String in zones:
		marks.marker(id,Vector3(zones[id].x,0,zones[id].y))
	for readout: Label3D in find_children("Readout","Label3D",true,false):
		readout.add_to_group("canopy")

func set_power(circuit: StringName, on: bool) -> void:
	super(circuit,on)
	if circuit == &"checkout" and _states.get(circuit,false) == on:
		$Shop/Television.switch(on)
