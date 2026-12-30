extends StaticBody3D
## Two vented, roll-front units. The clear centre fits the standing player capsule.
const Kit := preload("res://scripts/expanded/kit.gd")
var shutter := StaticBody3D.new()
var panel := Node3D.new()
var handle := Interactable.new()
var collision := CollisionShape3D.new()
var sound := AudioStreamPlayer3D.new()
var open := 0.0
var game: Node3D
var approach: Vector3


func install(host: Node3D, index: int) -> void:
	game = host
	var staff := index==0
	position = Vector3(5.63,0,-8.52) if staff else Vector3(-9.46,0,-6.03)
	rotation.y = 0 if staff else PI/2
	approach = to_global(Vector3(0,0,1.46))
	var layer := 128 if staff else 8
	var k := Kit.new(self,layer)
	var finish := "#27566a" if staff else "#7e4731"
	for side in [-1,1]:
		k.box(Vector3(.482*side,1,0),Vector3(.062,2,.935),finish,true)
		k.box(Vector3(.446*side,1,.471),Vector3(.038,2,.053),"trim")
	k.box(Vector3(0,1,-.442),Vector3(.92,2,.045),"trim",true)
	k.box(Vector3(0,2,0),Vector3(1.03,.055,.94),"steel",true)
	k.box(Vector3(0,.015,0),Vector3(.94,.03,.93),"rubber")
	k.box(Vector3(0,1.948,.45),Vector3(1.03,.163,.135),finish)
	k.box(Vector3(0,1.953,.522),Vector3(.9,.115,.01),"#e2d9bc")
	k.label("STAFF     /     01" if staff else "RECEIVING     /     04",Vector3(0,1.953,.531),.057,0,"20393e")
	k.flush()
	shutter.name = "Shutter"
	add_child(shutter)
	shutter.add_child(collision)
	var box := BoxShape3D.new()
	box.size = Vector3(.914,1.89,.046)
	collision.shape = box
	collision.position = Vector3(0,.95,.455)
	shutter.add_child(panel)
	panel.position = Vector3(0,1.9,.455)
	var skin := Kit.new(panel,layer)
	for span: Vector2 in [Vector2(.043,1.49),Vector2(1.78,1.9)]:
		skin.box(Vector3(0,span.x*.5+span.y*.5-1.9,0),Vector3(.89,span.y-span.x,.04),finish)
	for side in [-1,1]:
		skin.box(Vector3(.38*side,-.267,0),Vector3(.135,.30,.041),finish)
	for row in 5:
		var y := -.414+row*.072
		skin.box(Vector3(0,y,0),Vector3(.676,.022,.057),"steel")
		skin.box(Vector3(0,y-.012,-.022),Vector3(.663,.012,.018),"rubber")
	for row in 12:
		skin.box(Vector3(0,-1.8+row*.115,.021),Vector3(.876,.009,.008),"trim")
	skin.box(Vector3(0,-.68,.027),Vector3(.365,.138,.018),"#192627")
	skin.box(Vector3(0,-.679,.039),Vector3(.331,.105,.009),"#e7c981")
	skin.label("PULL UP",Vector3(0,-.679,.048),.058,0,"1a2a2b")
	skin.rod(Vector3(-.14,-.92,.078),Vector3(.14,-.92,.078),.023,"steel")
	for x in [-.126,.126]:
		skin.box(Vector3(x,-.92,.05),Vector3(.041,.049,.068),"steel")
	skin.flush()
	handle.name = "Interactable"
	handle.display_name = "Staff locker" if staff else "Stockroom cabinet"
	handle.action_text = "Hide"
	shutter.add_child(handle)
	handle.interacted.connect(func(actor: CharacterBody3D) -> void:
		if actor==host.player: host.enter_refuge(self))
	sound.bus = &"Interactions"
	sound.position = Vector3(0,1,.4)
	sound.volume_db = -10
	sound.stream = preload("res://assets/audio/investigation/hatch_latch.wav")
	add_child(sound)


func lift(value: float) -> void:
	open = clampf(value,0,1)
	panel.scale.y = 1.0-.989*open
	collision.disabled = open>.95
	handle.enabled = open<.001


func clear_path(from: Vector3, to: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var probe := CapsuleShape3D.new()
	probe.radius = .326
	probe.height = 1.8
	q.shape = probe
	q.transform = Transform3D(Basis.IDENTITY,from+Vector3.UP*.92)
	q.collision_mask = 11
	q.exclude = [game.player.get_rid(),shutter.get_rid()]
	var space := get_world_3d().direct_space_state
	if not space.intersect_shape(q,1).is_empty(): return false
	q.motion = to-from
	return space.cast_motion(q)[0]>=.999
