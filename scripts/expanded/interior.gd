extends RefCounted
const Kit := preload("res://scripts/expanded/kit.gd")
const HALF := PI/2
var rng := RandomNumberGenerator.new()

func furnish(site: Node3D) -> void:
	rng.seed = 1603
	_shop(Kit.new(site.get_node("Shop"),4),site.RUNS)
	_cold(Kit.new(site.get_node("Retail"),4))
	_storage(Kit.new(site.get_node("Storage"),8),site.RACKS)
	_staff(Kit.new(site.get_node("Staff"),128))
	_utility(Kit.new(site.get_node("Utility"),2))

func _shop(k: Kit,runs: Array) -> void:
	for i in range(-8,9):
		k.box(Vector3(i*1.17,3.189,2.5),Vector3(0.021,0.022,14),"#777e77")
	for j in range(23):
		k.box(Vector3(0,3.19,-4.33+j*0.6),Vector3(20,0.021,0.019),"#777e77")
	for side in [-1,1]:
		for band: Vector3 in [Vector3(.54,1.06,0),Vector3(.08,.16,1),Vector3(1.06,.087,1),Vector3(2.75,.38,2),Vector3(2.51,.066,3)]:
			k.box(Vector3(side*9.98,band.x,2.5),Vector3(.034,band.y,14),["cladding","trim","petrol","red"][band.z])
	for band: Vector2 in [Vector2(2.8,.4),Vector2(2.55,.06)]:
		k.box(Vector3(0,band.x,-4.475),Vector3(20,band.y,.04),"petrol" if band.x>2.6 else "red")
	for sign: Array in [[-4,"STOCKROOM",2.11],[6.3,"STAFF",1.12]]:
		k.box(Vector3(sign[0],2.446,-4.45),Vector3(sign[2],.245,.071),"trim")
		k.label(sign[1],Vector3(sign[0],2.446,-4.407),.143)
	k.lamp("StaffEntry",Vector3(6.4,2.3,-3),4.8,.63,"checkout","ffefcf")
	k.box(Vector3(8.48,1.58,-4.472),Vector3(1.67,1.065,.048),"#996744")
	for i in 4:
		var paper := Vector3(7.92+i*.345,1.624-.067*(i%2),-4.44)
		k.box(paper,Vector3(.291,.48,.014),"#f2ebdb")
		k.label(["SHIFT","COVER","CLOSING","CONTACTS"][i],paper+Vector3(0,.15,.011),.033,0,"34424b")
		for line in 7:
			k.box(paper+Vector3(-.015,.075-line*.032,.011),Vector3(rng.randf_range(.144,.225),.008,.004),"#737169")
		k.rod(paper+Vector3(0,.205,0),paper+Vector3(0,.205,.022),.011,"red")
	k.label("N  /  NORTHLINE      •      FOOD MART",Vector3(.9,2.8,-4.448),.185)
	# Disposable counter supplies on the free worktop beside the till.
	for i in 3:
		k.rod(Vector3(7.41+i*.121,1.065,-.811),Vector3(7.41+i*.121,1.245,-.811),.049,"#f4edd6")
		k.rod(Vector3(7.41+i*.121,1.245,-.811),Vector3(7.41+i*.121,1.246,-.811),.024,"rubber")
	k.box(Vector3(7.343,1.119,1.6),Vector3(.56,.109,.37),"trim")
	for i in 7:
		k.box(Vector3(7.34,1.133+i*.019,1.6),Vector3(.49,.014,.28),"#caa673" if i%2 else "#d1bb91",false,i*.035)
	k.box(Vector3(0,.006,8.38),Vector3(2.8,.012,1.87),"rubber")
	for i in 26:
		k.box(Vector3(0,.014,7.56+i*.065),Vector3(2.61,.004,.018),"#393c39")
	for i in runs.size():
		var x: float = runs[i]
		var end := 4.65 if i in [1,4] else 5.96
		var name: String = ["PANTRY","GROCERY","DAIRY","SNACKS","DRINKS","HOME"][i]
		for side in [-1,1]:
			var z: float = end if side>0 else -2.167
			var yaw := 0.0 if side>0 else PI
			k.box(Vector3(x,.898,z),Vector3(.919,1.78,.024),"cladding")
			k.box(Vector3(x,1.575,z+side*.02),Vector3(.932,.326,.026),"petrol")
			k.box(Vector3(x,1.39,z+side*.02),Vector3(.93,.037,.03),"red")
			k.label("0%d   %s"%[i+1,name],Vector3(x,1.579,z+side*.039),.126,yaw)
			if side<0:
				continue
			k.box(Vector3(x,.976,z+.021),Vector3(.57,.713,.032),"#f1d499")
			k.box(Vector3(x,1.212,z+.04),Vector3(.57,.15,.014),"red")
			k.label("WEEKLY BUY",Vector3(x,1.217,z+.052),.078)
			k.label(["HONEY","BEANS","MILK","CRUNCH","TEA","WASH"][i],Vector3(x,1.025,z+.052),.087,0,"273539")
			k.label(["$3.49","$1.29","$1.89","$2.19","$1.09","$4.59"][i],Vector3(x,.842,z+.052),.148,0,"aa3327")
			for u in [-.35,.35]:
				k.rod(Vector3(x+u,2.33,z-.43),Vector3(x+u,3.2,z-.43),.009,"steel")
			k.box(Vector3(x,2.338,z-.43),Vector3(1.26,.339,.065),"petrol")
			k.label("0%d   %s"%[i+1,name],Vector3(x,2.345,z-.39),.149)
	k.box(Vector3(-1.88,1.68,-.19),Vector3(.049,.18,.73),"petrol")
	k.label("MILK   /   03",Vector3(-1.85,1.68,-.19),.087,HALF)
	k.lamp("CoffeeFill",Vector3(8.16,2.34,6.4),4,.94,"main_shop","ffecd6")
	k.lamp("SignFill",Vector3(0,2.42,8.5),11,.49,"main_shop")
	k.lamp("CounterFill",Vector3(6.44,1.96,3.26),5,.48,"checkout","ffefdb")
	_coffee(k)
	_tv(k)
	k.flush()

