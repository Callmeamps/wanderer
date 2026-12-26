class_name PlayerController
extends CharacterBody3D

const WorldInteraction := preload("res://scripts/world_interaction.gd")
const Inventory := preload("res://scripts/inventory.gd")
const DiscoveryState := preload("res://scripts/discovery_state.gd")
const SurvivalState := preload("res://scripts/survival_state.gd")

enum MovementMode {
	GROUNDED,
	SPRINTING,
	SLIDING,
	AIRBORNE,
	WALL_RUN,
	WALL_CLIMB,
	WALL_SLIDE,
	GRAPPLING,
	AIR_DASH,
}

@export_group("Movement")
@export var walk_speed := 30.0
@export var sprint_speed := 51.0
@export var ground_acceleration := 102.0
@export var ground_braking := 84.0
@export var slide_speed := 60.0
@export var slide_duration := 0.65
@export var slide_braking := 8.0

@export_group("Air & Gravity")
@export var air_acceleration := 54.0
@export var air_braking := 3.6
@export var gravity := 72.0
@export var jump_velocity := 33.0

@export_group("Camera")
@export var mouse_sensitivity := 0.0025
@export var max_pitch_degrees := 80.0

@export_group("Interaction")
@export var grapple_range := 114.0
@export var grapple_aim_tolerance_degrees := 8.0
@export var wall_probe_radius := 0.85

@export_group("Edge & Step Detection")
@export var max_step_height := 0.58
@export var step_down_snap := 0.65
@export var step_lookahead := 0.16

@export_group("Grapple")
@export var player_mass := 1.0
@export var grapple_min_length := 2.0
@export var grapple_max_length := 126.0
@export var grapple_reel_step := 2.5
@export var grapple_full_reel_speed := 78.0
@export var grapple_swing_steer := 54.0
@export var grapple_double_click_window := 0.22

@export_group("Wall Traversal")
@export var wall_run_speed := 48.0
@export var wall_run_acceleration := 84.0
@export var wall_climb_speed := 31.5
@export var wall_slide_gravity_scale := 0.35
@export var wall_slide_max_fall_speed := 14.0
@export var wall_stick_force := 10.0
@export var wall_jump_up_velocity := 11.5
@export var wall_jump_push_velocity := 14.0
@export var min_wall_run_speed := 3.5
@export var auto_wall_run_grace_duration := 1.0
@export var ledge_mantle_height := 1.5
@export var ledge_mantle_forward_velocity := 9.0

@export_group("Air Dash")
@export var air_dash_speed := 72.0
@export var air_dash_duration := 0.22
@export var air_dash_lift := 13.5
@export var air_dash_cooldown := 0.85

var look_yaw := 0.0
var look_pitch := 0.0
var base_pitch := 0.0
var pending_look_delta := Vector2.ZERO
var movement_mode: MovementMode = MovementMode.GROUNDED
var current_grapple_candidate: WorldInteraction.SurfaceHit = WorldInteraction.SurfaceHit.new()
var current_wall_contact: WorldInteraction.SurfaceHit = WorldInteraction.SurfaceHit.new()

var grapple_active := false
var grapple_auto_reel := false
var grapple_target: Object = null
var grapple_local_point := Vector3.ZERO
var grapple_world_point := Vector3.ZERO
var grapple_rope_length := 0.0
var _reeling_light_target := false
var _pending_grapple_release_timer := 0.0
var _last_grapple_attach_timer := 0.0

var wall_running := false
var wall_climbing := false
var wall_sliding := false
var wall_normal := Vector3.ZERO
var auto_wall_run_timer := 0.0
var wall_reattach_cooldown := 0.0

var slide_timer := 0.0
var slide_direction := Vector3.ZERO

var dash_timer := 0.0
var dash_cooldown_timer := 0.0
var dash_direction := Vector3.ZERO

var _spawn_transform := Transform3D.IDENTITY
var _tether_mesh_instance: MeshInstance3D = null
var _tether_mesh: ImmediateMesh = null
var _step_down_grace_timer := 0.0

@export var controls_enabled := true
@export var camera: Camera3D
@export var camera_pivot: Node3D
## Optional FPS camera (sibling of the TPS spring arm). When set, it receives
## the same pitch the player applies to `camera_pivot`, so switching between
## TPS/FPS does not lose the current look direction.
@export var fps_camera: Camera3D

signal health_changed(current: float, maximum: float)
signal hit_landed(target: Object)
signal blocked_hit(amount: float)
signal parried_hit(source: Object)
## Perfect parry: the hit lands within the tight perfect_parry_window after
## block is pressed. The attack is negated and, for projectiles, reflected
## back at the shooter. Connected by the projectile system in Phase 2.
signal perfect_parried_hit(source: Object, push_direction: Vector3)
signal died

