# Agent Instructions

These instructions apply to all AI agents, code agents and human contributors working in this repository.

## 1. Mission

Build the game described in `docs/PRD.md` and `docs/GDD.md` in Godot 4.8. Work incrementally, preserve the established design, and keep the project understandable and easy to change.

This is an agentically developed project. The documentation is the shared context and working contract. Before changing code or design, read the relevant documents and inspect the existing implementation. Do not assume an earlier agent's summary is complete.

## 2. Source-of-truth order

When information conflicts, use this order:

1. Explicit decisions from the project owner in the conversation or an approved decision-log entry.
2. `docs/DECISIONS.md`.
3. `docs/PRD.md` and `docs/GDD.md`.
4. `docs/TECHNICAL_IMPLEMENTATION.md` and `docs/ROADMAP.md`.
5. Existing code and comments.
6. Agent inference or external examples.

Code is not automatically correct just because it already exists. If code conflicts with the design, report the conflict before refactoring it.

## 3. Decision labels

Use these labels in proposals, task notes and documentation:

- **ESTABLISHED** — explicitly set by the project owner. Do not alter without approval.
- **WORKING DEFAULT** — a practical starting rule accepted for implementation, but adjustable while building.
- **TBD** — not decided. Choose a reversible implementation only when needed; otherwise leave it open.
- **REJECTED** — explicitly discarded. Do not reintroduce it under another name.

Never promote a working default or agent suggestion to established canon without approval.

## 4. Non-negotiable design constraints

- There is **one supernatural power/resource: Aura**. It behaves like mana in a conventional RPG.
- Do not add separate mana, qi, chi, prana, essence, spirit-energy or soul-energy pools. “Aura” is the one resource name used by the game.
- Cultivation is the player's internal development of Aura. External practices apply Aura to other things. This is a distinction of application, not a second resource system.
- Character level, cultivation and individual technique/ability proficiency are separate progression dimensions. Do not merge them into one generic level.
- Techniques are learned immediately when acquired. Initial proficiency is based on compatibility; use improves proficiency/compatibility over time.
- The game is an open-world sandbox survival RPG. Do not turn it into a linear Metroidvania or make the world follow a mandatory ability-gated sequence. Companion abilities can expand traversal and options without forcing a linear route.
- Partners are mostly independent. They have jobs, skills and tasks; they rarely accompany the player directly. Soul Link allows an apparition to perform an attack or ability.
- Bases provide unified storage, respawning, fast healing, some partners' homes and eventually fast travel. Do not turn base building into a colony-management game.
- Building and crafting use simple blueprint/resource delivery logic. Do not add construction minigames or elaborate production chains without approval.
- Gathering is straightforward. Discovery and access to resources should provide the interesting challenge, not repetitive extraction minigames.
- The world uses persistent global simulation with LOCs (Levels of Computation). Do not replace LOC with an unrelated architecture or assume every NPC must run full local AI at all times.
- Combat is high-impact, high-mobility character action / beat-'em-up combat. Defence includes block, parry and dash.
- Enemies should be individually simple but diverse; combinations and synergies create dynamic encounters.
- Survival status effects affect stats and abilities and can also affect partner development.
- Preserve the Southern African futurist/folkloric direction. Do not flatten distinct cultural traditions into a generic “African magic” category or casually assign real-world sacred terminology to invented mechanics.

## 5. YAGNI and UNIX philosophy

**YAGNI — You Aren't Gonna Need It.** Build what the current gameplay requirement needs. Do not create speculative frameworks, abstract factories, universal managers, plugin systems, networking layers, editor tooling or future-proofing for features that are not currently required. Prefer a working, testable implementation over an architecture designed for hypothetical scale. Refactor when actual repetition or complexity justifies it.

**UNIX philosophy.** Prefer small components that do one job, clear inputs/outputs, simple interfaces and composition. Keep systems independently testable. A scene or script should have a clear responsibility. Avoid monolithic managers that know about every system. Let systems communicate through explicit calls, data contracts and Godot signals where appropriate.

These principles do not mean “make everything tiny” or “avoid architecture.” They mean use the least complicated structure that cleanly supports the current design.

## 6. Godot 4.8 rules

