extends "res://scripts/narrative/encounters.gd"
## Candidate replaces the legacy callback. Only the destination rectangles advance the shift.
const Library := preload("res://scripts/horror/library.gd")
enum State { QUIET, SCHEDULED, ARMED, PRESENT, DETECTED, LEAVING, COOLDOWN }

@export_group("Encounter pacing")
@export var run_seed := 0
@export_range(0,12) var appearance_limit := 8
@export_range(0,3) var major_limit := 2
@export_range(0,10) var sound_limit := 5
@export_range(30,180) var major_cooldown := 85.0
@export var quiet_range := Vector2(13,26)
@export var opening_quiet := 24.0
@export var outage_quiet := 11.0
@export var restoration_quiet := 6.0
@export var minimum_travel := 2.4
@export_group("Comfort")
@export var reduced_flashing := false
@export var quiet_stings := false
@export_group("Developer")
@export var diagnostics := false

var sight := preload("res://scripts/horror/sight.gd").new()
var poses := preload("res://scripts/horror/poses.gd").new()
var fx := preload("res://scripts/horror/effects.gd").new()
var pace := preload("res://scripts/horror/pacing.gd").new()
var state := State.QUIET
var current: Library.Event
var site := ""
var style := ""
var location: Transform3D
var exposed := 0
var first_seen := -1.0
var reveal := 0.0
var missing := 0.0
var peripheral := 0.0
var leaving := 0.0
var recent_vehicle := 0.0
var protection := 0.0
var ledger: Array[String] = []
var _manual := false
var _gate := false
var _moving_time := 0.0



func _ready() -> void:
	# Deliberately bypass the legacy objective signal and its three compulsory marks.
	sight.bind(shift)
	poses.bind(actor)
	fx.bind(self)
	pace.bind(self)
	actor.disappear()
	shift.objective_changed.connect(_changed)
	set_physics_process(true)
	log_event("seed "+str(pace.rng.seed))


func log_event(reason: String) -> void:
	if not diagnostics: return
	var entry := "%.2f %s %s %s %s %s %s seen=%.3f hold=%.3f cooldown=%.1f %s" % [
		pace.now,Step.keys()[shift.step],pace.current_zone,State.keys()[state],
		current.id if current else "-",site,style,first_seen,reveal,maxf(0,pace.next-pace.now),reason]
	if ledger.size()>=100: ledger.pop_front()
	ledger.append(entry)
	print("WARD ",entry)


func _changed(task: int) -> void:
	if task in [Step.BRING,Step.FIND,Step.TOOL,Step.MESSAGE,Step.PROBE,Step.WINDOW]:
		protection = maxf(protection,2.1)
	if current and (Library.phase(shift)==Library.LOCK or protection>0):
		finish("story change",true)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"interact") and shift.ray.target and shift.ray.accepts_gameplay_input():
		if shift.ray.target.get_parent().name=="Search":
			recent_vehicle = 8.5
		protection = maxf(protection,1.25)


func _notification(what: int) -> void:
	if what==NOTIFICATION_PAUSED and is_node_ready():
		if current: finish("pause",true)
		fx.stop()


func _exit_tree() -> void:
	if is_instance_valid(fx.source) and fx.source.is_inside_tree():
		fx.stop()


func _route(delta: float) -> void:
	var p: Vector3 = shift.player.global_position
	var floor_pos := Vector2(p.x,p.z)
	if shift.step==Step.WINDOW:
		if window_zone.has_point(floor_pos): _window_delay = maxf(_window_delay,0)
		if _window_delay>=0:
			_window_delay += delta
			if _window_delay>2.2 or p.z<2.4: shift.reach(Step.WINDOW)
	elif shift.step==Step.RETURN and stockroom_zone.has_point(floor_pos):
		shift.reach(Step.RETURN)


func _physics_process(delta: float) -> void:
	var blocked: bool = not shift.ray.accepts_gameplay_input() or shift.hud.note.visible or shift.journal.visible or shift.search.wheels.visible
	if blocked:
		if current: finish("modal",true)
		if fx.tail>0: fx.stop()
		_gate = true
		return
	if _gate:
		protection = maxf(protection,1.1)
		_gate = false
	recent_vehicle = maxf(0,recent_vehicle-delta)
	protection = maxf(0,protection-delta)
	_route(delta)
	pace.update(delta)
	if fx.tail>0: fx.tail = maxf(0,fx.tail-delta)
	if pace.stage==Library.LOCK or protection>0:
		if current: finish("protected",true)
		if fx.tail>0: fx.stop()
		return
	if current:
		_tick(delta)
	elif not _manual:
		if pace.now>=pace.next: state = State.QUIET
		pace.select()


func _reject(why: String) -> bool:
	log_event("rejected "+why)
	current = null
	state = State.QUIET
	return false


