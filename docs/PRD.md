# Product Requirements Document (PRD)

**Project:** Wanderer (working project label; final title TBD)  
**Genre:** Open-world post-apocalyptic magitech survival RPG  
**Engine:** Godot 4.8 stable  
**Status:** Initial product baseline

## 1. Product overview

The game is an open-world sandbox survival RPG about **The Wanderer**, an independent explorer developing extraordinary abilities in a post-apocalyptic world transformed by the interaction of supernatural energy and technology.

The player explores surface settlements and ruins, underground spaces, dangerous wilderness and floating territories. They gather and scavenge resources, fight dangerous inhabitants, acquire techniques, cultivate Aura, discover and develop partners, establish bases, and uncover hidden realms of power, debauchery, treasures and spiritual entities.

The game combines a persistent simulated world with immediate, high-impact character-action combat. The player is not required to rule a settlement, manage a colony or follow a fixed regional route. Bases are practical anchors for storage, recovery, respawning, partner homes and eventual fast travel.

## 2. Product vision

Deliver a responsive action-survival sandbox where exploration continuously feeds character development, combat capability, relationships and access to new opportunities. The game should feel like a living world that continues beyond the player's immediate view, while moment-to-moment play remains direct and readable.

## 3. Design pillars

### 3.1 Free exploration

The world is a sandbox, not a sequence of locked levels. Players choose where to travel, what to investigate, whom to engage and when to return home. Discoveries include resources, techniques, partners, locations, factions and hidden realms.

### 3.2 High-impact action

Combat is fast, mobile and expressive. The player has offensive options and three established defensive actions: block, parry and dash. Individual enemies use simple behaviours, while enemy combinations create tactical pressure.

### 3.3 One power, many applications

Aura is the only supernatural resource. It behaves like mana. Cultivation develops the player's internal Aura; techniques, rituals, equipment and other practices apply Aura externally. The range of possible effects comes from how Aura is used, not from multiplying energy types.

### 3.4 Partners are independent agents

Partners have their own work, skills, preferences and activities. They contribute even when not physically accompanying the player. Soul Link gives the player a way to call on a partner's apparition for a contextual combat or support action.

### 3.5 A living world

A persistent global simulation tracks the world's relevant state. LOCs (Levels of Computation) scale the detail used to simulate activity, from broad global outcomes to full player-visible behaviour.

### 3.6 Survival supports the adventure

Survival creates preparation and consequence. Status effects alter stats and abilities and can influence partner development. Survival should not become a constant interruption that prevents exploration.

## 4. Target experience

The player should feel:

- Free to choose their own route and priorities.
- Capable of becoming stronger through exploration, learning and practice.
- Powerful and mobile in combat, while still needing to respect dangerous encounters.
- Invested in partners as independent beings with useful capabilities and meaningful satisfaction.
- Motivated to establish homes and return to them without being forced into settlement management.
- Curious about the wider world and its hidden realms.

## 5. Core player loop

1. **Explore** — travel through the world and discover resources, locations, threats, techniques and partners.
2. **Engage** — fight, negotiate, investigate, gather or overcome an environmental challenge.
3. **Acquire** — collect resources, equipment, abilities, information and partner opportunities.
4. **Develop** — improve character level, cultivation, individual proficiency and partner satisfaction.
5. **Prepare** — use a base to store items, heal, respawn, craft/build and access partner services.
6. **Push further** — return to the world with improved capability and new leads.

The loop is flexible. The player may spend a long time exploring, fighting, gathering, socialising or maintaining a favourite home.

## 6. Systems and requirements

### 6.1 World and exploration

**Requirements**
- Provide open-ended traversal through surface, underground and floating/sky environments.
- Support settlements, ruined cities, wilderness, caves, ancient facilities, buried infrastructure and unusual ecosystems.
- Populate the world with hostile and neutral groups, wildlife, zombies, mutants, scavengers, factions, spirits, machines and practitioners.
- Make exploration the primary source of discoveries: resources, techniques, partners, locations, lore and hidden realms.
- Avoid mandatory linear region order or a single critical path.

