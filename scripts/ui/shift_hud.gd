extends CanvasLayer

const Text := preload("res://scripts/narrative/shift_text.gd")
const Step := Text.Step

@onready var notice: Control = $Layout/Notice
@onready var note: ColorRect = $Layout/Note
@onready var speech: VBoxContainer = $Layout/CaptionArea/Speech
@onready var subtitle: Label = $Layout/CaptionArea/Speech/Lines/Subtitle
@onready var task: Label = $Layout/Notice/Task
var _fade: Tween
var _paper_fade: Tween


func _ready() -> void:
	notice.hide()
	note.hide()
	line("")


func objective(chapter: int, title: String, instruction: String, completed: String,
		recall: bool, step: Text.Step) -> void:
	if _fade:
		_fade.kill()
	var kind := tr("CURRENT OBJECTIVE") if recall else tr("NEW OBJECTIVE")
	if step in [Step.RESTORED, Step.FOOTSTEPS, Step.LIMIT]:
		kind = tr("SHIFT UPDATE")
	$Layout/Notice/Kind.text = kind
	$Layout/Notice/Chapter.text = tr(Text.TITLES[chapter])
	$Layout/Notice/Title.text = title
	task.text = instruction.replace(". ", ".\n")
	$Layout/Notice/Chapter.visible = recall
	$Layout/Notice/Foot/Done.visible = not completed.is_empty()
	$Layout/Notice/Foot/Done.text = completed
	notice.modulate.a = 0.0
	notice.show()
	_fade = create_tween()
	_fade.tween_property(notice, "modulate:a", 1.0, 0.22)
	_fade.tween_interval(8.0)
	_fade.tween_property(notice, "modulate:a", 0.0, 0.55)
	_fade.tween_callback(notice.hide)


func dismiss_objective() -> void:
	if _fade:
		_fade.kill()
	notice.hide()


func reading(open: bool, delivery := false, back := false, step := Step.READ) -> void:
	if _paper_fade:
		_paper_fade.kill()
	note.visible = open
	if not open:
		return
	dismiss_objective()
	$Layout/Note/Sheet.visible = not delivery
	$Layout/Note/Slip.visible = delivery
	$Layout/Note/Close/Action.text = tr("Close delivery slip") if delivery else tr("Close checklist")
	$Layout/Note/Close.reset_size()
	if delivery:
		$Layout/Note/Slip/Seal.text = tr("NL 2048   /   BACK SHELF") if back else tr("NL 2049   /   RIGHT SHELF")
		$Layout/Note/Slip/Cargo.text = tr("24 cans of tomatoes") if back else tr("24 cans of beans")
		$Layout/Note/Slip/Message.text = tr(Text.BACK_NOTE if back else Text.SIDE_NOTE)
	else:
		var rows := 0
		for milestone: int in [Step.STOCK, Step.CHECK, Step.LOG, Step.WAIT]:
			if step >= milestone:
				rows += 1
		$Layout/Note/Sheet.checked = rows
	note.modulate.a = 0.0
	_paper_fade = create_tween()
	_paper_fade.tween_property(note, "modulate:a", 1.0, 0.16)


func line(words: String) -> void:
	subtitle.text = words
	subtitle.visible = not words.is_empty()
	speech.visible = subtitle.visible
	if subtitle.visible:
		var font := subtitle.get_theme_font(&"font")
		var width := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1,
				subtitle.get_theme_font_size(&"font_size")).x
		subtitle.custom_minimum_size.x = clampf(ceilf(width) + 6, 210, 710)
		subtitle.size.x = subtitle.custom_minimum_size.x
