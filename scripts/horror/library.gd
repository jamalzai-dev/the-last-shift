extends RefCounted
## Compact authored definitions. A slot names an expanded marker or a local amendment.
const Step := preload("res://scripts/narrative/shift_text.gd").Step
const Doc := preload("res://scripts/narrative/shift_text.gd").Document
const SLOTS := {
	"Van":Vector2(21.1,-7.25), "Behind":Vector2(-3.55,3.74),
	"Porthole":Vector2(-4.48,-6.6),
	"Pantry":Vector2(-5.85,1.15), "Dairy":Vector2(-1.25,1.2),
	"Gap":Vector2(-3.55,-3.18), "Till":Vector2(6.25,3.16),
	"Depot":Vector2(-3.45,-6.68), "Entry":Vector2(-5.85,13.84),
	"Far":Vector2(-2.6,18.6), "Island":Vector2(3,20),
	"Crossing":Vector2(19.45,-3.12), "Mirror":Vector2(25.14,-.23),
	"Drain":Vector2(17.1,18.2), "Verge":Vector2(11,31.5),
	"Rail":Vector2(24.3,32.8), "Rear":Vector2(-3.41,-10.3),
	"Ramp":Vector2(20,7.8), "Office":Vector2(8.2,-6.8),
	"Roadside":Vector2(24.5,17.9), "Counter":Vector2(6.5,-2.4)
}
const RECORDS := [Doc.BADGE,Doc.WALLET,Doc.RECORDING,Doc.TRACKS]
const OPEN := "open"
const DARK := "dark"
const KEY := "key"
const AFTER := "after"
const LOCK := "protected"
const NAMES := ["turn","shelf","window","beam","cars","highway","glass","echo","companion","broadcast","presence","second"]

class Event:
	var id: String
	var phases: PackedStringArray
	var sites: PackedStringArray
	var weight: float
	var intensity: int
	var distance: Vector2
	var styles: PackedStringArray
	var hold: float
	var timeout: float
	var exit: String
	var cue: String
	var sight: String
	var cooldown: float
	var repeatable: bool

	func _init(key: String, when: String, where: String, chance: float, level: int, near: float, far: float,
			poses: String, duration: float, wait: float, ending: String, sound := "", view := "hidden",
			repeat := false, rest := 55.0) -> void:
		id = key
		phases = when.split(" ")
		sites = where.split(" ")
		weight = chance
		intensity = level
		distance = Vector2(near,far)
		styles = poses.split(" ")
		hold = duration
		timeout = wait
		exit = ending
		cue = sound
		sight = view
		repeatable = repeat
		cooldown = rest


static func build() -> Dictionary[String, Event]:
	var events: Dictionary[String, Event] = {}
	for event: Event in [
		Event.new("turn","dark key after","Behind",1.45,3,1.28,1.8,"snap signature",.31,9,"cut","inhale","rear"),
		Event.new("shelf","dark key after","Pantry Dairy Gap AisleEnd Rear Blind",3,2,2,9,"peek hand",.51,8,"withdraw","","partial",true,68),
		Event.new("window","open dark key after","Window Entry Far",1.6,1,2.4,19,"tilt observer",1.05,10,"fade","","pane"),
		Event.new("beam","dark key","Refrigeration Pantry Gap Warehouse Rear Desk Emergency Waste Island Van Bank Ramp Electrical",2.7,2,2.1,12,"hunch tilt",.49,10,"fade","joint","beam",true,70),
		Event.new("cars","dark key","Crossing Mirror Van",3.8,2,2.3,13,"hand cross",.64,9,"cover","","partial"),
		Event.new("highway","open dark key","Highway Verge Rail",.86,1,12,31,"observer",1.32,12,"fade"),
		Event.new("glass","dark key after","Porthole Depot",3.6,2,2.2,9,"tilt hand",.65,10,"cut","joint","port"),
		Event.new("echo","dark key","Bank Drain Roadside",5.6,2,2,12,"cross observer",.69,10,"fade","line"),
		Event.new("companion","key","Electrical Emergency",5.4,3,1.35,1.8,"hunch snap",.34,8,"cut","treads","rear"),
		Event.new("broadcast","after","Screen",4,1,0,8,"signal",2.95,3,"reset","carrier","sound"),
		Event.new("presence","open dark key after","Checkout Warehouse Desk Emergency Waste Van Island Bank Electrical Refrigeration AisleEnd Ramp Rear Till",1.7,0,1,11,"sound",1.85,2,"stop","random","sound",true,23),
		Event.new("second","dark key after","Refrigeration Blind AisleEnd Checkout Till Desk Office Counter Warehouse Emergency Waste Electrical Island Ramp Entry Pantry Behind Gap",2.8,2,2,12,"signature tilt",.6,9,"dip","","memory",true,60)
	]:
		events[event.id] = event
	return events


static func phase(shift: Node) -> String:
	if shift.step in [Step.WAIT,Step.ANSWER,Step.LISTEN,Step.SILENCE,Step.OPEN,Step.RESET,Step.RESTORED,Step.FOOTSTEPS,Step.LIMIT]:
		return LOCK
	if shift.investigation.restored:
		return AFTER
	if not shift.investigation.outage:
		return OPEN
	return KEY if shift.investigation.has_key() else DARK


static func area(p: Vector3) -> String:
	if p.z>28: return "highway"
	if p.x>14 and p.z>15: return "crash"
	if p.z>9.7: return "forecourt"
	if p.x>10.15:
		if p.x<14 and p.z < -8: return "electrical"
		if p.x<14 and p.z < -3: return "exit"
		if p.x<14 and p.z < 3: return "waste"
		return "parking"
	if p.z< -4.6:
		if p.x<5: return "stock"
		return "staff" if p.z> -9.2 else "utility"
	if p.x< -7.55: return "cooler"
	if p.x>5.25: return "checkout"
	return "windows" if p.z>6 else "aisles"


static func allowed(event: Event, shift: Node, zone: String) -> bool:
	var stage := phase(shift)
	if stage not in event.phases or zone=="utility":
		return false
	match event.id:
		"turn": return (zone in ["aisles","stock","windows","staff","parking","forecourt","checkout"] and stage!=DARK) or (stage==DARK and shift.step==Step.HUNT and zone in ["stock","aisles","staff","parking"])
		"companion": return shift.step == Step.BRING and zone in ["exit","electrical","parking","waste","forecourt"]
		"cars": return zone in ["parking","exit","waste","forecourt"]
		"highway": return zone in ["forecourt","crash","highway"]
		"glass": return zone in ["aisles","cooler"]
		"window": return zone in ["windows","checkout","aisles","cooler"]
		"shelf": return zone in ["stock","aisles","cooler","windows"]
		"echo":
			if zone not in ["crash","highway","forecourt"]: return false
			for record: int in RECORDS:
				if record in shift.documents: return true
			return stage==KEY
		"broadcast": return zone in ["checkout","aisles","windows"]
	return true
