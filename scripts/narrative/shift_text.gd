extends RefCounted

enum Chapter { ROUTINE, CALL, FAILURE }
enum Step { READ, COLLECT, STOCK, CHECK, LOG, WAIT, ANSWER, LISTEN, SILENCE, OPEN, RESET, RESTORED, FOOTSTEPS, LIMIT }

const BACK_NOTE := "The driver had to turn back at the bridge. This is the last delivery until the water goes down. Save a tin for the morning crew.\n\n— June"
const SIDE_NOTE := "The bell outside is dead again. If the driver comes back for his paperwork, he’ll knock on the glass by the pumps.\n\n— June"

const TITLES := ["I    THE ROUTINE", "II    THE CALL", "III    POWER FAILURE"]

const TASKS := {
	Step.READ: "Read the clipboard beside the checkout phone.",
	Step.COLLECT: "Stockroom  /  Take the top box from the floor stack.",
	Step.STOCK: "03  Dairy  /  Fill the top shelf facing checkout.\nLook beside the milk offer.",
	Step.CHECK: "Stockroom  /  Check both delivery seals.\nLook on the back and side racks.",
	Step.LOG: "Return to checkout and log both seals at the till.",
	Step.WAIT: "Stay near the checkout.",
	Step.ANSWER: "Answer the checkout phone.",
	Step.LISTEN: "Listen to the caller.",
	Step.SILENCE: "The line is quiet.",
	Step.OPEN: "Restore power in the ELECTRICAL room.\nOpen the cabinet.   F  Flashlight",
	Step.RESET: "Reset the main breaker inside the cabinet.",
	Step.RESTORED: "Power restored.",
	Step.FOOTSTEPS: "Power restored.",
	Step.LIMIT: "Preview complete. The next chapter is not yet implemented.",
}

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
