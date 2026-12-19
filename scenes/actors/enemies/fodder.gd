extends "res://scenes/actors/enemies/enemy_base.gd"

## Phase 2 enemy role: Fodder.
##
## Low HP, straight approach, short melee lunge with telegraph.
## Small override of EnemyBase; stats come from an EnemyDefinition or fallback
## exports.

@export_group("Fodder")
@export var lunge_speed := 14.0
@export var lunge_damage_range_padding := 0.5

var _lunging := false

func _tick_behaviour(delta: float) -> void:
	if _player == null:
		return

	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	var dist := to_player.length()

	match state:
		State.IDLE, State.APPROACH:
			state = State.APPROACH
			if dist <= attack_range and attack_cooldown_timer <= 0.0:
				_begin_telegraph()
			else:
				move_toward_target(_player.global_position, _walk_speed(), delta)
				face_target(_player.global_position, delta)

		State.TELEGRAPH:
			face_target(_player.global_position, delta)
			velocity = velocity.move_toward(Vector3.ZERO, 40.0 * delta)
			if telegraph_timer <= 0.0:
				_attack()

		State.ATTACK:
			# Lunge applied in _attack(); coast then recover.
			velocity = velocity.move_toward(Vector3.ZERO, 30.0 * delta)
			if attack_cooldown_timer <= 0.0:
				state = State.IDLE

		State.RECOVER:
			if attack_cooldown_timer <= 0.0:
				state = State.IDLE

func _begin_telegraph() -> void:
	state = State.TELEGRAPH
	telegraph_timer = _telegraph_duration()

func _attack() -> void:
	state = State.ATTACK
	attack_cooldown_timer = _attack_cooldown()

	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	var dir := to_player.normalized() if to_player.length_squared() > 0.0001 else -global_transform.basis.z
	dir.y = 0.0
	velocity.x = dir.x * lunge_speed
	velocity.z = dir.z * lunge_speed

	# Deal damage if the player is within reach at lunge time.
	if _player != null and dist_to_player() <= attack_range + lunge_damage_range_padding:
		if _player.has_method("take_damage"):
			_player.take_damage(attack_damage, dir, self)

func dist_to_player() -> float:
	if _player == null:
		return 1e9
	var to := _player.global_position - global_position
	to.y = 0.0
	return to.length()

## Stat accessors that prefer the EnemyDefinition, falling back to exports.
func _walk_speed() -> float:
	return _definition.walk_speed if _definition != null else walk_speed

func _telegraph_duration() -> float:
	return _definition.telegraph_duration if _definition != null else telegraph_duration

func _attack_cooldown() -> float:
	return _definition.attack_cooldown_duration if _definition != null else attack_cooldown_duration
