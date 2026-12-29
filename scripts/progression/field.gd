extends RefCounted
const Kit := preload("res://scripts/expanded/kit.gd")
const Doc := preload("res://scripts/narrative/shift_text.gd").Document
const Compartment := preload("res://scripts/progression/compartment.gd")
var targets: Array[Interactable] = []
var evidence: Dictionary[int, StaticBody3D] = {}
var key: StaticBody3D
var chapter: Node


func install(controller: Node, site: Node3D) -> void:
	chapter = controller
	_office(site.get_node("Staff"))
	for i in 4:
		var car := site.get_node("Parking/" + ["Hatch","Courier","Saloon","Pickup"][i]) as StaticBody3D
		var compartment := Compartment.new()
		compartment.build(car,chapter,Doc.ROTA+i)
		evidence[Doc.ROTA+i] = compartment
	_crash(site.get_node("Crash/Wreck"))
	_path(site.get_node("Crash"))


func _record(k: Kit, doc: int, action: String, p: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = Doc.keys()[doc].capitalize()
	body.position = p
	body.collision_layer = 4
	body.collision_mask = 0
	k.parent.add_child(body)
	k.solid(Vector3.ZERO,size,0,"Hit",body)
	var component := Interactable.new()
	component.name = "Interactable"
	component.display_name = TranslationServer.translate(preload("res://scripts/narrative/shift_text.gd").DOCUMENTS[doc])
	component.action_text = TranslationServer.translate(action)
	component.interacted.connect(chapter.inspect.bind(doc))
	body.add_child(component)
	evidence[doc] = body
	targets.append(component)


func _office(office: StaticBody3D) -> void:
	var k := Kit.new(office,128)
	var board := Vector3(7.962,1.73,-8.921)
	k.box(board,Vector3(.439,.641,.012),"#eee1be")
	k.box(board+Vector3(0,.144,.011),Vector3(.395,.008,.008),"red")
	k.label("HANDOVER",board+Vector3(0,.211,.011),.054,0,"8b3626")
	k.label("SPARE KEY\n\nDUE TONIGHT\n\nSIGN BELOW",board+Vector3(0,-.053,.011),.034,0,"24383a")
	k.rod(board+Vector3(0,.29,0),board+Vector3(0,.29,.027),.016,"red")
	_record(k,Doc.HANDOVER,"Read handover",board,Vector3(.474,.69,.096))
	var book := Vector3(8.262,.851,-8.393)
	k.box(book,Vector3(.36,.044,.408),"petrol")
	k.box(book+Vector3(0,.024,0),Vector3(.319,.006,.358),"#dbc997")
	k.box(book+Vector3(-.134,.032,0),Vector3(.009,.004,.357),"red")
	var sign := k.label("KEY REGISTER\n\nELEC    /    02",book+Vector3(0,.034,0),.028,0,"1c3334")
	sign.rotation.x = -PI/2
	_record(k,Doc.REGISTER,"Read key register",book,Vector3(.435,.14,.446))
	k.flush()


func _crash(car: StaticBody3D) -> void:
	var k := Kit.new(car,16)
	var badge: Vector3 = car.get_node("StaffIdentification").position + Vector3(.315,-.218,-.51)
	k.box(badge,Vector3(.131,.012,.191),"#e6ddbf")
	k.box(badge+Vector3(0,.007,-.052),Vector3(.13,.005,.036),"petrol")
	k.label("NORTHLINE",badge+Vector3(0,.011,-.052),.014).rotation.x = -PI/2
	k.label("WARD\n031",badge+Vector3(0,.009,.03),.02,0,"252722").rotation.x = -PI/2
	k.rod(badge+Vector3(0,0,-.09),badge+Vector3(.18,0,-.22),.006,"red")
	_record(k,Doc.BADGE,"Inspect staff ID",badge+Vector3(0,.054,0),Vector3(.38,.14,.43))
	var wallet: Vector3 = car.get_node("DriverSeat").position + Vector3(.396,-.065,.028)
	k.box(wallet,Vector3(.195,.066,.129),"#75402d",false,.27)
	k.box(wallet+Vector3(.049,.035,0),Vector3(.112,.007,.087),"#f2e2c4",false,-.12)
	k.box(wallet+Vector3(.049,.04,0),Vector3(.092,.006,.069),"petrol",false,-.12)
	_record(k,Doc.WALLET,"Inspect wallet",wallet+Vector3(.127,.065,0),Vector3(.31,.36,.393))
	var camera: Vector3 = car.get_node("DashCamera").position + Vector3(.75,-.16,.33)
	k.rod(camera+Vector3(-.1,.204,-.133),camera,.022,"rubber")
	k.box(camera,Vector3(.127,.154,.245),"rubber")
	k.box(camera+Vector3(.068,0,0),Vector3(.012,.101,.146),"trim")
	k.rod(camera+Vector3(.079,0,0),camera+Vector3(.069,0,0),.032,"red")
	k.label("REC",camera+Vector3(.081,0,0),.022,PI/2)
	_record(k,Doc.RECORDING,"Play dashcam",camera+Vector3(.136,.044,-.04),Vector3(.258,.4,.448))
	k.flush()


func _path(zone: Node3D) -> void:
	var k := Kit.new(zone,16)
	var point: Vector3 = zone.get_node("DrainKey").position
	var start := Vector3(21.61,.011,22.27)
	var end: Vector3 = zone.get_node("Trail").position
	for i in 14:
		var at := start.lerp(point,i/9.0) if i<9 else point.lerp(end,(i-9)/5.0)
		var yaw := 1.17 if i<9 else .53
		at.y = .012
		at += Vector3(.127 if i%2 else -.127,0,0).rotated(Vector3.UP,yaw)
		for j in 6:
			var heel := j<2
			k.box(at+Vector3(0,0,(j-3)*.042+(.031 if not heel else 0)).rotated(Vector3.UP,yaw),
				Vector3(.099 if heel else .126,.013,.035),"#231c17",false,yaw)
		if i==3:
			_record(k,Doc.TRACKS,"Examine prints",at,Vector3(.78,.184,.69))
	k.flush()
	_make_key(zone,point)


func _make_key(zone: Node3D, point: Vector3) -> void:
	key = StaticBody3D.new()
	key.set_script(preload("res://scripts/inventory/item_pickup.gd"))
	key.name = "ElectricalKey"
	key.collision_layer = 4
	key.collision_mask = 0
	key.position = point+Vector3(.12,-.022,-.062)
	key.rotation.y = -.29
	var item := KeyItem.new()
	item.id = &"elec_02"
	item.preview = load("res://assets/textures/electrical_key.png")
	item.display_name = "Power Room Key"
	item.category = "Electrical   /   ELEC-02"
	item.description = "A steel key on a yellow tag. Fits the outside door marked ELECTRICAL."
	key.item = item
	var k := Kit.new(key,16)
	k.solid(Vector3(0,.07,0),Vector3(.595,.237,.513),0,"CollisionShape3D")
	var node := Interactable.new()
	node.name = "Interactable"
	node.action_text = "Take key   /   ELEC-02"
	key.add_child(node)
	var sound := AudioStreamPlayer.new()
	sound.name = "Sound"
	sound.stream = preload("res://assets/audio/investigation/tumbler.wav")
	sound.bus = &"Interactions"
	sound.pitch_scale = 1.42
	sound.volume_db = -4
	key.add_child(sound)
	k.box(Vector3(-.041,.003,0),Vector3(.101,.008,.047),"#ffd027")
	k.box(Vector3(-.041,.008,0),Vector3(.081,.002,.026),"#fff2b1")
	k.label("ELEC-02",Vector3(-.041,.01,0),.014,0,"1c1c16").rotation.x = -PI/2
	var metal := k.material("#dcdcd1")
	metal.metallic = .74
	metal.roughness = .26
	for n in 14:
		var a := n*TAU/14
		k.rod(Vector3(.011,.006,0)+Vector3.RIGHT.rotated(Vector3.UP,a)*.014,
			Vector3(.011,.006,0)+Vector3.RIGHT.rotated(Vector3.UP,a+TAU/14)*.014,.0018,"#dcdcd1")
	k.rod(Vector3(.033,.001,0),Vector3(.033,.008,0),.014,"#dcdcd1")
	k.box(Vector3(.065,.004,0),Vector3(.058,.005,.009),"#dcdcd1")
	for i in 4:
		k.box(Vector3(.07+.006*i,.004,.005),Vector3(.003,.005,.007+i*.001),"#dcdcd1")
	k.flush()
	zone.add_child(key)
	key.bind(chapter.shift.inventory,chapter.shift.player)
