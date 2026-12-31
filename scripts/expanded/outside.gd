extends RefCounted
const Kit := preload("res://scripts/expanded/kit.gd")
const HALF := PI/2
var rng := RandomNumberGenerator.new()

func furnish(site: Node3D) -> void:
	rng.seed = 2087
	_front(Kit.new(site.get_node("Storefront"),16))
	_fuel(Kit.new(site.get_node("Forecourt"),48))
	_park(Kit.new(site.get_node("Parking"),16))
	_fleet(site)
	_road(Kit.new(site.get_node("Roadside"),16))
	_bank(Kit.new(site.get_node("Crash"),16))
	_green(Kit.new(site.get_node("Roadside"),16))

func _front(k: Kit) -> void:
	for side in [-1,1]:
		for j in 6:
			k.box(Vector3(side*(1.17+j*1.747),1.63,9.6),Vector3(.077,2.142,.19),"trim")
		for y in [.58,1.102,2.36,2.682]:
			k.box(Vector3(side*5.54,y,9.6),Vector3(8.88,.063,.15),"trim")
		k.box(Vector3(side*5.54,1.1,9.6),Vector3(8.88,.027,.158),"red")
		k.panel("Porch",Vector3(side*4.9,2.76,9.92),Vector3(8.77,.046,.116),"signage")
		k.lamp("DoorGlow",Vector3(side*4.86,2.67,10.17),7,2.64,"signage","ffe5bc",true).light_cull_mask = 52
	for z in [-11.7,-6.25]:
		k.box(Vector3(10.216,2.46,z),Vector3(.044,.34,1.72),"trim")
		k.label("ELECTRICAL" if z< -8 else "EXIT ONLY",Vector3(10.246,2.46,z),.156,HALF,"efcc87")
		k.panel("ServiceLight",Vector3(10.39,2.815,z),Vector3(.33,.077,.65),"signage","warm")
		k.lamp("ServicePool",Vector3(10.67,2.72,z),5.2,1.9,"signage","ffce88",true).light_cull_mask=48
	k.box(Vector3(0,3.27,9.893),Vector3(20.64,1,.62),"petrol")
	k.box(Vector3(0,3.82,9.89),Vector3(20.79,.115,.71),"steel")
	k.panel("Fascia",Vector3(0,2.82,9.904),Vector3(20.65,.095,.63),"signage","red")
	k.label("N O R T H L I N E",Vector3(0,3.315,10.22),.618,0,"f8f7df","signage")
	k.label("FOOD  MART",Vector3(7.08,3.295,10.22),.388,0,"f8f7df","signage")
	k.label("24    /    HOURS",Vector3(-7.08,3.295,10.22),.36,0,"f8f7df","signage")
	for z in [-12.89,-9.21,-7.71,-4.61,1,5,9.6]:
		k.box(Vector3(10.21,1.6,z),Vector3(.085,3.2,.141),"trim")
	for span: Vector2 in [Vector2(-14,-12.3),Vector2(-11.1,-6.85),Vector2(-5.66,9.72)]:
		for j in 13:
			k.box(Vector3(10.206,j*.239+.117,(span.x+span.y)/2),Vector3(.036,.227,span.y-span.x),"cladding" if j>1 else "trim")
	k.box(Vector3(10.19,3.3,-2.24),Vector3(.36,.43,23.94),"petrol")
	k.box(Vector3(10.34,3.08,-2.24),Vector3(.068,.056,23.94),"red")
	k.label("PARKING    /    SERVICE    →",Vector3(10.265,2.18,7.1),.19,HALF)
	k.lamp("DoorPool",Vector3(11.15,2.1,-10.5),4,.45,"signage","ffe5af").light_cull_mask=48
	k.flush()

