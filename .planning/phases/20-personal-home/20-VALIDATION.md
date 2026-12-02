---
phase: "20"
slug: "personal-home"
# status lifecycle: draft (seeded by plan-phase) → validated (set by validate-phase §6)
# audit-milestone §5.5 distinguishes NOT-VALIDATED (draft) from PARTIAL (validated + nyquist_compliant: false) (#2117)
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-01"
---

# Phase 20 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.
> Source: `20-RESEARCH.md` § Validation Architecture.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Swift Testing and XCTest (`gamekitTests`), XCUITest (`gamekitUITests`) |
| **Config file** | none; scheme `gamekit` in `gamekit/gamekit.xcodeproj` |
| **Quick run command** | `xcodebuild -project gamekit/gamekit.xcodeproj -scheme gamekit -destination 'platform=iOS Simulator,id=E550B6B2-B04A-4204-B8DA-B64796E9899B' -quiet -only-testing:gamekitTests/<Suite> test` |
| **Full suite command** | same with `-only-testing:gamekitTests` |
| **UI tests** | by name, `-parallel-testing-enabled NO -only-testing:gamekitUITests/<Class>/<test>` |
| **Estimated runtime** | ~300 seconds full unit suite; one suite ~30-60 seconds |

---

## Sampling Rate

- **After every task commit:** the suite for the files touched
- **After every plan wave:** full unit suite
- **Before `/gsd-verify-work`:** full unit suite, `PersonalHomeTests` and every UI class whose helpers changed, by name; Release leftovers check
- **Max feedback latency:** ~300 seconds

---

## Per-Task Verification Map

Filled by the planner per task. Requirement map from research:

| Behavior | Requirement | Test Type | Suite | File Exists |
|----------|-------------|-----------|-------|-------------|
| Every slot carries a route; FreeCell route follows the save | HOME-20 | unit | `SaveSlotCatalogTests` | extend |
| One snapshot, one header pass, never writes, read budget | HOME-20 | unit | `SaveSlotCatalogTests` | extend |
| `consumePendingSave(.resume)` restores; `.ask` keeps the prompt | HOME-20 | unit | `SaveResumableTests` | W0 |
| Pin store order, cap six, no duplicates, persistence | HOME-20 | unit | `PinStoreTests` | W0 |
| Pin identity derived from catalog, matches save keys | HOME-20 | unit | `PinIdentityTests` | W0 |
| Backup pins round-trip, additive, validated, version unchanged | HOME-20 | unit | `StatsExporterTests` | extend |
| Home content builder states, deterministic suggestions | HOME-20 | unit | `HomeContentTests` | W0 |
| Home playback rules | HOME-20 | unit | `FacePlaybackTests` / `HomeFacesTests` | partly |
| Reorder target index | HOME-20 | unit | `PinReorderTests` | W0 |
| Root tabs, Continue opens without dialog, pins survive relaunch | HOME-20 | UI | `PersonalHomeTests` | W0 |

Per task (planner, 2026-12-01; renumbered after the plan check split 20-01 and 20-13). Status is set by 20-15.

