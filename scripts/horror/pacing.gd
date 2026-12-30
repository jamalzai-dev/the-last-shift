extends RefCounted
## Spend attempts on movement, never elapsed idle time. A missed apparition consumes its slot.
const Library := preload("res://scripts/horror/library.gd")
var events := Library.build()
var rng := RandomNumberGenerator.new()
var host: Node3D
var slots: Dictionary[String, Vector3] = {}
var history: Array[String] = []
var marks: Array[String] = []
var last: Dictionary = {}
var looked: Dictionary = {}
var visits: Dictionary = {}
var current_zone := ""
var travelled := 0.0
var last_point: Vector3
var next := 0.0
var major_next := 0.0
var scan := 0.0
var now := 0.0
var visible_count := 0
var majors := 0
var ordinary := 0
var sounds := 0
var stage := ""
var cursor := 0


func bind(director: Node3D) -> void:
	host = director
	if host.run_seed: rng.seed = host.run_seed
	else: rng.randomize()
	for marker: Marker3D in host.get_node("../Anchors").find_children("*","Marker3D",false,false):
		slots[marker.name] = marker.global_position
	for name: String in Library.SLOTS:
		var p: Vector2 = Library.SLOTS[name]
		slots[name] = Vector3(p.x,0,p.y)
	last_point = host.shift.player.global_position
	next = host.opening_quiet


func update(delta: float) -> void:
	now += delta
	var p: Vector3 = host.shift.player.global_position
	travelled += minf(p.distance_to(last_point),.16)
	last_point = p
	var zone := Library.area(p)
	if zone!=current_zone:
		current_zone = zone
		visits[zone] = visits.get(zone,0)+1
	var state := Library.phase(host.shift)
	if state!=stage:
		if stage==Library.LOCK and state in [Library.DARK,Library.KEY] and host.shift.step in [Library.Step.PROBE,Library.Step.BRING]:
			next = maxf(next,now+host.outage_quiet)
		if state==Library.AFTER and stage!=state:
			next = maxf(next,now+host.restoration_quiet)
		stage = state


func remember() -> void:
	# Four rotating samples per scan. Recent empty views expire even if a region is revisited.
	var sites: PackedStringArray = events["second"].sites
	for i in 4:
		var name := sites[cursor%sites.size()]
		cursor += 1
		var p := slots[name]+Vector3.UP*1.52
		if p.distance_squared_to(last_point)<144 and host.sight.visible(p) and host.sight.path(host.camera.global_position,p):
			looked[name] = now


func permitted(e: Library.Event) -> bool:
	if not Library.allowed(e,host.shift,current_zone): return false
	if e.id in last and (not e.repeatable or now-last[e.id]<e.cooldown or e.id in history.slice(-2)): return false
	if e.intensity>=3 and (majors>=host.major_limit or now<major_next): return false
	if e.sight!="sound" and visible_count>=host.appearance_limit: return false
	if e.sight=="sound" and sounds>=host.sound_limit: return false
	return stage!=Library.OPEN or ordinary==0


func sites_for(e: Library.Event) -> Array[String]:
	var possible: Array[String] = []
	if e.sight=="rear":
		if host.shift.player.velocity.length()>2.2: return possible
		possible.append(current_zone+" rear")
		return possible
	for name in e.sites:
		if name in marks.slice(-2): continue
		var d := slots[name].distance_to(last_point)
		if d<e.distance.x or d>e.distance.y: continue
		if e.sight=="memory" and now-looked.get(name,-100.0)>22: continue
		possible.append(name)
	return possible


func select() -> void:
	if now<scan or stage==Library.LOCK: return
	scan = now+.32
	remember()
	if now<next or travelled<host.minimum_travel: return
	travelled = 0
	next = now+rng.randf_range(2.6,5.6)
	var silence := .24 if stage!=Library.OPEN else .9
	if visits[current_zone]>3: silence += .15
	if rng.randf()<silence:
		host.log_event("quiet")
		return
	var pool: Array[Dictionary] = []
	for e: Library.Event in events.values():
		if not permitted(e): continue
		var sites := sites_for(e)
		if sites.is_empty(): continue
		var w := e.weight
		if stage==Library.KEY and e.intensity==3: w *= 1.7
		if e.sight=="beam" and not host.sight.beam.visible: w *= .42
		if e.id in last: w *= .65
		if e.id=="cars" and host.recent_vehicle>0: w *= 2.5
		# Independent exponential draws give a weighted order without replacement.
		pool.append({"e":e,"sites":sites,"rank":-log(maxf(.00001,rng.randf()))/w})
	pool.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return a.rank<b.rank)
	var attempts := 0
	for choice in pool:
		var e: Library.Event = choice.e
		var sites: Array = choice.sites
		while not sites.is_empty() and attempts<6:
			attempts += 1
			var name: String = sites.pop_at(rng.randi_range(0,sites.size()-1))
			var style := e.styles[rng.randi_range(0,e.styles.size()-1)]
			if host.schedule(e,name,style): return
	host.log_event("no valid site")


func finish(e: Library.Event, name: String) -> void:
	last[e.id] = now
	history.append(e.id)
	marks.append(name)
	if history.size()>12:
		history.pop_front()
		marks.pop_front()
	if e.sight=="sound": sounds += 1
	else: visible_count += 1
	if stage==Library.OPEN: ordinary += 1
	if e.intensity==3:
		majors += 1
		major_next = now+host.major_cooldown
	var delay := rng.randf_range(host.quiet_range.x,host.quiet_range.y)
	if e.intensity>=3: delay *= 1.6
	if e.intensity==0: delay *= .66
	if e.sight!="sound" and host.first_seen<0 and e.intensity<3:
		delay *= .72
	next = maxf(next,now+delay)
	travelled = 0
