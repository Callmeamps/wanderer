# Game Design Document (GDD)

**Working project label:** Wanderer  
**Genre:** Open-world post-apocalyptic magitech survival RPG  
**Engine:** Godot 4.8  
**Status:** Initial gameplay flow and structure

## 1. High-level game structure

The game is organised around an independent player moving through a persistent world. It is not chapter-gated. The player can choose a direction, investigate a location, take on a threat, discover a technique, recruit or develop a partner, gather resources, and return to a base when useful.

The world contains three broad spatial layers:

1. **Surface world** — ruined cities, settlements, wilderness, roads, dangerous districts and faction territory.
2. **Underground world** — caves, buried infrastructure, abandoned facilities and strange ecosystems.
3. **Floating/sky territories** — islands, lost or advanced civilisations, rare resources and aerial infrastructure.

These are world categories, not a prescribed order. Access can depend on traversal capabilities, local threats, equipment or player choice, but the game should not force a single sequence.

## 2. Main gameplay flow

```text
                    ┌─────────────────────┐
                    │      EXPLORE        │
                    │ places, people,     │
                    │ resources, threats  │
                    └──────────┬──────────┘
                               │
                 ┌─────────────┼──────────────┐
                 ▼             ▼              ▼
             DISCOVER       ENGAGE         GATHER
             techniques     combat         resources
             partners       encounters     materials
                 └─────────────┼──────────────┘
                               ▼
                    ┌─────────────────────┐
                    │      DEVELOP        │
                    │ level, Aura,        │
                    │ proficiency,        │
                    │ partners            │
                    └──────────┬──────────┘
                               ▼
                    ┌─────────────────────┐
                    │   RETURN / PREPARE  │
                    │ base, storage,      │
                    │ healing, crafting,  │
                    │ partner services    │
                    └──────────┬──────────┘
                               │
                               └──────► EXPLORE FURTHER
```

This is a feedback loop, not a fixed quest chain. The player may skip or repeat any activity when their current needs and goals allow.

## 3. Moment-to-moment exploration flow

1. Choose a route or point of interest.
2. Travel through terrain, settlements or hazardous spaces.
3. Read environmental clues, discover resources, find hidden paths or encounter inhabitants.
4. Decide whether to avoid, investigate, interact, gather or fight.
5. Resolve the encounter or discovery.
6. Record new locations, techniques, partner leads or resource knowledge.
7. Continue, establish a temporary camp or return to a base.

Exploration rewards should be varied. Not every point of interest needs combat; not every resource needs a puzzle; not every partner needs a quest chain.

## 4. Combat flow

### 4.1 Combat feel

Combat should feel like high-impact character action with beat-'em-up readability and high mobility. The player should be able to reposition, commit to attacks, defend on timing and exploit enemy openings.

### 4.2 Default action vocabulary

**Established defence:**
- **Block** — hold or timed input to mitigate attacks; exact mitigation rules TBD.
- **Parry** — timed defensive action that can interrupt an attack and create an opening.
- **Dash** — quick evasive movement; invulnerability rules and duration are tuning decisions.

**Working offensive defaults:**
- **Light attack** — quick attacks for pressure and combo continuity.
- **Heavy attack** — slower, higher-impact attacks that can stagger or break an enemy's commitment.
- **Combo** — chained attacks with context-specific follow-ups.
- **Technique** — an equipped/available learned ability, potentially Aura-powered.
- **Aerial/launcher option** — optional move family when supported by animation and combat tests.

Exact weapon list, combo notation, lock-on behaviour, camera and control layout remain TBD.

### 4.3 Encounter design

Enemies should have compact, understandable behaviour sets. Their combinations produce pressure:

| Example group | Interaction |
|---|---|
| Fodder + brute | Fodder occupy attention while the brute threatens a large area. |
| Flanker + ranged | The flanker forces movement while the ranged enemy punishes predictable routes. |
| Support + mixed group | Support enemy strengthens or sustains the others, giving the player a priority target. |
| Zombie swarm + elite | Many low-complexity threats constrain space while an elite creates a focused danger. |

