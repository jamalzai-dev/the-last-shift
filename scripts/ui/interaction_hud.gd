extends CanvasLayer

const FADE_SECONDS: float = 0.15
const FOCUSED_OPACITY: float = 0.95

@export var crosshair_visible: bool = true:
	set(value):
		crosshair_visible = value
		if is_node_ready():
			dot.visible = value
@export_range(0.0, 1.0, 0.05) var crosshair_opacity: float = 0.55:
	set(value):
		crosshair_opacity = value
		if is_node_ready():
			_update_dot()

var has_target: bool = false
var fade: float = 0.0

@onready var dot: Panel = $Layout/Dot
@onready var prompt: PanelContainer = $Layout/Prompt
@onready var object_name: Label = $Layout/Prompt/Row/Copy/ObjectName
@onready var action: Label = $Layout/Prompt/Row/Copy/Action


func _ready() -> void:
	dot.visible = crosshair_visible
	_update_dot()
	prompt.hide()
	set_process(false)


func set_prompt(display_name: String, action_text: String, show_key := true) -> void:
	has_target = not action_text.is_empty()
	if has_target:
		$Layout/Prompt/Row/Key.visible = show_key
		object_name.text = tr(display_name).to_upper()
		action.text = tr(action_text)
		prompt.reset_size()
		prompt.show()
	set_process(true)


func _process(delta: float) -> void:
	# Reverse the same fade on short edge misses, without restarting an animation.
	var goal: float = 1.0 if has_target else 0.0
	fade = move_toward(fade, goal, delta / FADE_SECONDS)
	prompt.modulate.a = smoothstep(0.0, 1.0, fade)
	_update_dot()
	if fade == goal:
		set_process(false)
		if not has_target:
			prompt.hide()
			object_name.text = ""
			action.text = ""


func _update_dot() -> void:
	dot.modulate.a = lerpf(crosshair_opacity, maxf(crosshair_opacity, FOCUSED_OPACITY), fade)
