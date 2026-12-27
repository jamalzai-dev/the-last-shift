class_name CombinationLock
extends Interactable
## Interact to request the dial view. The code stays on the prop.
signal unlocked

@export var combination := "000"
var locked := true


func submit(digits: String) -> bool:
	if not enabled or not locked or digits.length() != 3 or digits != combination:
		return false
	for digit in digits:
		if digit not in "0123456789":
			return false
	locked = false
	enabled = false
	unlocked.emit()
	return true
