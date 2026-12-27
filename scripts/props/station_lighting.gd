extends Node3D
## Local circuit entry point for future station events. Rear switches retain their own state.
const CIRCUITS: Array[StringName] = [&"main_shop", &"checkout", &"storage", &"utility", &"canopy", &"signage"]

@export_range(0.0, 1.0, 0.05) var reflection_strength := 0.72:
	set(value):
		reflection_strength = clampf(value, 0.0, 1.0)
		if is_node_ready():
			_update_reflection()
@export var fixture_shadows := true:
	set(value):
		fixture_shadows = value
		if is_node_ready():
			_apply_quality()
@export var glow := true:
	set(value):
		glow = value
		if is_node_ready():
			_apply_quality()
@export var distance_fog := true:
	set(value):
		distance_fog = value
		if is_node_ready():
			_apply_quality()

var _lit: Dictionary[MeshInstance3D, Material] = {}
var _off: Dictionary[MeshInstance3D, Material] = {}
var _supply_snapshot: Dictionary[StringName, bool] = {}
var _states: Dictionary[StringName, bool] = {}
var wet := ShaderMaterial.new()
@onready var rain: Node3D = $Rain
@onready var ground: MeshInstance3D = $Forecourt/Paving/Asphalt


func _ready() -> void:
	# Imported props default to layer one. Keep adjacent rooms out of their light lists.
	for section: Node in [$Shop, $Retail, $Workstation, $Storage, $Utility, $Dispensers, $Storefront]:
		var layer := 4
		if section == $Storage:
			layer = 8
		elif section == $Utility:
			layer = 2
		elif section == $Dispensers:
			layer = 16
		for mesh: GeometryInstance3D in section.find_children("*", "GeometryInstance3D", true, false):
			if mesh.layers == 1:
				mesh.layers = layer
			if mesh is Label3D and not mesh.is_in_group(&"signage") and mesh != $Storefront/Exit:
				mesh.shaded = true
	$Retail/Cooler.find_child("fridge_led_strips", true, false).add_to_group(&"main_shop")
	for circuit in CIRCUITS:
		for mesh in get_tree().get_nodes_in_group(circuit):
			if mesh is MeshInstance3D and is_ancestor_of(mesh):
				_prepare_fixture(mesh, circuit)
	wet.shader = preload("res://assets/materials/station/wet.gdshader")
	var dry: StandardMaterial3D = ground.mesh.material
	wet.set_shader_parameter("asphalt", dry.albedo_texture)
	wet.set_shader_parameter("grain", dry.normal_texture)
	wet.set_shader_parameter("rough", dry.roughness_texture)
	wet.set_shader_parameter("depressions", preload("res://assets/textures/ponding.png"))
	ground.material_override = wet
	_apply_quality()
	_update_reflection()


func _prepare_fixture(mesh: MeshInstance3D, circuit: StringName) -> void:
	var lit: StandardMaterial3D = mesh.get_active_material(0)
	if circuit == &"signage" and not lit.emission_enabled:
		lit = lit.duplicate()
		lit.emission_enabled = true
		lit.emission = lit.albedo_color
		lit.emission_energy_multiplier = 1.25 if lit.albedo_color.r > 0.7 else 0.42
		mesh.material_override = lit
	_lit[mesh] = mesh.material_override
	var dark: StandardMaterial3D = lit.duplicate()
	dark.emission_enabled = false
	_off[mesh] = dark


func cut_supply() -> void:
	if not _supply_snapshot.is_empty():
		return
	for circuit in CIRCUITS:
		_supply_snapshot[circuit] = _states.get(circuit, true)
	# Rear switches may have changed independently by hand.
	_supply_snapshot[&"storage"] = $Storage/Switch.powered
	_supply_snapshot[&"utility"] = $Utility/Switch.powered
	for control: ElectricalSwitch in [$Storage/Switch, $Utility/Switch]:
		control.component.unavailable_text = tr("No power")
		control.component.enabled = false
	for circuit in CIRCUITS:
		set_power(circuit, false)


func restore_supply() -> void:
	var previous := _supply_snapshot
	_supply_snapshot = {}
	for circuit in previous:
		set_power(circuit, previous[circuit])
	for control: ElectricalSwitch in [$Storage/Switch, $Utility/Switch]:
		control.component.unavailable_text = ""
		control.component.enabled = true


func set_power(circuit: StringName, on: bool) -> void:
	if on and not _supply_snapshot.is_empty():
		return
	if circuit not in CIRCUITS:
		push_error("Unknown station circuit " + circuit)
		return
	_states[circuit] = on
	for item in get_tree().get_nodes_in_group(circuit):
		if not is_ancestor_of(item):
			continue
		if item is ElectricalSwitch:
			item.set_power(on)
		elif item is Light3D:
			item.visible = on
		elif item is MeshInstance3D:
			var mesh := item as MeshInstance3D
			mesh.material_override = _lit[mesh] if on else _off[mesh]
		elif item is Label3D:
			item.shaded = not on
	if circuit == &"canopy" or circuit == &"signage":
		wet.set_shader_parameter(circuit, float(on))
		rain.material.set_shader_parameter("canopy" if circuit == &"canopy" else "porch", float(on))
		_update_reflection()


func _update_reflection() -> void:
	wet.set_shader_parameter("strength", reflection_strength)


func _apply_quality() -> void:
	var environment: Environment = $WorldEnvironment.environment
	environment.glow_enabled = glow
	environment.fog_enabled = distance_fog
	$Shop/Lighting/EastFront.shadow_enabled = fixture_shadows
	$Storage/WorkLight.shadow_enabled = fixture_shadows
