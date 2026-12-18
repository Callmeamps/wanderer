extends SceneTree

## Headless smoke test for Phase 0 + salvaged Phase 1 player prototype.
##
## Verifies the main scene loads, instantiates the test playground (with the
## player), and that the named Input Map actions exist; then lets the player
## settle on the floor over physics frames, walks it forward with simulated
## input, exercises the WorldInteraction queries, and toggles TPS<->FPS.
## Prints PASS and exits 0 on success; prints failures and exits non-zero
## otherwise.
##
## Run with:
##   godot --headless --path . --script res://tests/smoke_test.gd --quit-after 300

const MAIN_SCENE := preload("res://scenes/main/main.tscn")
const WORLD_INTERACTION := preload("res://scripts/world_interaction.gd")

const ALL_ACTIONS := [
	"move_forward", "move_backward", "move_left", "move_right", "move_jump",
	"aim", "toggle_camera", "sprint", "slide", "air_dash", "grapple",
	"grapple_reel_in", "grapple_reel_out", "grapple_reel_full", "wall_run",
	"reset_position",
]

var failures := []
var _setup_done := false
var _finished := false
var _main: Node = null
var _player: CharacterBody3D = null
var _physics_ticks := 0
var _move_start := Vector3.ZERO


func _process(_delta: float) -> bool:
	if _setup_done:
		return false
	_setup_done = true
	_check_main_scene()
	_check_input_actions()
	if failures.is_empty():
		_player = _main.get_node_or_null("TestPlayground/Player") as CharacterBody3D
	return false


func _physics_process(_delta: float) -> bool:
	if _finished or not _setup_done or _player == null:
		return false
	_physics_ticks += 1

	if _physics_ticks == 30:
		_check_settled_and_world_queries()
		_move_start = _player.global_position
		Input.action_press("move_forward")
	elif _physics_ticks == 75:
		Input.action_release("move_forward")
		_check_movement_and_camera()
		_finish()
	return false


func _finish() -> void:
	_finished = true
	if _main != null:
		_main.queue_free()
	if failures.is_empty():
		print("PASS")
		quit()
	else:
		for f in failures:
			print("FAIL: " + f)
		# Force a non-zero process exit on failure.
		var _nil: Object = null
		_nil.does_not_exist()


func _check_main_scene() -> void:
	_main = MAIN_SCENE.instantiate()
	get_root().add_child(_main)

	var playground := _main.get_node_or_null("TestPlayground")
	if playground == null:
		failures.append("main scene did not instantiate TestPlayground")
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

	_check_player_structure(playground)


func _check_player_structure(playground: Node) -> void:
	var player := playground.get_node_or_null("Player") as CharacterBody3D
	if player == null:
		failures.append("playground missing Player CharacterBody3D")
		return
	if player.get_node_or_null("CollisionShape3D") == null:
		failures.append("Player missing CollisionShape3D")
	var pivot := player.get_node_or_null("CameraPivot")
	if pivot == null or not (pivot is SpringArm3D):
		failures.append("Player missing CameraPivot SpringArm3D")
	elif pivot.get_node_or_null("TPSCamera") == null:
		failures.append("CameraPivot missing TPSCamera")
	if player.get_node_or_null("FPSCamera") == null:
		failures.append("Player missing sibling FPSCamera")


func _check_input_actions() -> void:
	for name in ALL_ACTIONS:
		if not InputMap.has_action(name):
			failures.append("InputMap missing action: " + name)


func _check_settled_and_world_queries() -> void:
	# Floor top is at y=0.5 (1-unit box centred on the origin); the body
	# origin sits at the capsule bottom, so a settled player rests near 0.5.
	if absf(_player.global_position.y - 0.5) > 0.6:
		failures.append("player did not settle near floor top, y=" + str(_player.global_position.y))
	if not _player.is_on_floor():
		failures.append("player not on floor after settling")

	var space_state := _player.get_world_3d().direct_space_state
	var exclude: Array[RID] = [_player.get_rid()]
	var wall_hit = WORLD_INTERACTION.query_wall_contact(
		space_state, _player.global_position + Vector3(0.0, 0.25, 0.0), 0.85,
		WORLD_INTERACTION.WALL_MASK, exclude)
	if wall_hit.valid:
		failures.append("expected no wall contact in open playground")

	var camera := _player.get_node_or_null("CameraPivot/TPSCamera") as Camera3D
	if camera != null:
		var grapple_hit = WORLD_INTERACTION.query_grapple_candidate(
			space_state, camera.global_position, -camera.global_transform.basis.z,
			114.0, 8.0, exclude)
		# The tolerance fan pitches down onto the floor, so a hit is expected;
		# this only pins the returned SurfaceHit shape (valid/point/normal).
		if not ("valid" in grapple_hit and "point" in grapple_hit and "normal" in grapple_hit):
			failures.append("grapple query did not return a SurfaceHit")


func _check_movement_and_camera() -> void:
	var displacement := _move_start - _player.global_position
	# Forward is -Z for the unrotated player; ~0.75s of walking must move it.
	if displacement.z < 1.5:
		failures.append("player barely moved forward, displacement=" + str(displacement))
	if not _player.is_on_floor():
		failures.append("player left the floor while walking on flat ground")

	var pivot := _player.get_node_or_null("CameraPivot")
	var fps_camera := _player.get_node_or_null("FPSCamera") as Camera3D
	if pivot != null and pivot.has_method("toggle_camera") and fps_camera != null:
		pivot.toggle_camera()
		if not pivot.fps_mode or not fps_camera.current:
			failures.append("toggle_camera did not switch to FPS camera")
		pivot.toggle_camera()
		if pivot.fps_mode:
			failures.append("toggle_camera did not switch back to TPS camera")
	else:
		failures.append("camera toggle unavailable (missing pivot/toggle/FPS camera)")