func _tv(k: Kit) -> void:
	var p := Vector3(9.53,2.29,1.05)
	k.box(p,Vector3(.57,.684,.939),"rubber")
	k.box(p+Vector3(.257,0,0),Vector3(.32,.6,.759),"trim")
	k.box(p+Vector3(-.29,0,0),Vector3(.03,.588,.742),"#141818")
	for j in 17:
		k.box(p+Vector3(-.29,.229-j*.026,.412),Vector3(.016,.012,.072),"trim")
	for j in 3:
		k.box(p+Vector3(-.29,-.235,.389+j*.026),Vector3(.024,.028,.012),"steel")
	k.box(p+Vector3(0,-.36,0),Vector3(.785,.044,.966),"trim")
	for z in [.7,1.4]:
		k.rod(Vector3(9.32,1.89,z),Vector3(9.96,1.62,z),.025,"steel")
	var tv := preload("res://scripts/expanded/receiver.gd").new()
	tv.position = p
	tv.rotation.y = -HALF
	tv.name = "Television"
	k.parent.add_child(tv)
	k.lamp("Phosphor",Vector3(9.16,2.2,1.05),1.65,.26,"checkout","87b5ff")
	k.lamp("TillBounce",Vector3(7,1.92,.7),4.2,.42,"checkout","ffe9ce")

