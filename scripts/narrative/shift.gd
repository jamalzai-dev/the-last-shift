extends Node
## One instance per station. The journal reads this shift’s live discoveries.
const Text := preload("res://scripts/narrative/shift_text.gd")
const Chapter := Text.Chapter
const Step := Text.Step
const Document := Text.Document
const Clue := Text.Clue

@onready var investigation: Node = get_node_or_null("../Investigation")
@onready var survival: Node = get_node_or_null("../Survival")
var inventory := KeyInventory.new()
var directions: Dictionary = {}
var knocks_at := Vector3(-2.6, 1.5, 4.65)
var documents: Array[Text.Document] = []
var clues: Array[Text.Clue] = []

signal objective_changed(step: Text.Step)
signal cue_started(id: StringName)

@export_range(2.0, 10.0, 0.1) var ring_interval := 5.2
@export_range(1.0, 20.0, 0.1) var blackout_delay := 8.0
@export_range(0.2, 2.0, 0.05) var cabinet_seconds := 0.7

@onready var station: Node3D = get_parent()
@onready var player: CharacterBody3D = $"../Player"
@onready var ray: RayCast3D = $"../Player/Head/CameraEffects/Camera3D/PlayerInteractor"
@onready var hud: CanvasLayer = $ShiftHUD
@onready var journal: Control = $ShiftHUD/Layout/Journal
@onready var search: Node = $Maintenance
@onready var pickup: StaticBody3D = $"../Storage/SpareKey"
@onready var clock: Timer = $Clock
@onready var audio: Node3D = $"../Audio"
@onready var carton: StaticBody3D = $"../Storage/UpperCarton"
@onready var dairy: StaticBody3D = $"../Retail/Bay32"
@onready var phone: StaticBody3D = $"../Workstation/Telephone"
@onready var cabinet: StaticBody3D = $"../Utility/Cabinet"
@onready var door: Node3D = cabinet.find_child("CabinetDoor", true, false)
@onready var breaker: ElectricalSwitch = $"../Utility/Main"

var chapter := Chapter.ROUTINE
var step := Step.READ
var _props: Dictionary[Interactable, Text.Step] = {}
var _paper: Interactable
var _memo: Interactable
var _previous_suspension: bool
var _back: Interactable
var _side: Interactable
var _panel: Interactable
var _reading: Interactable
var _previous_mouse: Input.MouseMode
var _previous_gate: bool
var _previous_hud: bool
var _line := 0
var _saying := false


func _ready() -> void:
	pickup.bind(inventory, player)
	search.bind()
	inventory.acquired.connect(_found)
	journal.document_requested.connect(_review)
	journal.close_requested.connect(_close_journal)
	_memo = _bind($"../Utility/KeyNote", Step.FIND, tr("Staff memo"), tr("Read memo"))
	_paper = _bind($"../Workstation/Clipboard/Paper", Step.READ, tr("Night shift"), tr("Read checklist"))
	_bind(carton, Step.COLLECT, tr("Milk box"), tr("Take milk box"))
	_bind(dairy, Step.STOCK, tr("03 Dairy"), tr("Restock milk"))
	_back = _bind($"../Storage/StockCarton", Step.CHECK, tr("Back shelf"), tr("Check delivery"))
	_side = _bind($"../Storage/DeliveryCarton", Step.CHECK, tr("Right shelf"), tr("Check delivery"))
	_bind($"../Workstation/Register", Step.LOG, tr("Cash register"), tr("Record deliveries"))
	_bind(phone, Step.ANSWER, tr("Counter phone"), tr("Answer phone"))
	_panel = _bind(cabinet, Step.OPEN, tr("Main breaker"), tr("Open cabinet"))
	dairy.top_row.visible_instance_count = dairy.top_start
	clock.timeout.connect(_timeout)
	if investigation:
		investigation.bind(self)
	_enter(Step.READ)


func _bind(body: Node, task: Text.Step, title: String, action: String) -> Interactable:
	var prop := Interactable.new()
	prop.name = "Interactable"
	prop.display_name = title
	prop.action_text = action
	body.add_child(prop)
	_props[prop] = task
	prop.interacted.connect(_use.bind(prop))
	return prop


func _enter(next: Text.Step, completed := "", notify := true) -> void:
	clock.stop()
	if investigation:
		investigation.leaving(step, next)
	step = next
	if step == Step.ANSWER:
		chapter = Chapter.CALL
	elif step == Step.OPEN:
		chapter = Chapter.FAILURE
	for prop in _props:
		prop.enabled = _props[prop] == step
	_memo.enabled = step >= Step.FIND
	_paper.enabled = step < Step.WAIT or step >= Step.FIND
	search.allow_input(_can_browse())
	pickup.component.enabled = pickup.visible and _can_browse()
	if investigation:
		investigation.sync()
	if notify:
		_show_task(completed)
	elif step == Step.SILENCE:
		# A last-second Tab recall must not leave "Listen" on the silent line.
		hud.dismiss_objective()
	objective_changed.emit(step)


