extends RefCounted
## Keep the existing planted lower-body rig. Contact phase is driven by actual travel.
var actor: Node3D
var rig: Skeleton3D
var poses: RefCounted
var body: CharacterBody3D
var finished_rig := false
var running := 0.0
var reaching := 0.0
var step := 0.0
var weight := 0.0
var player: AudioStreamPlayer3D
var breath: AudioStreamPlayer3D
var cue: AudioStreamPlayer3D
var next_breath := 0.0
var sound_index := 0
const SOLES := [preload("res://assets/audio/concrete3.wav"),preload("res://assets/audio/concrete1.wav"),
	preload("res://assets/audio/wet2.wav"),preload("res://assets/audio/wet4.wav")]


func bind(host: Node) -> void:
	finished_rig = host.get_parent().has_node("Finale")
	actor = host.director.actor
	poses = host.director.poses
	rig = poses.rig
	body = host.body
	player = speaker(.14)
	breath = speaker(1.48)
	cue = speaker(1.27)
	breath.stream = preload("res://assets/audio/ward/inhale.wav")
	breath.pitch_scale = .78
	breath.volume_db = -9


func speaker(h: float) -> AudioStreamPlayer3D:
	var s := AudioStreamPlayer3D.new()
	body.add_child(s)
	s.bus = &"Horror"
	s.position.y = h
	s.unit_size = 3.8
	s.max_distance = 24
	s.max_db = -3
	return s


func accent(stream: AudioStream, volume := -6.0, pitch := 1.0) -> void:
	cue.stream = stream
	cue.volume_db = volume
	cue.pitch_scale = pitch
	cue.play()


func present(delta: float, metres: float, motion: String, age: float) -> void:
	var p := body.global_position
	var outside := p.x>10.1 or p.z>9.65
	actor.coat.layers = 16 if outside else (4 if p.z> -4.6 else (8 if p.x<5 else (128 if p.z> -9.2 else 2)))
	actor.global_transform = body.global_transform
	var fast := motion=="pursue"
	running = move_toward(running,1.0 if fast else 0.0,delta*5.5)
	reaching = move_toward(reaching,1.0 if motion in ["touch","inspect","capture"] else 0.0,delta*4)
	var old := floori(step)
	step += metres/(lerpf(.65,.94,running) if finished_rig else (.94 if fast else .65))
	weight = move_toward(weight,1.0 if metres>.003 else 0.0,delta*6)
	if floori(step)!=old:
		sound_index = 1-sound_index
		player.stream = SOLES[sound_index+(2 if outside else 0)]
		player.volume_db = -3 if fast else -6
		player.pitch_scale = .79+.06*sound_index
		player.play()
	next_breath -= delta
	if next_breath<=0 and motion!="capture":
		next_breath = 2.4 if fast else 3.6
		breath.play()
	pose(motion,age,step,weight)


func pose(motion: String, age: float, phase: float, blend: float) -> void:
	poses.sample("observer")
	var run := motion=="pursue"
	var reach := motion in ["touch","inspect","capture"]
	var swing := cos(phase*PI)*blend
	var lean := .145 if run else 0.0
	if reach: lean = .19*smoothstep(0,.47,age)
	if finished_rig:
		# Constant support speed through mid-stance, eased reversals at contact.
		swing = lerpf(swing,(1.0-2.0*pingpong(phase,1.0))*blend,.76)
		lean = lerpf(.145*running,.19,reaching)
	poses._rotate("lumbar",Basis(Vector3.RIGHT,lean))
	var scan := sin(age*2.4)*.58 if motion in ["search","inspect"] else .035*sin(age*3.2)
	poses._rotate("neck",Basis(Vector3.UP,scan))
	if motion=="capture":
		poses._rotate("head",Basis(Vector3.BACK,.6*smoothstep(0,.24,age)))
	var stride := .52 if run else .365
	if finished_rig: stride = lerpf(.365,.52,running)
	for signum in [-1,1]:
		var key := str(signum)
		var gait: float = signum*swing*stride
		var lift := maxf(0,signum*sin(phase*PI))*blend*(.53 if run else .29)
		# Upper and lower leg counter-rotate for toe clearance during swing.
		poses._rotate("leg"+key,Basis(Vector3.BACK,-signum*.14)*Basis(Vector3.RIGHT,-gait-lift*.46))
		poses._rotate("shin"+key,Basis(Vector3.RIGHT,lift))
		poses._rotate("sole"+key,Basis(Vector3.RIGHT,gait-lift*.54))
		var arm := gait*.65
		if reach and signum==1: arm = -1.04*smoothstep(0,.47,age)
		if finished_rig:
			arm = lerpf(gait*.51,-.84,reaching if signum==1 else 0.0)
			poses._rotate("lo"+key,Basis(Vector3.RIGHT,-.22*running))
		poses._rotate("up"+key,Basis(Vector3.BACK,-signum*(.255 if finished_rig else .14))*Basis(Vector3.RIGHT,arm))
	# Sink the root relative to the supporting sole, never the collision body.
	var left := rig.get_bone_global_pose(poses.bones["sole1"]).origin.y
	var right := rig.get_bone_global_pose(poses.bones["sole-1"]).origin.y
	actor.get_node("Model").position.y = .11-minf(left,right)


func release() -> void:
	for s: AudioStreamPlayer3D in [player,breath,cue]: s.stop()
	next_breath = 0
	running = 0
	reaching = 0
	step = 0
	weight = 0
	actor.get_node("Model").position = Vector3.ZERO
	actor.disappear()
