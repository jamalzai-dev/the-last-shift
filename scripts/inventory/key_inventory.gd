class_name KeyInventory
extends RefCounted

signal acquired(item: KeyItem)
signal changed

var _items: Dictionary[StringName, KeyItem] = {}


func owns(id: StringName) -> bool:
	return _items.has(id)


func items() -> Array[KeyItem]:
	return _items.values()


func acquire(item: KeyItem) -> bool:
	if not item or item.id.is_empty() or owns(item.id):
		return false
	_items[item.id] = item
	acquired.emit(item)
	changed.emit()
	return true


func remove(id: StringName) -> bool:
	if not _items.erase(id):
		return false
	changed.emit()
	return true
