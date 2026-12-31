extends CharacterBody3D

@export_group("Movement")
@export_range(0.1, 10.0, 0.1, "suffix:m/s") var walk_speed: float = 2.8
@export_range(0.1, 10.0, 0.1, "suffix:m/s") var sprint_speed: float = 4.5
@export_range(1.0, 50.0, 0.5, "suffix:m/s²") var acceleration: float = 16.0
@export_range(1.0, 50.0, 0.5, "suffix:m/s²") var deceleration: float = 20.0

@export_group("Survival")
@export_range(1.0,2.5,.05) var low_speed := 1.42
@export_range(5.0,20.0,.5) var endurance := 10.0
@export_range(.04,.5,.01) var recovery_per_second := .185
var low := false
var reserve := 1.0
var spent := false
var recovery_delay := 0.0
var shelter: Node3D
var seating := false
var look_only := false
var look_center := 0.0
var stand_probe := PhysicsShapeQueryParameters3D.new()
@onready var survival: Node = get_node_or_null("../Survival")

@export_group("View")
@export_range(0.01, 0.5, 0.01, "suffix:°/px") var mouse_sensitivity: float = 0.1
@export_range(50.0, 110.0, 1.0, "degrees") var camera_fov: float = 75.0

@export_group("Camera Motion")
@export var camera_motion_enabled: bool = true
@export_range(0.0, 1.0, 0.05) var camera_motion_intensity: float = 1.0
@export_range(0.0, 0.05, 0.001, "suffix:m") var walk_bob_amplitude: float = 0.016
@export_range(0.5, 4.0, 0.1, "suffix:Hz") var walk_bob_frequency: float = 1.8
@export_range(0.0, 0.05, 0.001, "suffix:m") var sprint_bob_amplitude: float = 0.028
@export_range(0.5, 4.0, 0.1, "suffix:Hz") var sprint_bob_frequency: float = 2.5
@export_range(0.0, 1.0, 0.05, "degrees") var strafe_lean_intensity: float = 0.65

@export_group("Camera Transitions")
@export_range(0.0, 5.0, 0.1, "degrees") var sprint_fov_increase: float = 4.0
@export_range(1.0, 25.0, 0.5, "suffix:s⁻¹") var camera_effect_transition_speed: float = 12.0

const PITCH_LIMIT: float = deg_to_rad(85.0)
const MIN_GROUND_SPEED: float = 0.05
const BOB_SIDE_RATIO: float = 0.35

var controls_suspended := false
var ground_speed: float = 0.0
var lateral_speed: float = 0.0
var sprinting: bool = false
var bob_phase: float = 0.0
var bob_amplitude: float = 0.0

@onready var head: Node3D = $Head
@onready var camera_effects: Node3D = $Head/CameraEffects
@onready var camera: Camera3D = $Head/CameraEffects/Camera3D


func _ready() -> void:
	camera.fov = camera_fov
	if survival:
		stand_probe.shape = $CollisionShape3D.shape
		stand_probe.exclude = [get_rid()]
		stand_probe.collision_mask = 11
		stand_probe.shape = stand_probe.shape.duplicate()
		stand_probe.shape.radius = .318
		stand_probe.shape.height = 1.39
		$CollisionShape3D.shape = $CollisionShape3D.shape.duplicate()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if controls_suspended:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		# Mouse displacement already measures the distance moved since the last event.
		var look: Vector2 = event.screen_relative * deg_to_rad(mouse_sensitivity)
		if seating: return
		rotate_y(-look.x)
		var limit := .48 if shelter else PITCH_LIMIT
		if shelter:
			rotation.y = look_center+clampf(wrapf(rotation.y-look_center,-PI,PI),-.86,.86)
		head.rotation.x = clampf(head.rotation.x - look.y, -limit, limit)


