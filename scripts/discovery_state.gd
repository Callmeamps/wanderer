class_name DiscoveryState
extends RefCounted

## Per-player discovery state: tracks which PointOfInterest locations have
## been discovered by their stable id. Mutable instance state; the shared
## point-of-interest definitions live on the PointOfInterest scenes.
##
## Persistent: snapshot()/restore() round-trip to a Dictionary for
## save/load integration. Exact save-to-disk is deferred to a later
## save-system bead (Phase 7+).

signal discovery_added(id: String, display_name: String)

var _discovered: Dictionary = {}  # id -> {name: String, discovered_at: float}

## Returns true if the POI with `id` has been discovered.
func is_discovered(id: String) -> bool:
	return _discovered.has(id)

## Returns all discovered POI ids.
func get_discovered_ids() -> Array:
	return _discovered.keys()

## Marks the POI with `id` as discovered. Returns true if this was a new
## discovery (i.e. it was not already discovered). Emits discovery_added.
func mark_discovered(id: String, display_name: String = "") -> bool:
	if id == "":
		return false
	if _discovered.has(id):
		return false
	_discovered[id] = {"name": display_name, "time": Time.get_ticks_msec() / 1000.0}
	discovery_added.emit(id, display_name)
	return true

## Returns a Dictionary suitable for save/load serialization.
func snapshot() -> Dictionary:
	return _discovered.duplicate()

## Restores discovery state from a previously snapshotted Dictionary.
func restore(data: Dictionary) -> void:
	if data == null:
		return
	_discovered = data.duplicate()

## Returns the number of discoveries made.
func get_discovery_count() -> int:
	return _discovered.size()
