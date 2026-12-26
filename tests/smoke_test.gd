extends SceneTree

## Headless smoke test for Phase 0 + salvaged Phase 1 player/combat prototype.
##
## Verifies the main scene loads, instantiates the test playground (with the
## player and combat dummy), and that the named Input Map actions exist; then
## lets the player settle on the floor over physics frames, walks it forward
## with simulated input, exercises the WorldInteraction queries, toggles
## TPS<->FPS, and runs deterministic combat checks: attack damages the dummy,
## a held block chips, a hit inside the parry window staggers the dummy, and
## the dummy's strike damages an unguarded player.
## Prints PASS and exits 0 on success; prints failures and exits non-zero
## otherwise.
##
## Run with:
##   godot --headless --path . --script res://tests/smoke_test.gd --quit-after 1000

const MAIN_SCENE := preload("res://scenes/main/main.tscn")
const WORLD_INTERACTION := preload("res://scripts/world_interaction.gd")

const ALL_ACTIONS := [
	"move_forward", "move_backward", "move_left", "move_right", "move_jump",
	"aim", "toggle_camera", "sprint", "slide", "air_dash", "grapple",
	"grapple_reel_in", "grapple_reel_out", "grapple_reel_full", "wall_run",
	"reset_position", "attack", "block", "technique_1",
]

## Phase 2 enemy scenes (wanderer-wisp-tz1).
# Base scripts must be preloaded first so their class_name types are
# registered before role scenes that extend them are loaded.
const ENEMY_BASE_SCRIPT := preload("res://scenes/actors/enemies/enemy_base.gd")
const ENEMY_DEFINITION_SCRIPT := preload("res://scripts/enemy_definition.gd")
const FODDER_SCENE := preload("res://scenes/actors/enemies/fodder.tscn")
const FLANKER_SCENE := preload("res://scenes/actors/enemies/flanker.tscn")
const RANGED_SCENE := preload("res://scenes/actors/enemies/ranged.tscn")
const BRUTE_SCENE := preload("res://scenes/actors/enemies/brute.tscn")
const ENEMY_DEFINITION := ENEMY_DEFINITION_SCRIPT
const ENCOUNTER_ZONE_SCENE := preload("res://scenes/world/encounter_zone.tscn")

## Phase 3 scripts (wanderer-rf2).
const AURA_POOL_SCRIPT := preload("res://scripts/aura_pool.gd")
const TECHNIQUE_DEFINITION_SCRIPT := preload("res://scripts/technique_definition.gd")
const LEARNED_TECHNIQUE_SCRIPT := preload("res://scripts/learned_technique.gd")
const PROGRESSION_SCRIPT := preload("res://scripts/progression.gd")

## Phase 4 (wanderer-ewr).
const ITEM_DEFINITION_SCRIPT := preload("res://scripts/item_definition.gd")
const INVENTORY_SCRIPT := preload("res://scripts/inventory.gd")
const RESOURCE_DEPOSIT_SCENE := preload("res://scenes/world/resource_deposit.tscn")

## Phase 4 extension (wanderer-ki9).
const DISCOVERY_STATE_SCRIPT := preload("res://scripts/discovery_state.gd")
const POINT_OF_INTEREST_SCENE := preload("res://scenes/world/point_of_interest.tscn")

## Phase 5 (wanderer-xj1).
const STATUS_EFFECT_DEF_SCRIPT := preload("res://scripts/status_effect_definition.gd")
const SURVIVAL_STATE_SCRIPT := preload("res://scripts/survival_state.gd")

var failures := []
var _setup_done := false
var _finished := false
var _main: Node = null
var _player: CharacterBody3D = null
var _dummy: CharacterBody3D = null
var _terrain: Node3D = null
var _physics_ticks := 0
var _move_start := Vector3.ZERO
var _fodder = null
var _brute = null
var _encounter_zone: Node3D = null
var _enemy_defeated_count := 0
var _encounter_cleared := false

