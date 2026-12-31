extends Control

signal document_requested(doc: Text.Document)
signal close_requested

const Text := preload("res://scripts/narrative/shift_text.gd")
enum Section { OBJECTIVES, ITEMS, DOCUMENTS, CLUES }
const TABS := ["Objectives", "Items", "Documents", "Clues"]
const IVORY := Color("e8e1cc")
const STEEL := Color("b4bfbb")
const INK := Color("151c1c")

@onready var tabs: VBoxContainer = $Page/Desk/Tabs
@onready var content: VBoxContainer = $Page/Desk/Content
@onready var close: Button = $Page/Desk/Close
var _shift: Node
var _section := Section.OBJECTIVES
var _last_document: Button
var _fade: Tween
var _entrance: Tween


func _ready() -> void:
	for index in TABS.size():
		var button := _button(tabs, tr(TABS[index]), 60)
		button.toggle_mode = true
		button.pressed.connect(_select.bind(index))
		button.add_theme_font_override("font", get_theme_font("font", "Heading"))
		button.add_theme_font_size_override("font_size", 29)
	_style(close)
	close.pressed.connect(close_requested.emit)
	if DisplayServer.get_name() != "headless":
		_prepare_type()


func _prepare_type() -> void:
	# Allocate the first page's glyph atlases during scene loading. This canvas
	# item has no parent and can't display the page or claim keyboard focus.
	var canvas := RenderingServer.canvas_item_create()
	var titles := ""
	for task: Array in Text.TASKS.values():
		titles += tr(task[0])
	var tab_text := ""
	for title: String in TABS:
		tab_text += tr(title)
	var chapters := ""
	for chapter: String in Text.TITLES:
		chapters += tr(chapter)
	_prime(canvas, "Heading", 70, tr($Page/Desk/Title.text))
	_prime(canvas, "Heading", 29, tab_text)
	_prime(canvas, "Heading", 46, titles.to_upper())
	_prime(canvas, "Chapter", 24, chapters)
	_prime(canvas, "Action", 21, tr(close.text))
	_prime(canvas, "ObjectCaption", 14, tr("CURRENT OBJECTIVE") + tr("COMPLETED") + tr($Page/Desk/Brand.text))
	_prime(canvas, "Label", 18, titles)
	_prime(canvas, "Label", get_theme_font_size("font_size", "Label"), titles)
	_prime(canvas, "Direction", 21, tr(Text.TASKS[Text.Step.READ][1]))
	RenderingServer.free_rid(canvas)


func _prime(canvas: RID, role: String, pixels: int, words: String) -> void:
	var font := get_theme_font("font", role)
	font.draw_string(canvas, Vector2.ZERO, words, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels)
	var outline := get_theme_constant("outline_size", role)
	if outline > 0:
		font.draw_string_outline(canvas, Vector2.ZERO, words, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, outline)


func open(shift: Node) -> void:
	_shift = shift
	$Page/Desk/Chapter.text = tr(Text.TITLES[shift.chapter])
	show()
	$Page.show()
	_select(Section.OBJECTIVES)
	modulate.a = 0
	if _entrance:
		_entrance.kill()
	_entrance = create_tween()
	_entrance.tween_property(self, "modulate:a", 1.0, 0.13)


func hide_page() -> void:
	$Page.hide()


func return_to_documents() -> void:
	$Page.show()
	_last_document.grab_focus()


func _select(section: Section) -> void:
	_section = section
	content.offset_top = 133 if _shift.step>=Text.Step.CALLBACK else 164
	var dense: bool = section == Section.CLUES and _shift.clues.size() > 4
	content.add_theme_constant_override("separation", 3 if dense else 7)
	for button: Button in tabs.get_children():
		button.set_pressed_no_signal(button.get_index() == section)
	tabs.get_child(section).grab_focus()
	$Page/Desk/Grain.position = tabs.position + Vector2(0, section * 66)
	for child in content.get_children():
		content.remove_child(child)
		child.queue_free()
	match section:
		Section.OBJECTIVES:
			_objectives()
		Section.ITEMS:
			_items()
		Section.DOCUMENTS:
			_documents()
		Section.CLUES:
			_clues()
	if _fade:
		_fade.kill()
	content.modulate.a = 0
	_fade = create_tween()
	_fade.tween_property(content, "modulate:a", 1.0, 0.14)


