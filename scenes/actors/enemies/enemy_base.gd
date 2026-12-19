class_name EnemyBase
extends CharacterBody3D

## Shared Phase 2 enemy base.
##
## State machine: IDLE / APPROACH / TELEGRAPH / ATTACK / RECOVER / HITSTUN /
## STAGGERED / DEFEATED. Stats are read from an EnemyDefinition resource (set
## in the inspector or by EncounterZone at spawn). Mutable runtime state lives
## here; the definition is never mutated.
##
## collision_layer = 5 (enemy), collision_mask = 1 (hits player).
## ENEMY_MASK = 4 is the layer enemies query for player targets.

signal defeated
signal health_changed(current: float, maximum: float)

const ENEMY_MASK := 4

enum State {
	IDLE,
	APPROACH,
	TELEGRAPH,
	ATTACK,
	RECOVER,
	HITSTUN,
	STAGGERED,
	DEFEATED,
}

@export_group("Definition")
## Read-only data source. If null, fallback export values are used.
@export var definition: Resource = null

@export_group("Combat (fallback)")
@export var max_health: float = 40.0
@export var walk_speed: float = 4.0
@export var attack_damage: float = 12.0
@export var attack_range: float = 2.0
@export var attack_cooldown_duration: float = 1.4
## 0.0 = full knockback, 1.0 = immune.
@export var knockback_resistance: float = 0.0

@export_group("Timing (fallback)")
@export var telegraph_duration: float = 0.6
@export var hitstun_duration: float = 0.25
@export var stagger_duration: float = 1.5

@export_group("Presentation (fallback)")
@export var body_color: Color = Color(0.8, 0.25, 0.2, 1.0)
@export var body_scale: float = 1.0

## Health.
var health: float = 40.0
## Current state-machine state.
var state: State = State.IDLE
var stagger_timer := 0.0
var hitstun_timer := 0.0
var attack_cooldown_timer := 0.0
var telegraph_timer := 0.0
var defeated_timer := 0.0
var flash_timer := 0.0

var _player: Node3D = null
var _definition: Resource = null
var _material: StandardMaterial3D = null
var _base_albedo: Color = Color(0.8, 0.25, 0.2, 1.0)

@onready var _visual: MeshInstance3D = $Visual
@onready var _shape: CollisionShape3D = $CollisionShape3D
@onready var _label: Label3D = $HealthLabel

## Resolve a numeric stat from the definition Resource, falling back to the
## export value. Returns the fallback if the definition or property is missing.
func _stat(prop: StringName, fallback: float) -> float:
	if _definition != null:
		var val: Variant = _definition.get(prop)
		if val != null:
			return float(val)
	return fallback

## Resolve a color stat from the definition Resource, falling back to the
## export value.
func _stat_color(prop: StringName, fallback: Color) -> Color:
	if _definition != null:
		var val: Variant = _definition.get(prop)
		if val != null:
			return Color(val)
	return fallback

func _ready() -> void:
	collision_layer = 5
	collision_mask = 1

	_definition = definition
	health = _stat("max_health", max_health)

	# Visual setup.
	if _visual != null and _visual.material_override is StandardMaterial3D:
		_material = (_visual.material_override as StandardMaterial3D).duplicate()
		_visual.material_override = _material
		_base_albedo = _stat_color("body_color", body_color)
		_material.albedo_color = _base_albedo
		if _definition != null:
			var scale: Variant = _definition.get("body_scale")
			if scale != null:
				_visual.scale = Vector3.ONE * float(scale)
		else:
			_visual.scale = Vector3.ONE * body_scale

	_player = get_tree().get_first_node_in_group("player") as Node3D
	_update_label()

func _physics_process(delta: float) -> void:
	stagger_timer = maxf(0.0, stagger_timer - delta)
	hitstun_timer = maxf(0.0, hitstun_timer - delta)
	attack_cooldown_timer = maxf(0.0, attack_cooldown_timer - delta)
	telegraph_timer = maxf(0.0, telegraph_timer - delta)
	flash_timer = maxf(0.0, flash_timer - delta)
	_refresh_visual()

	if state == State.DEFEATED:
		defeated_timer -= delta
		velocity = velocity.move_toward(Vector3.ZERO, 40.0 * delta)
		velocity.y = maxf(velocity.y - 72.0 * delta, -120.0) if not is_on_floor() else 0.0
		move_and_slide()
		if defeated_timer <= 0.0:
			_queue_defeat()
		return

	if not is_on_floor():
		velocity.y = maxf(velocity.y - 72.0 * delta, -120.0)
	elif velocity.y < 0.0:
		velocity.y = 0.0

	# Staggered / hitstunned: no movement or attacks.
	if stagger_timer > 0.0 or hitstun_timer > 0.0:
		state = State.IDLE
		velocity = velocity.move_toward(Vector3.ZERO, 40.0 * delta)
		move_and_slide()
		return

	if _player == null:
		move_and_slide()
		return

	# Subclasses override _tick_behaviour(delta) to implement role-specific
	# APPROACH / TELEGRAPH / ATTACK / RECOVER logic.
	_tick_behaviour(delta)

	move_and_slide()