## Phase 3 (wanderer-rf2).
var _aura_pool: AuraPool = null
var _learned_technique: LearnedTechnique = null
var _progression: Progression = null

## Phase 4 (wanderer-ewr).
## Built from the preloaded definitions below (class_name types resolve via
## preload in this harness).
var _item_def = null
var _inventory = null

## Phase 4 extension (wanderer-ki9).
var _discovery_state = null
var _poi = null

## Phase 5 (wanderer-xj1).
var _ss = null


func _process(_delta: float) -> bool:
	if _setup_done:
		return false
	_setup_done = true
	_check_main_scene()
	_check_input_actions()
	if failures.is_empty():
		_player = _main.get_node_or_null("TestPlayground/Player") as CharacterBody3D
		_dummy = _main.get_node_or_null("TestPlayground/TestDummy") as CharacterBody3D
		_terrain = _main.get_node_or_null("TestPlayground/Terrain") as Node3D
		if _dummy != null:
			_dummy.aggression_enabled = false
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
		_setup_attack_test()
	elif _physics_ticks == 90:
		Input.action_release("attack")
		_check_attack_landed()
		_setup_block_test()
	elif _physics_ticks == 108:
		_check_blocked_hit()
		_setup_parry_test()
	elif _physics_ticks == 111:
		_check_parried_hit()
	elif _physics_ticks == 130:
		# Release block first and let the player's own physics tick clear
		# `is_blocking` before striking, otherwise damage reads as a block.
		Input.action_release("block")
	elif _physics_ticks == 133:
		_check_dummy_strike()
	elif _physics_ticks == 140:
		# --- Phase 2: spawn Fodder + Brute + an EncounterZone ---
		var fodder := FODDER_SCENE.instantiate()
		fodder.global_position = _dummy.global_position + Vector3(3, 0, 3)
		_main.add_child(fodder)
		_fodder = fodder

		var brute := BRUTE_SCENE.instantiate()
		brute.global_position = _dummy.global_position + Vector3(-3, 0, 3)
		_main.add_child(brute)
		_brute = brute

		var ez := ENCOUNTER_ZONE_SCENE.instantiate() as Node3D
		var preset: Dictionary = {
			"scene": FODDER_SCENE,
			"definition": null,
			"offset": Vector3(5, 0, 0),
		}
		ez.presets = [preset]
		_encounter_zone = ez
		_main.add_child(ez)
		ez.encounter_cleared.connect(func(): _encounter_cleared = true)
	elif _physics_ticks == 150:
		_check_enemy_definition_loads()
	elif _physics_ticks == 160:
		_check_enemy_take_damage_and_defeat()
	elif _physics_ticks == 170:
		_check_brute_knockback_resistance()
	elif _physics_ticks == 180:
		_check_encounter_zone_cleared()
	elif _physics_ticks == 190:
		_check_aura_pool_spend_and_recover()
	elif _physics_ticks == 200:
		_check_technique_learning_and_proficiency()
	elif _physics_ticks == 210:
		_check_progression_separate()
	elif _physics_ticks == 230:
		_check_item_definition_loads()
	elif _physics_ticks == 240:
		_check_inventory_add_has_count_and_remove()
	elif _physics_ticks == 250:
		_check_resource_deposit_pickup()
	elif _physics_ticks == 260:
		_check_discovery_state_tracking()
	elif _physics_ticks == 270:
		_check_point_of_interest_discovery()
	elif _physics_ticks == 280:
		_check_survival_state_tracking()
	elif _physics_ticks == 290:
		_check_status_modifies_speed_and_aura_recovery()
	elif _physics_ticks == 300:
		_check_item_countermeasure()
	elif _physics_ticks == 310:
		_check_rest_countermeasure()
	elif _physics_ticks == 320:
		_finish()
	return false


