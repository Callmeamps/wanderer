extends CanvasLayer
class_name DebugHUD

## Minimal runtime debug overlay for Phase 1 combat tuning.
## Shows live combat state and lets you tweak key values with keys while playing.
## YAGNI: no themes, no animations, no persistence. Just labels and keys.
## Toggle with F1.

@export var player_node: NodePath
@export var dummy_node: NodePath

var _player: PlayerController
var _dummy: CombatTestDummy
var _labels := {}

@onready var _container: VBoxContainer = $VBoxContainer

func _ready() -> void:
	if player_node != null:
		_player = get_node_or_null(player_node) as PlayerController
	if dummy_node != null:
		_dummy = get_node_or_null(dummy_node) as CombatTestDummy

	var rows := [
		"_row_player_health", "_row_player_block",
		"_row_player_parry", "_row_player_hitstun", "_row_player_atk_cd",
		"_row_dummy_health", "_row_dummy_state", "_row_dummy_stagger",
	]
	for name in rows:
		var label := Label.new()
		label.text = name + ": --"
		_container.add_child(label)
		_labels[name] = label

	visible = false

func _set_label(name: String, text: String) -> void:
	var label = _labels.get(name, null)
	if label != null:
		label.text = text

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_F1:
			visible = not visible
			return
		if not visible:
			return

		# --- Player tuning ------------------------------------------------
		if _player != null:
			if event.keycode == KEY_EQUAL:
				_player.attack_damage += 5.0
				print("attack_damage = ", _player.attack_damage)
			elif event.keycode == KEY_MINUS:
				_player.attack_damage = maxf(0.0, _player.attack_damage - 5.0)
				print("attack_damage = ", _player.attack_damage)
			elif event.keycode == KEY_0:
				_player.health = _player.max_health
				print("player health reset")
			elif event.keycode == KEY_9 and _player.health > 0.0:
				_player.take_damage(10.0, Vector3.ZERO)
				print("player took 10 dmg")

		# --- Dummy tuning -------------------------------------------------
		if _dummy != null:
			if event.keycode == KEY_KP_ADD:
				_dummy.health = _dummy.max_health
				print("dummy health reset")
			elif event.keycode == KEY_KP_SUBTRACT:
				_dummy.take_damage(10.0, Vector3.ZERO, _player)
				print("dummy took 10 dmg")

func _process(_delta: float) -> void:
	if not visible:
		return

	if _player != null:
		_set_label("_row_player_health", "Player health: %d/%d" % [_player.health, _player.max_health])
		_set_label("_row_player_block", "Blocking: %s" % [_player.is_blocking])
		_set_label("_row_player_parry", "Parry timer: %.2f" % [_player.parry_timer])
		_set_label("_row_player_hitstun", "Hitstun: %.2f" % [_player.hitstun_timer])
		_set_label("_row_player_atk_cd", "Atk cooldown: %.2f" % [_player.attack_cooldown_timer])
		if _player.survival_state != null:
			var names = _player.survival_state.get_active_display_names()
			_set_label("_row_player_status", "Status: " + (names.join(", ") if names.size() > 0 else "none"))
		else:
			_set_label("_row_player_status", "Status: --")

	if _dummy != null:
		_set_label("_row_dummy_health", "Dummy health: %d/%d" % [_dummy.health, _dummy.max_health])
		_set_label("_row_dummy_state", "Dummy state: %s" % [_dummy.state])
		_set_label("_row_dummy_stagger", "Dummy stagger: %.2f" % [_dummy.stagger_timer])
