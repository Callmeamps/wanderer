extends SceneTree

## Headless smoke test for Phase 0.
##
## Verifies the main scene loads, instantiates the test playground, and that the
## named Input Map actions exist. Prints PASS and exits 0 on success; prints the
## failures and exits non-zero otherwise.
##
## Run with:
##   godot --headless --path . --script res://tests/smoke_test.gd --quit-after 300

const MAIN_SCENE := preload("res://scenes/main/main.tscn")

var failures := []
var _ran := false

func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true

	_check_main_scene()
	_check_input_actions()

	if failures.is_empty():
		print("PASS")
		quit()
	else:
		for f in failures:
			print("FAIL: " + f)
		# Force a non-zero process exit on failure.
		var _nil: Object = null
		_nil.does_not_exist()
	return true


func _check_main_scene() -> void:
	var main := MAIN_SCENE.instantiate()
	get_root().add_child(main)

	var playground := main.get_node_or_null("TestPlayground")
	if playground == null:
		failures.append("main scene did not instantiate TestPlayground")
		main.queue_free()
		return

	var floor := playground.get_node_or_null("Floor")
	if floor == null or not (floor is StaticBody3D):
		failures.append("playground missing Floor StaticBody3D")
	elif floor.get_node_or_null("CollisionShape3D") == null:
		failures.append("Floor missing CollisionShape3D")

	if playground.get_node_or_null("DirectionalLight3D") == null:
		failures.append("playground missing DirectionalLight3D")

	if playground.get_node_or_null("Camera3D") == null:
		failures.append("playground missing Camera3D")

	main.queue_free()


func _check_input_actions() -> void:
	for name in ["move_forward", "move_backward", "move_left", "move_right", "move_jump"]:
		if not InputMap.has_action(name):
			failures.append("InputMap missing action: " + name)
