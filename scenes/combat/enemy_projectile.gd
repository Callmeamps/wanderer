class_name EnemyProjectile
extends Area3D

## Phase 2 projectile fired by the Ranged enemy.
##
## Travels in a straight line at constant speed. On hitting a body with
## `take_damage`, deals damage to it. Supports reflection: if the player
## perfect-parries, `perfect_parried_hit` fires with this projectile as
## source, reversing its direction and flipping its layers so it now
## damages enemies (the original shooter) instead of the player.

signal hit(body: Object)

@export var speed := 22.0
@export var damage := 18.0
@export var life_time := 3.0
@export var radius := 0.3

## Direction of travel (unit vector). Set by the spawner.
var direction := Vector3.ZERO
## The enemy that fired this projectile, so reflected shots don't re-hit it.
var _source: Object = null
## Set true by _on_perfect_parried_hit; reverses travel and flips layers.
var _reflecting := false
var _player: Node3D = null
var _timer := 0.0

@onready var _shape: CollisionShape3D = $CollisionShape3D

func _ready() -> void:
	# Enemy layer (5), hits player layer (1).
	collision_layer = 5
	collision_mask = 1
	_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player != null:
		_player.perfect_parried_hit.connect(_on_perfect_parried_hit)

func _physics_process(delta: float) -> void:
	_timer += delta
	if _timer >= life_time:
		queue_free()
		return
	if direction != Vector3.ZERO:
		global_position += direction * speed * delta

func _on_body_entered(body: Object) -> void:
	if _reflecting:
		# After reflect, hitting an enemy damages the enemy (the shooter).
		if body.has_method("take_damage") and body != _source:
			body.take_damage(damage, direction, self)
		queue_free()
		return
	if body.has_method("take_damage"):
		body.take_damage(damage, direction, self)
		hit.emit(body)
		if not _reflecting:
			queue_free()

## Called by the player when this projectile is perfect-parried.
func _on_perfect_parried_hit(source: Object, push_direction: Vector3) -> void:
	if source != self:
		return
	_reflecting = true
	# Reverse travel along the push direction (attacker -> player), falling
	# back to simply flipping the current direction.
	if push_direction != Vector3.ZERO:
		direction = push_direction.normalized()
	else:
		direction = -direction.normalized()
	# Flip layers: now on player layer (1), hitting enemy layer (5).
	collision_layer = 1
	collision_mask = 5
	# Give it a longer life so it can travel back to the shooter.
	_timer = 0.0
	life_time = 2.0