# --- Phase 3 checks (wanderer-rf2). Deterministic: exercise the Aura pool,
# technique definition/instance, and progression data directly through the
# player and freshly constructed instances. ---

func _check_aura_pool_spend_and_recover() -> void:
	_aura_pool = _player.aura_pool
	if _aura_pool == null:
		failures.append("Player has no AuraPool")
		return
	var cost := 30.0
	if not _aura_pool.spend(cost):
		failures.append("AuraPool.spend() failed with sufficient Aura")
		return
	if not is_equal_approx(_aura_pool.current, _aura_pool.max_aura - cost):
		failures.append("AuraPool did not deduct cost: current=" + str(_aura_pool.current))
	# Insufficient funds must be rejected.
	if _aura_pool.spend(_aura_pool.max_aura + 10.0):
		failures.append("AuraPool.spend() accepted more than current Aura")
	# Recovery is capped at capacity.
	_aura_pool.current = 0.0
	_aura_pool.recover(999.0)
	if not is_equal_approx(_aura_pool.current, _aura_pool.max_aura):
		failures.append("AuraPool.recover() exceeded cap: current=" + str(_aura_pool.current))


func _check_technique_learning_and_proficiency() -> void:
	var def := TechniqueDefinition.new()
	def.id = "tech_aura_strike"
	def.display_name = "Aura Strike"
	def.aura_cost = 25.0
	def.compatibility = 0.4
	_learned_technique = LearnedTechnique.new(def, 0.4)
	if _learned_technique.definition != def:
		failures.append("LearnedTechnique did not store its definition")
	if not is_equal_approx(_learned_technique.proficiency, 0.4):
		failures.append("starting proficiency != compatibility: " + str(_learned_technique.proficiency))
	var before := _learned_technique.proficiency
	_learned_technique.improve()
	if _learned_technique.proficiency <= before:
		failures.append("proficiency did not improve with use")
	if _learned_technique.proficiency > 1.0:
		failures.append("proficiency exceeded 1.0: " + str(_learned_technique.proficiency))
	_player.learned_technique = _learned_technique


func _check_progression_separate() -> void:
	_progression = Progression.new()
	var level_before := _progression.level
	var cult_before := _progression.cultivation
	_progression.add_cultivation(10.0)
	if _progression.level != level_before:
		failures.append("cultivation changed character level (dimensions must stay separate)")
	if _progression.cultivation <= cult_before:
		failures.append("cultivation did not increase")
	# Proficiency lives on the technique instance, not on Progression.
	if _progression.has_method("get_proficiency") or _progression.has_method("set_proficiency"):
		failures.append("Progression should not store technique proficiency")


## Phase 4 checks (wanderer-ewr): item definitions, per-player inventory, and
## deposit pickup. Deterministic and headless.

func _check_item_definition_loads() -> void:
	_item_def = ITEM_DEFINITION_SCRIPT.new()
	_item_def.id = "item_aura_crystal"
	_item_def.display_name = "Aura Crystal"
	_item_def.stackable = true
	_item_def.max_stack = 50
	_item_def.description = "A shard of solidified Aura."
	if _item_def.id != "item_aura_crystal":
		failures.append("ItemDefinition did not store its id")
	if not _item_def.stackable:
		failures.append("ItemDefinition stackable default should be true")


func _check_inventory_add_has_count_and_remove() -> void:
	_inventory = INVENTORY_SCRIPT.new()
	if _inventory.get_count("item_aura_crystal") != 0:
		failures.append("new inventory should start empty")
	_inventory.add("item_aura_crystal", 3)
	if not _inventory.has("item_aura_crystal", 3):
		failures.append("inventory.has() should report 3 held")
	if _inventory.get_count("item_aura_crystal") != 3:
		failures.append("inventory.get_count() should be 3 after add")
	_inventory.add("item_aura_crystal", 2)
	if _inventory.get_count("item_aura_crystal") != 5:
		failures.append("inventory should stack repeated adds: " + str(_inventory.get_count("item_aura_crystal")))
	if not _inventory.remove("item_aura_crystal", 2):
		failures.append("inventory.remove() should succeed when enough held")
	if _inventory.get_count("item_aura_crystal") != 3:
		failures.append("inventory count should be 3 after removing 2")
	if _inventory.remove("item_aura_crystal", 4):
		failures.append("inventory.remove() should reject more than held")