**Working direction**
- Surface environments can include Highveld grassland and rocky escarpments, bushveld, savannah, indigenous forests and arid/Karoo-like regions.
- Magitech should feel organically developed: living or grown-looking machinery, bioluminescent materials and spiritual energy integrated with technology.

### 6.2 Global simulation and LOC

**Requirements**
- Keep relevant world state persistent when the player is elsewhere.
- Simulate off-screen activity at a lower level of detail.
- Increase detail as entities become close or relevant to the player.
- Preserve outcomes when entities transition between simulation levels.
- Avoid simulating every distant character at full real-time fidelity.

**Working model**
- Global: factions, settlements, populations, territories, resources and major events.
- Regional: travelling groups, trade, gathering, creature populations and encounter outcomes.
- Local: individual NPC decisions, navigation, combat and interactions.
- Full presence: animation, physics, detailed reactions and player-visible interaction.

These are detail bands inside one simulation, not four unrelated engines.

### 6.3 Player and progression

**Requirements**
- Support general character progression through character level.
- Support Aura development through cultivation.
- Support individual proficiency progression for techniques and other abilities.
- Keep these progression dimensions distinct and readable.

**Working rules**
- Character level represents broad development.
- Cultivation improves Aura capability (capacity, control, potential and related measures as defined during balancing).
- Individual proficiency improves through use.
- Technique acquisition is immediate. Initial proficiency is determined by compatibility; repeated use improves proficiency/compatibility.

Exact attributes, levels, cultivation stages and curves remain configurable design details.

### 6.4 Aura and supernatural practices

**Requirements**
- Use one resource pool named Aura.
- Aura behaves like mana in a conventional RPG.
- Support both internal use (cultivation and self-enhancement) and external application (effects on other targets, objects, creatures and the environment).
- Support Aura use through techniques, abilities, spells, rituals, equipment and consumables without creating separate resource systems.
- Allow companions to have their own Aura and contribute their own powers.

**Constraints**
- No separate qi, chi, mana, prana, essence or spirit-energy meter.
- “Cultivation” and external practice are application/progression concepts, not separate power currencies.

### 6.5 Combat

**Requirements**
- High-impact, high-mobility character-action / beat-'em-up feel.
- Block, parry and dash are the core defensive actions.
- Support melee and supernatural techniques; exact weapon and ability catalogue is TBD.
- Enemies should have simple individual logic and diverse roles.
- Encounters should become dynamic through enemy synergies rather than complex per-enemy decision trees.

**Working combat kit**
- Light and heavy attacks, combos and special techniques.
- Optional launchers/aerial follow-ups where they improve mobility and impact.
- Hit reactions, stagger, knockback and clear attack telegraphs.

### 6.6 Enemies and factions

**Requirements**
- Include zombies alongside mutants, wildlife, spirits, machines, scavengers, factions and practitioners.
- Create small, readable enemy behaviour sets.
- Make combinations meaningful: for example, a ranged attacker pressures movement while a flanker closes distance and a brute controls space.

**Working role set**
- Fodder, flanker, ranged, brute, support and elite.
- Roles can overlap; they are not immutable species classes.

### 6.7 Survival and status effects

**Requirements**
- Use familiar survival RPG needs and conditions.
- Status effects must influence stats and abilities.
- Survival affects combat readiness and partner development.
- Keep survival manageable and subordinate to the wider exploration/action experience.

**Working need/status examples**
- Needs: health, hunger, thirst, fatigue, environmental exposure, injury and illness.
- Statuses: exhaustion, dehydration, malnutrition, infection, injury, poison, stress and temporary empowerment.
- Exact meters, decay rates and effects are tuneable. Remove any need that adds friction without creating meaningful decisions.

### 6.8 Partners and satisfaction

