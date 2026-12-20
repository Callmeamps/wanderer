class_name LearnedTechnique
extends RefCounted

signal proficiency_changed(technique_id: String, proficiency: float)

## Immutable shared definition; never mutated at runtime.
@export var definition: TechniqueDefinition = null
## Per-player proficiency (0..1). Separate from character level/cultivation.
var proficiency: float = 0.0
var uses: int = 0

func _init(def: TechniqueDefinition, starting_proficiency: float) -> void:
	definition = def
	proficiency = clampf(starting_proficiency, 0.0, 1.0)

## Use-based improvement with diminishing returns, capped at 1.0.
func improve() -> void:
	proficiency = clampf(proficiency + (1.0 - proficiency) * 0.1, 0.0, 1.0)
	uses += 1
	proficiency_changed.emit(definition.id, proficiency)