func _fuel(k: Kit) -> void:
	k.box(Vector3(0,4.86,20),Vector3(18.19,.73,10.18),"petrol")
	k.box(Vector3(0,5.267,20),Vector3(18.32,.113,10.3),"cladding")
	k.box(Vector3(0,4.483,20),Vector3(18.12,.054,10.09),"#abb4af")
	for x in range(-8,9):
		k.box(Vector3(x,4.448,20),Vector3(.028,.023,10.06),"steel")
	for z in range(16,25):
		k.box(Vector3(0,4.449,z),Vector3(18.03,.022,.043),"trim")
	for s in [-1,1]:
		k.panel("Ribbon",Vector3(0,4.562,20+5.1*s),Vector3(18.21,.093,.035),"signage","red")
		k.panel("Ribbon",Vector3(9.1*s,4.562,20),Vector3(.035,.093,10.21),"signage","red")
	k.lamp("CeilingBounce",Vector3(0,3.16,20),10,.71,"canopy","deeeff")
	for side in [-1,1]:
		k.label("N O R T H L I N E",Vector3(0,4.889,20+side*5.112),.455,0 if side>0 else PI,"fffede","signage")
		k.label("NORTHLINE",Vector3(side*9.118,4.89,20),.423,side*HALF,"fffede","signage")
		for x in [-5,5]:
			k.box(Vector3(x,2.31,20),Vector3(.535,4.6,.586),"steel",true)
			k.box(Vector3(x,.68,20),Vector3(.68,1.07,.71),"petrol")
			k.box(Vector3(x,1.28,20),Vector3(.58,.155,.627),"red")
			k.box(Vector3(x,4.13,20),Vector3(.61,.67,1.05),"trim")
			k.rod(Vector3(x,3.58,20),Vector3(x,4.43,20+side*1.82),.094,"steel")
			k.box(Vector3(x+side*.63,.193,20),Vector3(.083,.019,7.58),"safety")
			for z in [16.43,23.57]:
				var p := Vector3(x+side*.477,.18,z)
				k.rod(p,p+Vector3.UP*.878,.078,"safety")
				k.rod(p+Vector3.UP*.652,p+Vector3.UP*.76,.079,"rubber")
				k.rod(p,p+Vector3.UP*.141,.12,"trim")
			var num := (1 if x<0 else 3)+(1 if side>0 else 0)
			var point := Vector3(x,2.63,20+side*2)
			k.box(point,Vector3(1.26,.633,.75),"petrol")
			k.label("0"+str(num),point+Vector3(0,0,side*.39),.39,0 if side>0 else PI,"f6e9ca","canopy")
			k.label("0"+str(num),point+Vector3(.64*-signf(x),0,0),.355,-signf(x)*HALF,"f6e9ca","canopy")
			k.rod(point+Vector3.UP*.3,point+Vector3.UP*1.9,.043,"steel")
	for x in [-8.5,-3,3,8.5]:
		for z in [16,20,24]:
			k.box(Vector3(x,.003,z),Vector3(.088,.007,2.76),"#c2b484")
	for x in [-7.2,7.2]:
		k.lamp("Apron",Vector3(x,2.2,20),6,.33,"canopy")
	for x in [-11.69,11.69]:
		for z in [15.5,23.1]:
			_grate(k,Vector3(x,.008,z))
	k.box(Vector3(-10.22,2.74,27),Vector3(.22,5.5,.22),"steel",true)
	k.box(Vector3(-10.22,4.61,27),Vector3(2.87,2.62,.326),"petrol")
	k.label("NORTHLINE",Vector3(-10.22,5.38,27.18),.365,0,"ffffdf","signage")
	k.label("REG     3.69⁹\nDSL      3.89⁹",Vector3(-10.22,4.24,27.18),.338,0,"ffd295","signage")
	k.flush()

func _grate(k: Kit,p: Vector3) -> void:
	k.box(p,Vector3(.58,.014,.85),"trim")
	for j in 11:
		k.box(p+Vector3(0,.01,-.35+j*.07),Vector3(.472,.01,.035),"rubber")

