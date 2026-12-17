# Reference File

This file collects shared terminology, examples, inspirations and implementation links. Inspirations are references for particular design responsibilities, not templates to copy wholesale.

## 1. Glossary

| Term | Meaning in this project |
|---|---|
| **The Wanderer** | Player identity: an independent explorer who survives, develops and discovers the world. |
| **Aura** | The game's single supernatural power/resource. It functions like mana in a conventional RPG. |
| **Cultivation** | Development of the player's own Aura and its capacity/control/potential. |
| **External application** | Using Aura on other people, creatures, objects or the environment through techniques, rituals, equipment or other practices. |
| **Technique** | A learned move, ability or practice. It is available immediately when acquired; initial proficiency depends on compatibility and improves through use. |
| **Compatibility** | How well a technique fits the current character/progression state and therefore its initial effectiveness/proficiency. Exact formula TBD. |
| **Proficiency** | Individual development of a technique/ability through use. |
| **Soul Link** | Summoning a partner's apparition to perform an attack or ability without requiring the partner to physically accompany the player. |
| **Partner** | An independent person or supernatural entity with jobs, skills, preferences and potential contributions to the player. |
| **Partner satisfaction** | Partner state influenced by needs/preferences and sexual satisfaction; higher satisfaction improves outcomes/benefits. |
| **Base** | A home/anchor providing unified storage, respawn, fast healing, selected partner homes and eventually fast travel. A partner’s home is a respawn point and increases that partner’s satisfaction. |
| **Blueprint** | Data describing an item or structure and its resource requirements. |
| **Popup technology** | Advanced technology that stores/transports structures in a compact form. |
| **LOC** | Levels of Computation: simulation detail tiers used to represent world entities at different distances/relevance levels. |
| **Global simulation** | Persistent off-screen world state and activity, including factions, populations, territories and major events. |
| **Regional simulation** | Abstracted group activity such as travel, gathering, trading and encounters. |
| **Local simulation** | Detailed individual AI, movement, combat and interactions. |
| **Full presence** | Player-visible actor simulation including animation, physics and detailed reactions. |
| **Hidden realms** | Exceptional places associated with power, debauchery, treasures and spiritual entities. |
| **Magitech** | Technology integrated with supernatural power and transformed natural systems. |
| **Living/organic technology** | A visual and conceptual direction for machinery that appears grown, cultivated or symbiotic rather than purely industrial. |

## 2. System examples

### 2.1 One power, multiple applications

- A body-enhancement technique uses Aura internally.
- A blast technique projects Aura outward.
- A ritual applies Aura to an area or object.
- An item can store or focus an Aura effect.
- A partner uses their own Aura through a Soul Link action.

These are different uses of Aura, not different energy resources.

### 2.2 Technique learning

A player defeats an opponent and acquires a technique. The technique becomes available immediately. Its initial proficiency is based on compatibility. The player can test it right away; repeated use improves proficiency and effectiveness.

### 2.3 Enemy synergy

A simple ranged enemy fires from a distance. A simple flanker tries to close in. A group of fodder enemies occupies space. Their interaction creates a more demanding encounter without requiring complex individual AI.

### 2.4 Partner away from the player

A partner remains at a base and completes a gathering or research task. The player's world simulation advances. On return, the partner provides a resource or piece of intel. Higher satisfaction improves the benefit. During a later fight, the player summons that partner's apparition for an assist or support action.

### 2.5 Blueprint construction

The player selects a base blueprint, places it, and delivers the required resources. The structure completes. There is no mandatory construction minigame. Crafting follows the same resource-requirement pattern.

### 2.6 LOC transition

A travelling group is represented regionally while distant. When the player approaches, the group is represented by local actors with individual positions and combat behaviour. If the player leaves, the group's relevant outcome is written back to persistent state.

## 3. Inspiration map

### Core game structure

