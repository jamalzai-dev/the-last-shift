extends StaticBody3D

@export var item: KeyItem
@onready var component: Interactable = $Interactable
var _inventory: KeyInventory
var _player: CharacterBody3D


func bind(inventory: KeyInventory, player: CharacterBody3D) -> void:
	_inventory = inventory
	_player = player
	component.display_name = item.display_name
	component.interacted.connect(_take)
	_inventory.acquired.connect(_on_acquired)
	if inventory.owns(item.id):
		_retire()


func _take(actor: CharacterBody3D) -> void:
	if component.enabled and actor == _player and _inventory.acquire(item):
		$Sound.play()


func _on_acquired(found: KeyItem) -> void:
	if found.id == item.id:
		_retire()


func _retire() -> void:
	component.enabled = false
	hide()
	$CollisionShape3D.set_deferred("disabled", true)