**Requirements**
- Partners are independent entities and practitioners, including supernatural beings such as spirits, ghosts and demons, as well as other entities and people.
- Partners have jobs, skills and tasks and rarely accompany the player directly.
- Partners provide abilities, reduce stress, contribute intel or resources and offer bonuses when fully satisfied.
- Satisfaction has two core components: partner needs/preferences and sexual satisfaction. Better performance leads to better outcomes/benefits.
- Some partners can inhabit or be associated with a base/home.

**Working role examples**
- Combat, gathering, research/intel, crafting, spiritual support and domestic/base support.
- Roles can overlap and are assigned per partner.

### 6.9 Soul Link

**Requirements**
- Allow the player to summon an apparition of a partner to perform an attack or ability.
- Support fighting-game-style assists/tag-team attacks and support effects such as regeneration.
- The summoned apparition is a representation of the partner's contribution, not a requirement for the partner to accompany the player physically.

**Working defaults**
- Partner-specific actions.
- Aura cost and/or cooldown to control use.
- Partner satisfaction and proficiency can influence effectiveness.
- Exact slot count, duration, targeting and input mapping remain TBD.

### 6.10 Bases, building and crafting

**Requirements**
- Bases provide unified storage, respawn points, fast healing, some partners' homes and eventually fast travel. A home is a respawn point and increases the satisfaction of the partner who lives there.
- Structures and crafted items use blueprint/resource delivery logic.
- Gathering should be direct; discovering deposits and reaching resources should create the challenge.
- Portable technology can eventually compact and transport entire buildings.

**Working progression**
- Early: tents, vehicles, portable inventory and basic shelter.
- Middle: functional bases, storage, recovery and partner facilities.
- Later: advanced popup technology, compact building transport and fast travel between eligible bases.

### 6.11 Long-term motivation

The long-term draw is discovering hidden realms associated with power, debauchery, treasures and spiritual entities. The player is motivated by curiosity, opportunity, personal growth and the freedom to explore. The exact narrative structure, factions, mysteries and endgame are TBD.

## 7. Experience and usability requirements

- Core combat feedback must be immediate and readable: hit confirmation, stagger, defensive timing and resource use should be legible.
- Player status and Aura information should be visible without overwhelming the screen.
- The partner interface should communicate availability, needs/preferences, current jobs and satisfaction benefits.
- Base interactions should be quick: storage, healing, respawn selection and blueprint/resource delivery.
- The map and discovery log should support player-directed exploration without imposing a linear route.
- All systems should remain usable with the eventual chosen camera and control scheme; camera and inputs are TBD.

## 8. Technical/product constraints

- Engine: Godot 4.8 stable.
- Default language: GDScript.
- Prefer Godot-native scenes, nodes, Resources and signals.
- Develop a playable local foundation before advanced global simulation.
- Do not add networking, modding frameworks, third-party packages or other major capabilities without an explicit requirement.
- Performance decisions must be based on profiling and target hardware, which remains to be confirmed.

## 9. Non-goals

- Linear Metroidvania world progression.
- Settlement/colony management as the main game.
- Permanent party-following companions as the default.
- Multiple supernatural energy currencies.
- Manual extraction/construction minigames as core loops.
- Complex enemy AI for every basic enemy.
- Feature accumulation copied wholesale from inspiration games.

## 10. Product acceptance criteria

A playable vertical slice should demonstrate:

1. The player can move and fight with high-impact, high-mobility combat and use block, parry and dash.
2. A small group of simple enemy roles creates more interesting encounters through synergy.
3. Aura can be spent on at least one technique and is clearly the only supernatural resource.
4. A technique can be acquired and used immediately, with proficiency changing through use.
5. The player can explore a small space, discover a resource and return to a base.
6. A base provides storage, recovery and a respawn point.
7. At least one partner contributes a non-following service or resource and one Soul Link ability.
8. A survival status affects a player stat or ability in a visible, testable way.
9. A simple world-state simulation can persist an off-screen outcome.

These are vertical-slice proof points, not a claim that the full open world is small in scope.
