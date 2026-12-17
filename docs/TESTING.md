# Testing

## Smoke test

A dependency-free GDScript harness verifies the Phase 0 project foundation headless — no test plugin is used (see `docs/TECHNICAL_IMPLEMENTATION.md` section 8).

### Run

```
godot --headless --path . --script res://tests/smoke_test.gd --quit-after 300
```

### Expected result

```
PASS
```
Exit code `0`.

### What it checks

1. `res://scenes/main/main.tscn` loads and instantiates `res://scenes/world/test_playground.tscn`.
2. The playground contains a `Floor` (`StaticBody3D`) with a `CollisionShape3D`, a `DirectionalLight3D`, and a `Camera3D`.
3. The Input Map defines `move_forward`, `move_backward`, `move_left`, `move_right` and `move_jump`.

### Failure behaviour

If any check fails, the script prints one `FAIL: <reason>` line per failure instead of `PASS`. Godot 4.8 headless GDScript has no API to set the process exit code from a running script, so a failed run still exits `0` from the engine; detect failure by the absence of `PASS` / presence of `FAIL:` in stdout.

To verify a broken assertion is caught, temporarily break one condition (for example, remove an Input Map action from `project.godot` or rename a playground node), re-run the command, and confirm a `FAIL:` line appears. Revert the change afterward.