- **Enshrouded** — reference for survival/exploration/base-building and how gathering, preparation and world traversal feed the adventure. Do not copy its exact construction or progression model. [Official Steam page](https://store.steampowered.com/app/1203620/Enshrouded/)
- **Kenshi** — reference for open-ended sandbox freedom, faction/world activity, emergent encounters and a world that continues beyond the player. Do not copy its RTS/control model or make the player manage a squad as the core fantasy. [Official Steam page](https://store.steampowered.com/app/233860/Kenshi/)
- **Action RPGs / character-action games** — reference for combat impact, readable enemy roles, move variety, hit feedback and expressive mobility. Specific titles and mechanics are not locked.
- **Metroidvania design** — used only as a partner-ability progression inspiration: partner abilities can expand traversal and options. It does not define linear world gating.

### Supernatural systems and presentation

- **Cultivation fiction/manhua** — reference for internal development, techniques, progression, breakthroughs and mutual development with partners. Exact cultivation vocabulary and stages are not yet specified.
- **Diablo III Witch Doctor** — reference for summons, curses, poison, spirit attacks and battlefield control. The project uses its own unified Aura system and setting. [Official class page](https://eu.diablo3.blizzard.com/en-us/class/witch-doctor/)
- **World of Warcraft Shaman** — broad reference for spirit/elemental abilities, healing, totems and weapon enhancement; do not import a separate elemental resource taxonomy.
- **The Witcher 3** — reference for material-based preparation, potions, oils and monster-derived ingredients; the project's crafting remains blueprint/resource based and should not become a cumbersome alchemy simulator.
- **Black Book** — reference for folklore-informed atmosphere, spirits, charms and a world where supernatural beings are part of everyday life. It is Slavic in source material, not an African cultural reference. [Official Steam page](https://store.steampowered.com/app/1138660/Black_Book/)

### Cultural and visual research

The project's broad direction is Southern African futurism and folklore. Cultural research must remain specific to the region, language/community and practice being referenced. Avoid treating distinct traditions as interchangeable or using living cultural terms as generic fantasy labels.

Useful starting points:
- [South African History Online — Indigenous medicine and traditional healing](https://sahistory.org.za/article/indigenous-medicine-and-traditional-healing) — introductory overview; use as a starting point, not the sole authority for cultural representation.
- [Robert Thornton — The Transmission of Knowledge in South African Traditional Healing, *Africa* / Cambridge Core](https://www.cambridge.org/core/journals/africa/article/abs/transmission-of-knowledge-in-south-african-traditional-healing/AB7496C545C21C7A2045083D7DFC359B) — academic work discussing teaching, professional practice and knowledge transmission in Mpumalanga.
- [Religious and Medical Pluralism Among Traditional Healers in Johannesburg, South Africa](https://link.springer.com/article/10.1007/s10943-023-01795-7) — contemporary academic context.

Use consultation and further research before adapting sacred, restricted or community-specific material. The game can draw on broad themes—healing, divination, plants, ancestors, spirits, ritual, knowledge and relationships—without directly copying real practices.

## 4. Godot 4.8 official documentation

**Use versioned 4.8 pages.** Godot 4.8 stable was released 10 December 2026. The current archive and versioned documentation are the authoritative sources for engine-specific behaviour.

### Start and core concepts

- [Godot 4.8 documentation home](https://docs.godotengine.org/en/4.8/)
- [Godot 4.8 stable release notes](https://godotengine.org/releases/4.8/)
- [Godot 4.8 download archive entry](https://godotengine.org/download/archive/4.8-stable/)
- [Key concepts: nodes, scenes and signals](https://docs.godotengine.org/en/4.8/getting_started/introduction/key_concepts_overview.html)
- [Step-by-step introduction](https://docs.godotengine.org/en/4.8/getting_started/step_by_step/index.html)
- [Your first 3D game](https://docs.godotengine.org/en/4.8/getting_started/first_3d_game/index.html)

### Project structure and scripting

- [Project organization](https://docs.godotengine.org/en/4.8/tutorials/best_practices/project_organization.html)
- [Best practices introduction](https://docs.godotengine.org/en/4.8/tutorials/best_practices/introduction_best_practices.html)
- [GDScript style guide](https://docs.godotengine.org/en/4.8/tutorials/scripting/gdscript/gdscript_styleguide.html)
- [Scripting overview](https://docs.godotengine.org/en/4.8/tutorials/scripting/index.html)
- [Resources](https://docs.godotengine.org/en/4.8/tutorials/scripting/resources.html)
- [Autoloads versus regular nodes](https://docs.godotengine.org/en/4.8/tutorials/best_practices/autoloads_versus_regular_nodes.html)
- [Singletons / Autoload](https://docs.godotengine.org/en/4.8/tutorials/scripting/singletons_autoload.html)

### Movement, navigation and saving

- [Player scene and Input Map actions](https://docs.godotengine.org/en/4.8/getting_started/first_3d_game/02.player_input.html)
- [Using NavigationAgents](https://docs.godotengine.org/en/4.8/tutorials/navigation/navigation_using_navigationagents.html)
- [Saving games](https://docs.godotengine.org/en/4.8/tutorials/io/saving_games.html)
- [Logic preferences: choosing implementation approaches](https://docs.godotengine.org/en/4.8/tutorials/best_practices/logic_preferences.html)

## 5. Godot implementation reminders

- Scenes are reusable compositions of nodes; use them for actors, enemies, interactables, bases and UI.
- Signals help nodes communicate without requiring direct knowledge of every receiver.
- A Resource is a data object, not automatically a safe home for mutable runtime state shared by multiple instances.
- Autoload is useful for genuinely broad persistent services, but too many autoloads create hidden coupling.
- The Input Map gives device-independent action names.
- CharacterBody3D movement is controlled by game code; process physics movement in the physics update.
- NavigationAgent3D supplies path/avoidance logic but does not move its parent actor.
- Save explicit persistent data and stable entity identifiers.
- Profile before introducing complex streaming, scheduling or optimisation systems.

## 6. Naming examples

| Kind | Convention | Example |
|---|---|---|
| File | snake_case | `technique_definition.gd` |
| GDScript class | PascalCase | `TechniqueDefinition` |
| Node | PascalCase | `Player`, `NavigationAgent3D` |
| Function | snake_case | `apply_aura_cost()` |
| Variable | snake_case | `current_aura` |
| Constant | CONSTANT_CASE | `MAX_AURA` |
| Signal | snake_case | `technique_learned` |

## 7. Source and reference cautions

- Inspiration references describe a feature to study, not a feature commitment.
- Cultural research sources are starting points and may simplify regional distinctions. Seek deeper sources and consultation before using real-world names, stories, practices or symbols.
- Keep any specific mechanics, balance values and lore not yet decided marked as TBD or working defaults.
