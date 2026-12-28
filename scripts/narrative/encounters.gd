extends Node3D
## The two places advance the shift. Looking only changes the performance.
const Step := preload("res://scripts/narrative/shift_text.gd").Step
enum Beat { WAITING, OUTSIDE, AISLE, CROSSING, DOOR, DIP, DONE }

@export_range(0.1, 2.0, 0.05) var look_seconds := 0.32
@export_range(0.1, 3.0, 0.05) var aisle_hold := 0.9
@export_range(0.5, 2.0, 0.05) var dip_seconds := 1.15
@export var window_zone := Rect2(-4.1, 2.85, 3.65, 1.62)
@export var stockroom_zone := Rect2(-4.35, -5.6, 2.1, 2.6)

@onready var shift: Node = $"../Shift"
@onready var actor: Node3D = $Visitor
@onready var camera: Camera3D = shift.ray.camera
@onready var front: StaticBody3D = $"../Storefront"
@onready var diffuser: MeshInstance3D = $"../Shop/Lighting/WestBackDiffuser"
@onready var lamps: Array[Light3D] = [
	$"../Shop/Lighting/WestBack", $"../Shop/Lighting/WestFill", $"../Shop/Lighting/CoolerSpill",
	$"../Shop/Lighting/RearBounce", $"../Storage/WorkLight", $"../Storage/Bounce"
]

var beat := Beat.WAITING
var _elapsed := 0.0
var _look := 0.0
var _seen := false
var _window_delay := -1.0
var _energies: Array[float] = []
var _tube: StandardMaterial3D
var _original: Material
var _emission := 0.0
var _remaining := 1.0


func _ready() -> void:
	set_physics_process(false)
	shift.objective_changed.connect(_objective)


func _objective(step: Step) -> void:
	if step == Step.WINDOW and beat == Beat.WAITING:
		_change(Beat.OUTSIDE)
		actor.place($Canopy.global_transform, 16)
		set_physics_process(true)
	elif step == Step.LIMIT and beat == Beat.DONE:
		set_physics_process(false)


func _change(next: Beat) -> void:
	beat = next
	_elapsed = 0.0
	_look = 0.0
	_seen = false


func _physics_process(delta: float) -> void:
	if not shift.ray.accepts_gameplay_input():
		return
	_elapsed += delta
	var pos: Vector3 = shift.player.position
	_check_route(Vector2(pos.x, pos.z), delta)
	var distance := pos.distance_to(actor.position)
	match beat:
		Beat.OUTSIDE:
			_outside(delta, distance)
		Beat.AISLE:
			actor.opacity(smoothstep(0.0, 0.48, _elapsed))
			actor.pose(&"Idle", fmod(_elapsed, 4.0))
			_watch(delta)
			if distance < 2.65 or pos.z < -1.85 or (_seen and _look >= look_seconds + aisle_hold):
				_remaining = smoothstep(0.0, 0.48, _elapsed)
				_change(Beat.CROSSING)
		Beat.CROSSING:
			_crossing(distance, pos.z)
		Beat.DOOR:
			actor.opacity(smoothstep(0.0, 0.38, _elapsed))
			if distance < 3.5:
				_watch(delta, 0.91)
			if _look > look_seconds + 0.42 or distance < 1.65 or shift.step == Step.LIMIT:
				_begin_dip()
		Beat.DIP:
			_dip(distance)


func _check_route(floor_pos: Vector2, delta: float) -> void:
	if shift.step == Step.WINDOW:
		if window_zone.has_point(floor_pos) and _window_delay < 0:
			_window_delay = 0.0
		if _window_delay >= 0:
			_window_delay += delta
			if _window_delay > 2.2 or floor_pos.y < 2.4:
				shift.reach(Step.WINDOW)
				shift.audio.play_cue(&"bearing", $Aisle.global_position + Vector3.UP)
	elif shift.step == Step.RETURN and stockroom_zone.has_point(floor_pos):
		shift.reach(Step.RETURN)