func _park(k: Kit) -> void:
	for x in [15.4,25]:
		for j in 5:
			var z := -7.5+j*3 if x>20 else -4.5+j*3
			for i in 15:
				k.box(Vector3(x-2.41+i*.344,.002,z),Vector3(.345,.005,rng.randf_range(.071,.118)),"#b7af94")
		for z in ([-6,-3,0,3] if x>20 else [-3,0,3,6]):
			k.box(Vector3(x+(2.18 if x>20 else -2.18),.076,z),Vector3(.207,.151,1.77),"concrete",true)
	k.box(Vector3(28.6,.09,-2.2),Vector3(.23,.18,22.4),"concrete",true)
	for z in [-10,5]:
		k.rod(Vector3(29,0,z),Vector3(29,6,z),.097,"steel")
		k.rod(Vector3(29,5.96,z),Vector3(26,5.96,z),.067,"steel")
		k.panel("LotLamp",Vector3(26,5.84,z),Vector3(.95,.144,.63),"signage","warm")
		k.lamp("Sodium",Vector3(26,5.72,z),13,5.4,"signage","ffcb89",true).light_cull_mask=48
		k.solid(Vector3(29,3,z),Vector3(.27,6,.27))
		k.lamp("Spill",Vector3(18,3.9,z),12,1.58,"signage","c6daff").light_cull_mask=48
	for z in [-1.8,.56]:
		var p := Vector3(11.16,.81,z)
		k.box(p,Vector3(1.23,1.24,1.95),"#345044",true)
		k.box(p+Vector3.UP*.639,Vector3(1.31,.108,2.05),"rubber")
		for j in 8:
			k.box(p+Vector3(0,.714,-.91+j*.26),Vector3(1.248,.066,.076),"trim")
		for side in [-1,1]:
			k.box(p+Vector3(.633,0,side*.78),Vector3(.072,1.157,.061),"trim")
			k.box(p+Vector3(0,.14,side*1.025),Vector3(.73,.184,.137),"steel")
			k.rod(p+Vector3(.51,-.69,.78*side),p+Vector3(.63,-.69,.78*side),.119,"rubber")
		k.box(p+Vector3(.626,.145,0),Vector3(.025,.375,1),"#cbc9b8")
		k.label("NORTH  /  WASTE",p+Vector3(.647,.145,0),.083,HALF,"314039")
	for i in 7:
		k.box(Vector3(11.19+i*.049,.029+i*.04,2.086),Vector3(.673,.038,.66),"#a68452",false,rng.randf_range(-.5,.5))
	k.panel("BikeFixture",Vector3(10.5,2.854,3.2),Vector3(.51,.069,1.51),"signage")
	k.lamp("BikePool",Vector3(11.89,2.71,3.16),7.4,2.84,"signage","c2e5fc",true).light_cull_mask=48
	k.lamp("ServiceBounce",Vector3(12.51,2,-1.46),6.94,.94,"signage","d4e2ee").light_cull_mask=48
	k.rod(Vector3(10.384,0,2.8),Vector3(10.384,3.13,2.8),.084,"steel")
	k.box(Vector3(10.34,1.62,2.8),Vector3(.25,.756,.486),"trim")
	k.rod(Vector3(10.47,1.65,2.8),Vector3(10.56,1.65,2.8),.151,"steel")
	_grate(k,Vector3(12.03,.005,-4.23))
	_grate(k,Vector3(12.03,.005,6.7))
	_bike(k)
	k.flush()

