extends RefCounted
## Knowledge is written by the senses only. Search destinations never read occupancy.
enum Mode { DORMANT, MANIFEST, STALK, INVESTIGATE, PURSUE, SEARCH, INSPECT, CAPTURE, WITHDRAW }
const IMPACT := preload("res://assets/audio/ward/impact.wav")
const SNAP := preload("res://assets/audio/ward/joint.wav")
const VENT := Vector3(8.83,0,.35)
const RETREAT := [Vector3(-6,0,-11),Vector3(19,0,8),Vector3(-6,0,7),Vector3(7,0,-12)]
var game: Node3D
var player: CharacterBody3D
var body: CharacterBody3D
var motor: RefCounted
var sight: RefCounted
var rng := RandomNumberGenerator.new()
var state := Mode.DORMANT
var age := 0.0
var now := 0.0
var grace := 0.0
var attention := 0.0
var sample_in := 0.0
var lost := 0.0
var last_seen := Vector3.INF
var heard := Vector3.INF
var category := ""
var expires := 0.0
var goal := Vector3.ZERO
var centre := Vector3.ZERO
var end_search := 0.0
var wait := 0.0
var strike := 0.0
var known: Node3D
var checking: Node3D
var inspected := false
var history: Array[String] = []
var retreat := 0
var high_ground_time := 0.0
var failed_goal := Vector3.INF
var avoid_until := 0.0
var cost_us := 0
var worst_us := 0
var ticks := 0


func bind(host: Node3D) -> void:
	game = host
	body = game.body
	player = game.player
	motor = game.motor
	sight = game.director.sight
	rng.randomize()
	player.get_node("Footsteps").stepped.connect(_foot)
	for door: Node3D in sight.doors:
		door.component.interacted.connect(_loud.bind(door,"door"))
	for compartment in game.compartments:
		compartment.handle.interacted.connect(_loud.bind(compartment,"cargo"))


func _loud(_actor: CharacterBody3D, source: Node3D, kind: String) -> void:
	hear(source.global_position,12,kind)


func _foot(_surface: Variant, _clip: Variant) -> void:
	if player.low: hear(player.position,1.65,"soft")
	elif player.sprinting: hear(player.position,14,"run")
	else: hear(player.position,5.6,"step")


func hear(p: Vector3, radius: float, kind: String) -> void:
	if state in [Mode.DORMANT,Mode.CAPTURE] or known: return
	var dist := body.position.distance_to(p)
	if dist>radius: return
	if not sight.path(eye(),p+Vector3.UP): radius *= .48
	if exterior(body.position)!=exterior(p): radius *= .76
	if dist>radius: return
	var error := rng.randf_range(.38,1.1)
	heard = p+Vector3.RIGHT.rotated(Vector3.UP,rng.randf()*TAU)*error
	category = kind
	expires = now+game.memory_seconds


func exterior(p: Vector3) -> bool:
	return absf(p.x)>10.1 or p.z>9.65 or p.z< -14.4


func eye() -> Vector3:
	return body.position+Vector3.UP*1.74


func exposure() -> float:
	var p := player.position
	var offset := (p-body.position).slide(Vector3.UP)
	var d := offset.length()
	var lit: bool = sight.illuminated(eye())
	if d>(24 if lit else 19): return 0
	if d>.96 and offset.normalized().dot(body.basis.z)<(.29 if lit else .5): return 0
	var face: float = player.head.position.y
	var samples := 0
	for h: float in [face,face*.72,face*.43]:
		if sight.path(eye(),p+Vector3.UP*h): samples+=1
	if not samples: return 0
	var factor := 1.0 if not exterior(p) else .73
	if p.z< -4.6 and p.x<5 and not game.stock.powered: factor = .58
	if player.low: factor *= .67
	if lit: factor = 1.28
	return (2.9 if d<2.1 else 1.72)*factor*(samples/3.0)*clampf(1.38-d*.05,.58,1)