func _coffee(k: Kit) -> void:
	k.box(Vector3(9.41,.48,6.52),Vector3(1.07,.96,3.88),"petrol",true)
	for z in [5.116,6.036,6.976,7.916]:
		k.box(Vector3(8.861,.492,z),Vector3(.033,.787,.907),"cladding")
		k.rod(Vector3(8.817,.787,z-.15),Vector3(8.817,.787,z+.15),.02,"steel")
	k.box(Vector3(9.4,1,6.52),Vector3(1.13,.08,3.96),"trim",true)
	k.box(Vector3(9.95,1.63,6.52),Vector3(.045,1.17,3.96),"cladding")
	k.label("HOT COFFEE     /     FRESH  24 H",Vector3(9.938,2.73,6.52),.19,-HALF)
	for z in [5.21,5.92]:
		k.box(Vector3(9.49,1.42,z),Vector3(.56,.76,.59),"rubber")
		k.box(Vector3(9.2,1.617,z),Vector3(.17,.362,.592),"steel")
		k.box(Vector3(9.1,1.627,z),Vector3(.034,.13,.29),"trim")
		k.label("DARK" if z<5.4 else "DECAF",Vector3(9.076,1.63,z),.052,-HALF)
		k.rod(Vector3(9.16,1.43,z),Vector3(9.16,1.335,z),.036,"steel")
		for j in 6:
			k.box(Vector3(9.115,1.092,z-.18+j*.069),Vector3(.277,.016,.023),"trim")
		for j in 3:
			k.rod(Vector3(9.084,1.51,z-.084+j*.084),Vector3(9.067,1.51,z-.084+j*.084),.02,"red" if j==0 else "trim")
		k.box(Vector3(9.12,1.061,z),Vector3(.34,.042,.58),"steel")
		k.rod(Vector3(9.56,1.8,z),Vector3(9.56,2.035,z),.191,"#5e3d2a")
		k.rod(Vector3(9.56,2.035,z),Vector3(9.56,2.061,z),.201,"rubber")
	for z in [6.49,6.66,6.83]:
		k.rod(Vector3(9.24,1.04,z),Vector3(9.24,1.39,z),.066,"#eee2ce")
		for i in 10:
			k.rod(Vector3(9.24,1.26+i*.014,z),Vector3(9.24,1.265+i*.014,z),.071,"#ae5e3c")
	k.box(Vector3(9.42,1.253,7.72),Vector3(.52,.426,.768),"steel")
	k.box(Vector3(9.152,1.25,7.66),Vector3(.04,.337,.534),"rubber")
	k.box(Vector3(9.124,1.25,7.66),Vector3(.018,.219,.399),"trim")
	k.box(Vector3(9.105,1.25,7.89),Vector3(.07,.33,.04),"steel")
	for i in 4:
		k.box(Vector3(9.145,1.13+i*.076,8.015),Vector3(.04,.044,.068),"rubber")

func _cold(k: Kit) -> void:
	var dairy := k.prop("props/beverage_cooler","Fresh",Vector3(-9.43,0,-.31),HALF)
	dairy.find_child("fridge_led_strips",true,false).add_to_group("main_shop")
	for z in [-.31,3.5]:
		k.box(Vector3(-9.17,2.27,z),Vector3(.46,.34,3.75),"petrol")
		k.label("DAIRY    /    CHILLED FOOD" if z<0 else "COLD DRINKS",Vector3(-8.923,2.26,z),.178,HALF)
	# Insulated short case at the north end with wrapped meals and dairy.
	k.box(Vector3(-9.53,.42,6.71),Vector3(.85,.84,2.44),"enamel",true)
	k.box(Vector3(-9.52,.86,6.71),Vector3(.845,.073,2.43),"trim")
	for i in 10:
		for j in 3:
			k.box(Vector3(-9.78+j*.259,.927,5.66+.23*i),Vector3(.23,.07,.206),"#f1ddae")
			k.box(Vector3(-9.78+j*.259,.966,5.66+.23*i),Vector3(.08,.01,.192),"red" if i%3 else "petrol")
	k.box(Vector3(-9.52,1,6.71),Vector3(.845,.036,2.43),"glass")
	for z in [5.5,6.71,7.92]:
		k.box(Vector3(-9.52,1,z),Vector3(.85,.063,.037),"steel")
	k.flush()

