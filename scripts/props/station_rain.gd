extends Node3D
## Static columns, animated entirely in the vertex shader. Rect2 uses world X/Z.
const ZONES: Array[Rect2] = [
	Rect2(-12, 5.34, 24, 5.05),
	Rect2(-12, 16.61, 24, 8),
	Rect2(-12, 10.39, 5.18, 6.22),
	Rect2(6.82, 10.39, 5.18, 6.22),
]
const DENSITY := 22.0
const MARGIN := 0.56 # Maximum horizontal drift, jitter and half a streak width.

@export var enabled := true:
	set(value):
		enabled = value
		visible = value and amount > 0.0
@export_range(0.0, 1.0, 0.05) var amount := 0.8:
	set(value):
		amount = clampf(value, 0.0, 1.0)
		visible = enabled and amount > 0.0
		for zone: MultiMeshInstance3D in get_children():
			zone.multimesh.visible_instance_count = roundi(zone.multimesh.instance_count * amount)

var areas: Array[Rect2] = ZONES
var density := DENSITY
var material := ShaderMaterial.new()


func _ready() -> void:
	material.shader = preload("res://assets/materials/station/rain.gdshader")
	var streak := QuadMesh.new()
	streak.material = material
	var rng := RandomNumberGenerator.new()
	rng.seed = 809
	for area in areas:
		var drops := MultiMesh.new()
		drops.transform_format = MultiMesh.TRANSFORM_3D
		drops.use_custom_data = true
		drops.mesh = streak
		drops.instance_count = roundi(area.get_area() * density)
		for i in drops.instance_count:
			var x := rng.randf_range(area.position.x + MARGIN, area.end.x - MARGIN)
			var z := rng.randf_range(area.position.y + 0.03, area.end.y - 0.03)
			drops.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(x, 0, z)))
			drops.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
		drops.visible_instance_count = roundi(drops.instance_count * amount)
		var zone := MultiMeshInstance3D.new()
		zone.multimesh = drops
		zone.custom_aabb = AABB(Vector3(area.position.x, -0.2, area.position.y),
				Vector3(area.size.x, 8.4, area.size.y))
		zone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		zone.layers = 64
		add_child(zone)
	visible = enabled and amount > 0.0
