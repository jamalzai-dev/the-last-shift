extends Node
## One instance per station. Only the active task's props accept E.
const Text := preload("res://scripts/narrative/shift_text.gd")
const Chapter := Text.Chapter
const Step := Text.Step

signal objective_changed(step: Text.Step)
signal cue_started(id: StringName)

@export_range(2.0, 10.0, 0.1) var ring_interval := 5.2
@export_range(1.0, 20.0, 0.1) var blackout_delay := 8.0
@export_range(0.2, 2.0, 0.05) var cabinet_seconds := 0.7

@onready var station: Node3D = get_parent()
@onready var player: CharacterBody3D = $"../Player"
@onready var ray: RayCast3D = $"../Player/Head/CameraEffects/Camera3D/PlayerInteractor"
@onready var hud: CanvasLayer = $ShiftHUD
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
	step = next
	if step == Step.ANSWER:
		chapter = Chapter.CALL
	elif step == Step.OPEN:
		chapter = Chapter.FAILURE
	for prop in _props:
		prop.enabled = _props[prop] == step
	_paper.enabled = step < Step.WAIT or step == Step.LIMIT
	if notify:
		_show_task(completed)
	elif step == Step.SILENCE:
		# A last-second Tab recall must not leave "Listen" on the silent line.
		hud.dismiss_objective()
	objective_changed.emit(step)


func _show_task(completed := "", recall := false) -> void:
	var instruction := tr(Text.TASKS[step][1])
	if step == Step.CHECK:
		if not _back.enabled:
			instruction = tr(Text.SIDE_LEFT)
		elif not _side.enabled:
			instruction = tr(Text.BACK_LEFT)
	hud.objective(chapter, tr(Text.TASKS[step][0]), instruction, completed, recall, step)


func _input(event: InputEvent) -> void:
	if hud.note.visible:
		if event.is_action_pressed(&"interact") or event.is_action_pressed(&"ui_cancel"):
			_close_note()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"show_objective") and ray.accepts_gameplay_input():
		_show_task("", true)
		get_viewport().set_input_as_handled()


func _open_note(prop: Interactable) -> void:
	_reading = prop
	_previous_mouse = Input.mouse_mode
	_previous_gate = ray.gameplay_input_enabled
	_previous_hud = $"../Player/GameplayHUD".visible
	player.controls_suspended = true
	ray.gameplay_input_enabled = false
	$"../Player/GameplayHUD".hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.reading(true, prop != _paper, prop == _back, step)


func _close_note() -> void:
	hud.reading(false)
	player.controls_suspended = false
	ray.gameplay_input_enabled = _previous_gate
	$"../Player/GameplayHUD".visible = _previous_hud
	if get_window().has_focus():
		Input.mouse_mode = _previous_mouse
	if _reading != _paper:
		_reading.enabled = false
		if _side.enabled or _back.enabled:
			_show_task(tr("1 of 2 boxes checked"))
		else:
			_enter(Step.LOG, tr("Both deliveries checked"))
			_cue(&"knocks", Vector3(-2.6, 1.5, 4.65))
	elif step == Step.READ:
		_enter(Step.COLLECT, tr("Checklist read"))
	else:
		_show_task("", true)


func _use(actor: CharacterBody3D, prop: Interactable) -> void:
	if actor != player or not prop.enabled or hud.note.visible:
		return
	if prop == _paper or (step == Step.CHECK and _props[prop] == Step.CHECK):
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
			clock.start(Text.PAUSES[0])
		Step.OPEN:
			prop.enabled = false
			_swing(true)
		Step.RESET:
			breaker.set_power(true)
			breaker.sound.play()
			station.restore_supply()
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
			_dialogue()
		Step.SILENCE:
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
			_enter(Step.LIMIT)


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
			_enter(Step.SILENCE, "", false)
			clock.start(blackout_delay)
	_saying = not _saying


func _cue(id: StringName, at: Vector3) -> void:
	if audio.play_cue(id, station.to_global(at)):
		cue_started.emit(id)
