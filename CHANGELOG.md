# Changelog

## 2026-12-21 — Phase 4 extension: point of interest/discovery + persistent discovery state (wanderer-ki9)

- Added `scripts/discovery_state.gd`: `DiscoveryState` RefCounted tracking discovered PointOfInterest IDs by stable id, with `mark_discovered`/`is_discovered`/`get_discovered_ids` and `snapshot()`/`restore()` for save/load persistence. Emits `discovery_added` signal.
- Added `scenes/world/point_of_interest.gd` + `.tscn`: discoverable `Area3D` POI with `id`/`display_name`/`description` exports; entering its area marks it discovered on the player's `DiscoveryState` and emits `discovered`. Re-discovery is rejected.
- Player (`player_controller.gd`) gains `discovery_state` (instantiated in `_ready`), alongside `aura_pool`/`inventory`/`learned_technique`.
- Extended `tests/smoke_test.gd` with Phase 4 extension checks: DiscoveryState mark/is/get/snapshot-restore round-trip, and PointOfInterest discover/re-discover flow. Verified `PASS` headless on Godot 4.8 stable.
- Roadmap Phase 4 checkboxes checked: One point of interest/discovery, Persistent discovery state.

## 2026-12-20 — Phase 4: interactable resource deposit + item pickup + inventory (wanderer-ewr)

- Added `scripts/item_definition.gd`: immutable read-only `ItemDefinition` Resource (id, display_name, stackable, max_stack, description). Mutable held-count state lives on Inventory, not here.
- Added `scripts/inventory.gd`: per-player `Inventory` RefCounted mapping item_id -> held count, with `add`/`has`/`get_count`/`remove` and `item_added`/`item_removed` signals.
- Added `scenes/world/resource_deposit.*`: interactable `Area3D` deposit holding an `ItemDefinition` + amount; pressing `interact` (bound to `E`, working default) while in range transfers the item into the player's inventory, emits `depleted`, and removes the deposit. Direct pickup — no extraction minigame.
- Player gains `inventory` (instantiated in `_ready`), alongside `aura_pool` and `learned_technique`.
- Added Input Map action `interact` (key `E`, working default).
- Extended `tests/smoke_test.gd` with Phase 4 checks: ItemDefinition load, Inventory add/has/count/remove, and ResourceDeposit pickup into the player inventory. Verified `PASS` headless on Godot 4.8 stable.
- Roadmap Phase 4 checkboxes checked (interactable resource + item pickup/inventory).

## 2026-12-20 — Phase 3: Aura pool + one technique (wanderer-rf2)

- Added `scripts/aura_pool.gd`: `AuraPool` RefCounted holding current Aura, `max_aura` capacity and `recovery_rate`; `spend(amount)` rejects insufficient funds; `recover(delta)` ticks recovery capped at capacity. Aura is the one supernatural resource — no separate mana pools.
- Added `scripts/technique_definition.gd`: immutable read-only `TechniqueDefinition` Resource (id, display name, Aura cost, execution type, base effect, compatibility, proficiency modifiers, tags).
- Added `scripts/learned_technique.gd`: `LearnedTechnique` RefCounted storing per-player proficiency (0..1) and use count; `improve()` applies diminishing-returns gains capped at 1.0.
- Added `scripts/progression.gd`: `Progression` RefCounted tracking `level` and `cultivation` separately from technique proficiency.
- Player gains `aura_pool` and `learned_technique`, `aura_changed`/`technique_used` signals, Aura recovery each physics frame, and `_perform_technique()` — an Aura-gated strike executed on the `technique_1` input (bound to `V`, working default).
- Added Input Map action `technique_1` (key `V`, working default).
- Extended `tests/smoke_test.gd` with Phase 3 checks: Aura pool spend/recover/cap; technique learn with compatibility-based starting proficiency and proficiency improvement through use; level/cultivation/proficiency separation. Verified `PASS` headless on Godot 4.8 stable.
- Roadmap Phase 3 checkboxes checked.

## 2026-12-19 — Phase 2 enemy roles and encounter loop

- Added `scripts/enemy_definition.gd`: immutable read-only `EnemyDefinition` Resource with identity, roles, stats, timing, presentation and reward fields.
- Added `scenes/actors/enemies/enemy_base.gd` + `.tscn`: shared `CharacterBody3D` base with state machine (IDLE/APPROACH/TELEGRAPH/ATTACK/RECOVER/HITSTUN/STAGGERED/DEFEATED), `take_damage/stagger/defeated` API, hit flash + HealthLabel, ally-separation helper.
- Added `scenes/actors/enemies/fodder.gd` + `.tscn`: low-HP role with straight approach, telegraph and short melee lunge.
- Added `scenes/actors/enemies/flanker.gd` + `.tscn`: fast role with orbit/strafe approach, dash-in strike, hop-back cooldown.
- Added `scenes/actors/enemies/ranged.gd` + `.tscn` and `scenes/combat/enemy_projectile.gd` + `.tscn`: maintains preferred range, telegraphs aim, fires a projectile that calls `player.take_damage(...)`; projectile supports perfect-parry reflect.
- Added `scenes/actors/enemies/brute.gd` + `.tscn`: high-HP role with high knockback resistance, long telegraph, wide AoE/cleave sphere hit.
- Added `scenes/world/encounter_zone.gd` + `.tscn`: spawns preset enemy arrays, tracks living enemies via `defeated` signal, emits `encounter_cleared`, provides `reset()` helper.
- Player parry design decision: parries deflect (negate damage + stagger attacker); perfect parries reflect (negate damage + reverse projectile back at shooter via `perfect_parried_hit` signal).
- Extended `tests/smoke_test.gd` with Phase 2 checks: EnemyDefinition load, enemy take_damage/defeat, EncounterZone spawn + `encounter_cleared`. Verified `PASS` headless on Godot 4.8 stable.
- Roadmap Phase 2 checkboxes checked.

