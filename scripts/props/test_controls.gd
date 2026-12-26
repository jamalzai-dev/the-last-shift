extends Node3D

@export var light: SpotLight3D
@export var diffuser: MeshInstance3D
@export var lit_material: Material
@export var standby_material: Material
@export var unlit_material: Material

var button_on: bool = false


func _ready() -> void:
	$Button/Indicator.material_override = standby_material
	$Switch/Interactable.enabled = is_instance_valid(light)
	if is_instance_valid(light):
		_show_light_state()


func _toggle_light(_player: CharacterBody3D) -> void:
	light.visible = not light.visible
	_show_light_state()


func _show_light_state() -> void:
	$Switch/Rocker.rotation.x = -0.23 if light.visible else 0.23
	$Switch/Indicator.material_override = lit_material if light.visible else unlit_material
	if is_instance_valid(diffuser):
		diffuser.material_override = null if light.visible else unlit_material


func _press_button(_player: CharacterBody3D) -> void:
	button_on = not button_on
	$Button/Indicator.material_override = lit_material if button_on else standby_material
	$Button/Cap.position.z = 0.08 if button_on else 0.092