func schedule(e: Library.Event, mark: String, pose: String, override_at := Vector3.INF) -> bool:
	if current or protection>0 or not shift.ray.accepts_gameplay_input(): return false
	state = State.SCHEDULED
	current = e
	site = mark
	style = pose
	first_seen = -1
	reveal = 0
	_elapsed = 0
	_look = 0
	missing = 0
	peripheral = 0
	leaving = 0
	_moving_time = 0
	log_event("scheduled")
	var player_pos: Vector3 = shift.player.global_position
	var p: Vector3 = pace.slots.get(mark,Vector3.INF)
	if override_at!=Vector3.INF: p = override_at
	elif e.sight=="rear":
		var rear := camera.global_basis.z.slide(Vector3.UP).normalized()
		p = player_pos+rear.rotated(Vector3.UP,pace.rng.randf_range(-.35,.35))*pace.rng.randf_range(e.distance.x+.06,e.distance.y-.02)
		p.y = 0
	if not p.is_finite(): return _reject("no mark")
	var distance := p.distance_to(player_pos)
	if distance<e.distance.x or distance>e.distance.y+.01: return _reject("distance")
	var facing := (player_pos-p).slide(Vector3.UP)
	if pose=="cross":
		facing = (Vector3.ZERO-p).slide(Vector3.UP) if e.id=="echo" else Vector3(0,0,-1)
	if e.sight=="port": facing = Vector3.BACK
	if e.sight=="partial" and e.id=="shelf":
		facing = Vector3.BACK if facing.z>0 else Vector3.FORWARD
	location = Transform3D(Basis(Vector3.UP,atan2(facing.x,facing.z)),p)
	if e.sight!="sound":
		if not sight.clear(location,pose): return _reject(sight.rejection)
		if not sight.outside(location,pose): return _reject("inside camera")
		if e.sight=="memory" and pace.now-pace.looked.get(mark,-100.0)>22: return _reject("unseen site")
		if e.sight=="port" and not _closed(): return _reject("open door")
		if e.sight=="beam" and (not shift.investigation.outage or shift.investigation.restored): return _reject("powered")
		if e.sight=="rear" and not sight.path(camera.global_position,p+Vector3.UP*1.5): return _reject("behind wall")
		if e.sight!="rear":
			actor.global_transform = location
			poses.sample(style)
			var available := 0
			for point in poses.points():
				if sight.path(camera.global_position,point) and (e.sight not in ["port","pane"] or sight.through==e.sight):
					available += 1
			actor.disappear()
			if available<2: return _reject("occluded")
			if e.sight=="partial" and available>=10: return _reject("no edge")
	elif e.id=="broadcast" and (not fx.tv.is_processing() or not shift.investigation.restored):
		return _reject("no supply")
	state = State.ARMED
	log_event("validated")
	_manifest()
	return true


func _closed() -> bool:
	return $"../Shop/StorageDoor".state==0 and $"../Shop/StorageDoorRight".state==0


func _manifest() -> void:
	var p := location.origin
	state = State.PRESENT
	var cue := current.cue
	if current.id=="broadcast":
		fx.broadcast()
	else:
		if current.sight!="sound":
			var layer := 16
			if absf(p.x)<10.1 and p.z<9.7:
				layer = 4 if p.z> -4.6 else (8 if p.x<5 else 128)
			actor.place(location,layer)
			poses.sample(style)
		if cue=="random": cue = fx.SUBTLE[pace.rng.randi_range(0,fx.SUBTLE.size()-1)]
		if current.id=="companion" or current.id=="presence" or pace.rng.randf()<.63:
			fx.play(cue,p+Vector3.UP*(.17 if cue=="treads" else 1.44))
	log_event("manifest")


func _tick(delta: float) -> void:
	_elapsed += delta
	if current.sight=="sound":
		fx.tune(_elapsed)
		if _elapsed>=current.hold: finish("played")
		return
	if current.sight=="port" and not _closed():
		finish("leaf opened",true)
		return
	var player_pos: Vector3 = shift.player.global_position
	var d := player_pos.distance_to(actor.global_position)
	var near := 1.09 if current.sight=="rear" else 1.24
	if sight.overlaps(location,style) or d<near or d>current.distance.y+(2.6 if current.sight=="rear" else 5.0):
		finish("player moved",true)
		return
	if state==State.LEAVING:
		_leave(delta)
		return
	var result := sight.inspect(poses.points(),current.sight)
	exposed = result.count
	var seen: bool = result.upper and (result.count>=2 or current.sight in ["port","partial"])
	if state==State.PRESENT:
		if current.sight=="partial" and result.exposed==10:
			finish("lost cover",true)
			return
		if current.sight=="beam":
			seen = seen and result.lit
		if current.sight=="rear":
			peripheral = peripheral+delta if result.upper else 0.0
			seen = seen and (result.center or result.count>=4 or peripheral>=.18)
		_look = _look+delta if seen else maxf(0,_look-2*delta)
		if _look>=.028 or (seen and result.center and current.sight=="rear"):
			state = State.DETECTED
			first_seen = _elapsed
			if current.intensity==3: fx.play("impact",location.origin+Vector3.UP*1.4)
			log_event("recognized "+str(exposed))
		elif _elapsed>=current.timeout:
			finish("missed",true)
		elif current.sight=="beam" and result.upper and not seen:
			missing += delta
			if missing>.82: finish("unlit",true)
		return
	reveal += delta
	missing = 0.0 if result.upper else missing+delta
	if style=="snap": poses.sample(style,reveal)
	if style=="cross":
		_moving_time = minf(.7,reveal)
		poses.sample(style,_moving_time)
		actor.global_transform = location.translated_local(Vector3.BACK*_moving_time*.52)
	if missing>.071:
		finish("occluded")
	elif reveal>=current.hold:
		state = State.LEAVING
		if current.exit=="dip": fx.dip(location.origin+Vector3.UP)
		_leave(delta)


func _leave(delta: float) -> void:
	leaving += delta
	match current.exit:
		"fade","withdraw":
			var t := smoothstep(0,.18,leaving)
			if current.exit=="withdraw": poses.sample(style,0,t)
			actor.opacity(1.0-t)
			if t<1: return
		"dip":
			fx.update_dip(leaving/.36)
			if leaving>=.15 and actor.visible: actor.disappear()
			if leaving<.36: return
	finish(current.exit)


func finish(reason: String, cancel := false) -> void:
	if not current: return
	actor.disappear()
	fx.stop(not cancel)
	pace.finish(current,site)
	state = State.COOLDOWN
	log_event(("cancel " if cancel else "complete ")+reason+" history="+str(pace.history))
	current = null