## 2026-12-19 — Phase 1 combat tuning/debug controls

- Added `scenes/actors/player/debug_hud.gd` + `.tscn`: a minimal CanvasLayer debug overlay showing live player/dummy combat state (health, block, parry timer, hitstun, attack cooldown) with F1 toggle and runtime tuning keys (`+/-` attack damage, `0` reset player health, `9` damage player, `KP_ADD`/`KP_SUBTRACT` dummy health).
- Instanced DebugHUD in `test_playground.tscn` with `player_node`/`dummy_node` NodePath exports wired to Player/TestDummy.
- Extended `tests/smoke_test.gd` to verify DebugHUD presence. Verified `PASS` headless on Godot 4.8 stable.
- Roadmap Phase 1 "Tuning/debug controls for combat values" checked.

## 2026-12-18 — Terrain generator test area (Phase 4 blockout start)

- Added `scenes/world/terrain_generator.gd`: deterministic seeded FastNoiseLite heightfield (64m region, height/slope vertex colours, flattened centre, edge blend) generating its mesh and `HeightMapShape3D` collision on ready, with a `height_at_world()` query.
- Replaced the playground box floor with the generated terrain; spawn/combat centre stays flat. Smoke test now checks terrain generation, settled height against `height_at_world`, and off-centre raycast probes validating collision alignment. Verified `PASS` headless.
- Roadmap Phase 4 "traversable environment blockout" checked; real world generation remains future work.

## 2026-12-18 — Phase 1 combat sandbox: block, parry, one attack

- Player gains health/damage reception, one melee attack (`attack`: LMB/J, sphere query on the enemy layer with lunge), held block with chip damage and knockback (`block`: RMB/K), and parry (hit inside the 0.25s block-press window negates damage and staggers the attacker). All values are exported working defaults; no animation/hit-stop/Aura yet.
- Added `scenes/actors/enemy/test_dummy.*`: a Phase 1 sandbox dummy (not a Phase 2 enemy) that approaches, telegraphs (red pulse), strikes, flashes/recoils/staggers when hit, falls at 0 HP and respawns. Wired into the test playground alongside floating HP labels for player and dummy.
- Extended `tests/smoke_test.gd` with deterministic combat checks (attack damage, blocked chip, parry stagger, dummy strike). Verified `PASS` headless on Godot 4.8 stable. Manual playtesting skipped by owner decision.
- Preserved concurrent editor change: `main.tscn` now instances the playground directly and `main.gd` is a no-op stub (restored `extends Node3D` so it stays assignable to the root). Roadmap Phase 1 block/parry/attack checked; tuning/debug controls remain.

## 2026-12-18 — Salvaged player/camera prototype (Phase 1, partial)

- Recovered the uncommitted `mussel` worktree prototype (broken worktree registration after the repo rename) into `main`: `scenes/actors/player/player_controller.gd`, `camera_controller.gd` and new `player.tscn` (capsule body, TPS spring arm + FPS camera).
- Recreated the missing `scripts/world_interaction.gd` (`SurfaceHit`, `WALL_MASK`, grapple-cone and wall-contact queries) from its call sites.
- Added Input Map actions used by the prototype (`aim`, `toggle_camera`, `sprint`, `slide`, `air_dash`, `grapple`, `grapple_reel_in/out/full`, `wall_run`, `reset_position`); mapped the prototype's `jump` to the existing `move_jump`.
- Fixed duplicate mouse-look ownership (player owns yaw/pitch; camera handles ADS/TPS-FPS toggle) and stripped unrelated race/horde/suit state.
- Wired the player into `test_playground.tscn`; extended `tests/smoke_test.gd` to settle, walk with simulated input, query the world helpers and toggle camera over physics frames. Verified `PASS` headless on Godot 4.8 stable.
- Block, parry and attack/hit reaction are still pending Phase 1 work. See `docs/DECISIONS.md` (2026-12-18 entries; camera/input remain working defaults/TBD).

## 2026-12-17 — Phase 0 project foundation

- Created Godot 4.8 project (`project.godot`) targeting 4.8 stable with the GL Compatibility renderer.
- Added named Input Map actions: `move_forward`, `move_backward`, `move_left`, `move_right`, `move_jump`.
- Added `scenes/main/main.tscn` and `scenes/world/test_playground.tscn` (floor with collision, directional light, camera, reference geometry).
- Added headless smoke test (`tests/smoke_test.gd`) and `docs/TESTING.md`; verified it prints `PASS` and exits 0.
- Checked off Roadmap Phase 0; updated `README.md` and `START_HERE.txt` to reflect the runnable project foundation.

## 2026-12-17 — Initial documentation package

- Created PRD, GDD, technical implementation plan, reference file, decision register and roadmap.
- Added agent instructions covering source-of-truth hierarchy, design constraints, YAGNI and UNIX philosophy.
- Added static HTML/CSS/JS project documentation website.
- Targeted Godot 4.8 stable and included versioned official documentation links.
- Marked unconfirmed details as TBD and implementation baselines as working defaults.
