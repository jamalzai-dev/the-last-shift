extends Control
## Printed artwork sits underneath live labels. Render only on a page change.
@export var delivery := false
var checked := 0:
	set(value):
		checked = value
		queue_redraw()

const INK := Color("252b2c")
const STAMP := Color("923830")
const RULE := Color(0.18, 0.16, 0.12, 0.42)


func _draw() -> void:
	var w := size.x
	var h := size.y
	if not delivery:
		# Black fibreboard and a second sheet underneath.
		_box(Rect2(-17, -21, w + 34, h + 42), Color("393934"), 8, 16)
		_box(Rect2(-14, -18, w + 28, h + 36), Color("212424"), 6)
		draw_rect(Rect2(-4, 5, w + 6, h - 1), Color("aca28e"))
	draw_rect(Rect2(Vector2.ZERO, size), Color("e8e1cc"))
	_mark(Vector2(38, 41))
	draw_line(Vector2(38, 83), Vector2(w - 38, 83), INK, 2)
	if delivery:
		for x in range(0, int(w), 11):
			draw_circle(Vector2(x, 0), 3, Color("101414"))
			draw_circle(Vector2(x, h), 3, Color("101414"))
		draw_dashed_line(Vector2(36, 202), Vector2(w - 36, 202), RULE, 1, 5)
		draw_line(Vector2(39, 232), Vector2(39, 370), STAMP, 3)
		draw_dashed_line(Vector2(36, h - 60), Vector2(w - 36, h - 60), RULE, 1, 5)
	else:
		for i in 4:
			var y := 180 + i * 73
			draw_line(Vector2(38, y), Vector2(w - 38, y), RULE)
			draw_rect(Rect2(41, y + 23, 23, 23), INK, false, 1.7)
			if i < checked:
				_tick(Vector2(42, y + 23))
		draw_line(Vector2(38, 472), Vector2(w - 38, 472), INK, 1.5)
		_clip(w * 0.5)
	# Registration marks and a short stock code.
	var pen := w - 150
	for i in 32:
		var weight := 1 + ((i * 7) % 5) % 3
		draw_rect(Rect2(pen, h - 41, weight, 19), INK)
		pen += weight + (2 if i % 3 else 1)
	draw_set_transform(Vector2(w - 108, 54), -0.042)
	draw_rect(Rect2(-70, -18, 140, 36), STAMP, false, 2)
	draw_rect(Rect2(-67, -15, 134, 30), Color(STAMP, 0.45), false, 1)


func _box(rect: Rect2, shade: Color, radius: int, shadow := 0) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = shade
	style.set_corner_radius_all(radius)
	style.shadow_color = Color(0, 0, 0, 0.6)
	style.shadow_size = shadow
	style.shadow_offset = Vector2(1, 4)
	draw_style_box(style, rect)


func _mark(at: Vector2) -> void:
	# Sloped lanes form the N on Northline forms.
	draw_set_transform(at)
	draw_colored_polygon(PackedVector2Array([Vector2(0, 28), Vector2(7, 0), Vector2(16, 0),
		Vector2(26, 17), Vector2(30, 0), Vector2(39, 0), Vector2(32, 28), Vector2(23, 28),
		Vector2(13, 11), Vector2(9, 28)]), STAMP)
	draw_set_transform(Vector2.ZERO)


func _tick(at: Vector2) -> void:
	draw_polyline(PackedVector2Array([at + Vector2(1, 8), at + Vector2(9, 18),
		at + Vector2(29, -5)]), Color("284454"), 3.5, true)


func _clip(x: float) -> void:
	_box(Rect2(x - 89, -17, 178, 40), Color("555855"), 6, 5)
	_box(Rect2(x - 87, -15, 174, 32), Color("95968c"), 5)
	for i in 28:
		var v := 0.31 + 0.43 * pow(1.0 - absf(i - 6.0) / 24.0, 4)
		draw_line(Vector2(x - 85, -12 + i), Vector2(x + 85, -12 + i), Color(v, v, v * 0.94))
	_box(Rect2(x - 62, -23, 124, 29), Color("353936"), 4, 2)
	_box(Rect2(x - 60, -21, 120, 20), Color("6c6f68"), 3)
	_box(Rect2(x - 23, -16, 46, 9), Color("232623"), 4)
	for side in [-73, 73]:
		draw_circle(Vector2(x + side, 1), 5, Color("333733"))
		draw_circle(Vector2(x + side, 0), 3, Color("b9b8ae"))
	draw_line(Vector2(x - 85, 18), Vector2(x + 85, 18), Color("b8b9ad"), 2)
