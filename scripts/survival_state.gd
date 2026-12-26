class_name SurvivalState
extends RefCounted

const StatusEffectDefinition := preload("res://scripts/status_effect_definition.gd")
const Inventory := preload("res://scripts/inventory.gd")

## Per-player mutable survival/status-effect runtime state.
## Tracks active status effects keyed by StatusEffectDefinition.id,
## computes combined stat modifiers (movement speed, Aura recovery),
## and supports countermeasures via item consumption or resting.
##
## WORKING DEFAULT initial needs list reviewed against docs/PRD.md §6.7
## and docs/GDD.md §7: health, hunger, thirst, fatigue, environmental
## exposure, injury, illness. This slice implements the first concrete
## status effect ("dehydration") tied to thirst; exact meters/decay rates
## remain TBD and are intentionally not hard-coded here.

signal effect_applied(effect_id: String, display_name: String)
signal effect_removed(effect_id: String)

## Active effects: effect_id -> { "definition": StatusEffectDefinition, "remaining": float }
var _active: Dictionary = {}

## Factory helper for the Phase 5 working-default dehydration status.
static func make_dehydration() -> StatusEffectDefinition:
	var def := StatusEffectDefinition.new()
	def.id = "dehydration"
	def.display_name = "Dehydrated"
	def.description = "Low hydration slows movement and Aura recovery."
	def.duration = 0.0
	def.speed_multiplier = 0.85
	def.aura_recovery_multiplier = 0.7
	def.cure_item_id = "water_flask"
	def.cleared_by_rest = true
	return def

## Applies `definition` as an active status effect.
## Refreshes remaining duration if already active. Returns true if newly applied.
func apply_effect(definition) -> bool:
	if definition == null or definition.id == "":
		return false
	var is_new := not _active.has(definition.id)
	_active[definition.id] = {
		"definition": definition,
		"remaining": definition.duration,
	}
	if is_new:
		effect_applied.emit(definition.id, definition.display_name)
	return is_new

## Removes an active status effect by id. Returns true if it was active.
func remove_effect(effect_id: String) -> bool:
	if not _active.has(effect_id):
		return false
	_active.erase(effect_id)
	effect_removed.emit(effect_id)
	return true

## Returns true if the effect with `effect_id` is currently active.
func has_effect(effect_id: String) -> bool:
	return _active.has(effect_id)

## Returns the ids of all currently active status effects.
func get_active_effect_ids() -> Array:
	return _active.keys()

## Returns display names of all currently active status effects.
func get_active_display_names() -> Array[String]:
	var names: Array[String] = []
	for entry in _active.values():
		var def := entry["definition"] as StatusEffectDefinition
		names.append(def.display_name if def.display_name != "" else def.id)
	return names

## Advances timed status effects and removes expired ones.
func tick(delta: float) -> void:
	if delta <= 0.0 or _active.is_empty():
		return
	var expired: Array[String] = []
	for id in _active.keys():
		var entry := _active[id] as Dictionary
		var def := entry["definition"] as StatusEffectDefinition
		if def.duration > 0.0:
			var remaining: float = entry["remaining"] - delta
			entry["remaining"] = remaining
			if remaining <= 0.0:
				expired.append(id)
	for id in expired:
		remove_effect(id)

## Combined movement speed multiplier across active status effects.
func get_speed_multiplier() -> float:
	var mult := 1.0
	for entry in _active.values():
		var def := entry["definition"] as StatusEffectDefinition
		mult *= def.speed_multiplier
	return maxf(0.1, mult)

## Combined Aura recovery multiplier across active status effects.
func get_aura_recovery_multiplier() -> float:
	var mult := 1.0
	for entry in _active.values():
		var def := entry["definition"] as StatusEffectDefinition
		mult *= def.aura_recovery_multiplier
	return maxf(0.0, mult)

## Attempts to use `item_id` from `inventory` as a countermeasure.
## Consumes 1 unit only if at least one active effect is cured by `item_id`.
func apply_item_countermeasure(inventory, item_id: String) -> bool:
	if inventory == null or item_id == "" or not inventory.has(item_id, 1):
		return false
	var cured: Array[String] = []
	for id in _active.keys():
		var def := _active[id]["definition"] as StatusEffectDefinition
		if def.cure_item_id == item_id:
			cured.append(id)
	if cured.is_empty():
		return false
	if not inventory.remove(item_id, 1):
		return false
	for id in cured:
		remove_effect(id)
	return true

## Clears all active effects marked `cleared_by_rest`. Returns count cleared.
func rest() -> int:
	var cleared: Array[String] = []
	for id in _active.keys():
		var def := _active[id]["definition"] as StatusEffectDefinition
		if def.cleared_by_rest:
			cleared.append(id)
	for id in cleared:
		remove_effect(id)
	return cleared.size()

## Serializes active effect ids and remaining durations for save/load.
func snapshot() -> Dictionary:
	var out: Dictionary = {}
	for id in _active.keys():
		out[id] = float(_active[id]["remaining"])
	return out

## Restores active effects from a snapshot Dictionary using `definitions_by_id`.
func restore(data: Dictionary, definitions_by_id: Dictionary) -> void:
	_active.clear()
	if data == null or definitions_by_id == null:
		return
	for id in data.keys():
		if not definitions_by_id.has(id):
			continue
		var def := definitions_by_id[id] as StatusEffectDefinition
		if def == null:
			continue
		_active[id] = {
			"definition": def,
			"remaining": float(data[id]),
		}