func _objectives() -> void:
	var current: int = _shift.step
	_label(content, tr("SHIFT UPDATE") if current == Text.Step.LIMIT else tr("CURRENT OBJECTIVE"), "ObjectCaption")
	_label(content, _shift.task_title(current), "Heading", 46)
	_label(content, _shift.current_instruction(), "Direction")
	var completed: Array[int] = []
	for index: int in Text.OBJECTIVES:
		var discovery := index >= Text.Step.FIND and index < Text.Step.WINDOW
		var done: bool = _shift.search.completed(index) if discovery else index < current
		if done:
			completed.append(index)
	if _shift.investigation:
		completed = _shift.investigation.finished
	var dense := completed.size() >= 10
	if completed.size() > 16:
		content.add_theme_constant_override("separation", 3)
	else:
		_gap(4 if dense else 14)
	_label(content, tr("COMPLETED"), "ObjectCaption")
	if completed.is_empty():
		_label(content, tr("No objectives completed yet."))
		return
	var grid := GridContainer.new()
	grid.add_theme_constant_override("v_separation", 1 if dense else 4)
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20)
	content.add_child(grid)
	for index in completed:
		var row := _label(grid, "  /   " + _shift.task_title(index), "Label", 16 if completed.size() > 17 else (18 if dense else 0))
		row.custom_minimum_size.x = 354
		row.add_theme_color_override("font_color", STEEL)


func _items() -> void:
	var owned: Array[KeyItem] = _shift.inventory.items()
	if owned.is_empty():
		_empty(tr("No items collected"))
		return
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = 350
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(list)
	for item in owned:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 34)
		list.add_child(row)
		if item.preview:
			var image := TextureRect.new()
			image.texture = item.preview
			image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			image.custom_minimum_size = [Vector2(335,230), Vector2(280,168), Vector2(213,108)][mini(owned.size(),3)-1]
			row.add_child(image)
		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = SIZE_EXPAND_FILL
		copy.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(copy)
		_label(copy, tr(item.category).to_upper(), "ObjectCaption")
		_label(copy, tr(item.display_name), "Heading", 32 if owned.size() >= 3 else (40 if owned.size() == 2 else 48))
		_label(copy, tr(item.description), "Direction", 18 if owned.size() >= 3 else 0)


func _documents() -> void:
	if _shift.documents.is_empty():
		_empty(tr("No documents found"))
		return
	_label(content, tr("OPEN DOCUMENT"), "ObjectCaption")
	var list: Container = content
	if _shift.documents.size() > 6:
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("v_separation",2)
		content.add_child(grid)
		list = grid
	for doc: Text.Document in _shift.documents:
		var button := _button(list, tr(Text.DOCUMENTS[doc]), 46 if _shift.documents.size() > 4 else 58)
		if list != content:
			button.custom_minimum_size = Vector2(350, 34 if _shift.documents.size()>16 else 36)
		button.pressed.connect(_read.bind(doc, button))


func _read(doc: Text.Document, button: Button) -> void:
	_last_document = button
	document_requested.emit(doc)


func _clues() -> void:
	if _shift.clues.is_empty():
		_empty(tr("No clues recorded"))
		return
	for clue: Text.Clue in _shift.clues:
		var entry: Array = Text.CLUES[clue]
		var body := tr(entry[1])
		if clue == Text.Clue.WARNING:
			body = body % (tr("When it gets dark… don’t turn around.") if _shift.investigation else tr(Text.LINES[2]))
		if _shift.clues.size() > 4:
			_label(content, tr(entry[0]), "Heading", 22)
			_label(content, body, "Direction", 18)
		else:
			_label(content, tr(entry[0]), "Heading", 27)
			_label(content, body, "Direction")
			_gap(2)


func _empty(message: String) -> void:
	_label(content, tr(TABS[_section]).to_upper(), "ObjectCaption")
	_label(content, message, "Heading")


func _label(parent: Container, words: String, role := "Label", pixels := 0) -> Label:
	var label := Label.new()
	label.theme_type_variation = role
	if pixels:
		label.add_theme_font_size_override("font_size", pixels)
	label.uppercase = role == "Heading"
	label.text = words
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label


func _gap(height: int) -> void:
	var spacer := Control.new()
	spacer.custom_minimum_size.y = height
	content.add_child(spacer)


func _button(parent: Container, words: String, height: int) -> Button:
	var button := Button.new()
	button.text = words
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = height
	_style(button)
	parent.add_child(button)
	return button


func _style(button: Button) -> void:
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	button.add_theme_font_override("font", get_theme_font("font", "Action"))
	button.add_theme_font_size_override("font_size", 21)
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		var box := StyleBoxFlat.new()
		var selected := state.ends_with("pressed")
		box.bg_color = IVORY if selected else Color(IVORY, 0.14 if state == "hover" else 0.045)
		box.content_margin_left = 18
		box.content_margin_right = 18
		if state == "focus":
			box.draw_center = false
			box.border_color = Color("cf7656")
			box.border_width_left = 5
		button.add_theme_stylebox_override(state, box)
		var key := "font_color" if state == "normal" else "font_" + state + "_color"
		button.add_theme_color_override(key, INK if selected else IVORY)