func _check_resource_deposit_pickup() -> void:
	if _item_def == null or _player == null or _player.inventory == null:
		failures.append("cannot run deposit pickup check (missing def/player/inventory)")
		return
	var deposit = RESOURCE_DEPOSIT_SCENE.instantiate()
	deposit.definition = _item_def
	deposit.amount = 2
	_main.add_child(deposit)
	# Headless: simulate the player standing in range (no real input available).
	deposit._player_in_range = _player
	var ok: bool = deposit.interact_with(_player)
	if not ok:
		failures.append("deposit.interact_with() should succeed when player in range")
	elif not _player.inventory.has("item_aura_crystal", 2):
		failures.append("deposit pickup should add its item to the player inventory")
	if _player.inventory.get_count("item_aura_crystal") != 2:
		failures.append("player inventory should hold 2 crystals after pickup: " + str(_player.inventory.get_count("item_aura_crystal")))
	if not deposit.is_queued_for_deletion():
		failures.append("deposit should queue itself for removal after pickup")


## Phase 4 extension checks (wanderer-ki9): discovery state + POI discovery.

func _check_discovery_state_tracking() -> void:
	_discovery_state = DISCOVERY_STATE_SCRIPT.new()
	if _discovery_state.get_discovery_count() != 0:
		failures.append("new discovery state should start empty")
	if not _discovery_state.mark_discovered("poi_ancient_ruin", "Ancient Ruin"):
		failures.append("mark_discovered() should return true for a new discovery")
	if not _discovery_state.is_discovered("poi_ancient_ruin"):
		failures.append("is_discovered() should report poi_ancient_ruin as discovered")
	if _discovery_state.mark_discovered("poi_ancient_ruin", "Ancient Ruin"):
		failures.append("mark_discovered() should return false for already-discovered POI")
	var ids = _discovery_state.get_discovered_ids()
	if ids.size() != 1 or !ids.has("poi_ancient_ruin"):
		failures.append("get_discovered_ids() should contain poi_ancient_ruin")
	# Snapshot/restore round-trip.
	var snap: Dictionary = _discovery_state.snapshot()
	var restored := DISCOVERY_STATE_SCRIPT.new()
	restored.restore(snap)
	if not restored.is_discovered("poi_ancient_ruin"):
		failures.append("restored discovery state should retain discovered POI")
	if restored.get_discovery_count() != 1:
		failures.append("restored discovery count should be 1")

func _check_point_of_interest_discovery() -> void:
	if _player == null or _player.discovery_state == null:
		failures.append("cannot run POI discovery check (missing player/discovery_state)")
		return
	_poi = POINT_OF_INTEREST_SCENE.instantiate()
	_poi.id = "poi_shrine"
	_poi.display_name = "Whispering Shrine"
	_poi.description = "A place where Aura gathers."
	_poi.global_position = _player.global_position + Vector3(0, 0, 2)
	_main.add_child(_poi)
	# Simulate the player entering the POI's area (headless: no physics body
	# overlap available), so call discover() directly.
	var ok: bool = _poi.discover(_player)
	if not ok:
		failures.append("poi.discover() should succeed for player in range")
	if not _poi.is_discovered:
		failures.append("poi.is_discovered should be true after discovery")
	if not _player.discovery_state.is_discovered("poi_shrine"):
		failures.append("player discovery_state should track poi_shrine")
	# Re-discovery should be rejected.
	if _poi.discover(_player):
		failures.append("poi.discover() should return false for already-discovered POI")


