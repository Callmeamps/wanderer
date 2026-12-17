extends Node3D

## Entry scene for the project.
##
## The main scene owns which test space is loaded, so the boot path stays in one
## place. The playground is instantiated explicitly instead of being reached
## through a scene-tree path that lives outside this scene.

const PLAYGROUND_SCENE := preload("res://scenes/world/test_playground.tscn")

## Currently loaded playground. Exposed so tests and future tooling can inspect
## the active space without reaching into private state.
var playground: Node3D = null


func _ready() -> void:
	load_playground()


## (Re)loads the test playground as a child of this scene.
func load_playground() -> void:
	if playground != null:
		remove_child(playground)
		playground.queue_free()
		playground = null

	var instance := PLAYGROUND_SCENE.instantiate()
	playground = instance
	add_child(instance)