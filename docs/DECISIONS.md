# Design Decisions and Status

This file protects the design from accidental drift during agentic development.

## Status labels

- **ESTABLISHED** — directly specified by the project owner.
- **WORKING DEFAULT** — a practical baseline accepted for implementation and adjustable during development.
- **TBD** — not specified yet.
- **REJECTED** — explicitly ruled out.

## Established decisions

| Area | Decision |
|---|---|
| Genre | Open-world sandbox survival RPG with magitech and cultivation elements. |
| Player identity | The player is **The Wanderer**: an independent explorer, not a settlement ruler. |
| World | Post-apocalyptic transformed world; supernatural energy and technology are part of the world's transformation. |
| Aesthetic direction | Southern African futurism and folklore; organic/living magitech, bioluminescence and nature-inflected technology rather than generic neon/steel cyberpunk. |
| World structure | Open sandbox with surface districts, underground locations and floating/sky territories. The player is not required to follow a fixed regional sequence. |
| World simulation | Persistent global AI/simulation with LOCs (Levels of Computation). More detail is simulated as entities become locally relevant. |
| Supernatural resource | One power: **Aura**. It behaves like mana in a conventional RPG. |
| Cultivation | Cultivation develops the player's own Aura. External practices apply Aura to other things. These are different applications of one power, not separate energy systems. |
| Progression | Character level, cultivation and individual ability/technique proficiency are distinct progression dimensions. |
| Techniques | Acquired from opponents, hidden locations, stores and similar discoveries. Learning is immediate. Initial proficiency depends on compatibility; use improves proficiency/compatibility. |
| Combat | High-impact, high-mobility character action / beat-'em-up style. Defence uses block, parry and dash. |
| Enemies | Small, simple but diverse enemies. Their synergies make encounters dynamic. Includes zombies, mutants, creatures, spirits, machines, factions and practitioners. |
| Exploration | Main discovery channel for resources, abilities, partners and locations. |
| Survival | Classic survival RPG. Status effects affect stats and abilities and feed into combat and partner development. |
| Partners | Independent beings with their own jobs, skills and tasks. They rarely accompany the player directly. |
| Partner benefits | Abilities, stress reduction, intel, resources and bonuses when fully satisfied. |
| Satisfaction | Two core components: meeting partner needs/preferences and sexual satisfaction. Better sexual performance yields better outcomes/benefits. A partner’s home increases that partner’s satisfaction. |
| Soul Link | The player can summon an apparition of a partner to perform an attack or ability, including tag-team-style attacks or support effects such as regeneration. |
| Bases | Unified storage, respawn points, fast healing, homes for some partners and eventually fast travel. Homes are respawn points and increase the satisfaction of the partner who lives there. |
| Building/crafting | Blueprint + required resources. Place/deliver resources; construction or crafting completes. |
| Gathering | Straightforward. Resource discovery/access is the challenge, not repetitive extraction minigames. |
| Long-term motivation | Discover hidden realms of power, debauchery, treasures and spiritual entities. |

## Working defaults for implementation

These were adopted as sensible starting assumptions after the owner requested defaults for unspecified details. They are tunable, not final canon or balance values.

| Area | Working default |
|---|---|
| Basic combat kit | Light attacks, heavy attacks, combos and context-sensitive techniques. Add launch/aerial options only where they improve the feel. |
| Enemy role vocabulary | Fodder, flanker, ranged, brute, support and elite. These are functional roles, not rigid classes. A creature can combine roles. |
| Aura use | Abilities have Aura costs; recovery/capacity are influenced by cultivation and relevant effects. Exact rates and formulas remain tuneable. |
| Partner role examples | Combat, gathering, research/intel, crafting, spiritual support and domestic/base support. One partner can fill more than one role. |
| Soul Link use | Partner-specific summon/assist abilities with a cost and/or cooldown. Exact balance and input layout TBD. |
| Survival needs | Health, hunger, thirst, fatigue, environmental exposure, injury and illness are a starting set. Keep only what creates useful decisions. |
| Status examples | Exhaustion, dehydration, malnutrition, infection, injury, poison, stress and temporary empowerment. Exact effects are tuneable. |
| LOC detail bands | Global, regional, local and full player-visible simulation are a practical four-band starting model. The owner's term remains LOC; final names, thresholds and scheduling rules can evolve. |
| Base progression | Portable shelter/basic storage first; functional base next; advanced facilities and partner homes later; fast travel at a later progression stage. |
| Portable technology | Early progression can use tents, vehicles and inventory; advanced popup technology can compact/transport whole structures. |
| Resource processing | Simple extractors or stations may handle gathering/processing where appropriate; avoid turning this into a factory-management game. |
| Save model | Save persistent player, partner, base, discovery and world-state data. Exact schema and failure/death penalties TBD. |
| Initial deployment | Build a local single-player gameplay foundation first. Do not add networking unless requested. |

