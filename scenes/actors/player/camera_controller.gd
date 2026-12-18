extends SpringArm3D
class_name TpsCameraController

## TPS spring-arm camera with an FPS-camera toggle (WORKING DEFAULT; exact
## camera perspective is still TBD in docs/DECISIONS.md).
##
## The player controller owns mouse look: it yaws the body and pitches this
## arm (via its `camera_pivot` export) and the FPS camera. This controller
## therefore only handles ADS zoom, spring length, TPS<->FPS switching, and
## emitting the movement basis. Salvaged in wanderer-b2d; the duplicate
## mouse-motion handling from the source prototype was removed so the two
## scripts no longer fight over pitch.

signal move_basis_updated(forward: Vector3, right: Vector3)

@export var mouse_sensitivity: float = 0.003
@export var min_pitch_degrees: float = -35.0
@export var max_pitch_degrees: float = 45.0
@export var aim_distance: float = 3.0
@export var zoom_speed: float = 12.0
@export var ads_offset: Vector3 = Vector3(0.0, -0.05, 0.25)
@export var ads_fov: float = 55.0
@export var normal_fov: float = 75.0

var normal_distance: float = 5.0
var yaw: float = 0.0
var pitch: float = 0.0
var roll: float = 0.0
var ads_alpha: float = 0.0
var _fps_base_position: Vector3 = Vector3.ZERO

@onready var tps_camera: Camera3D = $TPSCamera
@onready var fps_camera: Camera3D = get_node("../FPSCamera") as Camera3D
var fps_mode: bool = false


func _ready() -> void:
	yaw = rotation.y
	pitch = rotation.x
	roll = rotation.z
	normal_distance = spring_length
	if fps_camera != null:
		_fps_base_position = fps_camera.position
		fps_camera.fov = normal_fov


func _physics_process(_delta: float) -> void:
	_emit_move_basis()


func _process(delta: float) -> void:
	var aiming: bool = Input.is_action_pressed("aim")
	var target_alpha: float = 1.0 if aiming else 0.0
	ads_alpha = move_toward(ads_alpha, target_alpha, zoom_speed * delta)

	if fps_mode:
		if fps_camera != null:
			var target_pos: Vector3 = _fps_base_position + ads_offset
			fps_camera.position = _fps_base_position.lerp(target_pos, ads_alpha)
			fps_camera.fov = lerp(normal_fov, ads_fov, ads_alpha)
	else:
		var target_distance: float = normal_distance
		if aiming:
			target_distance = aim_distance
		spring_length = move_toward(spring_length, target_distance, zoom_speed * delta)


func _unhandled_input(event: InputEvent) -> void:
	# Mouse look is owned by the player controller (see class docstring);
	# the only input handled here is the TPS<->FPS toggle.
	if event.is_action_pressed("toggle_camera"):
		toggle_camera()


func provide_basis() -> void:
	_emit_move_basis()


func _emit_move_basis() -> void:
	var forward: Vector3 = -global_transform.basis.z
	var right: Vector3 = global_transform.basis.x
	forward.y = 0.0
	right.y = 0.0
	move_basis_updated.emit(forward.normalized(), right.normalized())


func toggle_camera() -> void:
	if fps_camera == null or tps_camera == null:
		return
	fps_mode = not fps_mode
	ads_alpha = 0.0
	if fps_mode:
		tps_camera.current = false
		fps_camera.current = true
		spring_length = 0.0
		if fps_camera != null:
			fps_camera.position = _fps_base_position
			fps_camera.fov = normal_fov
	else:
		fps_camera.current = false
		tps_camera.current = true
		spring_length = normal_distance


func get_yaw() -> float:
	return yaw
