# Development Roadmap

This roadmap is ordered by gameplay dependencies. It is a plan, not a promise of dates. A phase is complete only when its exit checks pass.

## Overview

| Phase | Focus | Main dependency | Exit result |
|---:|---|---|---|
| 0 | Project foundation | None | Godot 4.8 project runs and is version-controlled |
| 1 | Player movement and combat playground | 0 | Movement, block, parry, dash and one attack work |
| 2 | Enemy roles and encounters | 1 | Simple enemy roles synergise in encounters |
| 3 | Aura, techniques and progression | 1–2 | One Aura pool and use-based technique proficiency work |
| 4 | Exploration and resource discovery | 0–1 | Player finds, collects and retains resources |
| 5 | Survival and status effects | 1, 3, 4 | A condition affects performance and can be addressed |
| 6 | Partners and Soul Link | 2–3 | Partner contributes independently and can be summoned |
| 7 | Bases, storage and blueprints | 4–6 | Base supports storage, recovery, respawn and simple building |
| 8 | Persistent simulation and LOCs | 4, 6–7 | Off-screen state changes persist and can be encountered later |
| 9 | World breadth and hidden realms | 2–8 | Existing systems support broader world content |
| 10 | Polish and release preparation | Core systems/content | Representative play session is stable and coherent |

## Phase details

### Phase 0 — Project foundation
- [x] Create Godot 4.8 project.
- [x] Initialise version control.
- [x] Add main scene and test playground.
- [x] Define named Input Map actions.
- [x] Add basic smoke-test instructions.
- [x] Keep this documentation in the repository.

### Phase 1 — Player movement and combat playground
- [x] Player movement. *(Salvaged prototype, wanderer-b2d: walk/sprint/slide/jump, grapple and wall traversal retained as prototype capability. WORKING DEFAULT, not established design.)*
- [x] Camera placeholder with replaceable perspective. *(TPS spring-arm with FPS toggle; exact perspective still TBD in `docs/DECISIONS.md`.)*
- [x] Block. *(Sandbox slice, wanderer-hor: hold `block`, chip damage + knockback; values are working defaults.)*
- [x] Parry. *(Sandbox slice: a hit inside the 0.25s block-press window negates damage and staggers the attacker.)*
- [x] Dash. *(Salvaged `air_dash` action; tuning is a working default.)*
- [x] One attack and hit reaction. *(Sandbox slice: one melee sphere-query attack; dummy flashes, recoils, staggers and falls over at 0 HP. No animation/Aura yet.)*
- [x] Tuning/debug controls for combat values. *(DebugHUD overlay: live combat-state labels + runtime tuning keys for attack damage, player/dummy health; toggle F1.)*

### Phase 2 — Enemy roles and encounter loop
- [x] Basic enemy actor.
- [x] Fodder behaviour.
- [x] One pressure role (flanker or ranged).
- [x] One contrasting role (brute or support).
- [x] Hit reactions and defeat flow.
- [x] Fixed encounter test combinations.

### Phase 3 — Aura, techniques and progression
- [x] One Aura pool.
- [x] Aura cost and recovery.
- [x] One Aura technique.
- [x] Technique acquisition.
- [x] Compatibility-based starting proficiency.
- [x] Proficiency improvement through use.
- [x] Separate character level, cultivation and individual proficiency data.

### Phase 4 — Exploration and resource discovery
- [x] Traversable environment blockout. *(Simple seeded terrain generator, wanderer-49v: 64m heightfield test region with flattened centre, now the playground test area. Real region/world generation remains future work.)*
- [x] Interactable resource. *(ResourceDeposit scene, wanderer-ewr: Area3D deposit that yields an ItemDefinition into the player inventory on interact; working default, no persistence yet.)*
- [x] Item pickup and inventory. *(Inventory RefCounted on the player; item_id -> count with add/has/remove; works with ResourceDeposit.)*
- [x] One point of interest/discovery. *(PointOfInterest scene, wanderer-ki9: Area3D POI that the player discovers on entering; DiscoveryState tracks discovered IDs with snapshot/restore for persistence.)*
- [x] Persistent discovery state. *(DiscoveryState RefCounted on the player; snapshot()/restore() round-trip to Dictionary for save/load integration.)*

### Phase 5 — Survival and status effects
- [ ] Initial needs list reviewed.
- [ ] One status effect implemented.
- [ ] Status modifies an actual stat/ability.
- [ ] Countermeasure through item/rest/base.
- [ ] UI communicates condition.

### Phase 6 — Partners and Soul Link
- [ ] One partner definition and state.
- [ ] One independent job/task.
- [ ] Partner contribution collected on return.
- [ ] Needs/preferences represented.
- [ ] Satisfaction changes benefit.
- [ ] One Soul Link apparition and ability.

### Phase 7 — Bases and blueprints
- [ ] Base identity and location persist.
- [ ] Unified storage.
- [ ] Healing/recovery.
- [ ] Respawn registration and use.
- [ ] One building blueprint.
- [ ] One craftable item blueprint.
- [ ] Partner home assignment.

### Phase 8 — Global simulation and LOCs
- [ ] Persistent entity/group records.
- [ ] Global state update.
- [ ] Regional activity simulation.
- [ ] Local actor promotion.
- [ ] Demotion to persistent state.
- [ ] Save/load simulation outcomes.

### Phase 9 — World breadth and hidden realms
- [ ] Surface environment set.
- [ ] Underground environment set.
- [ ] Floating/sky environment set.
- [ ] Faction/settlement content.
- [ ] Hidden realm discovery.
- [ ] Expanded enemy/partner/technique content.

### Phase 10 — Polish and release preparation
- [ ] Combat animation and feedback pass.
- [ ] Audio/VFX pass.
- [ ] UI/UX pass.
- [ ] Save integrity and edge-case pass.
- [ ] Performance profiling and fixes.
- [ ] Target platform confirmation and export tests.

## Working task format

For agentic tasks, create small issues using this format:

```text
Title:
Goal:
Design references:
Dependencies:
In scope:
Out of scope:
Acceptance checks:
Test/verification:
Files likely affected:
Decision needed? (yes/no; explain if yes)
```

Do not assign dates or percentage-complete estimates unless the project owner requests them. Track completed work by passing acceptance checks, not by code volume.
