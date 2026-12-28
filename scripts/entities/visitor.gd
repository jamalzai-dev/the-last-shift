extends Node3D
## A non-solid apparition. No body, interaction target or navigation agent.
## Sample local clips on the director's clock so reading freezes the whole pose.

@onready var animation: AnimationPlayer = $Model/AnimationPlayer
@onready var coat: MeshInstance3D = $Model/Visitor/Skeleton3D/Raincoat
var _fade_materials: Array[StandardMaterial3D] = []
var _origin: Transform3D
var _opaque := true


func _ready() -> void:
	animation.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	coat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	coat.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	# Mobile lacks per-instance geometry transparency. Keep opaque surfaces for
	# normal rendering and use private copies only during a transition.
	for i in coat.mesh.get_surface_count():
		var mat: StandardMaterial3D = coat.get_active_material(i).duplicate()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
		_fade_materials.append(mat)
	disappear()


func place(at: Transform3D, light_layer: int) -> void:
	_origin = at
	global_transform = at
	coat.layers = light_layer
	pose(&"Idle", 0.0)
	opacity(1.0)
	show()


func pose(clip: StringName, seconds: float) -> void:
	if animation.current_animation != clip:
		animation.play(clip)
	animation.seek(seconds, true)


func depart(seconds: float) -> void:
	var turn := animation.get_animation(&"Turn").length
	if seconds < turn:
		pose(&"Turn", seconds)
		return
	# The last turn key faces local +X. Carry its yaw into the in-place gait.
	var elapsed := seconds - turn
	global_transform = _origin.rotated_local(Vector3.UP, PI / 2.0).translated_local(
		Vector3.BACK * elapsed * 0.52)
	pose(&"Walk", fmod(elapsed, animation.get_animation(&"Walk").length))


func opacity(value: float) -> void:
	$Contact.modulate.a = value
	var opaque := value >= 1.0
	for i in _fade_materials.size():
		if opaque != _opaque:
			coat.set_surface_override_material(i, null if opaque else _fade_materials[i])
		if not opaque:
			_fade_materials[i].albedo_color.a = clampf(value, 0.0, 1.0)
	_opaque = opaque


func disappear() -> void:
	hide()
	animation.stop()
	opacity(1.0)