func sense(delta: float) -> void:
	if state==Mode.INSPECT and known and known==player.shelter and wait>1.35: return
	# The bank is steeper than the sampled ground. Investigate the last approach,
	# then finish a single search instead of repeatedly targeting the slope.
	if game.get_parent().has_node("Finale") and player.position.x>26.2 and player.position.y>.18 and player.position.z>12 and player.position.z<30:
		high_ground_time += delta
		if high_ground_time>=3.0:
			if state in [Mode.PURSUE,Mode.INVESTIGATE,Mode.STALK]:
				search(body.position)
			heard = Vector3.INF
			attention = 0
			return
	else:
		high_ground_time = 0.0
	var evidence := exposure()
	var seen := evidence>0
	if seen and now<avoid_until and player.position.distance_to(failed_goal)<1.4 and body.position.distance_to(player.position)>game.reach:
		seen = false
	attention = clampf(attention+delta*(evidence if seen else -1.14),0,1)
	if seen and player.shelter and game.hiding.entering and attention>=.32 and game.hiding.time>=.36:
		known = player.shelter
	if seen and (attention>=1 or state==Mode.PURSUE):
		lost = 0
		last_seen = player.position
		heard = Vector3.INF
		if state!=Mode.PURSUE: change(Mode.PURSUE)
	elif state==Mode.PURSUE:
		lost+=delta
		if lost>=game.lose_after:
			if known: inspect(known)
			else: investigate(last_seen)
	elif known and state!=Mode.INSPECT and not seen:
		inspect(known)
	if now>=expires: heard = Vector3.INF
	if heard!=Vector3.INF and not known and state not in [Mode.PURSUE,Mode.MANIFEST]:
		if state!=Mode.INVESTIGATE or goal.distance_to(heard)>1.1:
			investigate(heard)
		heard = Vector3.INF


func change(next: Mode) -> void:
	if next==state: return
	if state==Mode.INSPECT and next!=Mode.CAPTURE:
		if checking and checking.open>0 and not player.seating: checking.lift(0)
		checking = null
	# Finish a committed threshold crossing before responding to another stimulus.
	if not motor.nav.entering or next in [Mode.DORMANT,Mode.CAPTURE,Mode.MANIFEST]:
		motor.nav.reset()
	state = next
	age = 0
	strike = 0
	wait = 0
	if history.size()>=64: history.pop_front()
	history.append("%.2f "%now+Mode.keys()[state])
	if next==Mode.PURSUE:
		motor.gait.accent(SNAP,-15 if game.director.quiet_stings else -5,.81)
	elif next==Mode.CAPTURE:
		motor.gait.player.stop()
		motor.gait.breath.stop()
		motor.gait.accent(IMPACT,-16 if game.director.quiet_stings else -5,.68)
		game.caught()


func begin(at: Vector3, retry: bool) -> void:
	now = 0
	high_ground_time = 0
	avoid_until = 0
	attention = 0
	lost = 0
	sample_in = 0
	known = null
	checking = null
	heard = Vector3.INF
	last_seen = Vector3.INF
	expires = 0
	inspected = false
	history.clear()
	grace = game.warning_seconds+(2.5 if retry else 0.0)
	motor.start(at,VENT)
	change(Mode.MANIFEST)
	motor.gait.accent(preload("res://assets/audio/ward/bracket.wav"),-14 if game.director.quiet_stings else -4,.69)


func cancel() -> void:
	change(Mode.DORMANT)
	motor.stop()
	known = null
	checking = null


func investigate(p: Vector3) -> void:
	change(Mode.INVESTIGATE)
	age = 0
	goal = p


func search(p: Vector3) -> void:
	change(Mode.SEARCH)
	centre = p
	end_search = now+rng.randf_range(game.search_seconds.x,game.search_seconds.y)
	inspected = false
	next_corner()


func next_corner() -> void:
	if not motor.nav.entering: motor.nav.reset()
	goal = centre+Vector3.RIGHT.rotated(Vector3.UP,rng.randf()*TAU)*rng.randf_range(2,game.search_radius)
	wait = rng.randf_range(1,2.6)


func inspect(unit: Node3D) -> void:
	change(Mode.INSPECT)
	checking = unit
	inspected = true
	goal = unit.approach


func can_strike() -> bool:
	if state not in [Mode.PURSUE,Mode.INSPECT] or now<grace or game.protected(): return false
	if state==Mode.INSPECT and (not known or known!=player.shelter or known.open<.99): return false
	if state==Mode.PURSUE and (lost>0 or last_seen==Vector3.INF): return false
	var offset := player.position-body.position
	if offset.length()>game.reach or offset.normalized().dot(body.basis.z)<.32: return false
	return clear_reach(player.position+Vector3.UP*player.head.position.y*.84)


