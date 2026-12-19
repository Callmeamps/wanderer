extends "res://scenes/actors/enemies/enemy_base.gd"

## Phase 2 enemy role: Brute.
##
## High HP, high knockback_resistance, slow, long telegraph, wide AoE/cleave
## sphere hit instead of narrow melee.

@export_group("Brute")
@export var cleave_radius := 3.0

func _tick_behaviour(delta: float) -> void:
	if _player == null:
		return

	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	var dist := to_player.length()

	match state:
		State.IDLE, State.APPROACH:
			state = State.APPROACH
			move_toward_target(_player.global_position, _walk_speed(), delta)
			face_target(_player.global_position, delta)
			if dist <= attack_range and attack_cooldown_timer <= 0.0:
				_begin_telegraph()

		State.TELEGRAPH:
			face_target(_player.global_position, delta)
			velocity = velocity.move_toward(Vector3.ZERO, 40.0 * delta)
			if telegraph_timer <= 0.0:
				_attack()

		State.ATTACK:
			# Cleave applied in _attack(); stand during cooldown.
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

	var facing := -global_transform.basis.z
	facing.y = 0.0
	facing = facing.normalized()

	# Wide AoE/cleave sphere hit centred in front of the brute, not a narrow
	# melee strike. Damages everything in the sphere on the player layer.
	var space_state := get_world_3d().direct_space_state
	var sphere := SphereShape3D.new()
	sphere.radius = cleave_radius
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = sphere
	query.transform = Transform3D(Basis.IDENTITY, global_position + Vector3.UP * 1.0 + facing * attack_range * 0.6)
	query.collision_mask = 1  # player layer
	query.exclude = [get_rid()]
	var hit_anything := false
	for hit in space_state.intersect_shape(query):
		var target: Object = hit["collider"]
		if target != null and target.has_method("take_damage") and target != self:
			target.take_damage(attack_damage, facing, self)
			hit_anything = true

func _walk_speed() -> float:
	return _definition.walk_speed if _definition != null else walk_speed

func _telegraph_duration() -> float:
	return _definition.telegraph_duration if _definition != null else telegraph_duration

func _attack_cooldown() -> float:
	return _definition.attack_cooldown_duration if _definition != null else attack_cooldown_duration