@export_group("Combat (Phase 1 sandbox)")
## WORKING DEFAULT values for the block/parry/one-attack playground slice
## (wanderer-hor). Combat balance, moves and enemy design are TBD; Phase 2
## owns real enemies and Phase 3 owns Aura costs.
@export var max_health := 100.0
@export var attack_damage := 25.0
@export var attack_range := 2.4
@export var attack_cooldown_duration := 0.35
@export var attack_lunge_speed := 3.0
@export var block_chip_fraction := 0.1
@export var parry_window := 0.25
## Tight window (seconds) after pressing block in which a parry counts as
## perfect (reflect) rather than a mere deflect. WORKING DEFAULT.
@export var perfect_parry_window := 0.08
@export var block_speed_multiplier := 0.35
@export var hit_knockback_speed := 10.0
@export var block_knockback_speed := 6.0
const ENEMY_MASK := 4

var health := 100.0
var attack_cooldown_timer := 0.0
var parry_timer := 0.0
## Counts down from perfect_parry_window when block is pressed; a hit landing
## while this is > 0 is a perfect parry (reflect).
var perfect_parry_timer := 0.0
var hitstun_timer := 0.0
var is_blocking := false

## Phase 3: Aura & Technique (working default).
## Aura is the one supernatural resource; no separate mana pools.
## Cultivation, character level and technique proficiency are separate
## dimensions and are tracked on Progression / LearnedTechnique respectively.
var aura_pool: AuraPool = null
## The one learned technique. Acquired at runtime; usable immediately.
## nil until acquired (Phase 3 grants none by default).
var learned_technique: LearnedTechnique = null

## Phase 4: per-player inventory (working default). Held item counts keyed
## by ItemDefinition.id. Mutable instance state; ItemDefinition is shared.
var inventory: Inventory = null

## Phase 4: per-player discovery state. Tracks which PointOfInterest
## locations the player has discovered by stable id.
var discovery_state: DiscoveryState = null

## Phase 5: per-player survival/status-effect runtime state.
## Modifies movement speed and Aura recovery; supports item/rest countermeasures.
var survival_state: SurvivalState = null

signal aura_changed(current: float, maximum: float)
signal technique_used(technique_id: String)

@onready var _health_label: Label3D = $HealthLabel
# Salvage note (wanderer-b2d): pilot/suit/horde/race/mount/grab state from the
# source prototype was stripped as unrelated to Wanderer; only the movement,
# grapple and wall-traversal behaviour below was salvaged.


func _get_pitch_node() -> Node3D:
	return camera_pivot if camera_pivot != null else camera


func _ready() -> void:
	add_to_group("player")
	health = max_health
	aura_pool = AuraPool.new()
	aura_pool.changed.connect(_on_aura_changed)
	inventory = Inventory.new()
	discovery_state = DiscoveryState.new()
	survival_state = SurvivalState.new()
	_update_health_label()
	floor_snap_length = maxf(floor_snap_length, step_down_snap)
	_spawn_transform = global_transform
	_setup_tether_visual()
	# Fall back to the scene layout if the NodePath exports did not resolve
	# (e.g. a hand-edited .tscn missing node_paths): without a pitch node,
	# mouse-look yaw works but pitch silently writes to null.
	if camera_pivot == null:
		camera_pivot = get_node_or_null("CameraPivot") as Node3D
	if camera == null and camera_pivot != null:
		camera = camera_pivot.get_node_or_null("TPSCamera") as Camera3D
	if fps_camera == null:
		fps_camera = get_node_or_null("FPSCamera") as Camera3D
	look_yaw = rotation.y
	var pitch_node := _get_pitch_node()
	if pitch_node != null:
		base_pitch = pitch_node.rotation.x
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _setup_tether_visual() -> void:
	_tether_mesh = ImmediateMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.25, 0.95, 0.9, 1.0)
	_tether_mesh_instance = MeshInstance3D.new()  # scene-hygiene: procedural
	_tether_mesh_instance.mesh = _tether_mesh
	_tether_mesh_instance.material_override = mat
	_tether_mesh_instance.top_level = true
	_tether_mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_tether_mesh_instance.visible = false
	add_child(_tether_mesh_instance)


func _process(_delta: float) -> void:
	if _tether_mesh_instance == null or _tether_mesh == null:
		return
	if not grapple_active:
		_tether_mesh_instance.visible = false
		return

	_tether_mesh_instance.visible = true
	_tether_mesh.clear_surfaces()
	_tether_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	_tether_mesh.surface_add_vertex(global_position + Vector3(0.0, 0.4, 0.0))
	_tether_mesh.surface_add_vertex(grapple_world_point)
	_tether_mesh.surface_end()


