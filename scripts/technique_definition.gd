class_name TechniqueDefinition
extends Resource

## Immutable read-only data describing one learned technique.
## Mutable per-instance state (proficiency, uses) lives on LearnedTechnique,
## not here. Treat instances as shared definitions.

@export_group("Identity")
## Stable lookup key, e.g. "tech_aura_strike".
@export var id: String = ""
## Human-readable name for debug HUD / labels.
@export var display_name: String = "Technique"

@export_group("Cost")
@export var aura_cost: float = 10.0

@export_group("Execution")
## Working default execution family (strike | projectile | buff | ...).
@export var execution_type: String = "strike"
## Plain-language description of the base effect.
@export var base_effect: String = ""

@export_group("Proficiency")
## 0..1 basis for the starting proficiency when the technique is learned.
@export var compatibility: float = 0.5
@export var proficiency_modifiers: Dictionary = {}

@export_group("Tags")
@export var tags: PackedStringArray = []

## Guardian against accidental runtime mutation of shared data.
func _set(property: StringName, value: Variant) -> bool:
	if Engine.is_editor_hint():
		return false
	push_warning("TechniqueDefinition is immutable at runtime: " + property)
	return false
