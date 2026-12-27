extends CanvasLayer

const Text := preload("res://scripts/narrative/shift_text.gd")

@onready var notice: VBoxContainer = $Layout/Notice
@onready var note: ColorRect = $Layout/Note
@onready var subtitle: Label = $Layout/Subtitle
var _fade: Tween


func _ready() -> void:
	notice.hide()
	note.hide()
	subtitle.hide()


func objective(chapter: int, task: String, completed := "") -> void:
	$Layout/Notice/Chapter.text = tr(Text.TITLES[chapter]) + "     /     " + tr("TAB")
	$Layout/Notice/Task.text = task
	$Layout/Notice/Done.text = completed
	$Layout/Notice/Done.visible = not completed.is_empty()
	if _fade:
		_fade.kill()
	notice.modulate.a = 0.0
	notice.show()
	_fade = create_tween()
	_fade.tween_property(notice, "modulate:a", 1.0, 0.28)
	_fade.tween_interval(7.0)
	_fade.tween_property(notice, "modulate:a", 0.0, 0.65)
	_fade.tween_callback(notice.hide)


func reading(open: bool, delivery := false, back := false) -> void:
	$Layout/Note/Sheet.visible = not delivery
	$Layout/Note/Slip.visible = delivery
	if delivery:
		$Layout/Note/Slip/Seal.text = tr("NL  2048   /   BACK RACK") if back else tr("NL  2049   /   SIDE RACK")
		$Layout/Note/Slip/Cargo.text = tr("Tinned tomatoes    ×    24") if back else tr("Baked beans    ×    24")
		$Layout/Note/Slip/Message.text = tr(Text.BACK_NOTE if back else Text.SIDE_NOTE)
	note.visible = open
	if open:
		notice.hide()


func line(words: String) -> void:
	subtitle.text = words
	subtitle.visible = not words.is_empty()