## TBD — do not silently invent

- Final game title, protagonist appearance and backstory.
- Exact camera perspective and camera behaviour (FPS/TPS/camera system).
- Input layout and target platforms.
- Exact attribute list, level curve, cultivation stages and breakthrough rules.
- Exact Aura formula, regeneration rates, capacity and costs.
- Final move list, combo rules, animation set and hit-stop/stagger tuning.
- Exact enemy species, bosses, faction identities and population counts.
- World map size, region names, travel times and streaming strategy.
- Detailed lore, apocalypse chronology and metaphysics.
- Exact survival meters, decay rates and death consequences.
- Exact partner roster, relationship content boundaries, satisfaction formula and Soul Link slot limits.
- Exact building catalogue, resource list and fast-travel network rules.
- Multiplayer, mod support, platform/export plan and monetization.

## Rejected directions

- Multiple supernatural energy pools with different names/functions.
- Linear Metroidvania world progression or mandatory ability-gated region order.
- Turning the game into a settlement/colony management simulator.
- Making all partners permanent party followers.
- Complicated manual gathering/extraction minigames or elaborate construction workflows.
- Adding unrelated systems just because an inspiration game contains them.

## Decision log

Add new decisions below. Keep entries concise and include the reason and affected documents.

| Date | Status | Decision | Reason / affected systems |
|---|---|---|---|
| 2026-12-17 | BASELINE | Initial design baseline assembled from owner-established direction and accepted working defaults. | PRD, GDD, technical plan and roadmap created. |
| 2026-12-17 | WORKING DEFAULT | No git remote configured; repository stays local-only until the owner supplies a remote URL. `git push` cannot complete without a remote (not invented per AGENTS.md / task wanderer-bzu). | Session completion / git workflow. Revisit when a remote is provided. |
| 2026-12-18 | WORKING DEFAULT | Supersedes the entry above: git remote `origin` is configured (`https://github.com/Callmeamps/wanderer.git`) and `main` is pushed to it. | Session completion / git workflow. |
| 2026-12-18 | WORKING DEFAULT | Salvaged the orphaned `mussel` worktree player/camera prototype into `main` (task wanderer-b2d): movement, slide, jump, air-dash, grapple, wall run/climb/slide, ledge mantle and step handling in `scenes/actors/player/`, with the missing `scripts/world_interaction.gd` recreated. Unrelated prototype state (race/horde/suit/mount) was stripped. Grapple/wall traversal are retained prototype capability only — **not** established design or required Phase 1 scope. | Phase 1 player movement/camera/dash. Block, parry and one attack + hit reaction remain unimplemented; exit checks for Phase 1 are not yet met. |
| 2026-12-18 | WORKING DEFAULT | Camera perspective remains TBD: the salvaged TPS spring-arm with FPS toggle (`toggle_camera`, default `C`) and the new keyboard/mouse input bindings (`sprint`, `slide`, `air_dash`, `grapple*`, `wall_run`, `aim`, `reset_position`) are placeholder working defaults, rebindable in the Input Map. | Phase 1 camera/input. Do not treat as canon. |
| 2026-12-18 | WORKING DEFAULT | Phase 1 combat sandbox (wanderer-hor): one melee attack (`attack`, LMB/J), held block with 10% chip (`block`, RMB/K), parry on block-press inside a 0.25s window staggering the attacker, and a telegraphing `TestDummy` in the playground. All values/timings are tunable working defaults with no animation, hit-stop or Aura cost; real enemy roles remain Phase 2 and techniques/Aura Phase 3. Manual playtesting was skipped by owner decision; behaviour is covered only by the headless smoke test. | Combat / Phase 1 exit checks. Block/parry/attack roadmap boxes checked on headless evidence only. |
| 2026-12-18 | WORKING DEFAULT | Main scene instances the test playground directly in the scene tree (no runtime instantiation in `main.gd`, whose script is now an intentional no-op stub). | Boot path / scene composition. Discovered via concurrent editor edit during wanderer-hor; preserved rather than reverted, with `extends Node3D` restored so the stub script remains assignable to the root node. |
| 2026-12-18 | WORKING DEFAULT | Test area is now a simple seeded terrain generator (`scenes/world/terrain_generator.gd`, task wanderer-49v): deterministic 64m FastNoiseLite heightfield with vertex-colour mesh, HeightMapShape3D collision, flattened centre (radius 12m) and edge blend, replacing the box floor in the playground. Terrain/world generation design (streaming, biomes, scatter, persistence) remains TBD/future work. | Phase 4 traversable blockout / test area. Seed, size, heights and flattening are tunable exports, not canon. |
| 2026-12-19 | WORKING DEFAULT | Parry vs projectile: parries deflect (negate damage + stagger attacker); perfect parries reflect (negate damage + reverse projectile back at shooter via `perfect_parried_hit` signal). `perfect_parry_window` (0.08s) defines the tight timing window. | Player combat / Phase 2 parry behaviour. Affected: `player_controller.gd`, `enemy_projectile.gd`. |
| 2026-12-19 | WORKING DEFAULT | Phase 2 enemy roles and encounter loop (wanderer-wisp-tz1): `EnemyDefinition` Resource, `enemy_base` state machine, Fodder/Flanker/Ranged/Brute roles, `EnemyProjectile`, `EncounterZone`. All values/timings are tunable working defaults. No drops/XP/inventory, no Support/Elite roles, no `NavigationAgent3D`, no enemy Manager autoload. | Phase 2 implementation. Affected: `scripts/enemy_definition.gd`, `scenes/actors/enemies/`, `scenes/combat/`, `scenes/world/encounter_zone.*`, `tests/smoke_test.gd`. |
| 2026-12-20 | WORKING DEFAULT | Phase 3: one Aura pool + one Aura technique. `AuraPool` (current/max/recovery), `TechniqueDefinition` (immutable shared data), `LearnedTechnique` (per-player proficiency + uses, `improve()` capped at 1.0), `Progression` (level + cultivation, separate from proficiency). One `LearnedTechnique` is Aura-gated and executed via the `technique_1` input (bound to `V`, working default). Exact Aura formula/regeneration/costs and final input layout remain TBD. | Phase 3 implementation. Affected: `scripts/aura_pool.gd`, `scripts/technique_definition.gd`, `scripts/learned_technique.gd`, `scripts/progression.gd`, `scenes/actors/player/player_controller.gd`, `project.godot` (Input Map), `tests/smoke_test.gd`. |
| 2026-12-20 | WORKING DEFAULT | Phase 4: interactable resource deposit + item pickup + inventory. `ItemDefinition` (immutable shared Resource), `Inventory` (per-player instance RefCounted, item_id -> count), `ResourceDeposit` (Area3D interactable yielding an item/amount into the player inventory on `interact`, bound to `E`, then depletes). Direct pickup — no extraction minigame, no save/load persistence of depleted deposits yet (deferred to a later Phase 4 bead). | Phase 4 implementation. Affected: `scripts/item_definition.gd`, `scripts/inventory.gd`, `scenes/world/resource_deposit.*`, `scenes/actors/player/player_controller.gd` (adds `inventory`), `project.godot` (Input Map), `tests/smoke_test.gd`. |
