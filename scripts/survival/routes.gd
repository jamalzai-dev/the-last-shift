extends RefCounted
## Each door owns the only edge across its wall. Local A* searches never bake geometry.
const FloorMap := preload("res://scripts/survival/floor.gd")
const GATES := {
	"Storefront/Entrance":[Vector3(0,0,8.12),Vector3(0,0,11.1)],
	"Shop/StorageDoor":[Vector3(-4,0,-3.08),Vector3(-4,0,-6.12)],
	"Shop/StaffDoor":[Vector3(6.3,0,-3.18),Vector3(6.3,0,-6.03)],
	"Staff/SideExit":[Vector3(8.7,0,-6.25),Vector3(11.63,0,-6.25)],
	"Utility/PowerDoor":[Vector3(8.64,0,-11.7),Vector3(11.61,0,-11.7)]
}
var graph := AStar3D.new()
var gates: Dictionary[int, Node3D] = {}
var pairs: Array[int] = []
var body: CharacterBody3D
var path := PackedInt64Array()
var index := 0
var last_goal := Vector3.INF
var interval := 0.0
var stuck := 0.0
var attempts := 0
var waiting := false
var arrived := false
var failed := false
var enabled := false
var plans := 0
var cost_us := 0
var setup_ms := 0.0
var blocked := -1
var retry_in := 0.0
var last_pos := Vector3.INF
var entering: Node3D


func build(host: Node3D) -> void:
	var start := Time.get_ticks_usec()
	body = host.body
	var source := load("res://scenes/levels/northline_floor.res") as FloorMap
	if not source or source.cells.size()!=FloorMap.ROWS*FloorMap.STRIDE: return
	graph.reserve_space(source.cells.size()+12)
	for i in source.cells.size():
		if source.cells[i]: graph.add_point(i,FloorMap.point(i))
	if graph.get_point_count()<8000: return
	for i in source.cells.size():
		var mask := source.cells[i]
		if mask==0: continue
		for j in 4:
			if mask & (1<<j): graph.connect_points(i,i+FloorMap.NEIGHBOURS[j])
	for key: String in GATES:
		var leaf: Node3D = host.shift.station.get_node(key)
		leaf.obstruction_mask |= 8
		if leaf.mate: leaf.mate.obstruction_mask |= 8
		var id := source.cells.size()+pairs.size()*2
		pairs.append(id)
		for p: Vector3 in GATES[key]:
			var nearest := graph.get_closest_point(p)
			if graph.get_point_position(nearest).distance_to(p)>.52: return
			graph.add_point(id,p)
			graph.connect_points(nearest,id)
			gates[id] = leaf
			id+=1
	_sync()
	setup_ms = (Time.get_ticks_usec()-start)/1000.0
	enabled = true


func _sync() -> void:
	for a in pairs:
		var door := gates[a]
		var allowed: bool = not door.locked and a!=blocked
		# An unlocked leaf can be opened by the agent. Crossing still waits for full travel.
		if allowed!=graph.are_points_connected(a,a+1,false):
			if allowed: graph.connect_points(a,a+1,not door.exit_only)
			else: graph.disconnect_points(a,a+1,not door.exit_only)
		var weight := 1.0 if door.state==2 else 1.65
		graph.set_point_weight_scale(a,weight)
		graph.set_point_weight_scale(a+1,weight)


func route(a: Vector3, b: Vector3) -> PackedInt64Array:
	var start := Time.get_ticks_usec()
	_sync()
	var result := graph.get_id_path(graph.get_closest_point(a),graph.get_closest_point(b))
	cost_us += Time.get_ticks_usec()-start
	plans+=1
	return result


func reset() -> void:
	path.clear()
	index = 0
	interval = 0
	stuck = 0
	attempts = 0
	failed = false
	arrived = false
	waiting = false
	last_goal = Vector3.INF
	entering = null
	blocked = -1
	last_pos = Vector3.INF


func _open(door: Node3D) -> bool:
	if door.locked: return false
	for leaf: Node3D in [door,door.mate]:
		if not leaf: continue
		if leaf.state==0: leaf.open_door()
	return door.state==2 and (not door.mate or door.mate.state==2)


func steer(goal: Vector3, delta: float) -> Vector3:
	waiting = false
	if failed or not enabled: return Vector3.ZERO
	interval -= delta
	retry_in -= delta
	if blocked>=0 and retry_in<=0: blocked = -1
	var p := body.global_position
	if not entering and interval<=0 and (path.is_empty() or last_goal.distance_to(goal)>.86):
		path = route(p,goal)
		last_goal = goal
		index = 0
		interval = .62
		arrived = false
		if path.is_empty():
			failed = true
			return Vector3.ZERO
	# Advance on proximity. Never skip a threshold, even on a short route.
	while index<path.size():
		var id := path[index]
		var target := graph.get_point_position(id)
		var offset := (target-p).slide(Vector3.UP)
		var tolerance := .075 if gates.has(id) else .165
		if offset.length()>tolerance:
			if last_pos.is_finite() and last_pos.distance_to(p)<.002:
				stuck+=delta
			else: stuck = 0
			last_pos = p
			if entering and not _open(entering):
				waiting = true
				if stuck<2.5: return Vector3.ZERO
			if stuck>1.6:
				if entering:
					blocked = mini(id,path[index-1])
					retry_in = 4.0
				entering = null
				path.clear()
				stuck = 0
				attempts+=1
				failed = attempts>=3
				return Vector3.ZERO
			return offset
		entering = null
		if index+1<path.size() and gates.has(id) and gates.get(path[index+1])==gates[id]:
			entering = gates[id]
			if entering.exit_only and id not in pairs:
				failed = true
				return Vector3.ZERO
			_open(entering)
		index+=1
	arrived = true
	return Vector3.ZERO