func _bike(k: Kit) -> void:
	k.solid(Vector3(10.843,.573,4.36),Vector3(.682,1.145,1.98))
	for z in [3.77,4.95]:
		k.rod(Vector3(10.56,0,z),Vector3(10.56,.81,z),.036,"steel")
		k.rod(Vector3(10.56,0,z),Vector3(10.56,.087,z),.082,"trim")
	k.rod(Vector3(10.56,.81,3.77),Vector3(10.56,.81,4.95),.036,"steel")
	for z in [3.803,4.919]:
		var p := Vector3(10.88,.34,z)
		for i in 28:
			var a := Vector3.UP.rotated(Vector3.RIGHT,TAU*i/28)
			var b := Vector3.UP.rotated(Vector3.RIGHT,TAU*(i+1)/28)
			k.rod(p+a*.31,p+b*.31,.03,"rubber")
			k.rod(p+a*.277,p+b*.277,.012,"steel")
			k.rod(p,p+a*.276,.002,"steel")
		k.rod(p-Vector3.RIGHT*.07,p+Vector3.RIGHT*.07,.027,"trim")
	var rear := Vector3(10.88,.34,3.803)
	var seat := Vector3(10.88,.891,4.146)
	var crank := Vector3(10.88,.328,4.254)
	var head := Vector3(10.88,.863,4.731)
	for pair: Array in [[rear,seat],[seat,crank],[seat,head],[crank,head],[rear,crank],[head,Vector3(10.88,.34,4.919)]]:
		k.rod(pair[0],pair[1],.026,"red")
	k.rod(seat,seat+Vector3.UP*.148,.021,"steel")
	k.box(seat+Vector3.UP*.15,Vector3(.14,.07,.226),"rubber")
	k.rod(head,head+Vector3.UP*.238,.022,"steel")
	k.rod(head+Vector3(-.27,.24,0),head+Vector3(.27,.24,0),.022,"rubber")
	k.rod(crank,crank+Vector3.RIGHT*.09,.117,"steel")
	k.rod(crank+Vector3(.092,.103,0),rear,.008,"trim")
	k.rod(crank+Vector3(.092,-.103,0),rear,.008,"trim")
	for i in 26:
		var pos := Vector3(10.72+.226*cos(TAU*i/26),.808+.1*sin(TAU*i/26),4.303+.106*sin(TAU*i/26))
		for j in 6:
			var axis := Vector3.RIGHT.rotated(Vector3.UP,TAU*i/26)
			var tangent := axis.cross(Vector3.UP)
			var normal := Vector3.UP if i%2 else axis
			var a := TAU*j/6
			var b := TAU*(j+1)/6
			k.rod(pos+normal*.023*sin(a)+tangent*.047*cos(a),pos+normal*.023*sin(b)+tangent*.047*cos(b),.007,"steel")
	k.box(Vector3(10.944,.798,4.302),Vector3(.06,.113,.09),"safety")

func _fleet(site: Node3D) -> void:
	var ids := ["hatch","courier","saloon","pickup","wreck"]
	var angles := [-HALF,HALF,-HALF,HALF,PI-.35]
	var sizes := [Vector3(1.75,1.5,4.06),Vector3(2,2.2,5.16),Vector3(1.82,1.43,4.64),Vector3(1.98,1.8,5.14),Vector3(1.8,1.46,4.52)]
	for i in ids.size():
		var zone: Node3D = site.get_node("Crash" if i==4 else "Parking")
		var car := StaticBody3D.new()
		car.name = ids[i].capitalize()
		car.position = site.CARS[i]
		car.rotation.y = angles[i]
		zone.add_child(car)
		var k := Kit.new(car,16)
		var variant := "_final" if site.has_node("Finale") and i in [2,4] else ""
		var model: Node3D = load("res://assets/models/fleet/"+ids[i]+variant+".glb").instantiate()
		model.name = "Vehicle"
		car.add_child(model)
		for mesh: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
			mesh.layers = 16
			mesh.visibility_range_end = 49
			for surface in mesh.mesh.get_surface_count():
				var mat := mesh.get_active_material(surface) as StandardMaterial3D
				if mat and "mica" in mat.resource_name:
					mat.normal_enabled = true
					mat.normal_texture = preload("res://assets/textures/expanded/relief.png")
					mat.normal_scale = .16
					mat.uv1_scale = Vector3.ONE*2.5
		var size: Vector3 = sizes[i]
		k.solid(Vector3(0,.52,0),Vector3(size.x,1.04,size.z))
		k.solid(Vector3(0,size.y*.5,-.24),Vector3(size.x-.16,size.y,size.z*.53))
		k.marker("Cargo",Vector3(0,.79,-size.z*.5))
		k.marker("Console",Vector3(-.39,.85,.52))
		k.marker("DriverSeat",Vector3(.42,.68,0))
		k.marker("PersonalEffects",Vector3(.46,.52,-.83))
		# Contact pool, no dynamic reflection probes.
		var contact := Sprite3D.new()
		contact.texture = site.get_node("Encounters/Visitor/Contact").texture
		contact.position.y = .003
		contact.rotation.x = -HALF
		contact.pixel_size = .05
		contact.scale = Vector3(size.x*.93,size.z*.83,1)
		car.add_child(contact)
		if i==4:
			k.solid(Vector3(1.45,.74,.605),Vector3(.135,1.38,1.3),-1.14)
			k.marker("DashCamera",Vector3(0,1.31,.45))
			k.marker("StaffIdentification",Vector3(.82,.23,.13))
			_hazards(zone,car)
		k.flush()

