extends RefCounted

const Doc := preload("res://scripts/narrative/shift_text.gd").Document
# Heading, filing code, subject, status, body, signatory, stamp.
const SHEETS := {
	Doc.SLIP: ["Return slip", "NIGHTS    /    23:59:58", "Eli Ward   /   Former staff", "ELEC-02",
		"Grey sedan off the highway. Found his key by the drain. He called to say he was almost here.\n\nThe phone is ringing again. I can hear my own pen.",
		"— Lee, in my handwriting", "FILED"],
	Doc.HANDOVER: ["Shift handover", "NIGHTS    /    23:45", "For the night clerk", "ACTION DUE",
		"Eli Ward still has the spare electrical room key. He used to work nights here. He’s bringing it back tonight. Have him sign the register on the desk.",
		"— Management", "STAFF"],
	Doc.REGISTER: ["Key register", "ELECTRICAL    /    SPARE", "ELEC-02   /   Yellow", "AWAITING RETURN",
		"Holder     Eli Ward   /   Former night attendant\nVehicle    Grey sedan\nDue           Tonight          Received by    ________",
		"Check the return tag before signing.", "CUSTODY"],
	Doc.ROTA: ["Shift swap", "EMPLOYEE COPY", "Sunday   /   06:00", "APPROVED",
		"Lee, I left my apron in the back. If you’re still here when the bridge opens, give me a lift home? The bike chain’s come off again.",
		"— June", "STAFF"],
	Doc.CARGO: ["Load sheet", "VAN  18    /    RUN  4", "Dry goods", "TWO DROPS",
		"NL 2048    Tomatoes    24 cans\nNL 2049    Beans           24 cans\nReturn trip cancelled. Bridge flooded.",
		"Driver copy   /   Keep with vehicle", "FREIGHT"],
	Doc.ROAD_BAG: ["Travel bag", "REAR COMPARTMENT", "Bus ticket", "ONE WAY",
		"Two folded shirts, a child’s mitten and a ticket for the last coach out. A parking receipt is tucked inside the ticket.",
		"Paid through midnight.", "FOUND"],
	Doc.SERVICE: ["Work ticket", "SERVICE    /    41", "Cabinet latch", "PART ON ORDER",
		"Left the flathead in the red box by locker 7. The cabinet catches unless you back the screw out first. Don’t leave the tool in the truck.",
		"— Maintenance", "OPEN"],
	Doc.BADGE: ["Staff ID", "NORTHLINE    /    031", "Eli Ward", "INACTIVE",
		"Night attendant    /    Food Mart\nLast shift signed off. Uniform returned.\nOne item remains on the custody sheet.",
		"Return to the station office.", "STAFF"],
	Doc.WALLET: ["Photograph", "GREY SEDAN", "Inside the wallet", "WATER DAMAGE",
		"A man in a dark coat outside the Food Mart, holding a paper cup up to the camera. A yellow loop has torn away from the wallet seam.",
		"On the back    “Last night on the rota.”", "FOUND"],
	Doc.RECORDING: ["Dashcam", "CH 01    /    23:59:58", "Audio recovered", "PLAY",
		"[Rain against glass. Ragged breathing.]\n“I can see the lights.”    [Metal buckles.]\n“I’m almost there.”",
		"Recording ends abruptly.", "IMPACT"],
	Doc.TRACKS: ["Boot prints", "ROADSIDE    /    EAST", "Disturbed ground", "FRESH",
		"One set of prints leads away from the driver’s door. The left heel dragged through the mud. The marks turn toward the storm drain.",
		"The rain is filling them in.", "FOUND"],
}


static func show_record(hud: CanvasLayer, doc: int) -> void:
	var sheet: Array = SHEETS[doc]
	var slip: Control = hud.note.get_node("Slip")
	var labels := ["Heading", "Seal", "Cargo", "Status", "Message", "Sign", "Stamp"]
	for i in labels.size():
		slip.get_node(labels[i]).text = TranslationServer.translate(sheet[i])
	slip.get_node("Status").show()
	slip.get_node("Footer").text = TranslationServer.translate("NORTHLINE   /   NIGHT FILE")
	hud.note.get_node("Close/Action").text = TranslationServer.translate("Close record")
	hud.note.get_node("Close").reset_size()
