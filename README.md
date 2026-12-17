# Wanderer Project Starter

**Working title:** TBD  
**Genre:** Open-world post-apocalyptic magitech survival RPG  
**Engine target:** Godot 4.8 stable  
**Documentation status:** Initial design baseline; defaults are adjustable during development.

This package is the project’s starting documentation and lightweight roadmap website. It is designed for agent-assisted development. It is not yet a runnable Godot game project and contains no gameplay implementation.

## Start here

1. Read [`AGENTS.md`](AGENTS.md) before asking a coding agent to work on the project.
2. Read [`docs/DECISIONS.md`](docs/DECISIONS.md) to understand what is established versus provisional.
3. Read [`docs/PRD.md`](docs/PRD.md) for the product overview and systems.
4. Read [`docs/GDD.md`](docs/GDD.md) for gameplay flow and world/game structure.
5. Use [`docs/TECHNICAL_IMPLEMENTATION.md`](docs/TECHNICAL_IMPLEMENTATION.md) for Godot architecture, build order, phases and dependencies.
6. Keep [`docs/ROADMAP.md`](docs/ROADMAP.md) and [`docs/DECISIONS.md`](docs/DECISIONS.md) current as implementation proceeds.

The static documentation website is in [`site/`](site/). Open `site/index.html` directly in a browser, or serve the package root with any static file server. No framework, package manager or build step is required.

## Package contents

| File | Purpose |
|---|---|
| `AGENTS.md` | Instructions and constraints for coding agents |
| `docs/PRD.md` | Product overview, goals, pillars and systems |
| `docs/GDD.md` | Game flow, world structure and player-facing design |
| `docs/TECHNICAL_IMPLEMENTATION.md` | Godot implementation plan, architecture and dependencies |
| `docs/REFERENCE.md` | Glossary, examples, inspirations and useful links |
| `docs/DECISIONS.md` | Established decisions, working defaults and unresolved details |
| `docs/ROADMAP.md` | Phased development roadmap and completion checks |
| `templates/DECISION_LOG_TEMPLATE.txt` | Copyable template for future decisions |
| `START_HERE.txt` | Plain-text setup summary |
| `site/` | Lightweight HTML/CSS/JS documentation and roadmap site |

## Core design statement

The player is **The Wanderer**: an independent explorer surviving and growing in a transformed world. Exploration drives discovery; combat helps overcome danger and acquire techniques or partners; survival affects combat and partner development; partners contribute abilities, work, information, resources and bonuses; bases provide storage, recovery, respawning, partner homes and eventually fast travel.

The supernatural system uses **one power: Aura**. Aura is a mana-like resource. Cultivation develops the player's own Aura; external techniques and practices apply Aura to other people, objects, creatures and the environment. Do not introduce additional supernatural resource pools.

## Documentation rule

When implementation evidence contradicts a document, do not silently change either. Record the contradiction, identify which design decision is affected, and resolve it with the project owner. User-established decisions outrank agent assumptions.
