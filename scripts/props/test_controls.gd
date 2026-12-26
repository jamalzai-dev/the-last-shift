extends Node3D

@export var light: SpotLight3D
@export var diffuser: MeshInstance3D
@export var lit_material: Material
@export var standby_material: Material

var button_on: bool = false


func _ready() -> void:
	$Button/Indicator.material_override = standby_material
	var wall_switch: ElectricalSwitch = $Switch
	wall_switch.lights = [light]
	wall_switch.diffusers = [diffuser]
	wall_switch.set_power(wall_switch.starts_on)


func _press_button(_player: CharacterBody3D) -> void:
	button_on = not button_on
	$Button/Indicator.material_override = lit_material if button_on else standby_material
	$Button/Cap.position.z = 0.08 if button_on else 0.092
