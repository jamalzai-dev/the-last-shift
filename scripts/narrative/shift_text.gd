extends RefCounted

enum Chapter { ROUTINE, CALL, FAILURE }
enum Step { READ, COLLECT, STOCK, CHECK, LOG, WAIT, ANSWER, LISTEN, SILENCE, OPEN, RESET, RESTORED, FOOTSTEPS, LIMIT }

const BACK_NOTE := "The driver had to turn back at the bridge. No more deliveries until the water goes down. Save a can for the morning crew."
const SIDE_NOTE := "The bell outside is broken again. If the driver comes back for his papers, he’ll knock on the window by the pumps."

const TITLES := ["I   CLOSING TIME", "II   THE CALL", "III   LIGHTS OUT"]
const TASKS := {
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
