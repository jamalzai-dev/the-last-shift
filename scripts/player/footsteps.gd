extends AudioStreamPlayer
## The parent resolves motion first. Query the floor only on an actual footfall.
signal stepped(surface: StringName, clip: AudioStream)

const TILE: Array[AudioStream] = [
	preload("res://assets/audio/tile1.wav"), preload("res://assets/audio/tile2.wav"),
	preload("res://assets/audio/tile3.wav"), preload("res://assets/audio/tile4.wav"),
]
const CONCRETE: Array[AudioStream] = [
	preload("res://assets/audio/concrete1.wav"), preload("res://assets/audio/concrete2.wav"),
	preload("res://assets/audio/concrete3.wav"), preload("res://assets/audio/concrete4.wav"),
]
const WET: Array[AudioStream] = [
	preload("res://assets/audio/wet1.wav"), preload("res://assets/audio/wet2.wav"),
	preload("res://assets/audio/wet3.wav"), preload("res://assets/audio/wet4.wav"),
]

@export_range(-40, 0, 0.5) var level_db := -9.0
@export_range(0, 6, 0.5) var sprint_lift_db := 2.0
@onready var body: CharacterBody3D = get_parent()
var _phase := 0.6
var _last: Dictionary[StringName, int] = {}


func _physics_process(delta: float) -> void:
	var speed: float = body.ground_speed
	if not body.is_on_floor() or speed < 0.1:
		_phase = 0.6
		return
	var blend := clampf((speed - body.walk_speed) / maxf(0.01, body.sprint_speed - body.walk_speed), 0.0, 1.0)
	var cadence := lerpf(body.walk_bob_frequency, body.sprint_bob_frequency, blend)
	_phase += delta * cadence * minf(speed / body.walk_speed, 1.0)
	if _phase < 1.0:
		return
	_phase -= 1.0
	var surface := _surface()
	var clips := TILE
	if surface == &"concrete":
		clips = CONCRETE
	elif surface == &"wet":
		clips = WET
	var last: int = _last.get(surface, -1)
	var index := randi_range(0, clips.size() - 1 if last < 0 else clips.size() - 2)
	if last >= 0 and index >= last:
		index += 1
	_last[surface] = index
	stream = clips[index]
	pitch_scale = randf_range(0.968, 1.032)
	volume_db = level_db + blend * sprint_lift_db + randf_range(-1.0, 1.0)
	play()
	stepped.emit(surface, stream)


func _surface() -> StringName:
	var feet := body.global_position
	var query := PhysicsRayQueryParameters3D.create(feet + Vector3.UP * 0.12,
			feet + Vector3.DOWN * 0.22, 1, [body.get_rid()])
	var hit := body.get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var floor_body: Node = hit.collider
		if floor_body.is_in_group(&"concrete"):
			return &"concrete"
		if floor_body.is_in_group(&"wet"):
			return &"wet"
	return &"tile"
