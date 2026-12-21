class_name ResourceDeposit
extends Area3D

const ItemDefinitionScript := preload("res://scripts/item_definition.gd")

## An interactable resource deposit. A player standing in range can pick up
## its item/amount into their inventory; the deposit then depletes itself.
##
## Gathering is direct: discovery and access to the deposit provide the
## challenge, not an extraction minigame (AGENTS.md YAGNI + gathering rule).
##
## WORKING DEFAULT (wanderer-ewr): no save/load persistence of depleted
## deposits yet (deferred to a later Phase 4 bead).

@export_group("Deposit")
## The item definition this deposit yields when picked up.
@export var definition: ItemDefinition = null
## Amount yielded per pickup.
@export var amount: int = 1

## Emitted when the deposit is picked up and depletes itself.
signal depleted(definition: ItemDefinition, amount: int)

## The player currently standing inside this deposit's interaction area.
var _player_in_range: PlayerController = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	var player := body as PlayerController
	if player != null and body.is_in_group("player"):
		_player_in_range = player

func _on_body_exited(body: Node) -> void:
	var player := body as PlayerController
	if player == _player_in_range:
		_player_in_range = null

func _process(_delta: float) -> void:
	if _player_in_range != null and Input.is_action_just_pressed("interact"):
		interact_with(_player_in_range)

## Attempt to pick up the deposit's item into `player`'s inventory.
## Returns true if the pickup succeeded (player is the one in range and has
## an inventory). On success the deposit emits depleted and queues itself
## for removal so it cannot be picked up again this session.
func interact_with(player: PlayerController) -> bool:
	if player == null or _player_in_range != player:
		return false
	var inventory := player.inventory
	if inventory == null or definition == null:
		return false
	inventory.add(definition.id, amount)
	depleted.emit(definition, amount)
	queue_free()
	return true
