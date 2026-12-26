extends CharacterBody3D

@export_group("Movement")
@export_range(0.1, 10.0, 0.1, "suffix:m/s") var walk_speed: float = 2.8
@export_range(0.1, 10.0, 0.1, "suffix:m/s") var sprint_speed: float = 4.5
@export_range(1.0, 50.0, 0.5, "suffix:m/s²") var acceleration: float = 16.0
@export_range(1.0, 50.0, 0.5, "suffix:m/s²") var deceleration: float = 20.0

@export_group("View")
@export_range(0.01, 0.5, 0.01, "suffix:°/px") var mouse_sensitivity: float = 0.1
@export_range(50.0, 110.0, 1.0, "degrees") var camera_fov: float = 75.0

const PITCH_LIMIT: float = deg_to_rad(85.0)

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D


func _ready() -> void:
	camera.fov = camera_fov
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		# Mouse displacement already measures the distance moved since the last event.
		var look: Vector2 = event.screen_relative * deg_to_rad(mouse_sensitivity)
		rotate_y(-look.x)
		head.rotation.x = clampf(head.rotation.x - look.y, -PITCH_LIMIT, PITCH_LIMIT)


func _physics_process(delta: float) -> void:
	var movement: Vector2 = Vector2.ZERO
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		movement = Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	# Input.get_vector caps diagonals at one. Only the body turns, so pitch cannot affect speed.
	var direction: Vector3 = global_basis * Vector3(movement.x, 0.0, movement.y)
	var speed: float = sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	var rate: float = deceleration if movement.is_zero_approx() else acceleration
	var horizontal := Vector3(velocity.x, 0.0, velocity.z)
	horizontal = horizontal.move_toward(direction * speed, rate * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z

	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
