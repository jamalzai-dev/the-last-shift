extends "res://scripts/props/interactive_door.gd"
## Both leaves use the approved swept contact test. Mirror the second local frame.
const Kit := preload("res://scripts/expanded/kit.gd")
var mate: Node3D
var exit_only := false
var barrier: StaticBody3D
var walker: CharacterBody3D
var escaped := false

func build(kind: String, layer: int, second := false) -> void:
	display_name = kind
	exit_only = kind == "Emergency exit"
	var pair := kind in ["Main entrance","Stockroom"]
	var front := kind == "Main entrance"
	var steel := kind == "Electrical"
	var k := Kit.new($Hinge/Visuals,layer | 16 if steel or exit_only or front else layer)
	k.body.free()
	for item in $Frame.get_children():
		item.free()
	for item in $Hinge/Visuals.get_children():
		item.free()
	var length := 1.005 if pair else 0.94
	var half := length/2
	$Hinge.position = Vector3(-length if pair else -half,0,0)
	$Hinge/CollisionShape3D.position = Vector3(half,1.09,0)
	var bounds := BoxShape3D.new()
	bounds.size = Vector3(length-0.022,2.14,0.071)
	$Hinge/CollisionShape3D.shape = bounds
	if second:
		rotation.y += PI
	opening_direction = (-1 if front or exit_only else 1)*(-1 if second else 1)
	if pair:
		var bottom := 0.22 if front else 1.24
		var top := 2.04 if front else 1.83
		var edge := 0.072 if front else 0.295
		var finish := "trim" if front else "enamel"
		k.box(Vector3(half,(bottom+0.02)/2,0),Vector3(length-0.022,bottom-0.02,0.065),finish)
		k.box(Vector3(half,(top+2.16)/2,0),Vector3(length-0.022,2.16-top,0.065),finish)
		for x in [edge/2,length-edge/2]:
			k.box(Vector3(x,(bottom+top)/2,0),Vector3(edge-0.012,top-bottom,0.065),finish)
		k.box(Vector3(half,(bottom+top)/2,0),Vector3(length-2*edge+0.016,top-bottom,0.016),"glass")
		for y in [bottom,top]:
			k.box(Vector3(half,y,0),Vector3(length-2*edge+0.04,0.036,0.078),"rubber")
		for x in [edge,length-edge]:
			k.box(Vector3(x,(bottom+top)/2,0),Vector3(0.029,top-bottom,0.078),"rubber")
		k.box(Vector3(half,1.02,0),Vector3(0.96,0.088 if front else 0.23,0.078),"red" if front else "steel")
	else:
		k.box(Vector3(half,1.09,0),bounds.size,"steel" if steel else "petrol")
	for y in [0.25,1.15,2.01]:
		k.rod(Vector3(0,y-0.076,0.04),Vector3(0,y+0.076,0.04),0.019,"steel")
	k.box(Vector3(half,0.185,0),Vector3(length-0.098,0.27,0.08),"steel")
	for sign_side in [-1,1]:
		var z: float = sign_side*0.048
		if exit_only:
			if sign_side<0:
				k.box(Vector3(half,1.03,-0.083),Vector3(0.84,0.095,0.105),"rubber")
				k.box(Vector3(half,1.03,-0.14),Vector3(0.67,0.084,0.018),"safety")
		else:
			k.box(Vector3(0.88,1, z),Vector3(0.086,0.31,0.022),"steel")
			k.rod(Vector3(0.88,0.9,z),Vector3(0.88,0.9,z*1.4),0.03,"rubber")
			k.rod(Vector3(0.88,1.04,z),Vector3(0.88,1.04,z*2),0.019,"steel")
			k.rod(Vector3(0.88,1.04,z*2),Vector3(0.72,1.04,z*2),0.017,"steel")
	if steel:
		k.marker("Cylinder",Vector3(0.88,0.90,0.07))
	k.flush()
	if exit_only:
		barrier = StaticBody3D.new()
		barrier.name = "ExitInterlock"
		barrier.collision_layer = 0
		add_child(barrier)
		k.solid(Vector3(0,1.06,-0.035),Vector3(1.1,2.12,0.04),0,"Gate",barrier)

func _ready() -> void:
	super()
	if exit_only:
		walker = get_node("../../Player")
		set_process(true)
	else:
		set_process(false)

func _process(_delta: float) -> void:
	var local := to_local(walker.global_position)
	if local.z > 0.36:
		escaped = true
	elif local.z < -0.05:
		escaped = false
	component.enabled = not escaped
	barrier.collision_layer = 2 if escaped else 0
	if escaped and state == State.OPEN and (local.z>1.35 or absf(local.x)>1.85):
		close_door()

func _on_interacted(actor: CharacterBody3D) -> void:
	if exit_only and to_local(actor.global_position).z >= 0:
		return
	if mate:
		if state != mate.state or mate.locked or locked:
			return
		if state == State.CLOSED:
			mate.open_door()
		elif state == State.OPEN:
			mate.close_door()
	super(actor)