func task_title(task: Text.Step) -> String:
	if survival and survival.active and task==Step.WINDOW: return tr("Lose the Visitor")
	if investigation:
		return investigation.title(task)
	return tr(Text.TASKS[task][0])


func current_instruction() -> String:
	if survival and survival.active:
		return tr("Shift to run. Break sight, then keep quiet.")
	if investigation:
		var override: String = investigation.instruction()
		if override:
			return override
	if step == Step.FIND and Document.MEMO in documents:
		return tr("Look above the delivery box on the right shelf in the stockroom.")
	if step == Step.CODE and Document.MAINTENANCE in documents:
		return tr("Go outside and check the yellow service tag between the pumps.")
	if step == Step.MESSAGE and not search.screws.locked:
		return tr("Read the paper behind the loose vent.")
	var instruction := tr(directions.get(step, Text.TASKS[step][1]))
	if step == Step.CHECK:
		if not _back.enabled:
			instruction = tr(Text.SIDE_LEFT)
		elif not _side.enabled:
			instruction = tr(Text.BACK_LEFT)
	return instruction


func _show_task(completed := "", recall := false) -> void:
	hud.objective(chapter, task_title(step), current_instruction(), completed, recall, step)


func _can_browse() -> bool:
	return step not in [Step.WAIT, Step.LISTEN, Step.SILENCE, Step.RESTORED, Step.FOOTSTEPS] \
		and (step != Step.OPEN or _panel.enabled)


func _found(item: KeyItem) -> void:
	if investigation and item.id == &"elec_02":
		investigation.recovered(item)
		return
	progress_search(false)
	var toast: Tween = hud.found(item)
	if step >= Step.FIND or investigation:
		toast.tween_callback(_show_task)


func progress_search(notify := true) -> void:
	if step >= Step.FIND and step < Step.WINDOW:
		_enter(investigation.next_task() if investigation else search.next_step(), "", notify)


func reach(destination: Text.Step) -> void:
	if step == Step.WINDOW and destination == Step.WINDOW:
		_enter(Step.RETURN)
	elif step == Step.RETURN and destination == Step.RETURN:
		if station.has_node("Finale"):
			chapter = Chapter.DEPARTURE
			_enter(Step.CALLBACK)
		else:
			_enter(Step.LIMIT)


func _input(event: InputEvent) -> void:
	if investigation and step == Step.LISTEN and event.is_action_pressed(&"ui_accept") and ray.accepts_gameplay_input():
		investigation.disconnect_call()
		get_viewport().set_input_as_handled()
		return
	var toggle := event.is_action_pressed(&"journal")
	var cancel := event.is_action_pressed(&"ui_cancel")
	if search.wheels.visible:
		search.wheels.handle(event)
		get_viewport().set_input_as_handled()
	elif hud.note.visible:
		if event.is_action_pressed(&"interact") or cancel:
			_close_note()
		elif toggle and journal.visible:
			if investigation:
				investigation.stop_review()
			hud.close_document()
			_close_journal()
		get_viewport().set_input_as_handled()
	elif journal.visible:
		if toggle or cancel:
			_close_journal()
			get_viewport().set_input_as_handled()
		# Let mouse, focus and accept events reach the journal's native buttons.
	elif ray.accepts_gameplay_input():
		if toggle and _can_browse():
			_suspend()
			hud.dismiss_objective()
			journal.open(self)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(&"show_objective"):
			_show_task("", true)
			get_viewport().set_input_as_handled()


func _suspend() -> void:
	_previous_suspension = player.controls_suspended
	player.velocity.x = 0
	player.velocity.z = 0
	_previous_mouse = Input.mouse_mode
	_previous_gate = ray.gameplay_input_enabled
	_previous_hud = $"../Player/GameplayHUD".visible
	player.controls_suspended = true
	ray.gameplay_input_enabled = false
	$"../Player/GameplayHUD".hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _restore() -> void:
	player.controls_suspended = _previous_suspension
	ray.gameplay_input_enabled = _previous_gate
	$"../Player/GameplayHUD".visible = _previous_hud
	if get_window().has_focus():
		Input.mouse_mode = _previous_mouse


func _close_journal() -> void:
	journal.hide()
	_restore()
	_show_task("", true)


func _review(doc: Text.Document) -> void:
	if doc not in documents:
		return
	if journal.visible:
		journal.hide_page()
	hud.show_document(doc, step)
	if investigation:
		investigation.present(doc)


func _open_note(prop: Interactable) -> void:
	var doc := Document.CHECKLIST
	if prop == _back:
		doc = Document.BACK
	elif prop == _side:
		doc = Document.SIDE
	elif prop == _memo:
		doc = Document.MEMO
	read_paper(doc, prop)


func read_paper(doc: Text.Document, prop: Interactable = null) -> void:
	_reading = prop
	_suspend()
	if doc not in documents:
		documents.append(doc)
	_review(doc)


