extends RefCounted
var nav := preload("res://scripts/survival/routes.gd").new()
var gait := preload("res://scripts/survival/gait.gd").new()
var body: CharacterBody3D
var shape: CollisionShape3D


func bind(host: Node) -> void:
	body = host.body
	shape = CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.87
	capsule.radius = .355
	shape.shape = capsule
	shape.position.y = .935
	body.add_child(shape)
	body.collision_layer = 0
	gait.bind(host)
	nav.build(host)


func start(p: Vector3, face: Vector3) -> void:
	nav.reset()
	body.global_position = p
	body.collision_layer = 8
	body.velocity = Vector3.ZERO
	body.rotation.y = atan2(face.x-p.x,face.z-p.z)
	gait.actor.place(body.global_transform,4)
	gait.present(0,0,"idle",0)


func drive(goal: Vector3, speed: float, delta: float, motion: String, age: float, final_step := false) -> void:
	var p := body.global_position
	var offset := nav.steer(goal,delta) if speed>0 and not final_step else (goal-p).slide(Vector3.UP)
	if offset.length()>.02:
		var yaw := atan2(offset.x,offset.z)
		var angle := wrapf(yaw-body.rotation.y,-PI,PI)
		body.rotation.y += clampf(angle,-delta*5.6,delta*5.6)
		speed *= clampf(cos(angle)*1.38,0,1)
		speed = minf(speed,offset.length()/delta)
	else: speed = 0
	var vel := body.velocity.slide(Vector3.UP)
	vel = vel.move_toward(offset.normalized()*speed,delta*22)
	if nav.waiting or nav.arrived or nav.failed: vel = Vector3.ZERO
	body.velocity = vel + Vector3.DOWN*1.0
	body.move_and_slide()
	gait.present(delta,p.distance_to(body.global_position),"touch" if nav.waiting else motion,age)


func stop() -> void:
	nav.reset()
	body.collision_layer = 0
	body.velocity = Vector3.ZERO
	gait.release()
