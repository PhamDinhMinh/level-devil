# Development Roadmap

| Phase | Scope | Status |
|---|---|---|
| **1 · Game Design & Visual Foundation** | Pencil file (36 boards), 13 docs, map data for 200 levels, Level 001 detailed design | **In review**. See [DESIGN_QA_REPORT.md](DESIGN_QA_REPORT.md) for open items |
| 2 · Core Prototype | Godot project, player controller, Stage/Trap framework, Level 001 (5 stages) playable, HUD, instant respawn | Not started |
| 3 · Meta & UI | Main Menu, World Overview, Adventure Map (JSON-driven), save/load, Settings (all tabs), Language (en, vi), Pause, Level/World Complete | Not started |
| 4 · Content production | Levels 002–020 (World 01), trap library implementation, audio, final map art for W01–W02 | Not started |
| 5 · Scale-out | Worlds 02–10 content (levels 021–200), remaining locales, tablet assets | Not started |
| 6 · Release prep | Store assets, package / bundle ID decision, privacy, performance and device QA | Not started |

Explicitly **not** planned until decided: AdMob, IAP, Firebase, analytics, cloud save, push notifications.

## Phase 2 entry criteria

- [ ] Open items in the QA report are reviewed by the user.
- [ ] Package / bundle ID decided, or a placeholder agreed for internal builds.
- [ ] Physics tuning values (player spec) accepted for prototype.
- [ ] Map art production approach agreed (repaint vs upscale of the placeholder images).