| Plan-Task | Wave | Automated proof | Status |
|-----------|------|-----------------|--------|
| 01-1 | 1 | `SaveResumableTests`, `SaveSlotCatalogTests`, `HomeContentTests`, `FaceGalleryFixturesTests`; UI `PersonalHomeTests`; root/switch grep gate | pending |
| 02-1 | 2 | UI Release16 Sudoku, FreeCell, Stack and deep Profile, `MiniBoardFaceTests`, `MathCrosswordJourneyTests` from Library; `--start-tab` grep gate | pending |
| 02-2 | 2 | UI: root-pinned assertions; every migrated class by name; "The Drawer" grep gate | pending |
| 03-1 | 3 | UI `PersonalHomeTests`, `MiniBoardFaceTests/testEveryGameTileIsAButtonNamedByItsTitle`, `Release16ClosureTests/testDeepProfileSettings`; sheet-ownership grep gate | pending |
| 03-2 | 3 | Back-label and DESIGN.md §6 grep gate; UI `testStack`, `MathCrosswordJourneyTests` | pending |
| 04-1 | 4 | `SaveResumableTests`, `SaveSlotCatalogTests`, three face suites; UI Release16 Minesweeper, Merge, Nonogram | pending |
| 04-2 | 4 | `SaveResumableTests`, `SaveSlotCatalogTests`, Solitaire and FreeCell face suites; UI Release16 Klondike and FreeCell; capped-file gate | pending |
| 05-1 | 5 | `SaveResumableTests`, `SaveSlotCatalogTests`, Five Letter and Word Grid suites; UI Release16 Five Letter, Word Grid | pending |
| 05-2 | 5 | `SaveResumableTests`, all-32 route test, Math Crossword suites; UI `testContinueResumesMathCrosswordWithoutPrompt`; entry and size gate | pending |
| 06-1 | 6 | `SaveSlotCatalogTests` (snapshot, read budget), `FacePlaybackTests`; UI `MiniBoardFaceTests`, `testResetStatsClearsSavedFaces`; read-only grep gate | pending |
| 06-2 | 6 | `HomeContentTests`; UI Continue, See all, empty state | pending |
| 07-1 | 7 | Human decision: pin format and envelope version | pending |
| 07-2 | 7 | `PinIdentityTests`, `PinStoreTests` | pending |
| 07-3 | 7 | `StatsExporterTests`, `MathCrosswordStatsTests` | pending |
| 08-1 | 8 | UI panel pin toggle, seventh pin; panel regressions | pending |
| 08-2 | 8 | `HomeContentTests` (pinned); UI pins on Home, sheet, order after relaunch | pending |
| 09-1 | 9 | `PinReorderTests`; UI drag on iOS 27.2 and 18.5, remove, no launch in Edit | pending |
| 09-2 | 9 | UI menus on tiles and pieces; Accessibility Inspector human check | pending |
| 10-1 | 10 | `HomeContentTests` (suggestions, watching); UI first visit | pending |
| 10-2 | 10 | `HomeFacesTests`; UI playback stops and holds still | pending |
| 11-1 | 11 | `HomeFixturesTests` (never touches standard defaults) | pending |
| 11-2 | 11 | UI `HomeMatrixTests` on iPhone 17 and SE | pending |
| 12-1 | 12 | Full unit suite; UI classes; Release `strings` check | pending |
| 12-2 | 12 | Human decision: arrangement and calls | pending |
| 13-1 | 13 | Home suites; UI matrix; switch grep; Release `strings` check | pending |
| 13-2 | 13 | DESIGN.md grep gate | pending |
| 14-1 | 14 | Full unit suite; every UI class; SE and iPad; upgrade and Reduce Motion runs | pending |
| 14-2 | 14 | `ColdStartTimingTests` A/B in Release; worktree gate; cold start on Gabe's iPhone (human check) | pending |
| 15-1 | 15 | Validation and release-notes gate | pending |
| 15-2 | 15 | Fence gate; CLAUDE.md §0.5 gate on main | pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `SaveResumableTests`, `PinStoreTests`, `PinIdentityTests`, `HomeContentTests`, `PinReorderTests`, `PersonalHomeTests` (UI)
- [ ] All 32 slots filled: `AllSlotsFilled` already exists in `SaveSlotCatalogTests` (line 352 at PB); the snapshot cases sit beside it (20-06) and pin cases use `SaveFixtures.isolatedDefaults()` (20-07), so `SaveFixtures.swift` needs no change
- [ ] DEBUG starting-tab launch argument and UI helper edits (20-02)
- [ ] DEBUG Home fixture suite (first visit, returning, heavy), separate from standard defaults
- [ ] Cold-start baseline: `v1.6` (DesignKit `4ab0447`) and current `2.0`, Release builds
- [ ] Klondike and FreeCell defaults injection decision for resume tests

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Upgrade from 1.6 with saves; small phone; iPad; largest text; Classic and a Loud or Moody preset | HOME-20 (criterion 6) | device and visual judgement | Install 1.6, create saves, upgrade; screenshot each device and preset |
| Cold start not materially worse than 1.6 | HOME-20 (criterion 6) | Release timing on device/simulator | Release A/B per research Q3 |
| Gabe picks Home's arrangement | HOME-20 (criterion 7) | human choice by design | DEBUG switch on device, then remove; leftovers check |
| Mode pin vs whole-game pin are clearly told apart (D-06) | HOME-20 | human judgement | on-device check during verification |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 300s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
