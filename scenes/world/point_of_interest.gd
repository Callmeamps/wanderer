class_name PointOfInterest
extends Area3D

## A discoverable point of interest. When the player enters its area, it
## marks itself discovered on the player's DiscoveryState and emits the
## `discovered` signal. Gathering is direct: finding the POI is the
## challenge, not an extraction minigame (AGENTS.md YAGNI + gathering rule).
##
## WORKING DEFAULT: discovery state is not persisted to disk yet; use
## DiscoveryState.snapshot()/restore() for save/load integration.

@export_group("Point of Interest")
## Stable lookup key for this POI (used to track discovery persistently).
@export var id: String = ""
## Human-readable name for discovery notifications / UI.
@export var display_name: String = "Point of Interest"
## Description of what this POI is.
@export var description: String = ""

## Emitted when this POI is discovered by the player.
signal discovered(id: String, display_name: String)

## Whether this POI has been discovered (read-only after first discovery).
var is_discovered: bool = false

## The player currently inside this POI's interaction area.
var _player_in_range: PlayerController = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	var player := body as PlayerController
	if player != null and body.is_in_group("player"):
		_player_in_range = player
		_discover(player)

func _on_body_exited(body: Node) -> void:
	var player := body as PlayerController
	if player == _player_in_range:
		_player_in_range = null

## Discover this POI via the player's DiscoveryState. Returns true if this
## was a new discovery. Safe to call multiple times; only the first call
## takes effect.
func discover(player: PlayerController) -> bool:
	if player == null or id == "" or is_discovered:
		return false
	var discovery_state := player.discovery_state
	if discovery_state == null:
		return false
	var newly := discovery_state.mark_discovered(id, display_name)
	if newly:
		is_discovered = true
		discovered.emit(id, display_name)
	return newly

func _discover(player: PlayerController) -> void:
	discover(player)