func _hazards(zone: Node3D,car: Node3D) -> void:
	var hazard := Node3D.new()
	hazard.transform = car.transform
	hazard.name = "Hazards"
	zone.add_child(hazard)
	var k := Kit.new(hazard,16)
	var amber := k.material("warm").duplicate() as StandardMaterial3D
	amber.emission = Color(1,.235,.015)
	amber.emission_energy_multiplier = 4.6
	for s in [-1,1]:
		for end in [-1,1]:
			var z := 2.071 if end>0 else -2.301
			var lens := k.panel("Amber",Vector3(.79*s,.72,z),Vector3(.091,.15,.032),"")
			lens.material_override = amber
		k.lamp("Flash",Vector3(0,.77,2.46*s),3.39,1.85,"","ff7714").light_cull_mask = 48
	var timer := Timer.new()
	timer.name = "HazardTimer"
	timer.wait_time = .54
	timer.autostart = true
	timer.timeout.connect(func()->void: hazard.visible = not hazard.visible)
	zone.add_child(timer)

func _road(k: Kit) -> void:
	# Worn skips in the paint and wider gravel shoulders at the service entrance.
	for x in range(-68,68,5):
		for z in [33.91,34.09]:
			k.box(Vector3(x,.002,z),Vector3(3.27,.006,.07),"#c8a250")
		for z in [30.59,37.41]:
			k.box(Vector3(x,.003,z),Vector3(4.99,.007,.121),"#cdc9b4")
		if x< -12 or x>28:
			_post(k,Vector3(x,0,30))
		_post(k,Vector3(x,0,38.3))
	for x in [-40,40]:
		k.box(Vector3(x,.84,34.67),Vector3(.092,.315,8.56),"red")
		for i in 13:
			k.box(Vector3(x,.84,30.86+.64*i),Vector3(.107,.321,.27),"#d8d7bf")
		k.label("FLOOD   /   ROAD CLOSED",Vector3(x-signf(x)*.181,1.344,34.67),.153,-signf(x)*HALF,"ffe5a6")
		k.box(Vector3(x,1.345,34.67),Vector3(.24,.54,3.1),"trim")
		k.lamp("RoadWarning",Vector3(x-signf(x)*2.1,2.5,34.65),7,1.2,"","ffb882")
	for x in range(-55,61,14):
		k.rod(Vector3(x,0,40),Vector3(x,9,40),.137,"#533e2e")
		k.box(Vector3(x,8.69,40),Vector3(.145,.151,2.73),"#675344")
		for z in [39,40,41]:
			k.rod(Vector3(x,8.7,z),Vector3(x,8.99,z),.072,"steel")
			for j in 8:
				var a := float(j)/8
				var b := float(j+1)/8
				k.rod(Vector3(x+14*a,8.99-sin(PI*a)*.64,z),Vector3(x+14*b,8.99-sin(PI*b)*.64,z),.021,"rubber")
		k.rod(Vector3(x,6.2,40),Vector3(x,7,36),.057,"steel")
		k.panel("RoadLamp",Vector3(x,6.85,36),Vector3(.37,.178,.874),"","warm")
		k.lamp("Highway",Vector3(x,6.7,36),13,3.8,"","b0d1ed",true).light_cull_mask=48
	k.flush()

