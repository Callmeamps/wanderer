extends StaticBody3D
class_name TerrainGenerator

## Simple deterministic heightfield terrain for the small-region test area.
##
## Generates, on ready: a vertex-coloured ArrayMesh from seeded FastNoiseLite
## heights, and a HeightMapShape3D collision shape sampled from the same grid.
## The centre is flattened (spawn/combat sandbox) and heights blend back to
## the flat height at the region edge.
##
## WORKING DEFAULT test-area utility only (wanderer-49v): no streaming,
## biomes, scatter, erosion or persistence. Tune via the exports, or replace
## the height sampling here when real region generation is designed (Phase 4+).

@export var seed_value := 1234
## Full square extent of the region in metres.
@export var region_extent := 64.0
## Grid cells per side; vertex spacing is region_extent / cells_per_side.
@export var cells_per_side := 64
@export var max_height := 4.0
@export var noise_frequency := 0.03
@export var flat_height := 0.0
## Radius around the centre kept at flat_height, plus a blend band beyond it.
@export var flatten_radius := 12.0
@export var flatten_blend := 8.0
## Band at the region edge blended back to flat_height.
@export var edge_blend := 8.0

var _noise: FastNoiseLite = null
var _heights := PackedFloat32Array()
var _points := 0
var _spacing := 1.0

@onready var _mesh_instance: MeshInstance3D = $TerrainMesh
@onready var _collision: CollisionShape3D = $TerrainCollision


func _ready() -> void:
	_generate()


func _generate() -> void:
	_points = maxi(cells_per_side, 2) + 1
	_spacing = region_extent / float(cells_per_side)
	_noise = FastNoiseLite.new()
	_noise.seed = seed_value
	_noise.frequency = noise_frequency
	_noise.fractal_octaves = 4

	_heights.resize(_points * _points)
	for iz in _points:
		for ix in _points:
			var local_x := _grid_coord(ix)
			var local_z := _grid_coord(iz)
			_heights[iz * _points + ix] = _sample_height(local_x, local_z)

	_build_mesh()
	_build_collision()


func _grid_coord(index: int) -> float:
	# Points are centred on the origin: -region_extent/2 .. +region_extent/2.
	return -region_extent * 0.5 + float(index) * _spacing


func _sample_height(x: float, z: float) -> float:
	var height := _noise.get_noise_2d(x, z) * max_height

	var centre_distance := Vector2(x, z).length()
	var flatten_t := smoothstep(flatten_radius, flatten_radius + flatten_blend, centre_distance)
	height = lerpf(flat_height, height, flatten_t)

	var edge_distance := region_extent * 0.5 - maxf(absf(x), absf(z))
	var edge_t := smoothstep(0.0, edge_blend, edge_distance)
	height = lerpf(flat_height, height, edge_t)
	return height


## Terrain height at a world-space XZ position (bilinear over the generated
## grid once built; exact noise sampling before that). Used by tests and any
## spawning code that needs to sit objects on the ground.
func height_at_world(world_x: float, world_z: float) -> float:
	var local := to_local(Vector3(world_x, 0.0, world_z))
	if _heights.is_empty():
		_noise = FastNoiseLite.new()
		_noise.seed = seed_value
		_noise.frequency = noise_frequency
		_noise.fractal_octaves = 4
		return _sample_height(local.x, local.z)

	var gx := clampf((local.x + region_extent * 0.5) / _spacing, 0.0, float(_points - 1))
	var gz := clampf((local.z + region_extent * 0.5) / _spacing, 0.0, float(_points - 1))
	var ix := mini(int(floor(gx)), _points - 2)
	var iz := mini(int(floor(gz)), _points - 2)
	var fx := gx - float(ix)
	var fz := gz - float(iz)
	var h00: float = _heights[iz * _points + ix]
	var h10: float = _heights[iz * _points + ix + 1]
	var h01: float = _heights[(iz + 1) * _points + ix]
	var h11: float = _heights[(iz + 1) * _points + ix + 1]
	return lerpf(lerpf(h00, h10, fx), lerpf(h01, h11, fx), fz)


func _build_mesh() -> void:
	var segments := _points - 1
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 1.0
	surface.set_material(material)

	for iz in segments:
		for ix in segments:
			var a := Vector3(_grid_coord(ix), _heights[iz * _points + ix], _grid_coord(iz))
			var b := Vector3(_grid_coord(ix + 1), _heights[iz * _points + ix + 1], _grid_coord(iz))
			var c := Vector3(_grid_coord(ix), _heights[(iz + 1) * _points + ix], _grid_coord(iz + 1))
			var d := Vector3(_grid_coord(ix + 1), _heights[(iz + 1) * _points + ix + 1], _grid_coord(iz + 1))
			# Winding a,b,c / b,d,c: Godot front faces are clockwise seen from
			# the front, so this yields +Y normals (the reverse order gave
			# avg_normal.y ~= -0.98 — mesh culled from above, invisible).
			_add_vertex(surface, a, ix, iz)
			_add_vertex(surface, b, ix + 1, iz)
			_add_vertex(surface, c, ix, iz + 1)
			_add_vertex(surface, b, ix + 1, iz)
			_add_vertex(surface, d, ix + 1, iz + 1)
			_add_vertex(surface, c, ix, iz + 1)

	surface.index()
	surface.generate_normals()
	_mesh_instance.mesh = surface.commit()


func _add_vertex(surface: SurfaceTool, world_local: Vector3, ix: int, iz: int) -> void:
	surface.set_color(_color_for(ix, iz))
	surface.add_vertex(world_local)


func _color_for(ix: int, iz: int) -> Color:
	var height: float = _heights[iz * _points + ix]
	var low := Color(0.72, 0.62, 0.4)
	var mid := Color(0.36, 0.47, 0.25)
	var high := Color(0.55, 0.5, 0.45)
	var t := clampf((height + max_height) / (2.0 * max_height), 0.0, 1.0)
	var color := low.lerp(mid, clampf(t * 2.0, 0.0, 1.0)).lerp(high, clampf((t - 0.5) * 2.0, 0.0, 1.0))

	# Steep slopes read as exposed rock/sand regardless of elevation.
	var slope_x := _heights[iz * _points + mini(ix + 1, _points - 1)] - _heights[iz * _points + maxi(ix - 1, 0)]
	var slope_z := _heights[mini(iz + 1, _points - 1) * _points + ix] - _heights[maxi(iz - 1, 0) * _points + ix]
	var slope := Vector2(slope_x, slope_z).length() / (2.0 * _spacing)
	if slope > 0.65:
		color = color.lerp(Color(0.6, 0.53, 0.42), clampf((slope - 0.65) * 1.5, 0.0, 1.0))
	return color


func _build_collision() -> void:
	# HeightMapShape3D points are 1m apart and centred on the origin, so the
	# collision shape node is scaled by the grid spacing to match the mesh.
	# Row-major map_data: index = iz * width + ix (validated by raycast probes
	# in tests/smoke_test.gd).
	var shape := HeightMapShape3D.new()
	shape.map_width = _points
	shape.map_depth = _points
	shape.map_data = _heights
	_collision.shape = shape
	_collision.scale = Vector3(_spacing, 1.0, _spacing)
