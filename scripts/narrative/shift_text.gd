extends RefCounted

enum Chapter { ROUTINE, CALL, FAILURE, DEPARTURE }
enum Step { READ, COLLECT, STOCK, CHECK, LOG, WAIT, ANSWER, LISTEN, SILENCE, PROBE, HUNT, BRING, OPEN, RESET, RESTORED, FOOTSTEPS, FIND, LOCKER, CODE, BOX, TOOL, MESSAGE, WINDOW, RETURN, LIMIT, CALLBACK, LEAVE }

enum Document { CHECKLIST, BACK, SIDE, MEMO, MAINTENANCE, MESSAGE,
	HANDOVER, REGISTER, ROTA, CARGO, ROAD_BAG, SERVICE, BADGE, WALLET, RECORDING, TRACKS, SLIP }
enum Clue { KNOCK, WARNING, BLACKOUT, STEPS, PUMP, LOCKER }
const DOCUMENTS := ["Closing checklist", "Delivery slip   /   Back shelf", "Delivery slip   /   Right shelf", "Staff memo",
	"Maintenance note", "Handwritten message",
	"Shift handover", "Key register", "June’s rota", "Van manifest", "Travel bag",
	"Service ticket", "Staff ID", "Photograph", "Dashcam audio", "Boot prints", "Return slip"]
const MAINTENANCE := "For the toolbox, use both digits on the yellow pump service tag, then this locker’s number. Keep the zero. The loose vent behind checkout needs fixing."
const MESSAGE := "The phone rang again.\n\nThis time, I knew what it was going to say.\n\nSomething is wrong with this place.\n\nI need to get out."
const MEMO := "The spare key is in the stockroom. Check the shelf above the delivery box on the right."
const CLUES := {
	Clue.PUMP: ["Pump service tag", "The yellow service tag reads 02."],
	Clue.LOCKER: ["Staff locker", "The spare key fits locker 7."],
	Clue.KNOCK: ["At the window", "Someone knocked on the glass by the pumps."],
	Clue.WARNING: ["The caller’s warning", "“%s”"],
	Clue.BLACKOUT: ["Blackout", "The power went out just after the call."],
	Clue.STEPS: ["Footsteps", "I heard footsteps in the shop when the lights came back on."],
}
const OBJECTIVES := [Step.READ, Step.COLLECT, Step.STOCK, Step.CHECK, Step.LOG,
	Step.ANSWER, Step.LISTEN, Step.OPEN, Step.RESET, Step.FIND, Step.LOCKER, Step.CODE, Step.BOX, Step.TOOL, Step.MESSAGE, Step.WINDOW, Step.RETURN]

const BACK_NOTE := "The driver had to turn back at the bridge. No more deliveries until the water goes down. Save a can for the morning crew."
const SIDE_NOTE := "The bell outside is broken again. If the driver comes back for his papers, he’ll knock on the window by the pumps."

const TITLES := ["I   CLOSING TIME", "II   THE CALL", "III   LIGHTS OUT", "IV   SIGNING OFF"]
const TASKS := {
	Step.PROBE: ["Investigate the Power Room", "Use F. Leave through STAFF or the front. Follow the parking wall to ELECTRICAL."],
	Step.HUNT: ["Find the Power Room Key", "Go in through the front. Check the records in STAFF behind checkout."],
	Step.BRING: ["Return to the Power Room", "Use the yellow key at ELECTRICAL on the parking wall."],
	Step.READ: ["Read the checklist", "Look down at the clipboard next to the phone."],
	Step.COLLECT: ["Get the milk", "Go to the stockroom. Take the top box from the stack on the floor."],
	Step.STOCK: ["Restock the milk shelf", "Go to aisle 03, Dairy. Fill the empty top shelf facing the counter."],
	Step.CHECK: ["Check both deliveries", "In the stockroom, check the boxes on the back and right shelves."],
	Step.LOG: ["Return to the counter", "Use the cash register to record both deliveries."],
	Step.WAIT: ["Stay by the counter", "Your jobs are done. Wait here a moment."],
	Step.ANSWER: ["Answer the phone", "Pick up the phone at the counter."],
	Step.LISTEN: ["Listen to the caller", "Stay on the line."],
	Step.SILENCE: ["The line went quiet", "Wait a moment."],
	Step.OPEN: ["Restore the power", "Press F for your flashlight. Open the cabinet in the room marked ELECTRICAL."],
	Step.RESET: ["Turn the power back on", "Reset the main breaker inside the cabinet."],
	Step.RESTORED: ["Power restored", "The lights are back on."],
	Step.FOOTSTEPS: ["Power restored", "The lights are back on."],
	Step.FIND: ["Find the spare key", "Read the memo beside the breaker or search the stockroom."],
	Step.LOCKER: ["Open the staff locker", "Use the spare key at the back of the stockroom."],
	Step.CODE: ["Find the toolbox code", "Read the note inside the staff locker."],
	Step.BOX: ["Open the toolbox", "Try the lock beside the stockroom locker. Check your journal with J."],
	Step.TOOL: ["Take the screwdriver", "Look inside the open toolbox in the stockroom."],
	Step.MESSAGE: ["Find the hidden message", "Use the screwdriver on the loose wall vent behind checkout."],
	Step.WINDOW: ["Check the forecourt", "Go to the front window beside aisle 01, Pantry."],
	Step.RETURN: ["Check the stockroom", "Walk between Pantry and Grocery to the stockroom door."],
	Step.CALLBACK: ["The phone is ringing again", "Answer the phone at checkout."],
	Step.LEAVE: ["Abandon the shift", "Walk past the pumps to the yellow lines on the highway."],
	Step.LIMIT: ["End of preview", "The next chapter is still in development."],
}
const BACK_LEFT := "Check the box on the shelf at the back of the stockroom."
const SIDE_LEFT := "Check the box on the shelf to your right as you enter the stockroom."

# Seconds of silence before each line, then reading time. Voice clips can be
# keyed to the same line index without making progression depend on playback.
const LINES := [
	"You're still there.",
	"Good. Listen carefully.",
	"When the lights go out, don't look through the windows.",
	"Last time, you did.",
]
const PAUSES := [3.8, 3.0, 4.2, 6.0]
const DURATIONS := [3.6, 4.0, 6.4, 4.2]