func _unhandled_input(event: InputEvent) -> void:
	# The player owns mouse look (yaw on the body, pitch on the camera pivot);
	# the camera controller only handles ADS/zoom and TPS<->FPS switching.
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		pending_look_delta += event.relative
		_apply_pending_look()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func set_spawn_transform(t: Transform3D) -> void:
	_spawn_transform = t


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("reset_position"):
		_reset_to_spawn()
		return

	_apply_pending_look()
	attack_cooldown_timer = maxf(0.0, attack_cooldown_timer - delta)
	parry_timer = maxf(0.0, parry_timer - delta)
	hitstun_timer = maxf(0.0, hitstun_timer - delta)
	if survival_state != null:
		survival_state.tick(delta)
	if aura_pool != null:
		var recovery_mult := 1.0
		if survival_state != null:
			recovery_mult = survival_state.get_aura_recovery_multiplier()
		aura_pool.recover(delta * recovery_mult)
	# Defence timing: pressing block opens the parry window; holding it blocks.
	if Input.is_action_just_pressed("block"):
		parry_timer = parry_window
		perfect_parry_timer = perfect_parry_window
	perfect_parry_timer = maxf(0.0, perfect_parry_timer - delta)
	is_blocking = Input.is_action_pressed("block") and hitstun_timer <= 0.0
	if Input.is_action_just_pressed("attack") and attack_cooldown_timer <= 0.0 and not is_blocking and hitstun_timer <= 0.0 and controls_enabled:
		_perform_attack()
	if Input.is_action_just_pressed("technique_1") and learned_technique != null and hitstun_timer <= 0.0 and controls_enabled:
		_perform_technique()
	dash_cooldown_timer = maxf(0.0, dash_cooldown_timer - delta)
	wall_reattach_cooldown = maxf(0.0, wall_reattach_cooldown - delta)
	auto_wall_run_timer = maxf(0.0, auto_wall_run_timer - delta)
	_last_grapple_attach_timer = maxf(0.0, _last_grapple_attach_timer - delta)
	if _pending_grapple_release_timer > 0.0:
		_pending_grapple_release_timer -= delta
		if _pending_grapple_release_timer <= 0.0 and grapple_active:
			_release_grapple()

	if not controls_enabled:
		velocity.x = move_toward(velocity.x, 0.0, ground_braking * delta)
		velocity.z = move_toward(velocity.z, 0.0, ground_braking * delta)
		velocity.y = 0.0
		move_and_slide()
		_update_world_queries()
		_update_movement_mode(false)
		return

	var move_input := Input.get_vector("move_left", "move_right", "move_backward", "move_forward")
	if hitstun_timer > 0.0:
		move_input = Vector2.ZERO
	var local_direction := Vector3(move_input.x, 0.0, -move_input.y)
	var direction := (global_transform.basis * local_direction).normalized()

	_handle_grapple_input()
	_handle_dash_input(direction)

	var grounded := is_on_floor()
	var sprinting := grounded and Input.is_action_pressed("sprint") and move_input.length_squared() > 0.0

	if dash_timer > 0.0:
		dash_timer = maxf(0.0, dash_timer - delta)
		velocity.x = dash_direction.x * air_dash_speed
		velocity.z = dash_direction.z * air_dash_speed
	elif _try_wall_jump(grounded, direction):
		pass
	elif _try_step_wall_traversal(delta, move_input, direction, grounded):
		pass
	elif _try_step_slide(delta, direction, grounded):
		pass
	else:
		_step_standard_movement(delta, direction, grounded)

	if grapple_active:
		_step_grapple_tether(delta)

	var pre_move_vel_y := velocity.y
	if grounded:
		_step_down_grace_timer = 0.08
	else:
		_step_down_grace_timer = maxf(0.0, _step_down_grace_timer - delta)

	if grounded and not grapple_active and not wall_climbing and not wall_running and dash_timer <= 0.0 and velocity.y <= 1.0:
		_try_step_up_edge(delta)

	move_and_slide()
	_try_step_down_edge(grounded or _step_down_grace_timer > 0.0, pre_move_vel_y)
	_update_world_queries()
	_update_movement_mode(sprinting)


func _apply_pending_look() -> void:
	if pending_look_delta == Vector2.ZERO:
		return
	look_yaw -= pending_look_delta.x * mouse_sensitivity
	var max_pitch := deg_to_rad(max_pitch_degrees)
	look_pitch = clampf(look_pitch - pending_look_delta.y * mouse_sensitivity, -max_pitch, max_pitch)
	pending_look_delta = Vector2.ZERO
	rotation.y = look_yaw
	var pitch_node := _get_pitch_node()
	if pitch_node != null:
		pitch_node.rotation.x = base_pitch + look_pitch
	if fps_camera != null:
		fps_camera.rotation.x = look_pitch


