extends RefCounted
## In-place checkpoint. Retain the solved installation and retired physical pickups.
var doors: Dictionary = {}
var cars: Dictionary = {}
var lamps: Dictionary = {}
var bag: Dictionary
var documents: Array
var clues: Array
var finished: Array
var beam: bool
var site: Transform3D
var pitch: float
var task: int
var chapter: int


func save(game: Node3D) -> void:
	var shift: Node = game.shift
	site = game.player.global_transform
	site.origin = Vector3(8.83,.005,.35)
	pitch = game.player.head.rotation.x
	task = shift.step
	chapter = shift.chapter
	bag = shift.inventory._items.duplicate()
	documents = shift.documents.duplicate()
	clues = shift.clues.duplicate()
	finished = shift.investigation.finished.duplicate()
	beam = game.director.sight.beam.visible
	for door in game.director.sight.doors:
		doors[door] = [door._progress,door.state,door.hinge.rotation.y,door.locked,door.escaped]
	for unit: Node in game.compartments: cars[unit] = unit.opened
	for light in [game.stock,game.utility,shift.breaker]: lamps[light]=light.powered


func restore(game: Node3D) -> void:
	var shift: Node = game.shift
	shift.step = task
	shift.chapter = chapter
	shift.documents.assign(documents)
	shift.clues.assign(clues)
	shift.investigation.finished.assign(finished)
	shift.inventory._items.assign(bag)
	shift.inventory.changed.emit()
	game.director.sight.beam.visible = beam
	for light: ElectricalSwitch in lamps:
		if light.powered!=lamps[light]: light.set_power(lamps[light])
	for door: Node3D in doors:
		var d: Array = doors[door]
		door.sound.stop()
		door._progress = d[0]
		door.hinge.rotation.y = d[2]
		door.hinge.force_update_transform()
		door._set_locked(d[3])
		door._set_obstructed(false)
		door._set_state(d[1])
		door.set_physics_process(d[1] in [1,3])
		if door.exit_only:
			door.escaped = d[4]
			door.component.enabled = not door.escaped
			door.barrier.collision_layer = 2 if door.escaped else 0
	for unit: Node in cars:
		unit.move_panel(cars[unit])
		unit.sound.stop()
	shift.investigation.sync()
	game.player.recover_at(site,pitch)
