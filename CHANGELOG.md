# Changelog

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
