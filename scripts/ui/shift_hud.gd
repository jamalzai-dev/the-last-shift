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
	$Layout/Notice/Foot/Hint.text = tr("Tab — View objective")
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
	_fade_notice(8.0)


func found(item: KeyItem) -> Tween:
	dismiss_objective()
	$Layout/Notice/Kind.text = tr("ITEM FOUND")
	$Layout/Notice/Chapter.hide()
	$Layout/Notice/Title.text = tr(item.display_name)
	task.text = tr("J — Open journal")
	$Layout/Notice/Foot/Done.hide()
	$Layout/Notice/Foot/Hint.text = ""
	_fade_notice(3.0)
	return _fade


func _fade_notice(seconds: float) -> void:
	notice.modulate.a = 0.0
	notice.show()
	_fade = create_tween()
	_fade.tween_property(notice, "modulate:a", 1.0, 0.22)
	_fade.tween_interval(seconds)
	_fade.tween_property(notice, "modulate:a", 0.0, 0.55)
	_fade.tween_callback(notice.hide)


func dismiss_objective() -> void:
	if _fade:
		_fade.kill()
	notice.hide()


func close_document() -> void:
	if _paper_fade:
		_paper_fade.kill()
	note.hide()


func show_document(doc: Text.Document, step: Text.Step) -> void:
	close_document()
	dismiss_objective()
	note.show()
	var checklist := doc == Text.Document.CHECKLIST
	var letter := doc == Text.Document.MESSAGE
	var maintenance := doc == Text.Document.MAINTENANCE
	var memo := doc == Text.Document.MEMO or maintenance
	$Layout/Note/Letter.visible = letter
	$Layout/Note/Letter/Ink.text = tr(Text.MESSAGE) if letter else ""
	var slip := $Layout/Note/Slip
	$Layout/Note/Sheet.visible = checklist
	slip.visible = not checklist and not letter
	var action := tr("Close checklist") if checklist else tr("Close delivery slip")
	$Layout/Note/Close/Action.text = tr("Close memo") if memo else action
	if maintenance or letter:
		$Layout/Note/Close/Action.text = tr("Close note")
	$Layout/Note/Close.reset_size()
	if not checklist:
		var back := doc == Text.Document.BACK
		slip.get_node("Stamp").text = tr("NIGHT SHIFT") if memo else tr("RECEIVED")
		slip.get_node("Heading").text = tr("Staff Memo") if memo else tr("Delivery Record")
		slip.get_node("Status").visible = not memo
		slip.get_node("Footer").text = tr("AFTER HOURS") if memo else tr("HOLD FOR THE MORNING SHIFT")
		var seal := tr("NL 2048   /   BACK SHELF") if back else tr("NL 2049   /   RIGHT SHELF")
		var cargo := tr("24 cans of tomatoes") if back else tr("24 cans of beans")
		slip.get_node("Seal").text = "" if memo else seal
		slip.get_node("Cargo").text = tr("For the night clerk") if memo else cargo
		slip.get_node("Message").text = tr(Text.MEMO if memo else (Text.BACK_NOTE if back else Text.SIDE_NOTE))
		if maintenance:
			slip.get_node("Heading").text = tr("Maintenance")
			slip.get_node("Cargo").text = tr("Toolbox code")
			slip.get_node("Message").text = tr(Text.MAINTENANCE)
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