func _handle_grapple_input() -> void:
	if Input.is_action_just_pressed("grapple"):
		if not grapple_active:
			if current_grapple_candidate.valid:
				_attach_grapple(current_grapple_candidate)
		elif _last_grapple_attach_timer > 0.0 or _pending_grapple_release_timer > 0.0:
			# Double-click MMB activates auto full reel-in.
			_pending_grapple_release_timer = 0.0
			_last_grapple_attach_timer = 0.0
			grapple_auto_reel = true
		elif grapple_auto_reel:
			_release_grapple()
		else:
			_pending_grapple_release_timer = grapple_double_click_window

	if not grapple_active:
		return

	if Input.is_action_just_pressed("grapple_reel_in"):
		grapple_auto_reel = false
		grapple_rope_length = maxf(grapple_min_length, grapple_rope_length - grapple_reel_step)
	elif Input.is_action_just_pressed("grapple_reel_out"):
		grapple_auto_reel = false
		grapple_rope_length = minf(grapple_max_length, grapple_rope_length + grapple_reel_step)


func _attach_grapple(hit: WorldInteraction.SurfaceHit) -> void:
	wall_running = false
	wall_climbing = false
	wall_sliding = false
	dash_timer = 0.0
	grapple_active = true
	grapple_auto_reel = false
	_pending_grapple_release_timer = 0.0
	_last_grapple_attach_timer = grapple_double_click_window
	grapple_target = hit.collider
	grapple_world_point = hit.point
	if grapple_target is Node3D:
		grapple_local_point = (grapple_target as Node3D).to_local(hit.point)
	else:
		grapple_local_point = Vector3.ZERO
	grapple_rope_length = clampf(global_position.distance_to(hit.point), grapple_min_length, grapple_max_length)


func _release_grapple() -> void:
	grapple_active = false
	grapple_auto_reel = false
	_pending_grapple_release_timer = 0.0
	_last_grapple_attach_timer = 0.0
	grapple_target = null
	grapple_local_point = Vector3.ZERO
	_reeling_light_target = false


func _is_light_grapple_target() -> bool:
	if grapple_target == null or not is_instance_valid(grapple_target):
		return false
	if "grapple_mass" in grapple_target and grapple_target.has_method("apply_grapple_pull"):
		return float(grapple_target.grapple_mass) < player_mass
	return false


func _step_grapple_tether(delta: float) -> void:
	if grapple_target == null or not is_instance_valid(grapple_target):
		_release_grapple()
		return

	if grapple_target is Node3D:
		grapple_world_point = (grapple_target as Node3D).to_global(grapple_local_point)

	_reeling_light_target = false
	var offset := grapple_world_point - global_position
	var dist := offset.length()
	if dist <= 0.001:
		return

	var to_anchor := offset / dist
	if grapple_auto_reel or Input.is_action_pressed("grapple_reel_full"):
		if _is_light_grapple_target():
			_reeling_light_target = true
			if dist <= grapple_min_length:
				grapple_target.apply_grapple_pull(Vector3.ZERO)
			else:
				var pull_scale := clampf((dist - grapple_min_length) / 2.0, 0.15, 1.0)
				grapple_target.apply_grapple_pull(-to_anchor * (grapple_full_reel_speed * pull_scale))
			grapple_rope_length = clampf(dist, grapple_min_length, grapple_max_length)
			return
		else:
			if dist <= grapple_min_length + 0.15:
				# Hold smoothly at minimum distance without slamming into the surface.
				velocity = velocity.move_toward(Vector3.ZERO, 30.0 * delta)
				grapple_rope_length = grapple_min_length
				return
			# Smoothly ramp reel speed down as we approach grapple_min_length.
			var speed_scale := clampf((dist - grapple_min_length) / 2.5, 0.1, 1.0)
			var target_radial := grapple_full_reel_speed * speed_scale
			var current_radial := velocity.dot(to_anchor)
			if current_radial < target_radial:
				velocity += to_anchor * (target_radial - current_radial) * minf(1.0, 14.0 * delta)
			grapple_rope_length = maxf(grapple_min_length, minf(grapple_rope_length, dist))

	if dist > grapple_rope_length:
		var excess := dist - grapple_rope_length
		velocity += to_anchor * minf(excess * 20.0, grapple_full_reel_speed) * delta
		var radial_vel := velocity.dot(to_anchor)
		if radial_vel < 0.0:
			velocity -= to_anchor * radial_vel


func _handle_dash_input(direction: Vector3) -> void:
	if not Input.is_action_just_pressed("air_dash"):
		return
	if dash_cooldown_timer > 0.0 or dash_timer > 0.0:
		return

	wall_running = false
	wall_climbing = false
	wall_sliding = false
	slide_timer = 0.0

	var chosen_dir := direction
	if chosen_dir == Vector3.ZERO:
		chosen_dir = -global_transform.basis.z
		chosen_dir.y = 0.0
		chosen_dir = chosen_dir.normalized()

	dash_direction = chosen_dir
	dash_timer = air_dash_duration
	dash_cooldown_timer = air_dash_cooldown
	velocity = dash_direction * air_dash_speed + Vector3.UP * air_dash_lift


