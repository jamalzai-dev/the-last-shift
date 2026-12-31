"""Build a separate QA script from the existing input cases. Use in a diagnostic export only."""
from pathlib import Path
import re,sys
out = Path(sys.argv[1])
source = Path(__file__).parent
script = r'''extends Node
@onready var root: Window = get_tree().root
const Text := preload("res://scripts/narrative/shift_text.gd")
const Step := Text.Step
const Doc := Text.Document
const State := preload("res://scripts/survival/hunter.gd").Mode
const POWER := Vector3(10.1,1.3,-11.7)
const BREAKER := Vector3(7.29,1.51,-13.85)
const DESK := Vector3(8.83,0,.35)
var args := OS.get_cmdline_user_args()
var front: Node
var scene: Node3D
var player: CharacterBody3D
var cam: Camera3D
var ray: RayCast3D
var hud: CanvasLayer
var torch: SpotLight3D
var failures := 0
var shift: Node
var ui: CanvasLayer
var cue: AudioStreamPlayer3D
var search: Node
var wheels: Control
var journal: Control
var inquiry: Node
var director: Node3D
var visitor: Node3D
var game: Node3D
var ai: RefCounted
var unit: Node3D
var visits: Array[int] = []
var recording := false
var filming := false
var shot_ids := {}
var stamp := 0
var section := "powered"
var segments: Dictionary = {}
var peak_mem := 0.0
var last := 0
var dest := OS.get_executable_path().get_base_dir()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("run")

func run() -> void:
	var path := "res://scenes/levels/northline_final_review.tscn"
	print("RELEASE ",OS.has_feature("release")," ",path," ",RenderingServer.get_video_adapter_name())
	front = load(path).instantiate()
	front.store.path = "user://qa_executable.shift"
	front.prefs.path = "user://qa_executable.cfg"
	root.add_child(front)
	root.grab_focus()
	await ticks(35)
	check(front.page=="Home","main menu")
	await snap("home")
	if "continue" in args:
		check(front.snapshot.get("step")==Step.LEAVE,"checkpoint survived exit")
		front.continue_game()
	else:
		front.options("Sound")
		await snap("sound")
		front.home()
		front.new_game()
		if front.page=="Confirm": front.callback.call()
	await ticks(60)
	while front.busy: await ticks(1)
	scene=front.world
	player=scene.get_node("Player")
	shift=scene.get_node("Shift")
	cam=player.get_node("Head/CameraEffects/Camera3D")
	ray=shift.ray
	ui=shift.hud
	torch=cam.get_node("Flashlight")
	search=shift.search
	wheels=search.wheels
	journal=shift.journal
	inquiry=shift.investigation
	director=scene.get_node("Encounters")
	visitor=director.actor
	cue=scene.get_node("Audio/Cue")
	game=front.game
	ai=game.hunter
	ai.rng.seed=19
	director.pace.rng.seed=92
	unit=game.shelters[0]
	shift.objective_changed.connect(func(task: int) -> void: visits.append(task))
	check(ray.accepts_gameplay_input(),"native gameplay gate")
	print("STATE ",root.size," ",root.has_focus()," ",Input.mouse_mode," ",paused)
	await snap("game")
	if failures or "smoke" in args:
		quit(failures)
		return
	player.set_process_unhandled_input(false)
	if "continue" not in args:
		await press(KEY_ESCAPE)
		check(paused,"pause")
		await press(KEY_ESCAPE)
		check(not paused,"resume")
		RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
		RenderingServer.frame_post_draw.connect(meter)
		await routine()
		section="outage"
		await blackout()
		await evidence()
		await repair()
		print("HISTORY ",director.pace.history)
		check(not director.pace.history.is_empty(),"psychological encounters")
		await letter()
		await failure_loop()
		await evade()
		await stand(Vector3(-5.85,0,8.32),Vector3(-4.4,1.5,9.7))
		await ticks(160)
		await stand(Vector3(-4,0,-3.35),Vector3(-4,1,-5))
		check(shift.step==Step.CALLBACK,"stockroom")
		await use_at(8.83,.35,Vector3(8.24,1.15,2.09),"Answer the phone")
		await ticks(30)
		await press(KEY_ESCAPE)
		RenderingServer.frame_post_draw.disconnect(meter)
		numbers()
	check(shift.step==Step.LEAVE and game.resolved,"departure")
	await stand(Vector3(0,0,34.3),Vector3(0,1.36,20))
	await ticks(145)
	await snap("ending")
	await ticks(430)
	check(front.page=="Credits" and not front.game,"credits release world")
	await snap("credits")
	await press(KEY_ENTER)
	check(front.page=="Home","return to menu")
	if "continue" in args:
		front.launch({})
		await ticks(50)
		check(front.game.shift.step==Step.READ,"new shift after ending")
	print("DONE errors=",failures)
	front.exit_game()

func frame(id: String) -> void:
	if id in ["blackout","caller","wreck","restored_shop"]: await snap(id)

func snap(id: String) -> void:
	if "shots" not in args: return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest.path_join("release_"+id+".png"))==OK,id)
'''
for file, names in {
    'station_review':'check aim ticks key press stand walk_to blocked',
    'expanded_shift':'use_at until',
    'progression_review':'still routine circuits blackout inspect_record evidence collect_power_key repair',
    'survival_review':'verify_handoff letter failure_loop evade wait_out enter leave sprint shelter_run meter numbers',
}.items():
    text=(source/(file+'.gd')).read_text(encoding='utf8')
    for method in names.split():
        code=re.search(r'^func '+method+r'\(.*?(?=^func |\Z)',text,re.M|re.S)
        assert code, method
        script+='\n'+code[0].rstrip()+'\n'
script=re.sub(r'(?<!\.)\b(physics_frame|paused|quit|get_nodes_in_group)\b',r'get_tree().\1',script)
# Allow for slow submissions and log the natural disconnect.
script=script.replace('await until(Step.PROBE,470)', """var call_start := Time.get_ticks_usec()
	await until(Step.PROBE,1100)
	print("CALL remaining_ms ",(Time.get_ticks_usec()-call_start)/1000.0," line ",inquiry._line)""")
script=script.replace('"seated and shutter closed")','"seated and shutter closed")\n\tawait snap("hiding")')
out.write_text(script,encoding='utf8')
