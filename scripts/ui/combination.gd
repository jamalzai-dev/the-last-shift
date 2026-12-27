extends Control
## Draw in logical pixels around the viewport centre. Input uses the same rectangles.
signal submitted(value: String)
signal cancelled

const IVORY := Color("ede6d3")
const METAL := Color("b6bdb6")
const ORANGE := Color("ffad6e")
const BLACK := Color("0c1011")
const BACK := Rect2(-278, 145, 148, 50)
const HELP := Rect2(-116, 145, 142, 50)
const UNLOCK := Rect2(55, 142, 218, 54)
const HINTS := [
	"Check the note inside the staff locker.",
	"Look between the pumps for a yellow service tag.",
	"Use both digits on the tag, then the number on the locker.",
]

var digits: Array[int] = [0, 0, 0]
var selected := 0
var feedback := ""
var _hint := 0
var _hover := -1
var _entrance: Tween
var _turns: Array[Tween] = [null, null, null]
var _offsets: Array[float] = [0.0, 0.0, 0.0]


func open() -> void:
	selected = 0
	_hover = -1
	mouse_default_cursor_shape = CURSOR_ARROW
	feedback = ""
	show()
	modulate.a = 0.0
	if _entrance:
		_entrance.kill()
	_entrance = create_tween()
	_entrance.tween_property(self, "modulate:a", 1.0, 0.14)
	queue_redraw()


func reject() -> void:
	feedback = tr("Wrong code. Try again.")
	$Wrong.play()
	queue_redraw()


func _wheel(i: int) -> Rect2:
	return Rect2((i - 1) * 124 - 53, -129, 106, 212)


func handle(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE: cancelled.emit()
			KEY_LEFT: selected = posmod(selected - 1, 3)
			KEY_RIGHT, KEY_TAB: selected = (selected + 1) % 3
			KEY_UP: _turn(1)
			KEY_DOWN: _turn(-1)
			KEY_H: _help()
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: _confirm()
			_:
				var number: int = event.keycode - KEY_0
				if event.keycode >= KEY_KP_0 and event.keycode <= KEY_KP_9:
					number = event.keycode - KEY_KP_0
				if number in range(10):
					_turn(number - digits[selected])
					selected = (selected + 1) % 3
		queue_redraw()
	elif event is InputEventMouse:
		var point: Vector2 = event.position - size * 0.5
		var click: bool = event is InputEventMouseButton and event.pressed
		var left: bool = click and event.button_index == MOUSE_BUTTON_LEFT
		_hover = -1
		for i in 3:
			if _wheel(i).has_point(point):
				_hover = i
				if click:
					selected = i
					if left:
						_turn(1 if point.y < -23 else -1)
					elif event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
						_turn(1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
		if BACK.has_point(point):
			_hover = 3
			if left:
				cancelled.emit()
		elif HELP.has_point(point):
			_hover = 4
			if left:
				_help()
		elif UNLOCK.has_point(point):
			_hover = 5
			if left:
				_confirm()
		mouse_default_cursor_shape = CURSOR_POINTING_HAND if _hover >= 0 else CURSOR_ARROW
		queue_redraw()


func _help() -> void:
	feedback = tr(HINTS[_hint])
	_hint = mini(_hint + 1, HINTS.size() - 1)


func _confirm() -> void:
	submitted.emit("%d%d%d" % digits)


func _turn(amount: int) -> void:
	feedback = ""
	digits[selected] = posmod(digits[selected] + amount, 10)
	$Tick.play()
	if _turns[selected]:
		_turns[selected].kill()
	var motion := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	motion.tween_method(_roll.bind(selected), signf(amount) * -17.0, 0.0, 0.115)
	_turns[selected] = motion


func _roll(y: float, index: int) -> void:
	_offsets[index] = y
	queue_redraw()


func _text(words: String, x: float, baseline: float, height: int, color: Color, role := "Action") -> void:
	var font := get_theme_font("font", role)
	var width := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, height).x
	draw_string(font, Vector2(roundf(x - width * 0.5), baseline), words, HORIZONTAL_ALIGNMENT_LEFT, -1, height, color)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.018, 0.02, 0.72))
	draw_set_transform((size * 0.5).round())
	_text(tr("MAINTENANCE TOOLBOX"), 0, -229, 46, IVORY, "Heading")
	var face := Rect2(-300, -203, 600, 422)
	draw_rect(face.grow(6), BLACK)
	draw_rect(face.grow(2), Color("737a75"))
	for i in 422:
		var shade := Color("414a4a").lerp(Color("171b1c"), float(i) / 422)
		draw_rect(Rect2(-300, i - 203, 600, 1), shade.lightened(0.003 * ((i * 73) % 7)))
	for x in [-277, 277]:
		for y in [-180, 116]:
			var center := Vector2(x, y)
			draw_circle(center, 8, BLACK)
			draw_circle(center, 6, Color("818782"))
			draw_line(center - Vector2(4, 2), center + Vector2(4, 2), BLACK, 2, true)
	draw_line(Vector2(-300, 130), Vector2(300, 130), BLACK, 2)
	_text(tr("N O R T H L I N E     /     S E R V I C E"), 0, -162, 15, METAL)
	draw_rect(Rect2(-205, -135, 410, 224), BLACK)
	for i in 3:
		_draw_wheel(i)
	for side in [-1, 1]:
		var tip := Vector2(side * 211, -23)
		draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(side * 19, -10), tip + Vector2(side * 19, 10)]), IVORY)
	_text(feedback if feedback else tr("Use the arrow keys or click the wheels."), 0, 117, 19, ORANGE if feedback else IVORY)
	_text(tr("Esc   Back"), BACK.get_center().x, 177, 21, ORANGE if _hover == 3 else IVORY)
	_text(tr("H   Hint"), HELP.get_center().x, 177, 21, ORANGE if _hover == 4 else IVORY)
	draw_rect(UNLOCK, ORANGE if _hover == 5 else IVORY)
	_text(tr("Enter    Unlock"), UNLOCK.get_center().x, 176, 22, BLACK)


func _draw_wheel(i: int) -> void:
	var bounds := _wheel(i)
	var x := bounds.get_center().x
	var active := selected == i
	if active:
		draw_rect(bounds.grow(2), ORANGE, false, 3)
	for j in 210:
		var d := absf(j - 105.0) / 105.0
		var value := 0.94 - d * d * 0.85 + 0.018 * sin(j * 2.7)
		var tint := IVORY if active else METAL
		draw_rect(Rect2(x - 52, j - 128, 104, 1), Color(tint.r * value, tint.g * value, tint.b * value))
	for side in [-1, 1]:
		for k in range(0, 9, 3):
			draw_line(Vector2(x + side * (42 + k), -125), Vector2(x + side * (42 + k), 79), Color(0, 0, 0, 0.36))
		var y: int = -23 + side * 53
		draw_line(Vector2(x - 41, y), Vector2(x + 41, y), Color(0, 0, 0, 0.65), 2)
		var peak := Vector2(x, -23 + side * 87)
		draw_polyline(PackedVector2Array([peak + Vector2(-12, -side * 10), peak, peak + Vector2(12, -side * 10)]),
				ORANGE if active or _hover == i else IVORY, 4, true)
	_text(str(digits[i]), x, 9 + _offsets[i], 92, BLACK, "Heading")