- Target **Godot 4.8 stable**, using the 4.8 documentation. Do not silently switch to `latest`, `stable` (which may move), 4.7 or 4.9 APIs.
- Default language is **GDScript** unless the project owner changes this.
- Use Godot-native nodes, scenes, Resources, signals, groups and the Input Map before introducing external frameworks.
- Use typed GDScript for important data and public interfaces where it improves clarity; do not add type ceremony that makes simple code harder to read.
- Follow the Godot GDScript style guide: `snake_case` files/functions/variables, `PascalCase` class and node names, `CONSTANT_CASE` constants.
- Keep movement and physics operations in the physics loop. Use the engine's documented body and navigation workflows rather than writing custom physics prematurely.
- Treat `Resource` assets as shared definitions. Keep mutable per-instance runtime state in instance/state objects, not in a shared Resource that several entities may reference.
- Use Autoloads sparingly for genuinely cross-scene state/services. Do not create a “Manager” autoload for every system.
- Do not assume `NavigationAgent3D` moves its parent. The actor remains responsible for movement and should update its navigation path in the physics cycle as documented.
- Save persistent game state, not arbitrary live node internals. Give persistent entities stable IDs and define what must survive a save/load cycle.
- Profile before optimizing. LOC and world simulation should reduce unnecessary detail, but do not build a complex streaming or scheduler framework before a measured need exists.

Official docs index: https://docs.godotengine.org/en/4.8/

## 7. Agent workflow

For each task:

1. Read this file and the relevant design/technical sections.
2. Inspect the current repository and identify existing patterns before editing.
3. State the intended change in one or two sentences. Identify dependencies and acceptance checks.
4. Make the smallest complete change that satisfies the task.
5. Run the relevant test, headless project check or manual verification. Do not claim a test passed unless it was actually run.
6. Check for regressions in connected systems.
7. Update documentation only when behaviour or an approved decision changes. Do not rewrite unrelated documents.
8. Report changed files, verification performed, known limitations and any decision requiring owner input.

Do not ask the owner to repeat information already recorded here. If a decision is genuinely required, ask one focused question and explain why the implementation cannot reasonably proceed without it. For reversible details, use a working default and document it.

## 8. Scope control

- Do not add multiplayer/networking unless explicitly requested.
- Do not add monetization, live-service systems, battle passes or procedural quests by assumption.
- Do not add romance meters or generic gift economies beyond the partner satisfaction model in the design docs.
- Do not make every partner a constant party follower.
- Do not add a separate settlement population/colony-management loop.
- Do not introduce a new resource type just to represent a different Aura application.
- Do not use plugins or third-party dependencies unless a concrete need is demonstrated and the project owner is informed.
- Do not generate large amounts of placeholder content to make a system appear complete.

## 9. Documentation maintenance

- Record approved changes in `docs/DECISIONS.md` with date, decision, reason and affected systems.
- Keep `docs/ROADMAP.md` aligned with actual implementation status. A phase is not complete because its code exists; its acceptance checks must pass.
- If a decision changes, update all affected documents in the same task where practical.
- Mark examples and numbers as illustrative when they are not final balance values.
- Never present a suggestion, a temporary placeholder or a technical convenience as established game canon.

## 10. Definition of done

A task is done when:

- The requested behaviour exists and is reachable in-game or through a documented test.
- Relevant tests/checks pass, or failures are reported honestly.
- No unrelated system was introduced.
- The code follows the project's Godot conventions.
- Design/technical docs are updated when necessary.
- Another agent can understand the change from the code and its documentation without relying on hidden chat context.

<!-- BEGIN BEADS INTEGRATION v:1 profile:minimal hash:ca08a54f -->
## Beads Issue Tracker

This project uses **bd (beads)** for issue tracking. Run `bd prime` to see full workflow context and commands.

### Quick Reference

```bash
bd ready              # Find available work
bd show <id>          # View issue details
bd update <id> --claim  # Claim work
bd close <id>         # Complete work
```

### Rules

- Use `bd` for ALL task tracking — do NOT use TodoWrite, TaskCreate, or markdown TODO lists
- Run `bd prime` for detailed command reference and session close protocol
- Use `bd remember` for persistent knowledge — do NOT use MEMORY.md files

## Session Completion

**When ending a work session**, you MUST complete ALL steps below. Work is NOT complete until `git push` succeeds.

**MANDATORY WORKFLOW:**

1. **File issues for remaining work** - Create issues for anything that needs follow-up
2. **Run quality gates** (if code changed) - Tests, linters, builds
3. **Update issue status** - Close finished work, update in-progress items
4. **PUSH TO REMOTE** - This is MANDATORY:
   ```bash
   git pull --rebase
   bd dolt push
   git push
   git status  # MUST show "up to date with origin"
   ```
5. **Clean up** - Clear stashes, prune remote branches
6. **Verify** - All changes committed AND pushed
7. **Hand off** - Provide context for next session

**CRITICAL RULES:**
- Work is NOT complete until `git push` succeeds
- NEVER stop before pushing - that leaves work stranded locally
- NEVER say "ready to push when you are" - YOU must push
- If push fails, resolve and retry until it succeeds
<!-- END BEADS INTEGRATION -->
