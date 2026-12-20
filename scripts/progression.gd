class_name Progression
extends RefCounted

signal level_changed(level: int)
signal cultivation_changed(cultivation: float)

## Broad character progression. Separate from cultivation and proficiency.
var level: int = 1
## Cultivation develops the player's own Aura. Separate from level and from
## individual technique proficiency.
var cultivation: float = 0.0

func add_cultivation(amount: float) -> void:
	cultivation = clampf(cultivation + amount, 0.0, 100.0)
	cultivation_changed.emit(cultivation)