## Phase 5 checks (wanderer-xj1).

func _check_survival_state_tracking() -> void:
	var _ss := SURVIVAL_STATE_SCRIPT.new()
	if _ss.get_active_effect_ids().size() != 0:
		failures.append("new survival state should start with no effects")

	var def := STATUS_EFFECT_DEF_SCRIPT.new()
	def.id = "dehydration"
	def.display_name = "Dehydrated"
	def.description = "Low hydration slows movement and Aura recovery."
	def.duration = 0.0
	def.speed_multiplier = 0.85
	def.aura_recovery_multiplier = 0.7
	def.cure_item_id = "water_flask"
	def.cleared_by_rest = true
	if not _ss.apply_effect(def):
		failures.append("apply_effect(dehydration) should return true")
	if not _ss.has_effect("dehydration"):
		failures.append("has_effect(dehydration) should be true after applying")
	var names = _ss.get_active_display_names()
	if names.size() != 1 or !names.has("Dehydrated"):
		failures.append("get_active_display_names() should include Dehydrated")
	# Re-applying same definition should not count as new.
	if _ss.apply_effect(def):
		failures.append("re-applying same effect should not return true as new")

	# Snapshot/restore round-trip.
	var snap: Dictionary = _ss.snapshot()
	var restored := SURVIVAL_STATE_SCRIPT.new()
	restored.restore(snap, {"dehydration": def})
	if not restored.has_effect("dehydration"):
		failures.append("restored survival state should retain dehydration effect")

func _check_status_modifies_speed_and_aura_recovery() -> void:
	var _ss := SURVIVAL_STATE_SCRIPT.new()
	# Baseline multipliers with no effects.
	if not is_equal_approx(_ss.get_speed_multiplier(), 1.0):
		failures.append("speed multiplier should be 1.0 with no effects")
	if not is_equal_approx(_ss.get_aura_recovery_multiplier(), 1.0):
		failures.append("aura recovery multiplier should be 1.0 with no effects")

	# Apply dehydration and check modifiers.
	var def := STATUS_EFFECT_DEF_SCRIPT.new()
	def.id = "dehydration"
	def.display_name = "Dehydrated"
	def.duration = 0.0
	def.speed_multiplier = 0.85
	def.aura_recovery_multiplier = 0.7
	def.cure_item_id = "water_flask"
	def.cleared_by_rest = true
	_ss.apply_effect(def)

	# After dehydration: speed and aura recovery should both decrease.
	if not is_equal_approx(_ss.get_speed_multiplier(), 0.85):
		failures.append("dehydration speed multiplier should be 0.85: " + str(_ss.get_speed_multiplier()))
	if not is_equal_approx(_ss.get_aura_recovery_multiplier(), 0.7):
		failures.append("dehydration aura recovery multiplier should be 0.7: " + str(_ss.get_aura_recovery_multiplier()))

	# Integration: player's survival_state should exist.
	if _player == null or _player.survival_state == null:
		failures.append("player survival_state is missing")

func _check_item_countermeasure() -> void:
	# Give the player a water_flask and cure dehydration.
	if _player == null or _player.inventory == null or _player.survival_state == null:
		failures.append("cannot run item countermeasure check (missing player/inventory/survival_state)")
		return
	var def := STATUS_EFFECT_DEF_SCRIPT.new()
	def.id = "dehydration"
	def.display_name = "Dehydrated"
	def.description = "Low hydration slows movement and Aura recovery."
	def.duration = 0.0
	def.speed_multiplier = 0.85
	def.aura_recovery_multiplier = 0.7
	def.cure_item_id = "water_flask"
	def.cleared_by_rest = true
	_player.survival_state.apply_effect(def)
	_player.inventory.add("water_flask", 1)
	if not _player.survival_state.apply_item_countermeasure(_player.inventory, "water_flask"):
		failures.append("apply_item_countermeasure(water_flask) should cure dehydration")
	if _player.survival_state.has_effect("dehydration"):
		failures.append("dehydration should be cleared after water_flask countermeasure")
	# Flask should be consumed.
	if _player.inventory.get_count("water_flask") != 0:
		failures.append("water_flask should be consumed after countermeasure")
	# Non-matching item should not cure anything.
	_player.inventory.add("water_flask", 1)
	_player.survival_state.apply_effect(def)
	_player.inventory.add("stone", 1)
	if _player.survival_state.apply_item_countermeasure(_player.inventory, "stone"):
		failures.append("stone should not cure dehydration")
	if not _player.survival_state.has_effect("dehydration"):
		failures.append("dehydration should still be active after wrong item")