func _try_wall_jump(grounded: bool, direction: Vector3) -> bool:
	if grounded or not Input.is_action_just_pressed("move_jump"):
		return false

	var active_wall := wall_climbing or wall_running or wall_sliding or current_wall_contact.valid
	if not active_wall:
		return false

	var n := current_wall_contact.normal if current_wall_contact.valid else wall_normal
	if n.length_squared() <= 0.0001:
		return false

	wall_climbing = false
	wall_running = false
	wall_sliding = false
	auto_wall_run_timer = 0.0
	wall_reattach_cooldown = 0.22

	var horiz_vel := Vector3(velocity.x, 0.0, velocity.z)
	var tangent_vel := horiz_vel - n * horiz_vel.dot(n)
	var input_tangent := direction - n * direction.dot(n)
	if input_tangent.length_squared() > 0.0001:
		tangent_vel += input_tangent.normalized() * 4.0

	velocity = tangent_vel + n * wall_jump_push_velocity + Vector3.UP * wall_jump_up_velocity
	return true


func _try_ledge_mantle(n: Vector3) -> bool:
	var space_state := get_world_3d().direct_space_state
	var exclude: Array[RID] = [get_rid()]
	var into_wall := -Vector3(n.x, 0.0, n.z).normalized()
	if into_wall == Vector3.ZERO:
		return false

	# Raycast forward into the wall at lower body vs head height to detect the top edge.
	var low_origin := global_position + Vector3(0.0, -0.45, 0.0)
	var high_origin := global_position + Vector3(0.0, 0.65, 0.0)
	var low_ray := PhysicsRayQueryParameters3D.create(low_origin, low_origin + into_wall * 1.35, WorldInteraction.WALL_MASK, exclude)
	var high_ray := PhysicsRayQueryParameters3D.create(high_origin, high_origin + into_wall * 1.35, WorldInteraction.WALL_MASK, exclude)
	var low_hit := space_state.intersect_ray(low_ray)
	var high_hit := space_state.intersect_ray(high_ray)

	if not low_hit.is_empty() and high_hit.is_empty():
		wall_climbing = false
		wall_running = false
		wall_sliding = false
		auto_wall_run_timer = 0.0
		wall_reattach_cooldown = 0.28
		var up_speed := sqrt(2.0 * gravity * ledge_mantle_height)
		velocity = Vector3.UP * up_speed + into_wall * ledge_mantle_forward_velocity
		return true
	return false


func _try_step_wall_traversal(delta: float, move_input: Vector2, direction: Vector3, grounded: bool) -> bool:
	if wall_reattach_cooldown > 0.0:
		wall_climbing = false
		wall_running = false
		wall_sliding = false
		return false

	var has_wall := current_wall_contact.valid
	if not has_wall:
		if (wall_climbing or wall_running) and not grounded and velocity.y > 0.0:
			if _try_ledge_mantle(wall_normal):
				return true
		if wall_climbing:
			auto_wall_run_timer = auto_wall_run_grace_duration
		wall_climbing = false
		wall_running = false
		wall_sliding = false
		return false

	wall_normal = current_wall_contact.normal
	var sprinting := Input.is_action_pressed("sprint")
	var horiz_speed := Vector2(velocity.x, velocity.z).length()

	# 1. Wall Climb: sprinting at a wall (from ground or air) climbs vertically.
	if sprinting and (move_input.y > 0.05 or wall_climbing):
		wall_climbing = true
		wall_running = false
		wall_sliding = false
		if _try_ledge_mantle(wall_normal):
			return true
		var tangent := _get_wall_tangent(wall_normal, direction)
		var lateral_speed := clampf(direction.dot(tangent), -1.0, 1.0) * (wall_run_speed * 0.45)
		velocity.x = move_toward(velocity.x, tangent.x * lateral_speed, wall_run_acceleration * delta)
		velocity.z = move_toward(velocity.z, tangent.z * lateral_speed, wall_run_acceleration * delta)
		velocity.y = move_toward(velocity.y, wall_climb_speed, wall_run_acceleration * delta)
		velocity -= wall_normal * wall_stick_force * delta
		return true

	# Releasing sprint from a wall climb drops into ~1s automatic wall run.
	if wall_climbing and not sprinting:
		wall_climbing = false
		auto_wall_run_timer = auto_wall_run_grace_duration

	if grounded:
		wall_running = false
		wall_sliding = false
		return false

	# 2. Wall Run: horizontal movement along the wall tangent in the player's movement direction.
	var tangent_dir := _get_wall_tangent(wall_normal, direction)
	var has_tangent_intent := direction != Vector3.ZERO and absf(direction.dot(tangent_dir)) > 0.15
	var wants_manual_wall_run := not grapple_active and Input.is_action_pressed("wall_run")
	var can_wall_run := auto_wall_run_timer > 0.0 or wants_manual_wall_run or (horiz_speed >= min_wall_run_speed and has_tangent_intent)

	if can_wall_run and (wall_running or velocity.y >= -wall_slide_max_fall_speed or auto_wall_run_timer > 0.0):
		wall_running = true
		wall_sliding = false
		var run_dir := tangent_dir
		if direction == Vector3.ZERO:
			var cur_horiz := Vector3(velocity.x, 0.0, velocity.z)
			if cur_horiz.dot(run_dir) < 0.0:
				run_dir = -run_dir
		var target_speed := maxf(wall_run_speed, horiz_speed)
		velocity.x = move_toward(velocity.x, run_dir.x * target_speed, wall_run_acceleration * delta)
		velocity.z = move_toward(velocity.z, run_dir.z * target_speed, wall_run_acceleration * delta)
		velocity.y = move_toward(velocity.y, 0.0, wall_run_acceleration * delta)
		velocity -= wall_normal * wall_stick_force * delta
		return true

	# 3. Wall Slide: falling near a wall slows descent without sticking to the wall.
	wall_running = false
	if velocity.y < 0.0:
		wall_sliding = true
		velocity.y = maxf(velocity.y - gravity * wall_slide_gravity_scale * delta, -wall_slide_max_fall_speed)
		if direction != Vector3.ZERO:
			var target_speed := maxf(walk_speed, horiz_speed)
			velocity.x = move_toward(velocity.x, direction.x * target_speed, air_acceleration * delta)
			velocity.z = move_toward(velocity.z, direction.z * target_speed, air_acceleration * delta)
		return true

	wall_sliding = false
	return false


