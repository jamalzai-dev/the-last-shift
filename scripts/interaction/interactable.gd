class_name Interactable
extends Node

signal interacted(player: CharacterBody3D)

@export var display_name: String = "Object"
@export var action_text: String = "Use"
@export var enabled: bool = true
# Let a prop show status without advertising an action.
var show_key := true
var unavailable_text := ""


func can_interact(player: CharacterBody3D) -> bool:
	return enabled and is_inside_tree() and not is_queued_for_deletion() and is_instance_valid(player)


func interact(player: CharacterBody3D) -> void:
	if can_interact(player):
		interacted.emit(player)