## Role-specific behaviour. Implemented by Fodder / Flanker / Ranged / Brute.
func _tick_behaviour(_delta: float) -> void:
	pass

## Apply a hit. `push_direction` is attacker -> player (horizontal used).
func take_damage(amount: float, push_direction: Vector3, source: Object = null) -> void:
	if state == State.DEFEATED:
		return
	health = maxf(0.0, health - amount)
	flash_timer = 0.12
	var push := Vector3(push_direction.x, 0.0, push_direction.z)
	if push.length_squared() > 0.0001:
		push = push.normalized()
		var resistance := _stat("knockback_resistance", knockback_resistance)
		velocity.x += push.x * (1.0 - resistance) * 8.0
		velocity.z += push.z * (1.0 - resistance) * 8.0
	health_changed.emit(health, _stat("max_health", max_health))
	_update_label()
	if health <= 0.0:
		_defeat()
	else:
		hitstun_timer = maxf(hitstun_timer, _stat("hitstun_duration", hitstun_duration))
		state = State.IDLE

## Lock the enemy out briefly and cancel any telegraph. Called by the player
## on a successful parry (deflect) — damage is negated by the caller.
func stagger(duration: float) -> void:
	stagger_timer = maxf(stagger_timer, duration)
	state = State.IDLE
	telegraph_timer = 0.0
	velocity.x *= 0.3
	velocity.z *= 0.3
	flash_timer = maxf(flash_timer, 0.15)

func _defeat() -> void:
	state = State.DEFEATED
	defeated_timer = 1.0
	velocity = Vector3.ZERO
	health_changed.emit(0.0, _stat("max_health", max_health))
	_update_label()
	defeated.emit()

## Finalise defeat: remove from tree. Encounter owns re-spawning; this enemy
## does not auto-respawn.
func _queue_defeat() -> void:
	queue_free()

func _update_label() -> void:
	if _label != null:
		_label.text = str(int(ceil(maxf(0.0, health))))

func _refresh_visual() -> void:
	if _material == null or _visual == null:
		return
	var t: float = clamp(flash_timer / 0.12, 0.0, 1.0)
	_material.albedo_color = _base_albedo.lerp(Color(1.0, 1.0, 1.0, 1.0), t)

## Move toward `target` at `speed` (horizontal only). Helper for roles.
func move_toward_target(target: Vector3, speed: float, delta: float) -> void:
	var to := target - global_position
	to.y = 0.0
	var dist := to.length()
	if dist > 0.001:
		velocity.x = to.x / dist * speed
		velocity.z = to.z / dist * speed
	else:
		velocity = velocity.move_toward(Vector3.ZERO, 40.0 * delta)

## Face `target` horizontally.
func face_target(target: Vector3, delta: float) -> void:
	var to := target - global_position
	to.y = 0.0
	if to.length_squared() > 0.0001:
		var target_angle := atan2(-to.x, -to.z)
		rotation.y = lerp_angle(rotation.y, target_angle, minf(1.0, 10.0 * delta))

## Push nearby allies away so swarms don't collapse onto one point. Call from
## role behaviour when desired. `radius` / `strength` are tunable.
func separate_from_allies(radius: float, strength: float) -> void:
	var space_state := get_world_3d().direct_space_state
	var sphere := SphereShape3D.new()
	sphere.radius = radius
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = sphere
	query.transform = Transform3D(Basis.IDENTITY, global_position)
	query.collision_mask = ENEMY_MASK
	query.exclude = [get_rid()]
	for hit in space_state.intersect_shape(query):
		var other: Node3D = hit["collider"]
		if other == null:
			continue
		if not (other is CharacterBody3D):
			continue
		if other == self:
			continue
		var to_other := other.global_position - global_position
		to_other.y = 0.0
		var dist := to_other.length()
		if dist > 0.0 and dist < radius:
			var push := (global_position - other.global_position)
			push.y = 0.0
			if push.length_squared() > 0.0001:
				push = push.normalized()
			var factor := 1.0 - dist / radius
			other.velocity += push * strength * factor * 0.5
