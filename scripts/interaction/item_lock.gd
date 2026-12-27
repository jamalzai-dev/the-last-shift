class_name ItemLock
extends Interactable
## The host owns the open state and any interactions after unlocking.
signal unlocked

@export var required_item: StringName
@export var consume := false
@export var missing_text := "Locked."
@export var use_text := "Unlock"

var locked := true
var _inventory: KeyInventory
var _actor: CharacterBody3D


func bind(inventory: KeyInventory, actor: CharacterBody3D) -> void:
	_inventory = inventory
	_actor = actor
	inventory.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	if locked:
		show_key = _inventory.owns(required_item)
		action_text = tr(use_text if show_key else missing_text)


func interact(player: CharacterBody3D) -> void:
	if player != _actor or not can_interact(player):
		return
	if not locked:
		super.interact(player)
		return
	if not _inventory.owns(required_item):
		return
	locked = false
	if consume:
		_inventory.remove(required_item)
	unlocked.emit()
