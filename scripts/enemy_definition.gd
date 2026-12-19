class_name EnemyDefinition
extends Resource

## Immutable read-only data describing one enemy role's stats and presentation.
##
## Mutable per-instance runtime state (health, timers, state machine) lives on
## the enemy instance (enemy_base), not here. Treat instances of this Resource
## as shared definitions — never mutate them at runtime.

@export_group("Identity")
## Stable lookup key, e.g. "enemy_fodder", "enemy_brute".
@export var id: String = ""

## Human-readable name for debug HUD / labels.
@export var display_name: String = "Enemy"

@export_group("Roles")
## Functional role tags (Fodder, Flanker, Ranged, Brute, ...). A definition
## may carry multiple tags; role scenes pick the behaviour they need.
@export var roles: PackedStringArray = []

@export_group("Stats")
@export var max_health: float = 40.0
@export var walk_speed: float = 4.0
@export var attack_damage: float = 12.0
@export var attack_range: float = 2.0
@export var attack_cooldown_duration: float = 1.4
## 0.0 = full knockback, 1.0 = immune to knockback.
@export var knockback_resistance: float = 0.0

@export_group("Timing")
@export var telegraph_duration: float = 0.6
@export var hitstun_duration: float = 0.25
@export var stagger_duration: float = 1.5

@export_group("Presentation")
## Placeholder visuals until real art exists. Role scenes override these.
@export var body_color: Color = Color(0.8, 0.25, 0.2, 1.0)
@export var body_scale: float = 1.0

@export_group("Reward")
## Optional id of a drop/reward granted when defeated. Empty = none (Phase 3+).
@export var reward_id: String = ""

## Guardian against accidental runtime mutation of shared data. Editor
## inspection still works; runtime writes are rejected.
func _set(property: StringName, value: Variant) -> bool:
	if Engine.is_editor_hint():
		return false
	push_warning("EnemyDefinition is immutable at runtime: " + property)
	return false
