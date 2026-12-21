class_name ItemDefinition
extends Resource

## Immutable read-only data describing one kind of item (resource, consumable, etc.).
## Mutable per-instance state (held count) lives on Inventory, not here.
## Treat instances as shared definitions.

@export_group("Identity")
## Stable lookup key, e.g. "item_aura_crystal".
@export var id: String = ""
## Human-readable name for debug HUD / labels / pickup prompts.
@export var display_name: String = "Item"

@export_group("Stacking")
## Whether multiple instances merge into one stack in the inventory.
@export var stackable: bool = true
## Max per stack (only meaningful if stackable is true).
@export var max_stack: int = 999

@export_group("Description")
@export var description: String = ""

## Guardian against accidental runtime mutation of shared data.
func _set(property: StringName, value: Variant) -> bool:
	if Engine.is_editor_hint():
		return false
	push_warning("ItemDefinition is immutable at runtime: " + property)
	return false
