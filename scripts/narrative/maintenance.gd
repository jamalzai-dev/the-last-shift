extends Node
## Local physical state. Shift owns narrative timing, paper and modal input.
const Text := preload("res://scripts/narrative/shift_text.gd")
const Step := Text.Step
const Clue := Text.Clue
const Document := Text.Document

@onready var shift: Node = get_parent()
@onready var locker: Node3D = $"../../Storage/Locker"
@onready var key_lock: ItemLock = locker.component
@onready var toolbox: Node3D = $"../../Storage/Toolbox"
@onready var code_lock: CombinationLock = toolbox.get_node("Interactable")
@onready var tool: StaticBody3D = toolbox.get_node("Screwdriver")
@onready var cover: StaticBody3D = $"../../Workstation/Cover"
@onready var screws: ItemLock = cover.get_node("Interactable")
@onready var wheels: Control = $"../ShiftHUD/Layout/Combination"

var tag: Interactable
var note: Interactable
var _available := false
var _lid_open := false
var _exposed := false


func bind() -> void:
	tool.bind(shift.inventory, shift.player)
	key_lock.bind(shift.inventory, shift.player)
	screws.bind(shift.inventory, shift.player)
	key_lock.unlocked.connect(_unlock_locker)
	key_lock.interacted.connect(locker._on_interacted)
	locker.state_changed.connect(_door_changed)
	code_lock.interacted.connect(_dial)
	code_lock.unlocked.connect(_open_box)
	wheels.submitted.connect(_submit)
	wheels.cancelled.connect(_close_dial)
	screws.unlocked.connect(_remove_cover)
	screws.interacted.connect(_read.bind(Document.MESSAGE))
	note = _target(locker.get_node("Maintenance"), tr("Staff locker"), tr("Read maintenance note"))
	note.interacted.connect(_read.bind(Document.MAINTENANCE))
	locker.get_node("Maintenance/Print").text = tr("MAINTENANCE\n——————\nToolbox code\n— June")
	cover.get_node("Message/Print").font = preload("res://assets/fonts/Caveat.ttf")
	cover.get_node("Message/Print").text = tr("The phone rang again.\n\nThis time, I knew…")
	tag = _target($"../../Dispensers/ServiceTag", tr("Pump service tag"), tr("Inspect service tag"))
	tag.interacted.connect(_inspect)


func _target(body: Node, title: String, action: String) -> Interactable:
	var target := Interactable.new()
	target.name = "Interactable"
	target.display_name = title
	target.action_text = action
	body.add_child(target)
	return target


func allow_input(available: bool) -> void:
	_available = available
	key_lock.enabled = available
	code_lock.enabled = available and code_lock.locked
	tag.enabled = available and Clue.PUMP not in shift.clues
	note.enabled = available and locker.state == locker.State.OPEN
	tool.component.enabled = available and _lid_open and tool.visible
	screws.enabled = available and (screws.locked or _exposed) and (not shift.investigation or shift.investigation.restored)


func next_step() -> Text.Step:
	for task: Text.Step in [Step.FIND, Step.LOCKER, Step.CODE, Step.BOX, Step.TOOL, Step.MESSAGE]:
		if not completed(task):
			return task
	return Step.WINDOW


func completed(task: Text.Step) -> bool:
	match task:
		Step.FIND: return shift.inventory.owns(key_lock.required_item)
		Step.LOCKER: return not key_lock.locked
		Step.CODE:
			return not code_lock.locked or (Document.MAINTENANCE in shift.documents
				and Clue.PUMP in shift.clues and Clue.LOCKER in shift.clues)
		Step.BOX: return not code_lock.locked
		Step.TOOL: return shift.inventory.owns(screws.required_item)
		Step.MESSAGE: return Document.MESSAGE in shift.documents
	return false


func _unlock_locker() -> void:
	locker.unlock()
	locker.open_door()
	shift.clues.append(Clue.LOCKER)
	shift.progress_search()


func _door_changed(_state: int) -> void:
	allow_input(_available)


func _read(actor: CharacterBody3D, doc: Text.Document) -> void:
	if actor == shift.player and shift.ray.accepts_gameplay_input():
		shift.read_paper(doc)


func _inspect(actor: CharacterBody3D) -> void:
	if actor != shift.player:
		return
	if Clue.PUMP not in shift.clues:
		shift.clues.append(Clue.PUMP)
	tag.unavailable_text = tr("Service tag   /   02")
	tag.enabled = false
	shift.progress_search()


func _dial(actor: CharacterBody3D) -> void:
	if actor != shift.player or not shift.ray.accepts_gameplay_input():
		return
	shift._suspend()
	shift.hud.dismiss_objective()
	wheels.open()


func _submit(value: String) -> void:
	if code_lock.submit(value):
		_close_dial()
	else:
		wheels.reject()


func _close_dial() -> void:
	wheels.hide()
	shift._restore()
	shift._show_task("", true)


func _open_box() -> void:
	toolbox.get_node("Latch").play()
	var motion := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	motion.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	motion.tween_property(toolbox.get_node("Lid"), "rotation:x", -PI / 2, 0.55)
	motion.parallel().tween_callback(tool.show).set_delay(0.08)
	motion.tween_callback(_reveal_tool)
	shift.progress_search(false)


func _reveal_tool() -> void:
	_lid_open = true
	tool.get_node("CollisionShape3D").set_deferred("disabled", false)
	allow_input(_available)


func _remove_cover() -> void:
	screws.enabled = false
	cover.get_node("Latch").play()
	cover.get_node("Message").show()
	var motion := create_tween()
	# Leave the plate hanging from the lower left screw.
	var pivot: Node3D = cover.get_node("Pivot")
	for fastener in ["Screw01", "Cut01", "Screw10", "Cut10"]:
		pivot.get_node("Plate/" + fastener).hide()
	motion.tween_property(pivot, "position:z", 0.066, 0.12)
	motion.tween_property(pivot, "rotation:z", -2.26, 0.36).set_trans(Tween.TRANS_SINE)
	motion.tween_property(pivot, "rotation:z", -2.14, 0.13)
	motion.tween_callback(_reveal_message)


func _reveal_message() -> void:
	_exposed = true
	screws.display_name = tr("Handwritten message")
	screws.action_text = tr("Read message")
	allow_input(_available)
	if shift.step == Step.MESSAGE and shift.ray.gameplay_input_enabled:
		shift._show_task()
