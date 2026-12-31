extends Node
## Optional local chapter. Shift owns the clock, inventory, modal gates and task transitions.
const Text := preload("res://scripts/narrative/shift_text.gd")
const Step := Text.Step
const Doc := Text.Document
const Clue := Text.Clue
const Field := preload("res://scripts/progression/field.gd")
const Records := preload("res://scripts/progression/records.gd")
const CALL := [
	[0.0, "Hello? … NORTHLINE?"],
	[3.55, ""],
	[4.4, "I can see the lights."],
	[7.52, "I’m almost there."],
	[9.96, "Please… don’t let them go out."],
	[14.02, "[Ragged breathing. Metal strikes in the distance.]"],
	[16.62, "When it gets dark…"],
	[19.38, "Don’t turn around."],
	[22.0, ""]
]
const SOUNDS := "res://assets/audio/investigation/"
var shift: Node
var power_door: Node3D
var voice: AudioStreamPlayer
var feedback: AudioStreamPlayer
var field := Field.new()
var finished: Array[int] = []
var outage := false
var restored := false
var _line := 0
var media := preload("res://scripts/progression/inspection.gd").new()
var _recording: Tween
var _latch: AudioStreamPlayer3D
var examining: StaticBody3D
var _playing := false
var fixtures: Dictionary[MeshInstance3D, Material] = {}
@export var voice_enabled := true


func bind(controller: Node) -> void:
	shift = controller
	media.name = "Inspection"
	media.hide()
	shift.hud.note.add_child(media)
	voice = $Voice
	feedback = $Feedback
	power_door = $"../Utility/PowerDoor"
	power_door.lock()
	# These imported single-surface LED maps are part of the model, outside the light groups.
	for path in ["Forecourt/Pump-5", "Forecourt/Pump5", "Dispensers/WestPump", "Dispensers/EastPump", "Workstation/Telephone"]:
		var fixture := shift.station.get_node(path+"/Model/Mesh") as MeshInstance3D
		fixtures[fixture] = fixture.get_surface_override_material(0)
	var handle: Interactable = power_door.component
	handle.interacted.disconnect(power_door._on_interacted)
	handle.interacted.connect(_handle)
	_latch = AudioStreamPlayer3D.new()
	_latch.stream = preload("res://assets/audio/investigation/tumbler.wav")
	_latch.position = Vector3(0, 1, 0)
	_latch.bus = &"Interactions"
	power_door.add_child(_latch)
	shift.ray.collision_mask |= 4
	field.install(self, shift.station)
	shift.directions[Step.OPEN] = "Back in ELECTRICAL, use the screwdriver on the breaker cabinet."
	shift.directions[Step.LISTEN] = "Stay on the line. Space to hang up."
	shift.directions[Step.FIND] = "Read the memo by the breaker. Find the locker key in the stockroom."


func leaving(previous: Text.Step, next: Text.Step) -> void:
	if previous == next or previous in finished:
		return
	if previous in Text.OBJECTIVES or previous in [Step.PROBE, Step.HUNT, Step.BRING, Step.CALLBACK]:
		finished.append(previous)


func sync() -> void:
	var step: int = shift.step
	var available: bool = shift._can_browse()
	var maintenance: bool = available and not power_door.locked
	shift.search.allow_input(maintenance)
	shift.pickup.component.enabled = maintenance and shift.pickup.visible
	shift._memo.enabled = not power_door.locked and available
	if power_door.locked:
		var handle: Interactable = power_door.component
		handle.show_key = true
		handle.action_text = tr("Unlock with ELEC-02") if outage and has_key() else tr("Try handle")
	for target: Interactable in field.targets:
		target.enabled = available
	if step == Step.HUNT:
		power_door.component.action_text = tr("Locked   /   Requires ELEC-02")
	if step == Step.OPEN:
		shift._panel.action_text = tr("Unscrew cabinet")
	if step == Step.PROBE or step == Step.BRING:
		shift.chapter = Text.Chapter.FAILURE


func title(task: Text.Step) -> String:
	match task:
		Step.OPEN: return tr("Open the breaker cabinet")
		Step.RESET: return tr("Restore Electricity")
		Step.FIND: return tr("Find the locker key")
		Step.LOCKER: return tr("Open locker 7")
	return tr(Text.TASKS[task][0])


func instruction() -> String:
	if shift.step == Step.HUNT:
		var docs: Array = shift.documents
		if Doc.TRACKS in docs or Doc.RECORDING in docs or Doc.BADGE in docs or Doc.WALLET in docs:
			return tr("Follow the muddy prints from the open door toward the station.")
		if Doc.REGISTER in docs:
			return tr("Grey sedan, yellow tag. Look past the parking bays for amber lights by the road.")
		if Doc.HANDOVER in docs:
			return tr("Check the key register on the desk in STAFF.")
	if shift.step == Step.FIND and Doc.MEMO in shift.documents:
		return tr("Look above the right delivery box in the stockroom.")
	if shift.step == Step.LOCKER:
		return tr("Use the brass locker key at the back of the stockroom.")
	if shift.step == Step.MESSAGE and shift.search.screws.locked:
		return tr("Back at checkout, use the screwdriver on the loose vent.")
	return ""


