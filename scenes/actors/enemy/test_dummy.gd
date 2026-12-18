extends CharacterBody3D
class_name CombatTestDummy

## Phase 1 combat sandbox dummy (wanderer-hor).
##
## NOT a Phase 2 enemy design. It exists so block/parry/attack/hit-reaction
## can be exercised in the test playground: it walks at the player, telegraphs
## (red pulse) then strikes, flashes and recoils when hit, is staggered by a
## parry, falls over when defeated and respawns for repeated testing.
## All numbers are WORKING DEFAULT exports.

signal health_changed(current: float, maximum: float)
signal defeated

enum State { IDLE, TELEGRAPH, DEFEATED }

@export var max_health := 100.0
@export var walk_speed := 4.0
@export var attack_damage := 15.0
@export var attack_range := 2.1
@export var attack_cooldown_duration := 1.4
@export var telegraph_duration := 0.6
@export var knockback_speed := 8.0
@export var gravity := 72.0
## Set false by tests to freeze aggression while scripting deterministic hits.
@export var aggression_enabled := true

var health := 100.0
var state: State = State.IDLE
var stagger_timer := 0.0
var hitstun_timer := 0.0
var attack_cooldown_timer := 0.0
var telegraph_timer := 0.0
var defeated_timer := 0.0
var flash_timer := 0.0

var _player: Node3D = null
var _base_yaw := 0.0
var _base_albedo := Color(0.8, 0.25, 0.2, 1.0)

@onready var _visual: MeshInstance3D = $Visual
@onready var _shape: CollisionShape3D = $CollisionShape3D
@onready var _label: Label3D = $HealthLabel
var _material: StandardMaterial3D = null


func _ready() -> void:
	health = max_health
	_base_yaw = rotation.y
	_player = get_tree().get_first_node_in_group("player") as Node3D
	if _visual != null and _visual.material_override is StandardMaterial3D:
		_material = (_visual.material_override as StandardMaterial3D).duplicate()
		_visual.material_override = _material
		_base_albedo = _material.albedo_color
	_update_label()


func _process(delta: float) -> void:
	flash_timer = maxf(0.0, flash_timer - delta)
	_refresh_visual()


func _physics_process(delta: float) -> void:
	stagger_timer = maxf(0.0, stagger_timer - delta)
	hitstun_timer = maxf(0.0, hitstun_timer - delta)
	attack_cooldown_timer = maxf(0.0, attack_cooldown_timer - delta)
	_find_player()

	if state == State.DEFEATED:
		defeated_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, gravity * delta)
		velocity.z = move_toward(velocity.z, 0.0, gravity * delta)
		velocity.y = maxf(velocity.y - gravity * delta, -120.0) if not is_on_floor() else 0.0
		move_and_slide()
		if defeated_timer <= 0.0:
			_respawn()
		return

	if not is_on_floor():
		velocity.y = maxf(velocity.y - gravity * delta, -120.0)
	elif velocity.y < 0.0:
		velocity.y = 0.0

	# Staggered/hitstunned: no movement or attacks, just friction and gravity.
	if stagger_timer > 0.0 or hitstun_timer > 0.0:
		state = State.IDLE
		velocity.x = move_toward(velocity.x, 0.0, 40.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 40.0 * delta)
		move_and_slide()
		return

	if _player == null:
		move_and_slide()
		return

	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	var distance := to_player.length()
	var dir := to_player.normalized() if distance > 0.001 else Vector3.ZERO
	if dir != Vector3.ZERO:
		rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), minf(1.0, 10.0 * delta))

	if aggression_enabled and distance <= attack_range:
		if state == State.TELEGRAPH:
			telegraph_timer -= delta
			velocity.x = move_toward(velocity.x, 0.0, 40.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 40.0 * delta)
			if telegraph_timer <= 0.0:
				strike_player()
				state = State.IDLE
				attack_cooldown_timer = attack_cooldown_duration
		elif attack_cooldown_timer <= 0.0:
			state = State.TELEGRAPH
			telegraph_timer = telegraph_duration
			velocity.x = move_toward(velocity.x, 0.0, 40.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 40.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 40.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 40.0 * delta)
	else:
		state = State.IDLE
		if aggression_enabled and dir != Vector3.ZERO and distance > attack_range * 0.9:
			velocity.x = dir.x * walk_speed
			velocity.z = dir.z * walk_speed
		else:
			velocity.x = move_toward(velocity.x, 0.0, 40.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 40.0 * delta)

	move_and_slide()


## Strike the player if it is in range and roughly in front. Returns true on a
## landed strike. Called by the telegraph timer; also directly callable by tests.
func strike_player() -> bool:
	_find_player()
	if _player == null or state == State.DEFEATED or stagger_timer > 0.0 or hitstun_timer > 0.0:
		return false
	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	if to_player.length() > attack_range + 0.4:
		return false
	var dir := to_player.normalized()
	var facing := -global_transform.basis.z
	facing.y = 0.0
	if facing.normalized().dot(dir) < 0.3:
		return false
	if _player.has_method("take_damage"):
		_player.take_damage(attack_damage, dir, self)
		return true
	return false


## Parry punishment: cancels any telegraph and locks the dummy out briefly.
func stagger(duration: float) -> void:
	stagger_timer = maxf(stagger_timer, duration)
	state = State.IDLE
	telegraph_timer = 0.0
	velocity.x *= 0.3
	velocity.z *= 0.3
	flash_timer = maxf(flash_timer, 0.15)


func take_damage(amount: float, push_direction: Vector3, _source: Object = null) -> void:
	if state == State.DEFEATED:
		return
	health = maxf(0.0, health - amount)
	flash_timer = 0.12
	var push := Vector3(push_direction.x, 0.0, push_direction.z)
	if push.length_squared() > 0.0001:
		push = push.normalized()
		velocity.x += push.x * knockback_speed
		velocity.z += push.z * knockback_speed
	health_changed.emit(health, max_health)
	_update_label()
	if health <= 0.0:
		_defeat()
	else:
		hitstun_timer = maxf(hitstun_timer, 0.25)
		state = State.IDLE


func _defeat() -> void:
	state = State.DEFEATED
	defeated_timer = 2.0
	velocity = Vector3.ZERO
	rotation_degrees.z = 88.0
	_shape.set_deferred("disabled", true)
	defeated.emit()


func _respawn() -> void:
	health = max_health
	state = State.IDLE
	stagger_timer = 0.0
	hitstun_timer = 0.0
	attack_cooldown_timer = 0.0
	velocity = Vector3.ZERO
	rotation_degrees.z = 0.0
	rotation.y = _base_yaw
	_shape.set_deferred("disabled", false)
	health_changed.emit(health, max_health)
	_update_label()


func _find_player() -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D


func _refresh_visual() -> void:
	if _material == null:
		return
	if flash_timer > 0.0:
		_material.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
		_material.emission_enabled = false
	elif state == State.TELEGRAPH:
		_material.albedo_color = _base_albedo
		_material.emission_enabled = true
		_material.emission = Color(1.0, 0.15, 0.05)
		_material.emission_energy_multiplier = 1.5 + sin(Time.get_ticks_msec() * 0.03) * 0.8
	else:
		_material.albedo_color = _base_albedo
		_material.emission_enabled = false


func _update_label() -> void:
	if _label != null:
		_label.text = str(int(ceil(health)))
