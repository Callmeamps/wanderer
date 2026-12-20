class_name AuraPool
extends RefCounted

signal changed(current: float, maximum: float)

## One supernatural resource: Aura. Behaves like mana; no separate pools.
@export_group("Aura")
## Maximum/capacity of the pool.
@export var max_aura: float = 100.0
## Recovery per second, clamped to max_aura. WORKING DEFAULT.
@export var recovery_rate: float = 20.0

## Current Aura. Cultivation/level/proficiency are tracked elsewhere.
var current: float = max_aura

## Attempt to spend `amount`. Returns false when insufficient Aura.
func spend(amount: float) -> bool:
	if amount <= 0.0:
		return true
	if current >= amount:
		current -= amount
		changed.emit(current, max_aura)
		return true
	return false

## Tick-based recovery, capped at capacity. Call each physics frame.
func recover(delta: float) -> void:
	var previous := current
	current = clampf(current + recovery_rate * delta, 0.0, max_aura)
	if current != previous:
		changed.emit(current, max_aura)