func _storage(k: Kit,racks: Array) -> void:
	for x: float in racks:
		for z in [-11.25,-9.23,-7.21]:
			for offset in [-.46,.46]:
				k.box(Vector3(x+offset,1.15,z),Vector3(.068,2.3,.071),"petrol")
			for y in [.14,.69,1.25,1.82,2.26]:
				k.box(Vector3(x,y,z+.005),Vector3(.98,.098,.072),"safety")
		for y in [.14,.69,1.25,1.82,2.26]:
			k.box(Vector3(x,y,-9.23),Vector3(.92,.062,4.09),"steel")
			for side in [-1,1]:
				k.box(Vector3(x+side*.463,y,-9.23),Vector3(.05,.087,4.06),"safety")
			if y>2:
				continue
			for j in 7:
				for side in [-1,1]:
					if rng.randf()<.23:
						continue
					var h := rng.randf_range(.234,.408)
					var c := Vector3(x+side*.214,y+.032+h/2,-10.91+j*.554)
					if rng.randf()<.2:
						k.box(c,Vector3(.387,h,.49),"petrol")
						k.box(c+Vector3.UP*(h/2-.02),Vector3(.412,.04,.514),"trim")
						k.box(c+Vector3(side*.198,h/4,0),Vector3(.012,.042,.18),"rubber")
					else:
						k.box(c,Vector3(.384,h,.486),"#ae8553" if j%3 else "#c39664")
						k.box(c,Vector3(.39,h+.004,.046),"#947347")
						k.box(c+Vector3(side*.196,.012,.107),Vector3(.009,.105,.154),"#f3e9ce")
						if k.parent.get_parent().has_node("Finale"):
							k.box(c+Vector3(side*.202,.046,.107),Vector3(.004,.017,.133),"red" if j%3==1 else "petrol")
							for stripe in 5:
								k.box(c+Vector3(side*.202,-.009,.078+stripe*.015),Vector3(.003,.032,.005+stripe%2*.005),"trim")
		for y in [.38,1.48]:
			k.rod(Vector3(x-.45,y,-7.2),Vector3(x+.45,y+.65,-7.2),.018,"steel")
	for x in [-7.6,1.8]:
		var light := k.lamp("Stock",Vector3(x,3,-9.7),7.65,2.35,"","ffe3b6",true)
		var tube := k.panel("StockStrip",Vector3(x,3.105,-9.7),Vector3(2.5,.065,.28),"","warm")
		var control: ElectricalSwitch = k.parent.get_node("Switch")
		control.lights.append(light)
		control.diffusers.append(tube)
	k.parent.get_node("Bounce").omni_range = 8
	k.parent.get_node("Bounce").light_energy = .39
	k.parent.get_node("WorkLight").spot_range = 7
	for j in range(4):
		for row in [0,.62,1.15,1.655]:
			if j==2 or j==3 and row==1.15:
				continue
			k.box(Vector3(-5.8+.607*j,row+.179,-13.59),Vector3(.445,.294,.38),"#ae8553")
			k.box(Vector3(-5.8+.607*j,row+.179,-13.59),Vector3(.054,.299,.386),"#947347")
	if k.parent.get_parent().has_node("Finale"):
		for x in [-4.9,-1.1]:
			for i in range(14):
				k.box(Vector3(x,.002,-5.68-.54*i),Vector3(.048,.002,.43 if i%4 else .205),"#bf8948")
		k.label("KEEP AISLE CLEAR",Vector3(-4.8,2.23,-13.875),.078,0,"ddb669")
	k.label("RECEIVING     /     04",Vector3(-4.8,2.48,-13.88),.18)
	k.label("07    •    MAINTENANCE",Vector3(-2.4,2.1,-13.915),.094)
	k.label("DELIVERIES",Vector3(4.72,2.33,-5.95),.098,-HALF)
	for i in 3:
		for j in 6:
			k.box(Vector3(-8.68+j*.164,.124+.153*i,-13.21),Vector3(.131,.046,1.1),"#896641")
		for j in 3:
			k.box(Vector3(-8.27,.052+.153*i,-13.64+j*.43),Vector3(.961,.1,.085),"#b99460")
	k.solid(Vector3(-8.25,.235,-13.21),Vector3(1,.47,1.1))
	k.box(Vector3(-9.42,1.09,-5.35),Vector3(.9,2.18,.68),"cladding",true)
	for j in 4:
		k.box(Vector3(-9.41,.32+j*.51,-5.704),Vector3(.835,.48,.039),"trim")
		k.box(Vector3(-9.41,.38+j*.51,-5.74),Vector3(.29,.032,.05),"steel")
	k.rod(Vector3(-7.93,.2,-5.39),Vector3(-8.52,1.9,-4.83),.021,"steel")
	k.rod(Vector3(-7.93,0,-5.39),Vector3(-7.93,.36,-5.39),.248,"safety")
	for i in 4:
		k.rod(Vector3(-7.3+i*.17,0,-5.04),Vector3(-7.3+i*.17,.33,-5.04),.071,"enamel")
		k.rod(Vector3(-7.3+i*.17,.33,-5.04),Vector3(-7.3+i*.17,.39,-5.04),.033,"red")
	k.solid(Vector3(-7.53,.25,-5.22),Vector3(1.39,.5,.71))
	k.flush()

