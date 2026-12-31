extends RefCounted
## Versioned, data-only snapshots. The only spawn positions are authored safe marks.
const Text := preload("res://scripts/narrative/shift_text.gd")
const Step := Text.Step
const Doc := Text.Document
const STOPS := [Step.READ, Step.ANSWER, Step.PROBE, Step.HUNT, Step.BRING,
	Step.FIND, Step.LOCKER, Step.CODE, Step.BOX, Step.TOOL, Step.OPEN, Step.MESSAGE,
	Step.WINDOW, Step.RETURN, Step.CALLBACK, Step.LEAVE]
const REPAIRS := [Step.FIND, Step.LOCKER, Step.CODE, Step.BOX, Step.TOOL, Step.OPEN]
const LATE := [Step.WINDOW, Step.RETURN, Step.CALLBACK, Step.LEAVE]
const FLAGS := ["elec","brass","driver","locker","box","vent","escaped","torch","stock","utility"]
var path := "user://night.shift"
var notice := ""


func _ids(list: Variant, limit: int, unique := true) -> bool:
	if not list is Array or list.size()>limit: return false
	var used := {}
	for id: Variant in list:
		if typeof(id) not in [TYPE_FLOAT,TYPE_INT] or id!=int(id) or id<0 or id>=limit: return false
		if unique and used.has(id): return false
		used[id] = true
	return true


func valid(d: Dictionary) -> bool:
	if d.get("version")!=1 or typeof(d.get("step")) not in [TYPE_FLOAT,TYPE_INT]: return false
	if d.step!=int(d.step) or int(d.step) not in STOPS: return false
	for key: String in FLAGS:
		if typeof(d.get(key))!=TYPE_BOOL: return false
	if not _ids(d.get("docs"),Doc.size()) or not _ids(d.get("clues"),Text.Clue.size()): return false
	if not _ids(d.get("done"),Step.size()): return false
	if not _ids(d.get("doors"),7) or not _ids(d.get("cars"),4): return false
	if not d.get("events") is Array or d.events.size()>12: return false
	for event: Variant in d.events:
		if not event is String or event.length()>32: return false
	var step := int(d.step)
	if step!=Step.ANSWER and d.elec!=(step not in [Step.READ,Step.PROBE,Step.HUNT]): return false
	if d.locker and not d.brass or d.driver and not d.box: return false
	if step in [Step.READ,Step.ANSWER,Step.PROBE,Step.HUNT,Step.BRING] and (d.brass or d.box or d.vent): return false
	# Knowing the code lets a player repair power before visiting locker 7.
	var powered: Variant = d.get("restored",step==Step.MESSAGE or step in LATE)
	if typeof(powered)!=TYPE_BOOL: return false
	if powered and (not d.driver or step not in [Step.FIND,Step.LOCKER,Step.MESSAGE] and step not in LATE): return false
	if not powered and (d.vent or step==Step.MESSAGE or step in LATE): return false
	if d.escaped and not d.driver: return false
	if step in [Step.OPEN,Step.MESSAGE] or step in LATE:
		if not d.driver: return false
	if step==Step.FIND and d.brass or step==Step.LOCKER and (not d.brass or d.locker): return false
	if step in [Step.BOX,Step.CODE] and (not d.locker or d.box): return false
	if step==Step.TOOL and (not d.box or d.driver): return false
	if d.escaped and step not in LATE or step>Step.WINDOW and not d.escaped: return false
	var papers: Array[int] = []
	for id: Variant in d.docs: papers.append(int(id))
	if (Doc.SLIP in papers)!=(step==Step.LEAVE): return false
	if Doc.MESSAGE in papers and (not d.vent or step==Step.MESSAGE): return false
	if step in LATE and Doc.MESSAGE not in papers: return false
	return step not in LATE or d.vent


func read(file: String) -> Dictionary:
	if not FileAccess.file_exists(file): return {}
	var f := FileAccess.open(file,FileAccess.READ)
	if not f or f.get_length()>65536: return {}
	var digest := f.get_line()
	var content := f.get_line()
	f.close()
	if digest!=content.sha256_text(): return {}
	var parsed: Variant = JSON.parse_string(content)
	if not parsed is Dictionary or not valid(parsed): return {}
	for key: String in ["step","version"]: parsed[key] = int(parsed[key])
	for key: String in ["docs","clues","done","doors","cars"]:
		for i in parsed[key].size(): parsed[key][i] = int(parsed[key][i])
	return parsed


func latest() -> Dictionary:
	notice = ""
	for suffix in ["",".bak",".tmp"]:
		var d := read(path+suffix)
		if not d.is_empty():
			if suffix!="": notice = "Recovered the last intact checkpoint."
			return d
		if FileAccess.file_exists(path+suffix): notice = "Checkpoint damaged or incompatible. Start a new game."
	return {}


