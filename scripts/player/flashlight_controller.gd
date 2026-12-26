extends SpotLight3D

signal power_changed(on: bool)

@export var input_gate: RayCast3D
@export var starts_on: bool = false

@onready var switch_sound: AudioStreamPlayer = $SwitchSound


func _ready() -> void:
	set_power(starts_on)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"flashlight_toggle") \
		and is_instance_valid(input_gate) and input_gate.accepts_gameplay_input():
		set_power(not visible)


func set_power(on: bool) -> void:
	if visible == on:
		return
	visible = on
	if switch_sound != null and switch_sound.stream != null:
		switch_sound.play()
	power_changed.emit(on)