func _get_wall_tangent(n: Vector3, direction: Vector3) -> Vector3:
	var tangent := Vector3(n.z, 0.0, -n.x)
	if tangent.length_squared() <= 0.0001:
		return Vector3.RIGHT
	tangent = tangent.normalized()
	if direction != Vector3.ZERO and direction.dot(tangent) < 0.0:
		tangent = -tangent
	return tangent


func _try_step_slide(delta: float, direction: Vector3, grounded: bool) -> bool:
	if not grounded:
		slide_timer = 0.0
		return false

	if Input.is_action_just_pressed("slide") and slide_timer <= 0.0:
		_step_down_grace_timer = 0.08
		var horiz := Vector3(velocity.x, 0.0, velocity.z)
		var dir := direction if direction != Vector3.ZERO else (horiz.normalized() if horiz.length_squared() > 0.1 else -global_transform.basis.z)
		dir.y = 0.0
		dir = dir.normalized()
		slide_direction = dir
		slide_timer = slide_duration
		var burst_speed := maxf(horiz.length(), slide_speed)
		velocity.x = slide_direction.x * burst_speed
		velocity.z = slide_direction.z * burst_speed

	if slide_timer <= 0.0:
		return false

	if Input.is_action_just_pressed("move_jump"):
		slide_timer = 0.0
		velocity.y = jump_velocity
		return true

	slide_timer = maxf(0.0, slide_timer - delta)
	velocity.x = move_toward(velocity.x, 0.0, slide_braking * delta)
	velocity.z = move_toward(velocity.z, 0.0, slide_braking * delta)
	if not Input.is_action_pressed("slide") and slide_timer < slide_duration * 0.65:
		slide_timer = 0.0
	return true


func _step_standard_movement(delta: float, direction: Vector3, grounded: bool) -> void:
	var max_speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	if is_blocking:
		max_speed *= block_speed_multiplier
	if survival_state != null:
		max_speed *= survival_state.get_speed_multiplier()
	var acceleration := ground_acceleration if grounded else (grapple_swing_steer if grapple_active else air_acceleration)
	var braking := ground_braking if grounded else air_braking

	if direction != Vector3.ZERO:
		if grounded:
			var current_horiz := Vector2(velocity.x, velocity.z).length()
			var target_speed := maxf(max_speed, current_horiz) if grapple_active else max_speed
			velocity.x = move_toward(velocity.x, direction.x * target_speed, acceleration * delta)
			velocity.z = move_toward(velocity.z, direction.z * target_speed, acceleration * delta)
		else:
			# Preserve aerial/swing momentum: steer without capping above-max speed down.
			var current_horiz := Vector2(velocity.x, velocity.z).length()
			var target_speed := maxf(max_speed, current_horiz)
			velocity.x = move_toward(velocity.x, direction.x * target_speed, acceleration * delta)
			velocity.z = move_toward(velocity.z, direction.z * target_speed, acceleration * delta)
	else:
		if not grapple_active or grounded:
			velocity.x = move_toward(velocity.x, 0.0, braking * delta)
			velocity.z = move_toward(velocity.z, 0.0, braking * delta)

	if not grounded:
		# Terminal velocity clamp: prevents unbounded gravity accumulation
		# while wedged against geometry.
		velocity.y = maxf(velocity.y - gravity * delta, -120.0)
	elif Input.is_action_just_pressed("move_jump"):
		_step_down_grace_timer = 0.0
		velocity.y = jump_velocity


