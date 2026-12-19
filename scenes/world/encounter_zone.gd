class_name EncounterZone
extends Node3D

## Phase 2 encounter spawner.
##
## Spawns fixed preset arrays of enemies, tracks living enemies via their
## `defeated` signal, and emits `encounter_cleared` when all are defeated.
## Provides a `reset()` helper to respawn all enemies.

signal encounter_cleared

@export_group("Presets")
## Each preset: { "scene": PackedScene, "definition": EnemyDefinition,
## "offset": Vector3 }. Enemies spawn at `global_position + offset`.
@export var presets: Array = []

var _living: Array = []

func _ready() -> void:
	_spawn_all()

func _spawn_all() -> void:
	for preset in presets:
		var scene: PackedScene = preset["scene"]
		if scene == null:
			continue
		var enemy := scene.instantiate()
		var definition = preset["definition"]
		if definition != null and enemy.has("definition"):
			enemy.definition = definition
		var offset: Vector3 = preset["offset"]
		if offset == null:
			offset = Vector3.ZERO
		enemy.global_position = global_position + offset
		enemy.connect("defeated", Callable(self, "_on_enemy_defeated").bind(enemy))
		_living.append(enemy)
		get_tree().get_root().add_child(enemy)

func _on_enemy_defeated(enemy: Object) -> void:
	enemy.disconnect("defeated", Callable(self, "_on_enemy_defeated").bind(enemy))
	_living.erase(enemy)
	if _living.is_empty():
		encounter_cleared.emit()

## Respawn all preset enemies. Callable from tests or DebugHUD.
func reset() -> void:
	for enemy in _living:
		if enemy != null and enemy.is_inside_tree():
			enemy.queue_free()
	_living.clear()
	_spawn_all()

## Number of enemies currently alive.
func living_count() -> int:
	return _living.size()
