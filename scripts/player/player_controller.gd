extends CharacterBody3D

@export_group("Movement")
@export_range(0.1, 10.0, 0.1, "suffix:m/s") var walk_speed: float = 2.8
@export_range(0.1, 10.0, 0.1, "suffix:m/s") var sprint_speed: float = 4.5
@export_range(1.0, 50.0, 0.5, "suffix:m/s²") var acceleration: float = 16.0
@export_range(1.0, 50.0, 0.5, "suffix:m/s²") var deceleration: float = 20.0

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
		rotate_y(-look.x)
		head.rotation.x = clampf(head.rotation.x - look.y, -PITCH_LIMIT, PITCH_LIMIT)


func _physics_process(delta: float) -> void:
	var movement: Vector2 = Vector2.ZERO
	if not controls_suspended and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		movement = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	sprinting = not movement.is_zero_approx() and Input.is_action_pressed("sprint")

	# Input.get_vector caps diagonals at one. Only the body turns, so pitch cannot affect speed.
	var direction: Vector3 = global_basis * Vector3(movement.x, 0.0, movement.y)
	var speed: float = sprint_speed if sprinting else walk_speed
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