func _post(k: Kit,p: Vector3) -> void:
	k.box(p+Vector3.UP*.504,Vector3(.108,1.02,.13),"#938d78")
	k.box(p+Vector3.UP*.852,Vector3(.115,.184,.135),"rubber")
	k.box(p+Vector3.UP*.856,Vector3(.121,.096,.096),"safety")

func _bank(k: Kit) -> void:
	var soil := k.material("#796248")
	soil.albedo_texture = preload("res://assets/textures/expanded/earth.png")
	soil.normal_enabled = true
	soil.normal_texture = preload("res://assets/textures/expanded/relief.png")
	soil.uv1_triplanar = true
	soil.uv1_world_triplanar = true
	soil.albedo_color = Color(.83,.74,.59)
	k.box(Vector3(22,-.049,21),Vector3(17,.094,17.96),"#796248")
	for z in [14.5,27.85]:
		k.box(Vector3(15.15,.03,z),Vector3(.56,.069,3.54),"concrete")
	_grate(k,Vector3(18.34,.014,20.63))
	k.marker("DrainKey",Vector3(18.05,.058,20.85))
	k.marker("Trail",Vector3(16.5,.025,17.9))
	k.lamp("SkyBreak",Vector3(21,5.75,20),14,4.1,"","99bfdf",true).light_cull_mask=48
	for side in [-1,1]:
		var last := Vector3(7,.011,35.5+side*.71)
		for i in range(1,42):
			var t := i/41.0
			var point := Vector3(7+22*t-7*t*t+side*.71*t,.012,35.5-11.85*t*t+side*.71*(1-t))
			var diff := point-last
			var heading := atan2(diff.x,diff.z)
			k.box((point+last)/2,Vector3(.133,.009,diff.length()+.009),"#181818" if i<28 else "#372d23",false,heading)
			if i>27:
				k.box(point+Vector3(side*.136,.017,0),Vector3(.088,.036,diff.length()),"#534132",false,heading)
			last=point
	for i in 23:
		var a := rng.randf_range(-2,2)
		k.box(Vector3(23.65+a,.034,19.55+rng.randf_range(-.91,.45)),Vector3(rng.randf_range(.02,.107),rng.randf_range(.028,.078),rng.randf_range(.03,.185)),["steel","trim","rubber","red"][i%4],false,rng.randf_range(-PI,PI))
	k.rod(Vector3(24.8,.06,19.7),Vector3(26.27,.44,18.74),.129,"#463821")
	for i in 6:
		k.rod(Vector3(25.2,.24,19.3),Vector3(25.6+rng.randf(),rng.randf(),18.64+rng.randf()),.035,"#66533d")
	# An angled, walkable bank with a shallow drainage strip along its toe.
	var slope := Transform3D(Basis(Vector3.BACK,.263),Vector3(28.27,.45,21.1))
	k.part(slope.scaled_local(Vector3(5.76,.525,17.5)),"#796248")
	var c := k.solid(slope.origin,Vector3(5.76,.525,17.5))
	c.rotation.z=.263
	k.box(Vector3(25.44,.012,21.1),Vector3(.38,.019,17.3),"#243537")
	for z in [12.35,29.85]:
		for j in 7:
			var p := Vector3(25.73+j*.766,.10+j*.204,z)
			k.rod(p-Vector3.UP*.13,p+Vector3.UP*.736,.061,"steel")
			if j<6:
				k.rod(p+Vector3.UP*.62,p+Vector3(.766,.824,0),.064,"trim")
		k.solid(Vector3(28.09,1.02,z),Vector3(5.226,2.1,.14))
	k.flush()