The enemy role list is a working vocabulary: fodder, flanker, ranged, brute, support and elite. A single species can fulfil more than one role.

### 4.4 Combat resolution and rewards

Defeated opponents can provide experience, resources, equipment, information or techniques. Some techniques are learned from opponents. Do not assume every enemy drops a technique; acquisition should be authored or conditional where appropriate.

## 5. Player progression flow

The player develops through three distinct channels:

1. **Character level** — broad character development.
2. **Cultivation** — internal Aura development.
3. **Individual proficiency** — familiarity and effectiveness with a specific technique, weapon or ability.

A technique can be obtained and used immediately. Compatibility determines its starting proficiency or effectiveness. Using it improves proficiency/compatibility. This creates a reason to experiment without blocking use behind a long training gate.

### Technique acquisition channels

- Learned from opponents.
- Found in hidden places, facilities, ruins or spiritual locations.
- Purchased from stores or relevant practitioners.
- Potentially taught by partners.

Exact technique categories and unlock conditions can be filled in as content is created.

## 6. Aura gameplay flow

Aura is a mana-like resource used by supernatural techniques and practices. It is a shared power system, not a family of separate energies.

- The player spends Aura to perform supernatural abilities.
- Cultivation improves the player's own Aura development.
- Aura can be applied outward through techniques, rituals, equipment, consumables and other practices.
- Partners have their own Aura and can contribute through their abilities and Soul Link.
- Equipment or status effects may alter costs, capacity, recovery or effectiveness.

A technique definition should answer: what does it do, what is its Aura cost (if any), how is it executed, how does proficiency affect it, and what gameplay situation is it for?

## 7. Survival flow

Survival is a supporting system. It changes the player's readiness and can affect partner development, but it should not constantly pull attention away from the sandbox.

**Working needs:** health, hunger, thirst, fatigue, exposure, injury and illness.  
**Working status examples:** exhaustion, dehydration, malnutrition, infection, injury, poison, stress and empowerment.

Typical flow:

1. A need or hazard builds over time or through an event.
2. It produces a status or stat penalty.
3. The player responds with food, water, rest, medicine, equipment, a base facility or partner assistance.
4. The status clears, reduces or becomes manageable.

Do not implement a need solely because it is familiar from another survival game. It must have a clear effect on play.

## 8. Partner flow

Partners are people or supernatural entities with their own schedules, jobs, skills, preferences and activities. They are not default party followers.

### 8.1 Discovery and recruitment

Partners may be found through exploration, requests, rescue, payment, encounters or other authored circumstances. The exact recruitment rules can vary by partner.

### 8.2 Independent activity

A partner can contribute without accompanying the player:
- Use a skill or job to provide a service.
- Gather or secure resources.
- Research or provide intel.
- Craft or improve equipment.
- Reduce stress or provide spiritual support.
- Live at or be assigned to a home/base.

The partner's exact tasks depend on their individual capabilities.

### 8.3 Satisfaction

Satisfaction is based on two main elements:
- Whether the partner's needs, preferences and expectations are met.
- Sexual satisfaction, with better performance producing better outcomes and benefits.

Satisfaction should have visible consequences in partner contributions and bonuses. Avoid adding unrelated hidden meters or turning it into a generic gift score.

### 8.4 Soul Link

Soul Link lets the player summon a partner's apparition for a combat or support action. The partner does not need to physically travel with the player.

Working action types:
- **Assist** — partner performs an independent attack.
- **Tag/combination attack** — partner joins a player action for a combined move.
- **Support** — healing, regeneration or a temporary enhancement.
- **Unique ability** — an effect specific to that partner.

Aura cost, cooldown, duration, input and satisfaction scaling are tunable defaults, not final rules.

## 9. Base and home flow

Bases are functional anchors:
- Unified storage.
- Respawn location.
- Fast healing/recovery.
- Home for selected partners; a partner’s home increases that partner’s satisfaction.
- Respawn point.
- Fast travel destination later in progression.

### 9.1 Base construction

1. Select a building/structure blueprint.
2. Place the blueprint/stamp.
3. Deliver required resources.
4. The structure completes.

### 9.2 Crafting

