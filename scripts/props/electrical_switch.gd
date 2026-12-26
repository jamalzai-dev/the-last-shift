class_name ElectricalSwitch
extends StaticBody3D

signal power_changed(on: bool)

@export var starts_on: bool = true
@export var lights: Array[Light3D]
@export var diffusers: Array[MeshInstance3D]
@export var lit_material: Material
@export var unlit_material: Material

var powered: bool = true
var _diffuser_materials: Dictionary[MeshInstance3D, Material] = {}

@onready var component: Interactable = $Interactable
@onready var rocker: MeshInstance3D = $Rocker
@onready var indicator: MeshInstance3D = $Indicator
@onready var sound: AudioStreamPlayer3D = $SwitchSound


func _ready() -> void:
	set_power(starts_on)


func set_power(on: bool) -> void:
	var changed: bool = powered != on
	powered = on
	rocker.rotation.x = -0.23 if on else 0.23
	indicator.material_override = lit_material if on else unlit_material
	component.action_text = "Turn light off" if on else "Turn light on"
	for light in lights:
		if is_instance_valid(light):
			light.visible = on
	for diffuser in diffusers:
		if is_instance_valid(diffuser):
			if not _diffuser_materials.has(diffuser):
				_diffuser_materials[diffuser] = diffuser.material_override
			diffuser.material_override = _diffuser_materials[diffuser] if on else unlit_material
	if changed:
		power_changed.emit(on)


func _toggle(_player: CharacterBody3D) -> void:
	set_power(not powered)
	if sound.stream != null:
		sound.play()
