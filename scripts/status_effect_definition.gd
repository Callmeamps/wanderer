class_name StatusEffectDefinition
extends Resource

## Shared immutable definition for a survival status effect.
## Mutable per-player runtime state (active effects, remaining duration)
## lives in SurvivalState, never on this Resource.

## Stable unique identifier (e.g. "dehydration", "exhaustion").
@export var id: String = ""
## Human-readable label shown in UI.
@export var display_name: String = ""
## Short description of what the condition represents.
@export var description: String = ""
## Duration in seconds. 0.0 or less means persistent until cured or rested off.
@export var duration: float = 0.0
## Movement speed multiplier applied while active (1.0 = no change).
@export var speed_multiplier: float = 1.0
## Aura recovery rate multiplier applied while active (1.0 = no change).
@export var aura_recovery_multiplier: float = 1.0
## Optional Inventory item_id that cures this effect when consumed.
@export var cure_item_id: String = ""
## Whether resting clears this effect.
@export var cleared_by_rest: bool = true
