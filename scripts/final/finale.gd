extends Node
## One last return to checkout. No sight test controls the ending.
signal completed
const Campaign := preload("res://scripts/final/campaign.gd")
const Step := Campaign.Step
const Doc := Campaign.Doc
const TAKE := preload("res://assets/audio/investigation/night_call.wav")
var store := Campaign.new()
var resume: Dictionary = {}
var restoring := true
var ending := false
var elapsed := 0.0
var phone: Interactable
var saved_docs := 0
var saved_clues := 0
var saved_vent := false
@onready var s: Node = $"../Shift"
@onready var game: Node3D = $"../Survival"
@onready var director: Node3D = $"../Encounters"


func _ready() -> void:
	get_parent().ready.connect(start,CONNECT_ONE_SHOT)
	phone = s.phone.get_node("Interactable")
	phone.interacted.connect(answer)
	s.objective_changed.connect(changed)
	$Ring.timeout.connect(ring)


func start() -> void:
	if not resume.is_empty(): store.restore(game,resume)
	remember()
	restoring = false
	game.menu.hint("Esc    /    Pause               F1    /    Settings",4)


func remember() -> void:
	saved_docs = s.documents.size()
	saved_clues = s.clues.size()
	saved_vent = s.search.screws.locked


func save_point() -> void:
	if restoring or s.step not in Campaign.STOPS: return
	remember()
	var ok := store.write(store.capture(game))
	if not ok: game.menu.hint("Checkpoint unavailable. Check free space.",5)
	elif not game.active and not s.player.shelter: game.menu.hint("Checkpoint saved",1.8)


func changed(step: int) -> void:
	if step==Step.CALLBACK:
		phone.enabled = true
		phone.action_text = tr("Answer the phone")
		ring()
		$Ring.start()
	if step in [Step.CALLBACK,Step.LEAVE]:
		director.finish("last call",true)
		director.set_physics_process(false)
		director.fx.stop()
	if step!=Step.READ: save_point()


func ring() -> void:
	s.audio.stop_cue()
	s._cue(&"ring",s.phone.position)


func answer(actor: CharacterBody3D) -> void:
	if actor!=s.player or s.step!=Step.CALLBACK or not phone.enabled: return
	$Ring.stop()
	s.audio.stop_cue()
	phone.enabled = false
	s.investigation.voice.stream = TAKE
	s.investigation.voice.play()
	if game.menu.captions.button_pressed: game.menu.hint("Caller    /    Hello? … NORTHLINE?",3.5)
	s.read_paper(Doc.SLIP)
	get_tree().create_timer(3.5,false).timeout.connect(stop_receiver)


func stop_receiver() -> void:
	if s.investigation.voice.stream==TAKE:
		s.investigation.voice.stop()
		s.hud.line("")


func _physics_process(delta: float) -> void:
	var on_call: bool = s.step==Step.CALLBACK and s.investigation.voice.playing
	game.menu.message.visible = on_call or not (s.journal.visible or s.hud.note.visible or s.search.wheels.visible or s.hud.speech.visible)
	if ending:
		roll_credits(delta)
		return
	if game.active or game.failing or s.player.shelter or s.player.seating or s.player.controls_suspended: return
	if s.step in Campaign.STOPS and s.step!=Step.READ and (saved_docs!=s.documents.size() or saved_clues!=s.clues.size() or saved_vent!=s.search.screws.locked):
		save_point()
	if s.step!=Step.LEAVE or not s.ray.accepts_gameplay_input(): return
	if s.player.position.z<33.35: return
	ending = true
	s.hud.dismiss_objective()
	s.ray.gameplay_input_enabled = false
	s.player.get_node("GameplayHUD").hide()
	game.menu.hint("")
	s.set_process_input(false)
	game.set_physics_process(false)
	s.player.look_only = true
	# Keep mouse look available until blackout, without steering the player's view.
	var point := Vector3(0,0,23.1)
	director.actor.place(Transform3D(Basis(Vector3.UP,atan2(s.player.position.x,s.player.position.z-point.z)),point),16)
	director.poses.sample("observer")
	director.actor.opacity(0.0)


func roll_credits(delta: float) -> void:
	var prior := elapsed
	elapsed += delta
	if prior<1.0:
		director.actor.opacity(smoothstep(0,1,elapsed))
	if prior<1.4 and elapsed>=1.4:
		s.investigation.voice.stream = TAKE
		s.investigation.voice.play(4.4)
		s.hud.line(tr("I can see the lights."))
	if prior<4.52 and elapsed>=4.52: s.hud.line(tr("I’m almost there."))
	if prior<6.8 and elapsed>=6.8:
		s.investigation.voice.stop()
		s.hud.line("")
	game.menu.shade.color.a = smoothstep(6.1,8.6,elapsed)
	if elapsed>=9.0:
		set_physics_process(false)
		completed.emit()