1. Select an item blueprint/recipe.
2. Check required resources.
3. Provide the resources.
4. The item is produced.

Crafting and building share this simple interaction model. Advanced popup technology can eventually compact buildings for transport. Do not make construction a freeform voxel editor unless explicitly redesigned.

## 10. World simulation flow and LOCs

The world continues beyond the player's local view. LOCs are Levels of Computation that determine the detail needed to simulate an entity or area.

| Detail band (working names) | Typical work |
|---|---|
| Global | Faction relationships, populations, settlement state, territory and major events. |
| Regional | Group travel, trade, gathering, creature populations and resolved encounters. |
| Local | Individual NPC decisions, navigation, combat and interaction. |
| Full presence | Detailed animation, physics and player-visible reactions. |

An entity can be abstractly represented at a distance and instantiated with more detail when the player approaches. When it leaves relevance, its result is folded back into persistent state. Transitions should preserve identity, inventory, health/condition, goals and important outcomes.

Do not implement a fully simulated living world all at once. Start with a small persistent simulation proof, then add detail bands where gameplay requires them.

## 11. World and setting structure

### 11.1 World premise

A post-apocalyptic transformation changed the relationship between technology, the natural world and supernatural power. The precise chronology and metaphysics are TBD. The world's visible result includes ruins, altered ecosystems, living/organic magitech and regions where spiritual phenomena are physically consequential.

### 11.2 Environment categories

- **Ruined urban districts:** abandoned infrastructure, scavengers, factions, zombies and buried secrets.
- **Settlements:** trade, services, inhabitants, partner leads and safe/contested spaces.
- **Wilderness:** resources, wildlife, mutants, traversal hazards and discoveries.
- **Underground:** caves, ancient facilities, old infrastructure and unusual ecosystems.
- **Floating/sky territories:** lost/advanced civilisations, aerial routes, rare resources and spiritual phenomena.
- **Hidden realms:** exceptional spaces associated with power, debauchery, treasures and spiritual entities.

### 11.3 Visual direction

Southern African futurism and folklore provide the cultural and environmental direction. Use regional specificity rather than a single undifferentiated visual vocabulary. The technology should feel grown, cultivated or integrated with natural systems: bioluminescent materials, organic machinery, geometric energy forms and transformed landscapes.

The exact visual style guide, cultural references and fictional naming system require continued research and owner review.

## 12. Narrative structure

The game is driven by player-directed discovery and the wider mystery of the transformed world. The player is the Wanderer, not automatically a chosen ruler or settlement founder. The long-term draw is access to hidden realms of power, debauchery, treasures and spiritual entities.

Quest structure, main narrative, faction arcs, ending and protagonist history are TBD. The implementation should support local stories and world events without requiring a single linear campaign structure.

## 13. UI and information flow

Initial UI needs:
- Player status: health and selected survival conditions.
- Aura: current amount and maximum/availability.
- Current technique/ability feedback.
- Partner overview: status, task, availability, satisfaction and Soul Link options.
- Inventory and unified base storage.
- Map/discovery log.
- Blueprint/resource requirements.

Avoid locking exact screen layout before the camera, input and target platforms are established.

## 14. Content examples (illustrative only)

**Example encounter:** A small group contains two fodder enemies, one flanker and one ranged unit. The fodder occupy space, the flanker pressures the player's side and the ranged unit punishes staying still. The player uses dash to reposition, parries the flanker and uses a learned technique to interrupt the ranged unit. The encounter feels layered even though each enemy has simple logic.

**Example exploration reward:** The player discovers a buried facility, finds a technique record, obtains a rare material and learns the location of a nearby partner. The player can pursue any reward first.

**Example partner loop:** A partner remains at a base and performs a research or gathering task. The player explores elsewhere. On return, the partner provides intel/resources. Improved satisfaction grants a stronger benefit. The player can also summon the partner's apparition through Soul Link during combat.

**Example base loop:** The player returns carrying materials, deposits everything into unified storage, heals, fulfils a blueprint's resource requirements and rests. The base also serves as a respawn point.

All names, numbers and specific outcomes in these examples are placeholders.