func clear_reach(target: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(eye(),target,3,[player.get_rid()])
	return sight.space.intersect_ray(ray).is_empty()


func attack(delta: float) -> void:
	strike = strike+delta if can_strike() else 0.0
	if strike>.29: change(Mode.CAPTURE)


func tick(delta: float) -> void:
	var start := Time.get_ticks_usec()
	now+=delta
	age+=delta
	sample_in-=delta
	if state!=Mode.CAPTURE and sample_in<=0 and now>=grace:
		sense(.1)
		sample_in+=.1
		sample_in=maxf(.09,sample_in)
	update(delta)
	var elapsed := Time.get_ticks_usec()-start
	cost_us+=elapsed
	worst_us=maxi(worst_us,elapsed)
	ticks+=1


func update(delta: float) -> void:
	var nav: RefCounted = motor.nav
	match state:
		Mode.MANIFEST:
			motor.drive(VENT,0,delta,"idle",age)
			if age>=2.3: change(Mode.STALK)
		Mode.STALK,Mode.INVESTIGATE:
			var stalking := state==Mode.STALK
			if stalking: goal = VENT
			var pace: float = game.stalk_speed if stalking else 2.28
			if now<grace and body.position.distance_to(VENT)<3.1: pace = 0
			motor.drive(goal,pace,delta,"stalk",age)
			if nav.failed or nav.arrived or age>13: search(body.position)
		Mode.PURSUE:
			var near := body.position.distance_to(last_seen)
			var close := near<1.6 and lost==0 and clear_reach(last_seen+Vector3.UP*.91)
			if close and nav.arrived: nav.reset()
			var approach: float = minf(game.chase_speed,maxf(0,near-.99)*6.4) if close else game.chase_speed
			motor.drive(last_seen,approach,delta,"pursue",age,close)
			attack(delta)
			if state==Mode.PURSUE and (nav.failed or (nav.arrived and not close and near>game.reach and age>3)):
				failed_goal = last_seen
				avoid_until = now+32
				search(body.position)
		Mode.SEARCH:
			if now>=end_search:
				change(Mode.WITHDRAW)
				retreat = 0
				goal = RETREAT[0]
			elif wait>0:
				wait-=delta
				motor.drive(goal,0,delta,"search",age)
				if wait<=0 and not inspected:
					for unit in game.shelters:
						if unit.approach.distance_to(centre)<5 and rng.randf()<.65:
							inspect(unit)
							break
			else:
				motor.drive(goal,game.stalk_speed,delta,"search",age)
				if nav.arrived or nav.failed: next_corner()
		Mode.INSPECT:
			examine(delta)
		Mode.WITHDRAW:
			motor.drive(goal,1.94,delta,"stalk",age)
			if age>2.1 and unseen():
				game.escape()
			elif nav.arrived or nav.failed:
				retreat=(retreat+1)%RETREAT.size()
				goal=RETREAT[retreat]
				nav.reset()
		Mode.CAPTURE:
			motor.drive(player.position,0,delta,"capture",age)
			game.fade_out(age)


func unseen() -> bool:
	if sight.outside(body.global_transform,"observer"): return true
	# A vented shutter can be looked through. Test occlusion from outside its grille.
	var from: Vector3 = sight.camera.global_position
	if player.shelter: from+=player.shelter.basis.z*.54
	if from.distance_to(body.position)<3.5: return false
	for y: float in [.18,1.0,1.89]:
		for x: float in [-.42,0,.42]:
			if sight.path(from,body.to_global(Vector3(x,y,.17))): return false
	return true


func examine(delta: float) -> void:
	if body.position.distance_to(goal)>.49 and wait==0:
		motor.drive(goal,1.85,delta,"search",age)
		if motor.nav.failed or age>15:
			known = null
			search(body.position)
		return
	var p: Vector3 = checking.position
	if wait<1.8 or not known or player.shelter!=checking:
		motor.drive(p,0,delta,"inspect",wait)
	if wait==0: checking.sound.play()
	wait+=delta
	if wait<1.4 or player.seating: return
	if known==checking and player.shelter==checking:
		checking.lift((wait-1.4)*2.5)
		if motor.nav.arrived: motor.nav.reset()
		if checking.open>=1:
			var front: Vector3 = p+checking.basis.z*.92
			motor.drive(front,.82 if body.position.distance_to(p)>1.01 else 0.0,delta,"touch",wait,true)
			attack(delta)
	if wait>3.4 and state==Mode.INSPECT:
		known = null
		if now<end_search:
			change(Mode.SEARCH)
			next_corner()
		else: search(body.position)