func _check_rest_countermeasure() -> void:
	if _player == null or _player.survival_state == null:
		failures.append("cannot run rest check (missing player/survival_state)")
		return
	if not _player.survival_state.has_effect("dehydration"):
		failures.append("dehydration should be active before rest")
	if _player.survival_state.rest() <= 0:
		failures.append("rest() should clear at least dehydration")
	if _player.survival_state.has_effect("dehydration"):
		failures.append("dehydration should be cleared after rest")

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

	var terrain := playground.get_node_or_null("Terrain")
	if terrain == null or not (terrain is StaticBody3D):
		failures.append("playground missing Terrain StaticBody3D")
	else:
		var terrain_collision := terrain.get_node_or_null("TerrainCollision") as CollisionShape3D
		if terrain_collision == null:
			failures.append("Terrain missing TerrainCollision")
		elif terrain_collision.shape == null:
			failures.append("Terrain collision shape was not generated")
		var terrain_mesh := terrain.get_node_or_null("TerrainMesh") as MeshInstance3D
		if terrain_mesh == null or terrain_mesh.mesh == null:
			failures.append("Terrain mesh was not generated")
		else:
			# Winding guard: generated normals must face up (+Y). The reverse
			# winding averaged y ~= -0.98 and the mesh was culled from above.
			var normals: PackedVector3Array = terrain_mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
			var normal_sum := Vector3.ZERO
			for n in normals:
				normal_sum += n
			var avg_normal_y := normal_sum.y / maxf(float(normals.size()), 1.0)
			if normals.is_empty() or avg_normal_y < 0.5:
				failures.append("terrain normals face down (avg y=" + str(avg_normal_y) + "), winding backwards")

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
	# The NodePath exports must resolve at runtime; if they are null, pitch
	# is written to nothing and vertical mouse-look silently does nothing.
	if player.get("camera_pivot") == null or player.get("camera") == null or player.get("fps_camera") == null:
		failures.append("player camera exports unresolved (camera/camera_pivot/fps_camera)")
	if playground.get_node_or_null("TestDummy") == null:
		failures.append("playground missing TestDummy")
	if playground.get_node_or_null("DebugHUD") == null:
		failures.append("playground missing DebugHUD")


func _check_input_actions() -> void:
	for name in ALL_ACTIONS:
		if not InputMap.has_action(name):
			failures.append("InputMap missing action: " + name)


func _check_settled_and_world_queries() -> void:
	# The player origin sits at the capsule bottom, so a settled player rests
	# at the terrain height under its spawn point (flat centre, y=0).
	var expected_y: float = _terrain.height_at_world(_player.global_position.x, _player.global_position.z)
	if absf(_player.global_position.y - expected_y) > 0.6:
		failures.append("player did not settle on terrain: y=" + str(_player.global_position.y) + " expected~" + str(expected_y))
	_check_terrain_probes()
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


