extends Node3D
## Station-local playback. Horror stays silent until explicitly requested.
const CUES: Dictionary[StringName, AudioStream] = {
	&"ring": preload("res://assets/audio/ring.ogg"),
	&"knocks": preload("res://assets/audio/knocks.wav"),
	&"strides": preload("res://assets/audio/strides.ogg"),
	&"bearing": preload("res://assets/audio/bearing.ogg"),
}
const THUNDER: Array[AudioStream] = [
	preload("res://assets/audio/thunder1.ogg"),
	preload("res://assets/audio/thunder2.ogg"),
]

@export_range(-40, 0, 0.5) var exterior_db := -8.0
@export_range(-40, 0, 0.5) var interior_db := -15.0
@export_range(-40, 0, 0.5) var wind_db := -17.0
@export_range(-40, 0, 0.5) var thunder_db := -8.0
@export_range(0.1, 2.0, 0.05) var transition_seconds := 0.42
@export var thunder_interval := Vector2(47, 115)

@onready var _player: CharacterBody3D = $"../Player"
@onready var _rain: Node3D = $"../Rain"
@onready var _entrance: Node3D = $"../Storefront/Entrance"
@onready var _timer: Timer = $ThunderClock
@onready var _cue: AudioStreamPlayer3D = $Cue
@onready var _roof_gain: float = $Roof.volume_linear
var _fades: Dictionary[StringName, Tween] = {}
var _outside := 0.0
var _storm := 0.0


func _ready() -> void:
	# Movie Maker mixes to disk through the dummy driver. Skip only silent test runs.
	if AudioServer.get_driver_name() == "Dummy" and Engine.get_write_movie_path().is_empty():
		set_physics_process(false)
		return
	# Observe the same lights and switches used by station.set_power and manual E.
	_follow_light($"../Shop/Lighting/EastFront", $Shop)
	_follow_light($"../Shop/Lighting/EastFront", $Cooler)
	_follow_light($"../Shop/Lighting/EastBack", $Checkout)
	_follow_switch($"../Storage/Switch", $Storage)
	_follow_switch($"../Utility/Switch", $Cabinet)
	_timer.timeout.connect(_thunder)
	_schedule_thunder()
	_outside = _exposure()
	_storm = float(_rain.enabled)
	_mix_weather()
	for bed: Node in [$Exterior, $Interior, $Wind, $Roof]:
		bed.play()


func _follow_light(light: Light3D, speaker: AudioStreamPlayer3D) -> void:
	light.visibility_changed.connect(func() -> void: _power(light.visible, speaker))
	_power(light.visible, speaker)


func _follow_switch(control: ElectricalSwitch, speaker: AudioStreamPlayer3D) -> void:
	control.power_changed.connect(_power.bind(speaker))
	_power(control.powered, speaker)


func _power(on: bool, speaker: AudioStreamPlayer3D) -> void:
	if on and not speaker.playing:
		speaker.play(randf_range(0.0, speaker.stream.get_length()))
	elif not on:
		speaker.stop()


var east_wall := INF

func _exposure() -> float:
	if _player.position.x > east_wall - 0.25:
		return smoothstep(east_wall - 0.25, east_wall + 0.55, _player.position.x)
	var z := _player.position.z - _entrance.position.z
	# Closed glazing stays muffled. An open entrance admits rain near the gap.
	var opening := smoothstep(-1.5, 1.25, z)
	var doorway := 1.0 - smoothstep(0.45, 1.7, absf(_player.position.x - _entrance.position.x))
	return lerpf(smoothstep(-0.2, 0.8, z), opening, doorway * absf(sin(_entrance.hinge.rotation.y)))


func _physics_process(delta: float) -> void:
	var exposure := _exposure()
	var weather := float(_rain.enabled)
	if is_equal_approx(_outside, exposure) and _storm == weather:
		return
	_outside = move_toward(_outside, exposure, delta / transition_seconds)
	_storm = move_toward(_storm, weather, delta / transition_seconds)
	_mix_weather()


func _mix_weather() -> void:
	# Crossfade independent recordings in linear power. Particle count is visual only.
	$Exterior.volume_linear = db_to_linear(exterior_db) * _storm * sqrt(_outside)
	$Interior.volume_linear = db_to_linear(interior_db) * _storm * sqrt(1.0 - _outside)
	$Roof.volume_linear = _roof_gain * _storm * _outside
	$Wind.volume_linear = db_to_linear(wind_db) * lerpf(0.12, 1.0, _outside)
	$Thunder.volume_linear = db_to_linear(thunder_db) * _storm * lerpf(0.4, 1.0, _outside)
	if _storm == 0.0:
		$Thunder.stop()


func _schedule_thunder() -> void:
	_timer.start(randf_range(thunder_interval.x, thunder_interval.y))


func _thunder() -> void:
	_schedule_thunder()
	if not _rain.enabled or $Thunder.playing:
		return
	$Thunder.stream = THUNDER[1] if $Thunder.stream == THUNDER[0] else THUNDER[0]
	$Thunder.pitch_scale = randf_range(0.92, 1.0)
	$Thunder.play()


func play_cue(id: StringName, world_position: Vector3) -> bool:
	if not CUES.has(id) or _cue.playing:
		return false
	_cue.global_position = world_position
	_cue.stream = CUES[id]
	_cue.play()
	return true


func stop_cue() -> void:
	_cue.stop()


func set_muted(bus: StringName, muted: bool) -> void:
	var index := AudioServer.get_bus_index(bus)
	if index >= 0:
		AudioServer.set_bus_mute(index, muted)


func set_level(bus: StringName, db: float, seconds := 0.0) -> void:
	var index := AudioServer.get_bus_index(bus)
	if index < 0:
		return
	if _fades.has(bus) and _fades[bus].is_valid():
		_fades[bus].kill()
	var level := clampf(db, -80.0, 0.0)
	if seconds <= 0.0:
		AudioServer.set_bus_volume_db(index, level)
		return
	_fades[bus] = create_tween()
	_fades[bus].tween_method(func(value: float) -> void: AudioServer.set_bus_volume_db(index, value),
			AudioServer.get_bus_volume_db(index), level, seconds)
