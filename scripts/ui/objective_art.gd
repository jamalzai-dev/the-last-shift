extends Control
## Rebuild this small static drawing only when the notice changes.
var gradient := GradientTexture2D.new()
var done := false
var columns := 1


func _ready() -> void:
	var ink := get_theme_color(&"ink", &"Northline")
	gradient.gradient = Gradient.new()
	gradient.gradient.offsets = PackedFloat32Array([0, 0.8, 1])
	gradient.gradient.colors = PackedColorArray([Color(ink, 0.96), Color(ink, 0.87), Color(ink, 0)])


func _draw() -> void:
	var red := get_theme_color(&"red", &"Northline")
	var ivory := get_theme_color(&"ivory", &"Northline")
	var foot := size.y - 38.0
	draw_texture_rect(gradient, Rect2(Vector2.ZERO, size), false)
	draw_rect(Rect2(0, 0, 4, 26), red)
	draw_line(Vector2(2, 29), Vector2(2, foot - 3), Color(ivory, 0.44), 1)
	draw_line(Vector2(20, foot - 4), Vector2(408, foot - 4), Color(ivory, 0.26))
	for i in 3:
		var at := Vector2(25 + i * 7, 13)
		draw_line(at, at + Vector2(-6, 14), red if i < columns else Color(ivory, 0.35), 4, true)
	if done:
		draw_polyline(PackedVector2Array([Vector2(22, foot + 13), Vector2(27, foot + 18),
			Vector2(37, foot + 7)]), Color("b6d1be"), 2.5, true)
