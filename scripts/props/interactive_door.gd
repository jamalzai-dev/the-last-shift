extends Node3D

enum State { CLOSED, OPENING, OPEN, CLOSING }

signal state_changed(new_state: State)
signal lock_changed(is_locked: bool)
signal obstruction_changed(is_obstructed: bool)

@export_range(75.0, 110.0, 1.0, "degrees") var opening_angle: float = 90.0
@export_enum("Into room:1", "Out of room:-1") var opening_direction: int = 1
@export_range(0.7, 2.0, 0.05, "suffix:s") var swing_duration: float = 0.85
@export var starts_locked: bool = false
@export var display_name: String = ""
@export_flags_3d_physics var obstruction_mask: int = 1
@export var open_sound: AudioStream
@export var close_sound: AudioStream
@export var locked_sound: AudioStream

const MAX_STEP: float = PI / 240.0
const CLEARANCE: float = 0.008

var state: State = State.CLOSED
var locked: bool = false
var obstructed: bool = false
var _progress: float = 0.0
var _end_angle: float = 0.0
var _reach: Vector2
var _probe := BoxShape3D.new()
var _query := PhysicsShapeQueryParameters3D.new()

@onready var hinge: AnimatableBody3D = $Hinge
@onready var shape: CollisionShape3D = $Hinge/CollisionShape3D
@onready var component: Interactable = $Hinge/Interactable
@onready var sound: AudioStreamPlayer3D = $DoorSound


func _ready() -> void:
	if not display_name.is_empty():
		component.display_name = display_name
	var box: BoxShape3D = shape.shape
	_reach = Vector2(absf(shape.position.x) + box.size.x * 0.5,
		absf(shape.position.z) + box.size.z * 0.5)
	_query.shape = _probe
	_query.exclude = [hinge.get_rid()]
	_query.collide_with_areas = false
	locked = starts_locked
	_update_prompt()
	set_physics_process(false)


func open_door() -> bool:
	if state != State.CLOSED or locked:
		return false
	_end_angle = deg_to_rad(opening_angle) * opening_direction
	_begin(State.OPENING, open_sound)
	return true


func close_door() -> bool:
	if state != State.OPEN:
		return false
	_begin(State.CLOSING, null)
	return true


func lock() -> bool:
	if state != State.CLOSED:
		return false
	_set_locked(true)
	return true


func unlock() -> void:
	_set_locked(false)


func _set_locked(value: bool) -> void:
	if locked != value:
		locked = value
		_update_prompt()
		lock_changed.emit(locked)


func _on_interacted(_player: CharacterBody3D) -> void:
	if locked:
		if not sound.playing:
			_play(locked_sound)
	elif state == State.CLOSED:
		open_door()
	elif state == State.OPEN:
		close_door()


func _begin(next: State, clip: AudioStream) -> void:
	set_physics_process(true)
	_play(clip)
	_set_state(next)


func _physics_process(delta: float) -> void:
	var opening: bool = state == State.OPENING
	var goal: float = 1.0 if opening else 0.0
	var next: float = move_toward(_progress, goal, delta / swing_duration)
	var angle: float = _end_angle * smoothstep(0.0, 1.0, next)
	if _sweep_is_blocked(hinge.rotation.y, angle):
		_set_obstructed(true)
		return

	_progress = next
	hinge.rotation.y = angle
	hinge.force_update_transform()
	_set_obstructed(false)
	if next == goal:
		set_physics_process(false)
		if not opening:
			_play(close_sound)
		_set_state(State.OPEN if opening else State.CLOSED)


func _sweep_is_blocked(from: float, to: float) -> bool:
	# Enclose each short arc with a box at its midpoint. Bound the sine and
	# cosine terms separately on each axis to keep the probe tight at the jamb.
	var steps: int = maxi(1, ceili(absf(to - from) / MAX_STEP))
	var step: float = (to - from) / steps
	var half_angle: float = absf(step) * 0.5
	var cross_axis: float = sin(half_angle)
	var same_axis: float = 1.0 - cos(half_angle)
	var padding_x: float = CLEARANCE + _reach.x * same_axis + _reach.y * cross_axis
	var padding_z: float = CLEARANCE + _reach.y * same_axis + _reach.x * cross_axis
	var box: BoxShape3D = shape.shape
	_probe.size = box.size + Vector3(padding_x, 0.0, padding_z) * 2.0
	_query.collision_mask = obstruction_mask
	var space := get_world_3d().direct_space_state
	for index in steps:
		var midpoint := Basis(Vector3.UP, from + step * (index + 0.5))
		_query.transform = global_transform * Transform3D(midpoint, hinge.position) * shape.transform
		if not space.intersect_shape(_query, 1).is_empty():
			return true
	return false


func _set_state(next: State) -> void:
	state = next
	_update_prompt()
	state_changed.emit(state)


func _set_obstructed(value: bool) -> void:
	if obstructed != value:
		obstructed = value
		_update_prompt()
		obstruction_changed.emit(value)


func _update_prompt() -> void:
	component.show_key = not locked and not obstructed and state in [State.CLOSED, State.OPEN]
	if locked:
		component.action_text = "The door is locked."
	elif obstructed:
		component.action_text = "Something is blocking the door."
	else:
		match state:
			State.CLOSED: component.action_text = "Open door"
			State.OPENING: component.action_text = "Opening…"
			State.OPEN: component.action_text = "Close door"
			State.CLOSING: component.action_text = "Closing…"


func _play(clip: AudioStream) -> void:
	if clip != null:
		sound.stream = clip
		sound.play()