## One melee attack: a sphere query in front of the player on the enemy
## layer, hitting the first target that accepts `take_damage`. No animation
## or Aura cost yet (Phase 3 owns techniques/Aura).
func _perform_attack() -> void:
	attack_cooldown_timer = attack_cooldown_duration
	var facing := -global_transform.basis.z
	facing.y = 0.0
	facing = facing.normalized()
	velocity.x += facing.x * attack_lunge_speed
	velocity.z += facing.z * attack_lunge_speed

	var space_state := get_world_3d().direct_space_state
	var sphere := SphereShape3D.new()
	sphere.radius = 0.9
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = sphere
	query.transform = Transform3D(Basis.IDENTITY, global_position + Vector3.UP * 1.0 + facing * attack_range * 0.6)
	query.collision_mask = ENEMY_MASK
	query.exclude = [get_rid()]
	for hit in space_state.intersect_shape(query):
		var target: Object = hit["collider"]
		if target != null and target.has_method("take_damage"):
			target.take_damage(attack_damage, facing, self)
			hit_landed.emit(target)
			break


## Phase 3 technique: an Aura-gated strike. Costs Aura, applies damage via
## take_damage, and improves the learned technique's proficiency through use.
## Aura cost/recovery and damage are working defaults, not final balance.
func _perform_technique() -> void:
	if learned_technique == null or aura_pool == null:
		return
	var cost := learned_technique.definition.aura_cost
	if not aura_pool.spend(cost):
		return  # insufficient Aura
	var facing := -global_transform.basis.z
	facing.y = 0.0
	facing = facing.normalized()
	var space_state := get_world_3d().direct_space_state
	var sphere := SphereShape3D.new()
	sphere.radius = 0.9
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = sphere
	query.transform = Transform3D(Basis.IDENTITY, global_position + Vector3.UP * 1.0 + facing * attack_range * 0.6)
	query.collision_mask = ENEMY_MASK
	query.exclude = [get_rid()]
	for hit in space_state.intersect_shape(query):
		var target: Object = hit["collider"]
		if target != null and target.has_method("take_damage"):
			target.take_damage(attack_damage, facing, self)
			hit_landed.emit(target)
			break
	learned_technique.improve()
	technique_used.emit(learned_technique.definition.id)
	aura_changed.emit(aura_pool.current, aura_pool.max_aura)


func _on_aura_changed(current: float, maximum: float) -> void:
	aura_changed.emit(current, maximum)


## Receive a hit. `push_direction` is the direction the hit pushes the player
## (attacker -> player), horizontal component used. A hit landing inside the
## parry window staggers the attacker; a held block negates most damage.
func take_damage(amount: float, push_direction: Vector3, source: Object = null) -> void:
	if health <= 0.0:
		return
	var push := Vector3(push_direction.x, 0.0, push_direction.z)
	if push.length_squared() > 0.0001:
		push = push.normalized()

	if perfect_parry_timer > 0.0:
		# Perfect parry: negate damage, stagger the attacker, and reflect the
		# attack back at the shooter (projectiles connect to
		# perfect_parried_hit to reverse themselves in Phase 2).
		parry_timer = 0.0
		perfect_parry_timer = 0.0
		perfect_parried_hit.emit(source, push)
		if source != null and source.has_method("stagger"):
			source.stagger(1.5)
		return

	if parry_timer > 0.0:
		# Regular parry: deflect — negate damage, knock back the attacker.
		parry_timer = 0.0
		velocity.x += push.x * block_knockback_speed * 0.5
		velocity.z += push.z * block_knockback_speed * 0.5
		parried_hit.emit(source)
		if source != null and source.has_method("stagger"):
			source.stagger(1.5)
		return

	if is_blocking:
		var chip := amount * block_chip_fraction
		health = maxf(0.0, health - chip)
		velocity.x += push.x * block_knockback_speed
		velocity.z += push.z * block_knockback_speed
		blocked_hit.emit(chip)
	else:
		health = maxf(0.0, health - amount)
		hitstun_timer = maxf(hitstun_timer, 0.25)
		velocity.x += push.x * hit_knockback_speed
		velocity.z += push.z * hit_knockback_speed

	health_changed.emit(health, max_health)
	_update_health_label()
	if health <= 0.0:
		died.emit()
		health = max_health
		hitstun_timer = 0.0
		_reset_to_spawn()
		health_changed.emit(health, max_health)
		_update_health_label()


func _update_health_label() -> void:
	if _health_label != null:
		_health_label.text = str(int(ceil(health)))