func _outside(delta: float, distance: float) -> void:
	if actor.visible:
		_watch(delta, 0.98)
		if (_seen or shift.step != Step.WINDOW) and _out_of_frame():
			actor.disappear()
		elif distance < 3.0:
			# Walking all the way to the pumps must also stay passable.
			_remaining = minf(_remaining, smoothstep(1.35, 3.0, distance))
			actor.opacity(_remaining)
			if distance <= 1.35:
				actor.disappear()
	if shift.step == Step.LIMIT:
		_finish()
	elif shift.step == Step.RETURN and not actor.visible:
		_change(Beat.AISLE)
		actor.place($Aisle.global_transform, 4)
		actor.opacity(0.0)


func _crossing(distance: float, z: float) -> void:
	actor.depart(_elapsed)
	# The hood clears the top shelf. Fade the last part of the walk even
	# if the player takes a side route or doubles back.
	_remaining = minf(_remaining, smoothstep(0.75, 2.6, distance))
	actor.opacity(_remaining * (1.0 - smoothstep(2.45, 3.3, _elapsed)))
	if _remaining > 0.0 and _elapsed < 3.3 and (_elapsed <= 0.2 or not _out_of_frame()):
		return
	actor.disappear()
	if shift.step == Step.LIMIT or z < -3.65:
		_finish()
	else:
		_change(Beat.DOOR)
		actor.place($Doorway.global_transform, 4)
		actor.opacity(0.0)


func _begin_dip() -> void:
	_remaining = smoothstep(0.0, 0.38, _elapsed)
	_change(Beat.DIP)
	for lamp in lamps:
		_energies.append(lamp.light_energy)
	_original = diffuser.material_override
	_tube = diffuser.get_active_material(0).duplicate()
	_emission = _tube.emission_energy_multiplier
	diffuser.material_override = _tube


func _dip(distance: float) -> void:
	var t := _elapsed / dip_seconds
	var power := 1.0 - 0.99 * (smoothstep(0.0, 0.32, t) - smoothstep(0.52, 1.0, t))
	for i in lamps.size():
		lamps[i].light_energy = _energies[i] * power
	_tube.emission_energy_multiplier = _emission * power
	# Keep the flashlight independent and clear the camera on a sprint.
	_remaining = minf(_remaining, smoothstep(0.45, 1.25, distance))
	actor.opacity(_remaining * (1.0 - smoothstep(0.19, 0.41, t)))
	if t >= 1.0:
		diffuser.material_override = _original
		_finish()


func _finish() -> void:
	actor.disappear()
	_change(Beat.DONE)
	# Keep checking the destination for players who stop short of the door.
	if shift.step == Step.LIMIT:
		set_physics_process(false)


func _watch(delta: float, threshold := 0.86) -> void:
	if _seen:
		_look += delta
		return
	var point := actor.global_position + Vector3.UP * 1.55
	var direction := camera.global_position.direction_to(point)
	if -camera.global_basis.z.dot(direction) < threshold:
		_look = 0.0
		return
	var query := PhysicsRayQueryParameters3D.create(camera.global_position, point)
	query.exclude = [shift.player.get_rid()]
	var space := get_world_3d().direct_space_state
	var hit := space.intersect_ray(query)
	if hit.get("collider") == front:
		# Glazing shares its body with the opaque sill, wall and transom.
		var owner := front.shape_find_owner(hit.shape)
		if front.shape_owner_get_owner(owner).name in [&"LeftPaneCollision", &"RightPaneCollision"]:
			query.exclude = [shift.player.get_rid(), front.get_rid()]
			hit = space.intersect_ray(query)
	_look = _look + delta if hit.is_empty() else 0.0
	_seen = _look >= look_seconds


func _out_of_frame() -> bool:
	# A sphere enclosing the entire coat must clear a frustum plane.
	var center := actor.global_position + Vector3.UP
	for plane in camera.get_frustum():
		if plane.distance_to(center) > 1.2:
			return true
	return false