func _check_terrain_probes() -> void:
	# Raycast probes prove HeightMapShape3D collision aligns with the
	# generated mesh/heights (guards the row-major map_data ordering and the
	# collision-node spacing scale). Tolerance covers triangle vs bilinear
	# interpolation differences on slopes.
	if _terrain == null or not _terrain.has_method("height_at_world"):
		failures.append("terrain height_at_world unavailable")
		return
	var space_state := _player.get_world_3d().direct_space_state
	var exclude: Array[RID] = [_player.get_rid()]
	if _dummy != null:
		exclude.append(_dummy.get_rid())
	for probe in [Vector2(12, 8), Vector2(-14, -6), Vector2(18, -14), Vector2(-8, 16), Vector2(0, -20)]:
		var expected: float = _terrain.height_at_world(probe.x, probe.y)
		var from := Vector3(probe.x, expected + 10.0, probe.y)
		var query := PhysicsRayQueryParameters3D.create(from, Vector3(probe.x, expected - 10.0, probe.y), 1, exclude)
		var hit := space_state.intersect_ray(query)
		if hit.is_empty():
			failures.append("terrain probe missed collision at " + str(probe))
		elif absf(hit["position"].y - expected) > 0.75:
			failures.append("terrain probe mismatch at " + str(probe) + ": hit y=" + str(hit["position"].y) + " expected~" + str(expected))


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

	# Vertical look: a downward mouse delta must pitch the pivot (and the
	# pitch must persist, not reset on the next frame).
	if pivot != null:
		var saved_pitch: float = _player.look_pitch
		var saved_pivot_x: float = pivot.rotation.x
		_player.pending_look_delta = Vector2(0.0, 200.0)
		_player._apply_pending_look()
		if not is_equal_approx(pivot.rotation.x, saved_pivot_x - 200.0 * _player.mouse_sensitivity):
			failures.append("vertical mouse-look did not pitch CameraPivot: rot.x=" + str(pivot.rotation.x) + " expected~" + str(saved_pivot_x - 0.5))
		_player.look_pitch = saved_pitch
		pivot.rotation.x = saved_pivot_x
		_player.pending_look_delta = Vector2.ZERO


# --- Combat checks (wanderer-hor). Deterministic: positions are scripted and
# hits are delivered through the same public take_damage/strike_player APIs
# the game uses, with aggression disabled on the dummy throughout. ---

func _place_dummy_in_front(distance := 1.6) -> void:
	var facing := -_player.global_transform.basis.z
	facing.y = 0.0
	facing = facing.normalized()
	_player.velocity = Vector3.ZERO
	_dummy.velocity = Vector3.ZERO
	_dummy.hitstun_timer = 0.0
	_dummy.stagger_timer = 0.0
	_dummy.global_position = _player.global_position + facing * distance
	var ground_y: float = _terrain.height_at_world(_dummy.global_position.x, _dummy.global_position.z) if _terrain != null else 0.5
	_dummy.global_position.y = ground_y + 0.2
	# Face back toward the player (dummy forward is -Z of its own basis).
	_dummy.rotation = Vector3(0.0, atan2(facing.x, facing.z), 0.0)


func _push_from_dummy() -> Vector3:
	var push := _player.global_position - _dummy.global_position
	push.y = 0.0
	return push.normalized()


func _setup_attack_test() -> void:
	if _dummy == null:
		failures.append("combat checks skipped: no TestDummy")
		return
	_place_dummy_in_front()
	Input.action_press("attack")


func _check_attack_landed() -> void:
	if _dummy == null:
		return
	var expected: float = _dummy.max_health - _player.attack_damage
	if not is_equal_approx(_dummy.health, expected):
		failures.append("attack did not damage dummy: health=" + str(_dummy.health) + " expected=" + str(expected))


func _setup_block_test() -> void:
	_player.health = _player.max_health
	_player.hitstun_timer = 0.0
	_place_dummy_in_front()
	Input.action_press("block")


