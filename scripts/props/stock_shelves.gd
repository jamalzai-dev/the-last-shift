extends StaticBody3D
## One static batch per package mesh. Bay layout is deterministic across loads.

@export_range(0, 7) var layout: int = 0

# The checkout-facing top row is the last run in its product batch.
var top_row: MultiMesh
var top_start: int

const FOOD := preload("res://assets/models/long_life_food.glb")
const PRODUCTS := ["milk", "tomatoes", "beans", "sardines"]
const PRICES := ["1.89", "2.49", "1.29", "1.99"]
const SHELVES := [0.14, 0.52, 0.9, 1.28]
const STOCK := [
	[1, 2, 1, 2], [2, 1, 3, 2], [1, 2, 2, 0],
	[1, 3, 2, 1], [2, 1, 0, 2], [0, 2, 1, 3],
	[0, 0, 2, 0], [1, 0, 0, 0],
]


func _ready() -> void:
	var food := FOOD.instantiate()
	var rng := RandomNumberGenerator.new()
	rng.seed = 714 + layout
	for product in PRODUCTS.size():
		var model: MeshInstance3D = food.get_node("long_life_food_" + PRODUCTS[product])
		var bounds := model.get_aabb()
		var origin := Vector3(bounds.get_center().x, bounds.position.y, bounds.get_center().z)
		var placements: Array[Transform3D] = []
		for side: int in [-1, 1]:
			for row in SHELVES.size():
				var assortment: int = layout if side == 1 else (layout + 1) % STOCK.size()
				if STOCK[assortment][row] != product:
					continue
				if side == 1 and row == SHELVES.size() - 1:
					top_start = placements.size()
				var spacing := bounds.size.x + 0.012
				var columns := floori(1.145 / spacing)
				var yaw := 0.0 if side > 0 else PI
				var edge := 0.47 if row == 0 else 0.41
				for column in columns:
					if rng.randf() < 0.12:
						continue
					var x := (column - (columns - 1) * 0.5) * spacing
					var depth := rng.randi_range(1, 2)
					for rank in depth:
						var z := edge - 0.022 - bounds.size.z * 0.5 - rank * (bounds.size.z + 0.012)
						var stack := 4 if product == 3 else 1
						var basis := Basis(Vector3.UP, yaw + rng.randf_range(-0.055, 0.055))
						for level in stack:
							var y: float = SHELVES[row] + level * bounds.size.y
							placements.append(Transform3D(basis, Vector3(x, y, z * side) - basis * origin))
				_add_price(row, side, yaw, product)
		if not placements.is_empty():
			var batch := MultiMesh.new()
			batch.transform_format = MultiMesh.TRANSFORM_3D
			batch.mesh = model.mesh
			batch.instance_count = placements.size()
			for i in placements.size():
				batch.set_instance_transform(i, placements[i])
			var goods := MultiMeshInstance3D.new()
			goods.name = PRODUCTS[product]
			goods.layers = 4
			goods.multimesh = batch
			if STOCK[layout].back() == product:
				top_row = batch
			goods.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(goods)
	food.free()
	$Model/Gondola.layers = 4


func _add_price(row: int, side: int, yaw: float, product: int) -> void:
	var price := Label3D.new()
	price.text = "$" + PRICES[product]
	price.font_size = 48
	price.outline_size = 0
	price.pixel_size = 0.00049
	price.double_sided = false
	price.modulate = Color(1.0, 0.93, 0.68)
	price.position = Vector3(0.3 * side, 0.14 if row == 0 else SHELVES[row] - 0.038,
			side * (0.493 if row == 0 else 0.417))
	price.rotation.y = yaw
	price.visibility_range_end = 3.5
	add_child(price)