func _close_note() -> void:
	if investigation:
		investigation.stop_review()
	hud.close_document()
	if journal.visible:
		journal.return_to_documents()
		return
	_restore()
	if step == Step.CALLBACK and Document.SLIP in documents:
		_enter(Step.LEAVE, tr("I’m not waiting for him."))
		return
	if _reading == _back or _reading == _side:
		_reading.enabled = false
		if _side.enabled or _back.enabled:
			_show_task(tr("1 of 2 boxes checked"))
		else:
			_enter(Step.LOG, tr("Both deliveries checked"))
			_cue(&"knocks", knocks_at)
	elif not _reading:
		if step >= Step.FIND and step < Step.WINDOW:
			progress_search()
		else:
			_show_task("", true)
	elif step == Step.READ:
		_enter(Step.COLLECT, tr("Checklist read"))
	else:
		_show_task("", true)


func _use(actor: CharacterBody3D, prop: Interactable) -> void:
	if actor != player or not prop.enabled or hud.note.visible or journal.visible:
		return
	if prop == _paper or prop == _memo or (step == Step.CHECK and _props[prop] == Step.CHECK):
		_open_note(prop)
		return
	if _props[prop] != step:
		return
	match step:
		Step.COLLECT:
			carton.hide()
			carton.get_node("CollisionShape3D").set_deferred("disabled", true)
			_enter(Step.STOCK, tr("Milk collected"))
		Step.STOCK:
			var batch: MultiMesh = dairy.top_row
			create_tween().tween_property(batch, "visible_instance_count", batch.instance_count, 1.4)
			_enter(Step.CHECK, tr("Milk shelf filled"))
		Step.LOG:
			_enter(Step.WAIT, tr("Deliveries recorded"))
			clock.start(6.5)
		Step.ANSWER:
			audio.stop_cue()
			_enter(Step.LISTEN, tr("Call connected"))
			if investigation:
				investigation.call_start()
			else:
				clock.start(Text.PAUSES[0])
		Step.OPEN:
			if investigation and not investigation.can_repair():
				return
			prop.enabled = false
			pickup.component.enabled = false
			search.allow_input(false)
			_swing(true)
		Step.RESET:
			if investigation and not investigation.can_repair():
				return
			breaker.set_power(true)
			breaker.sound.play()
			station.restore_supply()
			if investigation:
				investigation.restarted()
			_enter(Step.RESTORED, tr("Breaker reset"))
			_swing(false)
			clock.start(4.5)


func _swing(open: bool) -> void:
	var swing := create_tween()
	if not open:
		swing.tween_interval(1.2)
	else:
		breaker.sound.play()
	swing.set_trans(Tween.TRANS_SINE)
	swing.tween_property(door, "rotation:y", deg_to_rad(-112.0) if open else 0.0, cabinet_seconds)
	if open:
		swing.parallel().tween_callback(breaker.show).set_delay(cabinet_seconds * 0.35)
		swing.tween_callback(_opened)
	else:
		swing.parallel().tween_callback(breaker.hide).set_delay(cabinet_seconds * 0.65)


func _opened() -> void:
	_props[_panel] = Step.RESET
	_panel.action_text = tr("Reset main breaker")
	_enter(Step.RESET, tr("Cabinet open"))


func _timeout() -> void:
	match step:
		Step.WAIT, Step.ANSWER:
			if step == Step.WAIT:
				audio.stop_cue()
				_enter(Step.ANSWER)
			_cue(&"ring", phone.position)
			clock.start(ring_interval)
		Step.LISTEN:
			if investigation:
				investigation.next_line()
			else:
				_dialogue()
		Step.SILENCE:
			clues.append(Clue.BLACKOUT)
			station.cut_supply()
			_enter(Step.OPEN)
		Step.RESTORED:
			_enter(Step.FOOTSTEPS, "", false)
			var source := Vector3(-1.8, 0.12, -3.2)
			if player.position.distance_to(source) < 3.0:
				source = Vector3(4.6, 0.12, -1.0)
			_cue(&"strides", source)
			clock.start(6.0)
		Step.FOOTSTEPS:
			_enter(search.next_step())


func _dialogue() -> void:
	if not _saying:
		hud.line(tr(Text.LINES[_line]))
		clock.start(Text.DURATIONS[_line])
	else:
		hud.line("")
		_line += 1
		if _line < Text.LINES.size():
			clock.start(Text.PAUSES[_line])
		else:
			clues.append(Clue.WARNING)
			_enter(Step.SILENCE, "", false)
			clock.start(blackout_delay)
	_saying = not _saying


func _cue(id: StringName, at: Vector3) -> void:
	if audio.play_cue(id, station.to_global(at)):
		if id == &"knocks":
			clues.append(Clue.KNOCK)
		elif id == &"strides":
			clues.append(Clue.STEPS)
		cue_started.emit(id)
