extends "res://scenes/actors/enemies/enemy_base.gd"

## Phase 2 enemy role: Flanker.
##
## Fast, strafe/orbit approach at an angle offset to player facing, dash-in
## strike, then hop back to cooldown.

@export_group("Flanker")
@export var orbit_radius := 3.5
@export var orbit_speed := 4.0
@export var dash_speed := 24.0
@export var hop_back_speed := 16.0
@export var orbit_angle_offset_degrees := 75.0

var _orbit_angle := 0.0
var _hopping_back := false

func _tick_behaviour(delta: float) -> void:
	if _player == null:
		return

	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	var dist := to_player.length()

	match state:
		State.IDLE, State.APPROACH:
			state = State.APPROACH
			_orbit_angle += orbit_speed * delta
			_orbit_and_approach(delta)
			if dist <= attack_range + 1.0 and attack_cooldown_timer <= 0.0:
				_begin_telegraph()

		State.TELEGRAPH:
			face_target(_player.global_position, delta)
			velocity = velocity.move_toward(Vector3.ZERO, 40.0 * delta)
			if telegraph_timer <= 0.0:
				_attack()

		State.ATTACK:
			# Dash applied in _attack(); coast then hop back.
			velocity = velocity.move_toward(Vector3.ZERO, 30.0 * delta)
			if attack_cooldown_timer <= 0.0 and not _hopping_back:
				_hop_back()

		State.RECOVER:
			if attack_cooldown_timer <= 0.0 and not _hopping_back:
				state = State.IDLE

func _orbit_and_approach(delta: float) -> void:
	if _player == null:
		return
	var target_pos := _player.global_position
	var to_player := target_pos - global_position
	to_player.y = 0.0
	var dist := to_player.length()

	# Desired position: offset from player along the orbit angle relative to
	# the player's facing direction.
	var player_basis := _player.global_transform.basis
	var forward := -player_basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := forward.cross(Vector3.UP)
	var angle_rad := deg_to_rad(_orbit_angle + orbit_angle_offset_degrees)
	var offset := forward * cos(angle_rad) + right * sin(angle_rad)
	var desired := target_pos + offset * orbit_radius

	# Move toward desired position, but don't get closer than attack_range.
	var to_desired := desired - global_position
	to_desired.y = 0.0
	var desired_dist := to_desired.length()
	if desired_dist > 0.001:
		var dir := to_desired / desired_dist
		var speed := _walk_speed()
		# Slow down as we reach the orbit position.
		speed *= clamp(desired_dist / 2.0, 0.5, 1.0)
		velocity.x = dir.x * speed
		velocity.z = dir.z * speed
		face_target(_player.global_position, delta)

func _begin_telegraph() -> void:
	state = State.TELEGRAPH
	telegraph_timer = _telegraph_duration()
	_hopping_back = false

func _attack() -> void:
	state = State.ATTACK
	attack_cooldown_timer = _attack_cooldown()
	_hopping_back = false

	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	var dir := to_player.normalized() if to_player.length_squared() > 0.0001 else -global_transform.basis.z
	dir.y = 0.0
	velocity.x = dir.x * dash_speed
	velocity.z = dir.z * dash_speed

	# Deal damage if the player is within reach at dash time.
	if _player != null and dist_to_player() <= attack_range + 0.5:
		if _player.has_method("take_damage"):
			_player.take_damage(attack_damage, dir, self)

func _hop_back() -> void:
	if _player == null:
		return
	_hopping_back = true
	var away := global_position - _player.global_position
	away.y = 0.0
	if away.length_squared() > 0.0001:
		away = away.normalized()
	else:
		away = -global_transform.basis.z
	velocity.x = away.x * hop_back_speed
	velocity.z = away.z * hop_back_speed
	# Hop back briefly, then enter recovery.
	var t := 0.35
	# Use a one-shot timer via attack_cooldown_timer reuse is not ideal;
	# instead just let velocity decay and transition on next tick.
	state = State.RECOVER

func dist_to_player() -> float:
	if _player == null:
		return 1e9
	var to := _player.global_position - global_position
	to.y = 0.0
	return to.length()

func _walk_speed() -> float:
	return _definition.walk_speed if _definition != null else walk_speed

func _telegraph_duration() -> float:
	return _definition.telegraph_duration if _definition != null else telegraph_duration

func _attack_cooldown() -> float:
	return _definition.attack_cooldown_duration if _definition != null else attack_cooldown_duration
