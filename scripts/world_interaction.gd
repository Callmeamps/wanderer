extends RefCounted

## World queries used by the salvaged player controller.
##
## Recreated during the mussel-prototype salvage (wanderer-b2d): the original
## `res://scripts/world_interaction.gd` was never committed, so the API below
## is inferred from every call site in `player_controller.gd`:
## - `SurfaceHit` with `valid`, `point`, `normal` and `collider` fields.
## - `WALL_MASK` used as the collision mask for wall/ledge raycasts.
## - `query_grapple_candidate(...)` searching a cone around the view direction.
## - `query_wall_contact(...)` probing horizontally around the player.
##
## This is a WORKING DEFAULT implementation, not established design: any
## surface counts as a grapple candidate and the cone is sampled with a small
## fixed fan centred on the view direction.

const WALL_MASK := 1


class SurfaceHit extends RefCounted:
	var valid := false
	var point := Vector3.ZERO
	var normal := Vector3.ZERO
	var collider: Object = null
	var distance := INF


static func query_grapple_candidate(
	space_state: PhysicsDirectSpaceState3D,
	origin: Vector3,
	direction: Vector3,
	max_range: float,
	tolerance_degrees: float,
	exclude: Array[RID],
) -> SurfaceHit:
	if direction.length_squared() <= 0.0001:
		return SurfaceHit.new()
	var dir := direction.normalized()
	var tolerance := deg_to_rad(maxf(tolerance_degrees, 0.0))

	var candidates: Array[Vector3] = [dir]
	if tolerance > 0.0:
		candidates.append_array([
			dir.rotated(Vector3.UP, tolerance),
			dir.rotated(Vector3.UP, -tolerance),
			dir.rotated(dir.cross(Vector3.UP).normalized(), tolerance)
			if absf(dir.dot(Vector3.UP)) < 0.99 else dir.rotated(Vector3.RIGHT, tolerance),
			dir.rotated(dir.cross(Vector3.UP).normalized(), -tolerance)
			if absf(dir.dot(Vector3.UP)) < 0.99 else dir.rotated(Vector3.RIGHT, -tolerance),
		])

	var best := SurfaceHit.new()
	for candidate_dir in candidates:
		var query := PhysicsRayQueryParameters3D.create(
			origin, origin + candidate_dir * max_range, WALL_MASK, exclude)
		var hit := space_state.intersect_ray(query)
		if hit.is_empty():
			continue
		var result := SurfaceHit.new()
		result.valid = true
		result.point = hit["position"]
		result.normal = hit["normal"]
		result.collider = hit["collider"]
		result.distance = origin.distance_to(result.point)
		if not best.valid or result.distance < best.distance:
			best = result
	return best


static func query_wall_contact(
	space_state: PhysicsDirectSpaceState3D,
	origin: Vector3,
	radius: float,
	mask: int,
	exclude: Array[RID],
) -> SurfaceHit:
	var best := SurfaceHit.new()
	for i in 8:
		var angle := TAU * float(i) / 8.0
		var dir := Vector3(cos(angle), 0.0, sin(angle))
		var query := PhysicsRayQueryParameters3D.create(
			origin, origin + dir * radius, mask, exclude)
		var hit := space_state.intersect_ray(query)
		if hit.is_empty():
			continue
		var hit_normal: Vector3 = hit["normal"]
		# Floors/ceilings are not walls.
		if absf(hit_normal.y) >= 0.7:
			continue
		var result := SurfaceHit.new()
		result.valid = true
		result.point = hit["position"]
		result.normal = hit_normal
		result.collider = hit["collider"]
		result.distance = origin.distance_to(result.point)
		if not best.valid or result.distance < best.distance:
			best = result
	return best