func write(d: Dictionary) -> bool:
	if not valid(d): return false
	var main := ProjectSettings.globalize_path(path)
	var temp := main+".tmp"
	var backup := main+".bak"
	# Preserve a sole intact, interrupted write before opening another temporary file.
	if read(main).is_empty() and read(backup).is_empty() and not read(temp).is_empty():
		if DirAccess.rename_absolute(temp,backup)!=OK: return false
	var f := FileAccess.open(temp,FileAccess.WRITE)
	if not f: return false
	var content := JSON.stringify(d)
	f.store_line(content.sha256_text())
	f.store_line(content)
	f.flush()
	var result := f.get_error()
	f.close()
	if result!=OK or read(temp).is_empty(): return false
	if not read(main).is_empty() and DirAccess.rename_absolute(main,backup)!=OK: return false
	if DirAccess.rename_absolute(temp,main)!=OK: return false
	return not read(main).is_empty()


func capture(game: Node3D) -> Dictionary:
	var s: Node = game.shift
	var q: Node = s.search
	var inv: Node = s.investigation
	var supply: Dictionary = s.station._supply_snapshot
	var d := {"version":1,"step":s.step,"docs":s.documents.duplicate(),"clues":s.clues.duplicate(),
		"done":inv.finished.duplicate(),"elec":inv.has_key(),"restored":inv.restored,"brass":q.completed(Step.FIND),
		"driver":q.completed(Step.TOOL),"locker":not q.key_lock.locked,"box":not q.code_lock.locked,
		"vent":not q.screws.locked,"escaped":game.resolved,"torch":game.director.sight.beam.visible,
		"stock":supply.get(&"storage",game.stock.powered),"utility":supply.get(&"utility",game.utility.powered),
		"events":game.director.pace.history.duplicate(),"doors":[],"cars":[]}
	var doors: Array = game.director.sight.doors
	for i in doors.size():
		if doors[i].state in [1,2] and not doors[i].exit_only: d.doors.append(i)
	for i in game.compartments.size():
		if game.compartments[i].opened and not game.compartments[i].moving: d.cars.append(i)
	return d


func restore(game: Node3D, d: Dictionary) -> void:
	var s: Node = game.shift
	var inv: Node = s.investigation
	var q: Node = s.search
	var step := int(d.step)
	if step==Step.READ: return
	s.carton.hide()
	s.carton.get_node("CollisionShape3D").set_deferred("disabled",true)
	s.dairy.top_row.visible_instance_count = s.dairy.top_row.instance_count
	s.documents.assign(d.docs)
	s.clues.assign(d.clues)
	# Rebuild owned resources without replaying acquisition, audio or toast callbacks.
	for pickup: StaticBody3D in [inv.field.key,s.pickup,q.tool]:
		var item: KeyItem = pickup.item
		if {&"elec_02":d.elec,q.key_lock.required_item:d.brass,q.screws.required_item:d.driver}[item.id]:
			s.inventory._items[item.id] = item
			pickup._retire()
	s.inventory.changed.emit()
	game.stock.set_power(d.stock)
	game.utility.set_power(d.utility)
	inv.outage = step!=Step.ANSWER
	inv.restored = d.get("restored",step==Step.MESSAGE or step in LATE)
	s.chapter = Text.Chapter.FAILURE if inv.outage else Text.Chapter.CALL
	if step in [Step.CALLBACK,Step.LEAVE]: s.chapter = Text.Chapter.DEPARTURE
	if inv.restored or step in REPAIRS: inv.power_door.unlock()
	if inv.outage and not inv.restored:
		inv.darken()
	if inv.restored: s.breaker.set_power(true)
	if d.locker:
		q.key_lock.locked = false
		q.locker.unlock()
		q.locker.open_door()
		q.locker.sound.stop()
	if d.box:
		q.code_lock.locked = false
		q.toolbox.get_node("Lid").rotation.x = -PI/2
		q._lid_open = true
		if not d.driver:
			q.tool.show()
			q._reveal_tool()
	if d.vent:
		q.screws.locked = false
		q._remove_cover()
		q.cover.get_node("Latch").stop()
	for i: int in d.doors:
		var door: Node3D = game.director.sight.doors[i]
		if not door.locked and not door.exit_only:
			door.open_door()
			door.sound.stop()
	for i: int in d.cars:
		game.compartments[i].move_panel(true)
		game.compartments[i].sound.stop()
	game.director.sight.beam.visible = d.torch
	game.resolved = d.escaped
	var pace: RefCounted = game.director.pace
	for id: String in d.events:
		if pace.events.has(id):
			pace.finish(pace.events[id],"")
	if game.resolved: pace.next = game.recovery
	var place := Vector3(8.83,.005,.35)
	var yaw := PI
	if step in REPAIRS:
		place = Vector3(7.29,.005,-11.7)
		yaw = 0
	elif step in [Step.BRING,Step.HUNT]:
		place = Vector3(12,.005,-11.7)
		yaw = PI/2
	game.player.recover_at(Transform3D(Basis(Vector3.UP,yaw),place),-.08)
	s._enter(step,"Checkpoint restored")
	inv.finished.assign(d.done)
	if step==Step.ANSWER:
		s._cue(&"ring",s.phone.position)
		s.clock.start(s.ring_interval)
	if game.active:
		game.retries = 1
		game.checkpoint.save(game)