func _staff(k: Kit) -> void:
	# The survival scene replaces the first two solid props with one usable locker.
	var first := 2 if k.parent.get_parent().has_node("Survival") else 0
	for i in range(first,4):
		var x := 5.37+i*.55
		k.box(Vector3(x,.97,-8.78),Vector3(.54,1.94,.568),"trim",true)
		k.box(Vector3(x,.99,-8.482),Vector3(.506,1.826,.036),"cladding")
		for j in 5:
			k.box(Vector3(x,1.598+j*.038,-8.455),Vector3(.309,.016,.015),"rubber")
		k.box(Vector3(x+.171,.94,-8.436),Vector3(.07,.136,.062),"steel")
		k.label("0"+str(i+1),Vector3(x,1.43,-8.45),.082)
	k.box(Vector3(5.011,1.6,-6.9),Vector3(.019,3.18,4.396),"paint")
	for span: Vector2 in [Vector2(5,5.72),Vector2(6.88,10)]:
		k.box(Vector3((span.x+span.y)/2,1.6,-4.715),Vector3(span.y-span.x,3.18,.025),"paint")
	k.box(Vector3(8.47,1.43,-4.741),Vector3(1.2,.381,.028),"petrol")
	k.label("CLOCK OUT   /   SIGN OFF",Vector3(8.47,1.43,-4.764),.076,PI)
	for z in [-8.06,-6.39]:
		k.box(Vector3(7.474,3.185,z),Vector3(4.937,.018,.019),"steel")
	k.box(Vector3(8.79,.76,-8.54),Vector3(2.11,.083,.89),"#88603f",true)
	for x in [7.86,9.73]:
		k.box(Vector3(x,.36,-8.55),Vector3(.099,.72,.784),"trim",true)
	k.box(Vector3(8.9,.49,-7.624),Vector3(.49,.123,.49),"petrol")
	k.box(Vector3(8.9,.884,-7.39),Vector3(.49,.385,.108),"petrol")
	k.rod(Vector3(8.9,.07,-7.624),Vector3(8.9,.49,-7.624),.055,"steel")
	for i in 5:
		var foot := Vector3(8.9,.045,-7.624)+Vector3(0,0,.296).rotated(Vector3.UP,TAU*i/5)
		k.rod(Vector3(8.9,.099,-7.624),foot,.031,"trim")
		k.rod(foot-Vector3.UP*.045,foot,.044,"rubber")
	k.solid(Vector3(8.9,.5,-7.624),Vector3(.52,1,.52))
	k.box(Vector3(8.49,1.676,-9.045),Vector3(1.68,1.118,.096),"#864f2d")
	for i in 3:
		var p := Vector3(7.962+.516*i,1.73-i*.061,-8.984)
		k.box(p,Vector3(.429,.631,.021),"#efe1bb")
		k.label(["NIGHT ROSTER","INVENTORY","SERVICE LOG"][i],p+Vector3(0,.225,.016),.056,0,"143d42")
		k.label(["MO  JUNE   22–06\nTU  LEE    21–05\nWE  JUNE   22–06","MILK      12 / 24\nCOFFEE     4 /  6\nFILTERS   __ / 12","05   TUBES\n11   AIR FILTER\n16   SEAL PUMP"][i],p+Vector3(0,-.03,.016),.037,0,"333333")
		k.rod(p+Vector3(0,.294,.02),p+Vector3(0,.294,.038),.015,"red")
	k.rod(Vector3(9.62,2.1,-9.08),Vector3(9.62,2.1,-8.98),.235,"rubber")
	k.rod(Vector3(9.62,2.1,-8.98),Vector3(9.62,2.1,-8.966),.211,"#f6ead2")
	for i in 12:
		var dir := Vector3.UP.rotated(Vector3.BACK,TAU*i/12)
		k.rod(Vector3(9.62,2.1,-8.957)+dir*.158,Vector3(9.62,2.1,-8.957)+dir*.196,.008,"trim")
	for dx in [-.028,.023]:
		k.rod(Vector3(9.62,2.1,-8.953),Vector3(9.62+dx,2.21 if dx<0 else 2.27,-8.953),.009,"rubber")
	k.rod(Vector3(9.31,.8,-8.52),Vector3(9.31,.936,-8.52),.054,"red")
	for i in 6:
		k.box(Vector3(8.245+i*.01,.804+.004*i,-8.4),Vector3(.245,.004,.33),"#fcdfb0",false,i*.09)
	k.box(Vector3(8.63,.81,-8.31),Vector3(.134,.015,.09),"petrol",false,.38)
	k.box(Vector3(8.605,.82,-8.3),Vector3(.056,.006,.059),"#e6dece",false,.38)
	k.lamp("OfficeFill",Vector3(7.82,2.12,-6.6),5,.59,"checkout","ffdfba")
	k.label("PUSH TO EXIT",Vector3(9.966,2.45,-6.25),.112,-HALF,"235042")
	k.flush()