func _speak(file: String) -> void:
	voice.stop()
	var output := AudioServer.get_driver_name() != "Dummy" or not Engine.get_write_movie_path().is_empty()
	if voice_enabled and output and ResourceLoader.exists(SOUNDS + file):
		voice.stream = load(SOUNDS + file)
		if voice.stream:
			voice.play()


func _sound(clip: AudioStream) -> void:
	feedback.stream = clip
	feedback.play()


func call_start() -> void:
	_speak("night_call.wav")
	next_line()


func next_line() -> void:
	if shift.step != Step.LISTEN or outage:
		return
	if _line == CALL.size() - 1:
		disconnect_call()
		return
	shift.hud.line(tr(CALL[_line][1]))
	_line += 1
	shift.clock.start(CALL[_line][0] - CALL[_line-1][0])


func disconnect_call() -> void:
	if outage or shift.step != Step.LISTEN:
		return
	outage = true
	voice.stop()
	voice.stream = null
	shift.hud.line("")
	if _line >= 8:
		shift.clues.append(Clue.WARNING)
	shift.clues.append(Clue.BLACKOUT)
	_sound(preload("res://assets/audio/investigation/relay.wav"))
	darken()
	shift._enter(Step.BRING if has_key() else Step.PROBE, tr("Line disconnected"))


func darken() -> void:
	for fixture in fixtures:
		var unlit := fixture.get_active_material(0).duplicate() as StandardMaterial3D
		unlit.emission_enabled = false
		fixture.set_surface_override_material(0,unlit)
	shift.station.cut_supply()


func has_key() -> bool:
	return shift.inventory.owns(&"elec_02")


func recovered(item: KeyItem) -> void:
	if outage and power_door.locked:
		shift._enter(Step.BRING, "", false)
	var toast: Tween = shift.hud.found(item)
	toast.tween_callback(shift._show_task)


func _handle(actor: CharacterBody3D) -> void:
	if actor != shift.player or not shift.ray.accepts_gameplay_input():
		return
	if not power_door.locked:
		power_door._on_interacted(actor)
		return
	if not outage or not has_key():
		power_door._on_interacted(actor)
		if shift.step == Step.PROBE:
			shift._enter(Step.HUNT, tr("Locked   /   Spare key missing"))
		else:
			power_door.component.action_text = tr("Locked   /   Maintenance access only") if not outage else tr("Locked   /   Requires ELEC-02")
		return
	power_door.unlock()
	_latch.play()
	power_door.open_door()
	shift._enter(next_task(), tr("Electrical room unlocked"))


func next_task() -> Text.Step:
	if restored:
		return shift.search.next_step()
	if shift.search.completed(Step.TOOL):
		return Step.OPEN
	return shift.search.next_step()


func can_repair() -> bool:
	return outage and not restored and has_key() and not power_door.locked and shift.search.completed(Step.TOOL)


func restarted() -> void:
	restored = true
	for fixture in fixtures:
		fixture.set_surface_override_material(0,fixtures[fixture])
	_sound(preload("res://assets/audio/investigation/relay.wav"))


func inspect(actor: CharacterBody3D, doc: Text.Document) -> void:
	if actor == shift.player and shift.ray.accepts_gameplay_input() and shift._can_browse():
		shift.read_paper(doc)


func present(doc: Text.Document) -> void:
	var slip: Control = shift.hud.note.get_node("Slip")
	slip.get_node("Sign").text = tr("— June")
	if doc != Doc.RECORDING:
		_sound(preload("res://assets/audio/investigation/paper_turn.wav"))
	if doc == Doc.MEMO:
		slip.get_node("Message").text = tr("Cabinet latch seized again. Use the screwdriver from the red toolbox. The key for locker 7 is above the right delivery box in storage.")
	if doc < Doc.HANDOVER:
		return
	Records.show_record(shift.hud, doc)
	if doc == Doc.RECORDING:
		_playing = true
		_speak("road_echo.wav")
		_recording = create_tween()
		_recording.tween_method(media.seek,0.0,6.58,6.58)
	if doc in [Doc.BADGE,Doc.RECORDING]:
		slip.hide()
		media.show_item(doc==Doc.BADGE,voice.stream as AudioStreamWAV)


func stop_review() -> void:
	media.hide()
	if examining:
		examining.move_panel(false)
		examining = null
	if _playing:
		_recording.kill()
		voice.stop()
		voice.stream = null
		_playing = false
