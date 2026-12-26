extends RayCast3D

signal prompt_changed(display_name: String, action_text: String)

@export var player: CharacterBody3D
@export_range(0.1, 5.0, 0.1, "suffix:m") var interaction_distance: float = 2.0:
	set(value):
		interaction_distance = value
		target_position = Vector3.FORWARD * value
@export var gameplay_input_enabled: bool = true:
	set(value):
		gameplay_input_enabled = value
		if not value:
			_clear_target()

var target: Interactable
var pending_target: Interactable
var shown_name: String = ""
var shown_action: String = ""

@onready var camera: Camera3D = get_parent() as Camera3D


func _ready() -> void:
	# Cast explicitly after the player moves, once per active physics tick.
	enabled = false
	target_position = Vector3.FORWARD * interaction_distance
	add_exception(player)
	get_window().focus_exited.connect(_clear_target)


func accepts_gameplay_input() -> bool:
	return gameplay_input_enabled and camera.current and get_window().has_focus() \
		and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and player.can_process()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"interact") and accepts_gameplay_input() and is_instance_valid(target):
		# Remember which object was displayed. A new hit must match it before activation.
		pending_target = target
	elif event.is_action_pressed(&"ui_cancel"):
		_clear_target()


func _physics_process(_delta: float) -> void:
	if not accepts_gameplay_input():
		_clear_target()
		return

	force_raycast_update()
	target = _resolve_hit(get_collider() as Node)
	var activate: bool = is_instance_valid(target) and target == pending_target
	pending_target = null
	if activate:
		target.interact(player)
		if not is_instance_valid(target) or not target.can_interact(player):
			target = null
	_update_prompt()


func _resolve_hit(hit: Node) -> Interactable:
	# Look only along the first collider's branch, never through a blocking surface.
	while hit != null:
		if hit.is_queued_for_deletion() or not hit.is_inside_tree():
			return null
		var component := hit.get_node_or_null(^"Interactable") as Interactable
		if component != null:
			return component if component.can_interact(player) else null
		hit = hit.get_parent()
	return null


func _clear_target() -> void:
	target = null
	pending_target = null
	_update_prompt()


func _update_prompt() -> void:
	var next_name: String = target.display_name if target != null else ""
	var next_action: String = target.action_text if target != null else ""
	if next_name != shown_name or next_action != shown_action:
		shown_name = next_name
		shown_action = next_action
		prompt_changed.emit(shown_name, shown_action)