func _utility(k: Kit) -> void:
	k.box(Vector3(5.015,1.6,-11.65),Vector3(.025,3.19,4.7),"concrete")
	k.box(Vector3(7.5,1.6,-9.319),Vector3(5,3.19,.029),"concrete")
	for j in 4:
		k.rod(Vector3(5.074,.38+j*.13,-13.84),Vector3(5.074,.38+j*.13,-9.34),.036,"steel")
	for z in [-10,-11.7,-13.3]:
		k.box(Vector3(5.077,.551,z),Vector3(.114,.558,.095),"trim")
	for i in 3:
		var x := 5.51+i*.445
		k.box(Vector3(x,1.48,-13.81),Vector3(.42,1.26,.347),"trim",true)
		k.box(Vector3(x,1.48,-13.619),Vector3(.38,1.21,.044),"steel")
		k.box(Vector3(x,1.69,-13.59),Vector3(.303,.142,.021),"safety")
		k.label("HV  /  0"+str(i+1),Vector3(x,1.69,-13.573),.039,0,"282416")
		for j in 5:
			k.box(Vector3(x,1.2+j*.048,-13.59),Vector3(.244,.016,.019),"rubber")
		k.rod(Vector3(x,2,-13.81),Vector3(x,3,-13.81),.034,"steel")
		k.rod(Vector3(x,2.86+.083*i,-13.806),Vector3(9.96,2.86+.083*i,-13.806),.029,"steel")
	k.box(Vector3(7.33,.005,-12.95),Vector3(1.49,.01,1.14),"rubber")
	k.parent.get_node("Bounce").omni_range=5
	k.parent.get_node("Bounce").light_energy=.45
	k.label("DANGER   /   HIGH VOLTAGE",Vector3(7.39,2.58,-13.90),.1,0,"db8c38")
	k.flush()
