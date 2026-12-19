extends "res://scenes/actors/enemies/enemy_base.gd"

## Phase 2 enemy role: Ranged.
##
## Maintains `preferred_range` (backs off if closed), telegraphs an aim/charge
## pulse, then fires a projectile that calls `player.take_damage(...)`. The
## projectile respects block/parry/dash defence, including perfect-parry
## reflect (see `player_controller.gd` and `enemy_projectile.gd`).

@export_group("Ranged")
@export var preferred_range := 8.0
@export var retreat_speed := 5.0
@export var projectile_scene: PackedScene = null

var _aiming := false

func _tick_behaviour(delta: float) -> void:
	if _player == null:
		return

	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	var dist := to_player.length()

	match state:
		State.IDLE, State.APPROACH:
			state = State.APPROACH
			_maintain_range(dist, delta)
			if dist <= preferred_range and attack_cooldown_timer <= 0.0:
				_begin_telegraph()

		State.TELEGRAPH:
			face_target(_player.global_position, delta)
			velocity = velocity.move_toward(Vector3.ZERO, 40.0 * delta)
			if telegraph_timer <= 0.0:
				_attack()

		State.ATTACK:
			# Projectile launched in _attack(); stand during cooldown.
			velocity = velocity.move_toward(Vector3.ZERO, 30.0 * delta)
			if attack_cooldown_timer <= 0.0:
				state = State.IDLE

		State.RECOVER:
			if attack_cooldown_timer <= 0.0:
				state = State.IDLE

func _maintain_range(dist: float, delta: float) -> void:
	# Back off if too close, approach if too far, hold position otherwise.
	if dist < preferred_range - 1.5:
		var away := global_position - _player.global_position
		away.y = 0.0
		if away.length_squared() > 0.0001:
			away = away.normalized()
		velocity.x = away.x * retreat_speed
		velocity.z = away.z * retreat_speed
		face_target(_player.global_position, delta)
	elif dist > preferred_range + 1.5:
		move_toward_target(_player.global_position, _walk_speed(), delta)
		face_target(_player.global_position, delta)
	else:
		velocity = velocity.move_toward(Vector3.ZERO, 40.0 * delta)
		face_target(_player.global_position, delta)

func _begin_telegraph() -> void:
	state = State.TELEGRAPH
	telegraph_timer = _telegraph_duration()
	_aiming = true

func _attack() -> void:
	state = State.ATTACK
	attack_cooldown_timer = _attack_cooldown()
	_aiming = false

	if _player == null or projectile_scene == null:
		return

	var projectile = projectile_scene.instantiate()
	var spawn_pos := global_position + Vector3.UP * 1.0
	projectile.global_position = spawn_pos

	var to_player := _player.global_position - spawn_pos
	to_player.y = 0.0
	if to_player.length_squared() > 0.0001:
		projectile.direction = to_player.normalized()
	else:
		projectile.direction = -global_transform.basis.z
		projectile.direction.y = 0.0

	projectile._source = self
	get_tree().get_root().add_child(projectile)

func _walk_speed() -> float:
	return _definition.walk_speed if _definition != null else walk_speed

func _telegraph_duration() -> float:
	return _definition.telegraph_duration if _definition != null else telegraph_duration

func _attack_cooldown() -> float:
	return _definition.attack_cooldown_duration if _definition != null else attack_cooldown_duration
