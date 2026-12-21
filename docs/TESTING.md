# Testing

## Smoke test

A dependency-free GDScript harness verifies the Phase 0 project foundation and the salvaged Phase 1 player prototype headless — no test plugin is used (see `docs/TECHNICAL_IMPLEMENTATION.md` section 8).

### Run

```
godot --headless --path . --script res://tests/smoke_test.gd --quit-after 1000
```

### Expected result

```
PASS
```
Exit code `0`.

### What it checks

1. `res://scenes/main/main.tscn` loads and instantiates `res://scenes/world/test_playground.tscn`.
2. The playground contains a generated `Terrain` (`StaticBody3D`) with generated mesh and `HeightMapShape3D` collision, a `DirectionalLight3D`, and a `Camera3D`.
3. The Input Map defines `move_forward`, `move_backward`, `move_left`, `move_right`, `move_jump`, plus the salvaged-prototype actions (`aim`, `toggle_camera`, `sprint`, `slide`, `air_dash`, `grapple`, `grapple_reel_in`, `grapple_reel_out`, `grapple_reel_full`, `wall_run`, `reset_position`) and the combat actions (`attack`, `block`, `technique_1`).
4. The playground's `Player` (`CharacterBody3D`) has its collision shape, `CameraPivot` spring arm with `TPSCamera`, and sibling `FPSCamera`; the playground also contains the combat `TestDummy`.
5. Over real physics frames the player settles onto the floor, the `WorldInteraction` wall/grapple queries return `SurfaceHit` results without error, and simulated `move_forward` input walks the player across flat ground.
6. `toggle_camera()` switches TPS → FPS → TPS.
7. Deterministic combat checks with aggression scripted off: a simulated `attack` damages the dummy by the player's configured amount; a held `block` (after the parry window) takes only chip damage; a hit inside the parry window deals no damage and staggers the dummy; the dummy's `strike_player()` damages an unguarded player by its configured amount.
8. Terrain raycast probes at several off-centre points hit collision within tolerance of `Terrain.height_at_world`, validating the `HeightMapShape3D` data ordering/scale against the generated mesh grid.
9. The playground contains a `DebugHUD` (`CanvasLayer`) with `player_node`/`dummy_node` exports wired to `Player`/`TestDummy`.
10. Phase 2 (wanderer-wisp-tz1): `EnemyDefinition` script preloads cleanly.
11. Phase 2: each enemy role takes damage and reaches 0 HP when dealt lethal damage.
12. Phase 2: `EncounterZone` spawns its preset and emits `encounter_cleared` when all enemies are defeated.
13. Phase 3 (wanderer-rf2): the player holds an `AuraPool`; `spend()` deducts Aura and rejects insufficient funds, and tick-based `recover()` restores Aura up to the `max_aura` cap.
14. Phase 3: a `TechniqueDefinition` plus `LearnedTechnique` start at compatibility-based proficiency; `improve()` raises proficiency through use, capped at 1.0.
15. Phase 3: `Progression` tracks `level` and `cultivation` as separate dimensions; individual technique proficiency lives on `LearnedTechnique`, not on `Progression`.
16. Phase 4 (wanderer-ewr): `ItemDefinition` script preloads cleanly with id/display_name/stackable fields.
17. Phase 4: `Inventory.add` increases count, `has`/`get_count` reflect it, and `remove` rejects more than held.
18. Phase 4: a `ResourceDeposit` transfers its item/amount into the player inventory on interact and queues itself for removal (depletes).

### Failure behaviour

If any check fails, the script prints one `FAIL: <reason>` line per failure instead of `PASS`. Godot 4.8 headless GDScript has no API to set the process exit code from a running script, so a failed run still exits `0` from the engine; detect failure by the absence of `PASS` / presence of `FAIL:` in stdout.

To verify a broken assertion is caught, temporarily break one condition (for example, remove an Input Map action from `project.godot` or rename a playground node), re-run the command, and confirm a `FAIL:` line appears. Revert the change afterward.