func _physics_process(delta: float) -> void:
	if survival and (shelter or seating):
		velocity = Vector3.ZERO
		sprinting = false
		ground_speed = 0
		regain(delta)
		return
	var movement: Vector2 = Vector2.ZERO
	if not controls_suspended and not look_only and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		movement = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	sprinting = not movement.is_zero_approx() and Input.is_action_pressed("sprint")

	if survival:
		if not controls_suspended:
			stance(Input.is_action_pressed("crouch"))
			head.position.y = move_toward(head.position.y,.88 if low else 1.65,delta*3.7)
		sprinting = sprinting and not low and not spent
		if sprinting and ground_speed>.3:
			reserve = maxf(0,reserve-delta/endurance)
			recovery_delay = 1.2
			if reserve==0: spent = true
		else:
			regain(delta)

	# Input.get_vector caps diagonals at one. Only the body turns, so pitch cannot affect speed.
	var direction: Vector3 = global_basis * Vector3(movement.x, 0.0, movement.y)
	var speed: float = low_speed if low else (sprint_speed if sprinting else walk_speed)
	var rate: float = deceleration if movement.is_zero_approx() else acceleration
	var horizontal := Vector3(velocity.x, 0.0, velocity.z)
	horizontal = horizontal.move_toward(direction * speed, rate * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z

	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()

	# Use displacement after collision. Input can stay held while a wall stops the body.
	var ground_velocity: Vector3 = get_real_velocity() if is_on_floor() else Vector3.ZERO
	ground_velocity.y = 0.0
	ground_speed = ground_velocity.length()
	lateral_speed = ground_velocity.dot(global_basis.x)


func _process(delta: float) -> void:
	var weight: float = 1.0 - exp(-camera_effect_transition_speed * delta)
	var moving: bool = ground_speed > MIN_GROUND_SPEED
	var sprint_blend: float = 0.0
	if moving and sprint_speed > walk_speed:
		sprint_blend = clampf(inverse_lerp(walk_speed, sprint_speed, ground_speed), 0.0, 1.0)

	var target_fov: float = camera_fov
	if sprinting:
		target_fov += sprint_fov_increase * sprint_blend
	camera.fov = lerpf(camera.fov, target_fov, weight)
	if sprint_fov_increase <= 0.0 or absf(camera.fov - target_fov) < 0.001:
		camera.fov = target_fov

	if not camera_motion_enabled or camera_motion_intensity <= 0.0:
		bob_amplitude = 0.0
		bob_phase = 0.0
		camera_effects.position = Vector3.ZERO
		camera_effects.rotation = Vector3.ZERO
		return

	var target_amplitude: float = 0.0
	var target_roll: float = 0.0
	if moving:
		var walk_fraction: float = minf(ground_speed / walk_speed, 1.0)
		target_amplitude = lerpf(walk_bob_amplitude, sprint_bob_amplitude, sprint_blend)
		target_amplitude *= walk_fraction * camera_motion_intensity
		var frequency: float = lerpf(walk_bob_frequency, sprint_bob_frequency, sprint_blend)
		# One side-to-side cycle spans two vertical steps.
		bob_phase = fposmod(bob_phase + TAU * 0.5 * frequency * walk_fraction * delta, TAU)
		var strafe: float = clampf(lateral_speed / walk_speed, -1.0, 1.0)
		target_roll = -deg_to_rad(strafe_lean_intensity) * strafe * camera_motion_intensity

	# Freeze the step phase on a stop and ease the remaining offset back to zero.
	bob_amplitude = lerpf(bob_amplitude, target_amplitude, weight)
	if target_amplitude == 0.0 and bob_amplitude < 0.0001:
		bob_amplitude = 0.0
		bob_phase = 0.0
	camera_effects.position = bob_amplitude * Vector3(BOB_SIDE_RATIO * sin(bob_phase), sin(2.0 * bob_phase), 0.0)

	var roll: float = lerpf(camera_effects.rotation.z, target_roll, weight)
	if target_roll == 0.0 and absf(roll) < 0.00001:
		roll = 0.0
	camera_effects.rotation.z = roll


func regain(delta: float) -> void:
	recovery_delay -= delta
	if recovery_delay<=0:
		reserve = minf(1,reserve+delta*recovery_per_second)
		if reserve>=.37: spent = false


func stance(crouched: bool) -> void:
	if low==crouched: return
	if not crouched:
		stand_probe.transform = Transform3D(Basis.IDENTITY,global_position+Vector3.UP*1.105)
		if not get_world_3d().direct_space_state.intersect_shape(stand_probe,1).is_empty(): return
	low = crouched
	var h := 1.05 if low else 1.8
	$CollisionShape3D.shape.height = h
	$CollisionShape3D.position.y = h*.5
	$Footsteps.level_db = -19 if low else -9


func shelter_motion(at: Vector3, yaw: float, pitch: float, height: float) -> void:
	global_position = at
	rotation.y = yaw
	head.rotation.x = pitch
	head.position.y = height
	velocity = Vector3.ZERO


func recover_at(place: Transform3D, pitch: float) -> void:
	shelter = null
	seating = false
	controls_suspended = false
	global_transform = place
	velocity = Vector3.ZERO
	stance(false)
	head.position.y = 1.65
	head.rotation.x = pitch
	sprinting = false
	reserve = 1
	recovery_delay = 0
	spent = false
	bob_phase = 0
	bob_amplitude = 0
	ground_speed = 0
