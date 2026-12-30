extends RefCounted
## One short spatial voice on the existing Horror bus. The receiver keeps its live clock.
const SOUNDS := {
	"joint": preload("res://assets/audio/ward/joint.wav"),
	"treads": preload("res://assets/audio/ward/treads.wav"),
	"inhale": preload("res://assets/audio/ward/inhale.wav"),
	"bracket": preload("res://assets/audio/ward/bracket.wav"),
	"hiss": preload("res://assets/audio/ward/hiss.wav"),
	"line": preload("res://assets/audio/ward/line.wav"),
	"carrier": preload("res://assets/audio/ward/carrier.wav"),
	"impact": preload("res://assets/audio/ward/impact.wav")
}
const SUBTLE := ["joint","treads","bracket","hiss","line","inhale"]
var source := AudioStreamPlayer3D.new()
var tv: AudioStreamPlayer3D
var panel: MeshInstance3D
var interference: ShaderMaterial
var normal_gain: float
var lamp: Light3D
var energy: float
var candidate: Node3D
var caption := false
var tail := 0.0


func bind(host: Node3D) -> void:
	candidate = host
	source.name = "Trace"
	source.bus = &"Horror"
	source.unit_size = 2.6
	source.max_distance = 17
	source.max_db = -3
	host.add_child(source)
	tv = host.get_node("../Shop/Television")
	panel = tv.get_child(0)
	interference = tv.screen.duplicate()


func play(id: String, location: Vector3) -> void:
	if id.is_empty(): return
	source.stop()
	source.global_position = location
	source.stream = SOUNDS[id]
	var outside := location.x>10.1 or location.z>9.7
	source.volume_db = -8.0 if outside else -10.0
	if id=="impact":
		source.volume_db = -15 if candidate.quiet_stings else -5
		tail = 1.18
	elif id=="carrier":
		source.volume_db = -4
	elif id=="inhale":
		source.volume_db = -7
	if AudioServer.get_driver_name()!="Dummy" or not Engine.get_write_movie_path().is_empty():
		source.play()


func broadcast() -> void:
	normal_gain = tv.volume_db
	tv.volume_db = -36
	panel.material_override = interference
	interference.set_shader_parameter("phase",8.59 if candidate.reduced_flashing else 8.67)
	caption = true
	candidate.shift.hud.line(tr("[TV interference]  I can see the lights."))
	play("carrier",tv.global_position)


func tune(t: float) -> void:
	if not caption: return
	var phase := 8.572 if candidate.reduced_flashing else 8.575+.062*absf(cos(t*1.7))
	interference.set_shader_parameter("phase",phase)


func dip(location: Vector3) -> void:
	if candidate.reduced_flashing or not candidate.shift.investigation.restored: return
	var nearest := 5.5
	for light: Node in candidate.get_tree().get_nodes_in_group("main_shop"):
		if light is Light3D and light.is_visible_in_tree() and candidate.shift.station.is_ancestor_of(light):
			var dist := location.distance_to(light.global_position)
			if dist<nearest:
				lamp = light
				energy = light.light_energy
				nearest = dist


func update_dip(t: float) -> void:
	if is_instance_valid(lamp):
		lamp.light_energy = energy*(1.0-.84*pow(sin(PI*clampf(t,0,1)),2))


func stop(allow_tail := false) -> void:
	if not allow_tail or tail<=0.0:
		source.stop()
		tail = 0
	if is_instance_valid(lamp):
		lamp.light_energy = energy
		lamp = null
	if caption:
		if is_instance_valid(tv) and is_instance_valid(panel):
			tv.volume_db = normal_gain
			panel.material_override = tv.screen
		if is_instance_valid(candidate.shift.hud) and candidate.shift.step!=candidate.Step.LISTEN:
			candidate.shift.hud.line("")
		caption = false
