class_name Inventory
extends RefCounted

## Per-player instance inventory: maps item_id -> held count.
## Mutable instance state; the shared ItemDefinition lives separately.

signal item_added(item_id: String, amount: int, total: int)
signal item_removed(item_id: String, amount: int, total: int)

var _items: Dictionary = {}

## Returns the count currently held for item_id (0 if none).
func get_count(item_id: String) -> int:
	return _items.get(item_id, 0)

## Returns true if at least `amount` of item_id is held.
func has(item_id: String, amount: int = 1) -> bool:
	return get_count(item_id) >= amount

## Adds `amount` of item_id to the inventory. Emits item_added.
func add(item_id: String, amount: int) -> void:
	if amount <= 0 or item_id == "":
		return
	var before := get_count(item_id)
	_items[item_id] = before + amount
	item_added.emit(item_id, amount, _items[item_id])

## Removes `amount` of item_id if available. Returns true on success.
func remove(item_id: String, amount: int) -> bool:
	if amount <= 0 or item_id == "" or not has(item_id, amount):
		return false
	var before := get_count(item_id)
	var after := before - amount
	if after <= 0:
		_items.erase(item_id)
	else:
		_items[item_id] = after
	item_removed.emit(item_id, amount, after)
	return true

## Returns a copy of the item_id -> count mapping.
func snapshot() -> Dictionary:
	return _items.duplicate()