func _reset_to_spawn() -> void:
	_release_grapple()
	wall_running = false
	wall_climbing = false
	wall_sliding = false
	auto_wall_run_timer = 0.0
	wall_reattach_cooldown = 0.0
	slide_timer = 0.0
	dash_timer = 0.0
	dash_cooldown_timer = 0.0
	velocity = Vector3.ZERO
	global_transform = _spawn_transform
	look_yaw = rotation.y
	look_pitch = 0.0
	var pitch_node := _get_pitch_node()
	if pitch_node != null:
		pitch_node.rotation.x = base_pitch
	if fps_camera != null:
		fps_camera.rotation.x = 0.0


func _update_world_queries() -> void:
	var space_state := get_world_3d().direct_space_state
	var exclude: Array[RID] = [get_rid()]
	if camera != null:
		current_grapple_candidate = WorldInteraction.query_grapple_candidate(
			space_state,
			camera.global_position,
			-camera.global_transform.basis.z,
			grapple_range,
			grapple_aim_tolerance_degrees,
			exclude,
		)
	else:
		current_grapple_candidate = WorldInteraction.SurfaceHit.new()

	current_wall_contact = WorldInteraction.query_wall_contact(
		space_state,
		global_position + Vector3(0.0, 0.25, 0.0),
		wall_probe_radius,
		WorldInteraction.WALL_MASK,
		exclude,
	)
	if current_wall_contact.valid:
		var foot_y := global_position.y - 0.9
		if current_wall_contact.point.y <= foot_y + max_step_height + 0.12:
			current_wall_contact = WorldInteraction.SurfaceHit.new()


func _update_movement_mode(sprinting: bool) -> void:
	if dash_timer > 0.0:
		movement_mode = MovementMode.AIR_DASH
	elif wall_climbing:
		movement_mode = MovementMode.WALL_CLIMB
	elif wall_running:
		movement_mode = MovementMode.WALL_RUN
	elif wall_sliding:
		movement_mode = MovementMode.WALL_SLIDE
	elif slide_timer > 0.0:
		movement_mode = MovementMode.SLIDING
	elif grapple_active:
		movement_mode = MovementMode.GRAPPLING
	elif not is_on_floor():
		movement_mode = MovementMode.AIRBORNE
	elif sprinting:
		movement_mode = MovementMode.SPRINTING
	else:
		movement_mode = MovementMode.GROUNDED


func get_mode_name() -> String:
	return MovementMode.keys()[movement_mode]


func _try_step_up_edge(delta: float) -> void:
	if max_step_height <= 0.0:
		return
	var horiz_vel := Vector3(velocity.x, 0.0, velocity.z)
	if horiz_vel.length_squared() <= 0.001:
		return

	var horiz_dir := horiz_vel.normalized()
	var step_motion := horiz_vel * delta
	if step_motion.length() < step_lookahead:
		step_motion = horiz_dir * step_lookahead

	if not test_move(global_transform, step_motion):
		return

	var up_offset := Vector3.UP * max_step_height
	if test_move(global_transform, up_offset):
		return

	var raised_xf := global_transform.translated(up_offset)
	if test_move(raised_xf, step_motion):
		return

	var space_state := get_world_3d().direct_space_state
	if space_state == null:
		return

	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.45
	capsule.height = 1.8
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = capsule
	query.transform = raised_xf.translated(step_motion)
	query.motion = Vector3.DOWN * max_step_height
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	query.collide_with_areas = false

	var fractions := space_state.cast_motion(query)
	if fractions.size() < 2 or fractions[1] >= 1.0:
		return

	var down_dist: float = max_step_height * float(fractions[1])
	var step_rise := max_step_height - down_dist
	if step_rise <= 0.015 or step_rise > max_step_height:
		return

	query.transform = query.transform.translated(query.motion * float(fractions[1]))
	query.motion = Vector3.ZERO
	var rest := space_state.get_rest_info(query)
	if rest.is_empty():
		return

	var surface_normal: Vector3 = rest["normal"]
	if surface_normal.y < cos(floor_max_angle):
		return

	global_position.y += step_rise + 0.015
	velocity.y = maxf(velocity.y, 0.0)


func _try_step_down_edge(was_grounded: bool, pre_move_vel_y: float) -> void:
	if not was_grounded or is_on_floor() or step_down_snap <= 0.0:
		return
	if pre_move_vel_y > 0.1 or grapple_active or wall_running or wall_climbing or dash_timer > 0.0:
		return

	var start_pos := global_position
	var col := move_and_collide(Vector3.DOWN * step_down_snap)
	if col == null:
		global_position = start_pos
		return

	if col.get_normal().y < cos(floor_max_angle):
		global_position = start_pos
		return

	_step_down_grace_timer = 0.0
	velocity.y = 0.0
	move_and_slide()