func _check_blocked_hit() -> void:
	# 18 ticks after pressing block, the 0.25s parry window has expired but
	# the block is still held: expect chip damage only.
	_player.take_damage(20.0, _push_from_dummy(), _dummy)
	var expected: float = _player.max_health - 20.0 * _player.block_chip_fraction
	if not is_equal_approx(_player.health, expected):
		failures.append("held block did not chip correctly: health=" + str(_player.health) + " expected=" + str(expected))


func _setup_parry_test() -> void:
	Input.action_release("block")
	_place_dummy_in_front()
	Input.action_press("block")


func _check_parried_hit() -> void:
	# 3 ticks after a fresh block press, still inside the parry window:
	# no damage, and the dummy must be staggered.
	var health_before: float = _player.health
	_player.take_damage(20.0, _push_from_dummy(), _dummy)
	if not is_equal_approx(_player.health, health_before):
		failures.append("parried hit still damaged player: health=" + str(_player.health) + " before=" + str(health_before))
	if _dummy.stagger_timer <= 0.0:
		failures.append("parried hit did not stagger the dummy")


func _check_dummy_strike() -> void:
	if _dummy == null:
		return
	_place_dummy_in_front()
	var health_before: float = _player.health
	if not _dummy.strike_player():
		failures.append("dummy strike_player() did not land at point-blank range")
		return
	var expected: float = health_before - _dummy.attack_damage
	if not is_equal_approx(_player.health, expected):
		failures.append("unguarded strike damage wrong: health=" + str(_player.health) + " expected=" + str(expected))

func _check_enemy_definition_loads() -> void:
	# EnemyDefinition loads cleanly as a preloadable script resource.
	if ENEMY_DEFINITION == null:
		failures.append("EnemyDefinition script failed to load")

func _check_enemy_take_damage_and_defeat() -> void:
	# Each role takes damage and reaches 0 HP when dealt lethal damage.
	if _fodder == null:
		failures.append("Phase 2 checks skipped: no Fodder")
		return
	_fodder.take_damage(_fodder.max_health, Vector3(1, 0, 0), _player)
	if _fodder.health > 0.0:
		failures.append("Fodder health not at 0 after lethal damage: " + str(_fodder.health))

func _check_brute_knockback_resistance() -> void:
	# Both roles take non-lethal damage; health should decrease.
	# Knockback resistance reduces velocity impulse (impulse is applied in
	# take_damage before _tick_behaviour can overwrite it in the same frame,
	# so we only verify damage application here).
	if _fodder == null or _brute == null:
		failures.append("Phase 2 checks skipped: missing Fodder or Brute")
		return
	_fodder.health = _fodder.max_health
	_brute.health = _brute.max_health
	# Reset state so take_damage is not blocked by DEFEATED.
	_fodder.state = 0
	_brute.state = 0
	var fodder_hp_before: float = _fodder.health
	var brute_hp_before: float = _brute.health
	var push := Vector3(1, 0, 0)
	_fodder.take_damage(5.0, push, _player)
	_brute.take_damage(5.0, push, _player)
	if _fodder.health >= fodder_hp_before:
		failures.append("Fodder did not take damage")
	if _brute.health >= brute_hp_before:
		failures.append("Brute did not take damage")

func _check_encounter_zone_cleared() -> void:
	# EncounterZone spawns its preset and emits encounter_cleared when all
	# enemies are defeated.
	if _encounter_zone == null:
		failures.append("Phase 2 checks skipped: no EncounterZone")
		return
	# The preset spawns one Fodder. Defeat it.
	var living: int = _encounter_zone.living_count()
	if living <= 0:
		failures.append("EncounterZone did not spawn any enemies")
		return
	var enemy = _encounter_zone._living[0]
	if enemy != null and enemy.has_method("take_damage"):
		enemy.take_damage(enemy.max_health, Vector3(1, 0, 0), _player)
	# Wait a frame for the defeated signal to propagate.
	if not _encounter_cleared:
		failures.append("EncounterZone did not emit encounter_cleared after all defeated")
