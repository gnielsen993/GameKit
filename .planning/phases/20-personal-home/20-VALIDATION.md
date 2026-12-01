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

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `SaveResumableTests`, `PinStoreTests`, `PinIdentityTests`, `HomeContentTests`, `PinReorderTests`, `PersonalHomeTests` (UI)
- [ ] Extend `gamekitTests/Helpers/SaveFixtures.swift` to fill all 32 slots plus pins
- [ ] DEBUG starting-tab launch argument and UI helper edits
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