func _green(k: Kit) -> void:
	# Shoulders beyond the retaining rails. Keep a water channel between berms.
	var dirt := k.material("#574a36")
	dirt.albedo_texture = preload("res://assets/textures/expanded/earth.png")
	dirt.uv1_world_triplanar = true
	dirt.uv1_triplanar = true
	k.box(Vector3(0,.092,46.3),Vector3(138,.18,9),"#574a36")
	k.box(Vector3(0,.035,40.47),Vector3(138,.1,2.44),"#1b262d")
	for x in [-39,55]:
		k.box(Vector3(x,.052,8),Vector3(47,.106,44),"#574a36")
	for x in range(-54,56,3):
		k.rod(Vector3(x,.23,39),Vector3(x,1.14,39),.067,"steel")
		if x< -12 or x>31:
			k.rod(Vector3(x,.23,30.41),Vector3(x,.94,30.41),.048,"steel")
	k.box(Vector3(0,1,39),Vector3(114,.166,.157),"trim")
	var forest := StandardMaterial3D.new()
	forest.vertex_color_use_as_albedo=true
	forest.cull_mode = BaseMaterial3D.CULL_DISABLED
	forest.roughness = 1
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 190:
		var pos := Vector3(rng.randf_range(-60,60),0,rng.randf_range(41,51))
		if j%3==0:
			pos = Vector3(rng.randf_range(31.3,42),0,rng.randf_range(-20,29))
		elif j%3==1:
			pos = Vector3(rng.randf_range(-32,-12.5),0,rng.randf_range(-18,29))
		elif j%5==0:
			pos = Vector3(rng.randf_range(1,31),0,-15-rng.randf()*7)
		var h := rng.randf_range(4.2,14.2)
		k.rod(pos,pos+Vector3.UP*h*.88,h*.014,"#362d21")
		for tier in 8:
			var radius := h*(.17-.014*tier)
			var apex := pos+Vector3.UP*h*(.47+tier*.08)
			for i in 13:
				var a := TAU*i/13+rng.randf()*.17
				var offset := Vector3(radius*rng.randf_range(.6,1.14),-radius*1.36,0)
				st.set_color(Color("17291f").lightened(rng.randf()*.061))
				st.add_vertex(apex)
				st.add_vertex(apex+offset.rotated(Vector3.UP,a))
				st.add_vertex(apex+offset.rotated(Vector3.UP,a+.54)+Vector3.UP*rng.randf()*.43)
	for i in 520:
		var x := rng.randf_range(13.6,30)
		var p := Vector3(x,maxf(0,(x-25.6)*.27),rng.randf_range(12.9,29.5))
		if i%3==0:
			p=Vector3(rng.randf_range(-40,40),0,38.58)
		elif x<25.73 and p.z>17.8:
			continue
		for blade in 15:
			var a := rng.randf()*TAU
			var foot := p+Vector3(.19*rng.randf(),0,0).rotated(Vector3.UP,a)
			st.set_color(Color("49512c").darkened(.5*rng.randf()))
			st.add_vertex(foot)
			st.add_vertex(foot+Vector3(0,0,.044).rotated(Vector3.UP,a))
			st.add_vertex(foot+Vector3(.16,rng.randf_range(.126,.59),0).rotated(Vector3.UP,a))
	st.generate_normals()
	st.set_material(forest)
	var plants := MeshInstance3D.new()
	plants.mesh=st.commit()
	plants.layers=16
	plants.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	k.parent.add_child(plants)
	k.flush()
