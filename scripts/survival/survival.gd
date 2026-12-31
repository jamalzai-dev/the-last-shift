extends Node3D
## Exclusive owner of the single Visitor between the restored letter and the window.
const Text := preload("res://scripts/narrative/shift_text.gd")
const Refuge := preload("res://scripts/survival/refuge.gd")
const Hunter := preload("res://scripts/survival/hunter.gd")
const MARKS := [Vector3(1.2,0,-2.85),Vector3(.05,0,3.25),Vector3(3.18,0,-2.86),
	Vector3(-5.85,0,6.8),Vector3(-4,0,-7.34),Vector3(0,0,12)]
@export_range(1,2,.05) var stalk_speed := 1.58
@export_range(3,4.4,.05) var chase_speed := 4.04
@export_range(.9,1.2,.01) var reach := 1.12
@export_range(3,10,.1) var warning_seconds := 5.0
@export_range(.3,2,.05) var lose_after := .65
@export_range(1,10,.1) var memory_seconds := 4.0
@export var search_seconds := Vector2(16,24)
@export_range(3,12,.5) var search_radius := 5.5
@export_range(90,150) var recovery := 110.0
var motor := preload("res://scripts/survival/motor.gd").new()
var hunter := Hunter.new()
var checkpoint := preload("res://scripts/survival/checkpoint.gd").new()
var hiding := preload("res://scripts/survival/hiding.gd").new()
var menu := preload("res://scripts/survival/overlay.gd").new()
var shelters: Array[Refuge] = []
var compartments: Array[Node] = []
var breathing := AudioStreamPlayer.new()
var breath_in := 0.0
var active := false
var resolved := false
var failing := false
var pending := false
var retry_pending := false
var retries := 0
var guided := false
var exhausted := false
@onready var director: Node3D = $"../Encounters"
@onready var shift: Node = $"../Shift"
@onready var player: CharacterBody3D = $"../Player"
@onready var body: CharacterBody3D = $Body
@onready var stock: ElectricalSwitch = $"../Storage/Switch"
@onready var utility: ElectricalSwitch = $"../Utility/Switch"


func _ready() -> void:
	for i in 2:
		var unit := Refuge.new()
		unit.name = "Locker" if i==0 else "Cabinet"
		add_child(unit)
		unit.install(self,i)
		shelters.append(unit)
	for prop: Node in shift.investigation.field.evidence.values():
		if prop.has_method("move_panel"): compartments.append(prop)
	player.collision_mask |= 8
	motor.bind(self)
	hunter.bind(self)
	hiding.game = self
	hiding.player = player
	menu.persistence = not get_parent().has_node("Finale")
	add_child(menu)
	menu.bind(self)
	if not menu.persistence:
		menu.set_process_input(false)
	add_child(breathing)
	breathing.bus = &"Horror"
	breathing.stream = preload("res://assets/audio/ward/inhale.wav")
	shift.objective_changed.connect(_objective)
	menu.hint("F1    /    Comfort settings",4)


func _objective(task: int) -> void:
	if active or resolved or task!=Text.Step.WINDOW: return
	if not shift.investigation.restored or Text.Document.MESSAGE not in shift.documents: return
	active = true
	director.finish("handover",true)
	director.fx.stop()
	director.set_physics_process(false)
	director.set_process_input(false)
	checkpoint.save(self)
	pending = true
	shift._show_task()


func begin() -> void:
	pending = false
	if motor.nav.enabled:
		for p: Vector3 in MARKS:
			if p.distance_to(player.position)<6: continue
			var at := Transform3D(Basis.looking_at(p.direction_to(Hunter.VENT),Vector3.UP,true),p)
			if director.sight.outside(at,"observer") and director.sight.clear(at,"observer"):
				hunter.begin(p,retries>0)
				return
	push_warning("No safe manifestation mark or missing walkable floor. Returning chapter control.")
	escape()


func protected() -> bool:
	return player.controls_suspended or shift.hud.note.visible or shift.journal.visible or shift.search.wheels.visible or not shift.ray.has_control_focus() or (not player.shelter and not shift.ray.gameplay_input_enabled)


func enter_refuge(unit: Refuge) -> void:
	if not failing and unit in shelters: hiding.begin(unit,true)


func _input(event: InputEvent) -> void:
	if player.shelter and not player.seating and not failing and not protected() and event.is_action_pressed("interact"):
		hiding.exit_requested = true
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if retry_pending: recover()
	if failing:
		if not menu.failure.visible: hunter.tick(delta)
		return
	if protected(): return
	if pending: begin()
	hiding.update(delta)
	if active:
		hunter.tick(delta)
		if hunter.now>7.8 and not guided:
			if not player.shelter: menu.hint("Hold Ctrl to crouch. Use E at a locker to hide.",4)
			guided = true
	exertion(delta)


func exertion(delta: float) -> void:
	if exhausted!=player.spent:
		exhausted = player.spent
		if not player.shelter: menu.hint("Catch your breath." if exhausted else "Ready to run.",1.8)
	breath_in -= delta
	if breath_in<=0 and (player.reserve<.46 or player.shelter):
		breathing.volume_db = -22 if player.shelter else -14
		breathing.pitch_scale = 1.1 if player.shelter else 1.32
		breathing.play()
		breath_in = 4.1 if player.shelter else 1.8


func caught() -> void:
	failing = true
	breathing.stop()
	shift.hud.dismiss_objective()
	menu.hint("")
	shift._suspend()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func fade_out(seconds: float) -> void:
	menu.shade.color.a = smoothstep(.14,.73,seconds)
	if seconds<1.15: return
	motor.stop()
	menu.failure.show()
	menu.retry.grab_focus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func choose() -> bool:
	if not failing or not menu.failure.visible: return false
	menu.failure.hide()
	return true


func restart() -> void:
	if choose(): get_tree().call_deferred("reload_current_scene")


func retry() -> void:
	if choose(): retry_pending = true


func recover() -> void:
	retry_pending = false
	retries+=1
	hunter.cancel()
	hiding.reset()
	shift._restore()
	shift.ray.gameplay_input_enabled = true
	checkpoint.restore(self)
	exhausted = false
	failing = false
	pending = true
	menu.shade.color.a = 0
	shift._show_task("Power restored")


func escape() -> void:
	hunter.cancel()
	active = false
	resolved = true
	director.pace.next = director.pace.now+recovery
	director._window_delay = -1
	director.set_process_input(true)
	director.set_physics_process(true)
	shift._show_task("Footsteps fade")
	if get_parent().has_node("Finale"): $"../Finale".save_point()
	breathing.volume_db = -15
	breathing.pitch_scale = .93
	breathing.play()
