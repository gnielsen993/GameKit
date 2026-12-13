---
phase: 20
slug: personal-home
status: verified
threats_open: 0
asvs_level: 1
register_authored_at_plan_time: true
created: 2026-12-13
---

# Personal Home security review

## Trust boundaries

Home reads local save slots and routes taps into games. Pin storage and imported backups may contain malformed entries. Debug fixtures must stay isolated from player data and release builds.

## Threat register

Each plan number links the finding to its original threat model and corresponding summary. Evidence combines source inspection with previously recorded results through 20-16.

| ID | Category | Component | Severity | Disposition | Plan | Evidence | Status |
|---|---|---|---|---|---|---|---|
| T-20-01 | Tampering | `consumePendingSave`, `SudokuGameView` | high | mitigate | 20-01 | SaveResumableTests cover prompt and restore paths | closed |
| T-20-02 | Denial of service | `SaveSlotDescriptor.launchRoute`, `GameRoute.modeKey` | high | mitigate | 20-01 | SaveSlotCatalogTests skip corrupt routed data | closed |
| T-20-03 | Tampering | `SaveSlotCatalog` | high | mitigate | 20-01 | Catalog scan preserves bytes in SaveSlotCatalogTests | closed |
| T-20-04 | Elevation of privilege | `--start-tab` | low | mitigate | 20-02 | RootTabView guards argument parsing with DEBUG | closed |
| T-20-05 | Denial of service | `RootSheet` ownership | low | mitigate | 20-03 | RootTabView owns the shared item sheet | closed |
| T-20-06 | Repudiation | Back label | low | accept | 20-03 | Accessibility label only | closed |
| T-20-07 | Denial of service | FreeCell `launch` closure | high | mitigate | 20-04 | FreeCell route fallback and malformed input checks | closed |
| T-20-08 | Tampering | resume path in five games | high | mitigate | 20-04 | SaveResumableTests cover saved boards and scores | closed |
| T-20-09 | Tampering | `consumePendingSave` in three inits | high | mitigate | 20-05 | Init-time resume checks and slot filtering | closed |
| T-20-10 | Tampering | Five Letter Daily when today's Daily is complete | medium | mitigate | 20-05 | Daily completion preserves the save | closed |
| T-20-11 | Denial of service | Route on 32 slots | medium | mitigate | 20-05 | All 32 slot routes checked | closed |
| T-20-12 | Denial of service | `SaveSlotCatalog.snapshot` on first appearance | high | mitigate | 20-06 | Snapshot tests bound full reads to 19 without repeats | closed |
| T-20-13 | Tampering | `SavedGames`, `snapshot` | high | mitigate | 20-06 | Read-only snapshot and catalog scans | closed |
| T-20-14 | Information disclosure | `savedGames.scan` interval, skip logs | low | mitigate | 20-06 | SaveSlotCatalog logs key and reason only | closed |
| T-20-15 | Tampering | `StatsExporter.importing` pins | high | mitigate | 20-07 | StatsExporterPinsTests cover validation and legacy backups | closed |
| T-20-16 | Denial of service | `PinStore.init` decoding `gamekit.pins` | medium | mitigate | 20-07 | PinStore decodes lossy entries without rewriting on load | closed |
| T-20-17 | Tampering | Backup format | high | mitigate | 20-07 | Version 3 keeps pins optional in StatsExportEnvelope | closed |
| T-20-18 | Elevation of privilege | `--reset-pins` | low | mitigate | 20-07 | Release string check in 20-13 | closed |
| T-20-19 | Tampering | Mode pin launch | high | mitigate | 20-08 | Saved mode uses the prompt path or hides while in progress | closed |
| T-20-20 | Denial of service | Seventh pin | low | mitigate | 20-08 | PinStore rejects a seventh entry | closed |
| T-20-21 | Tampering | Panel sheet launch | low | mitigate | 20-08 | Whole-game panel and Home navigation tests | closed |
| T-20-22 | Tampering | Drag reorder | medium | mitigate | 20-09 | PinReorderTests and identity-based PinStore move | closed |
| T-20-23 | Tampering | Menu and Edit actions | low | mitigate | 20-09 | Menu actions change PinStore only | closed |
| T-20-24 | Information disclosure | `HomeContent` suggestions | low | mitigate | 20-10 | HomeContent derives discovery from local inputs | closed |
| T-20-25 | Denial of service | Home playback | medium | mitigate | 20-10 | HomeFacesTests and tab playback checks | closed |
| T-20-26 | Elevation of privilege | `homeFaces.playing` probe | low | mitigate | 20-10 | Release string check in 20-13 | closed |
| T-20-27 | Tampering | `HomeFixtures` | high | mitigate | 20-11 | HomeFixtures requires a separate defaults suite | closed |
| T-20-28 | Tampering | Taps in a fixture state | high | mitigate | 20-11 | Heavy fixture launch test in 20-13 | closed |
| T-20-29 | Information disclosure | Debug switch and fixtures in Release | medium | mitigate | 20-11 | DEBUG guards and Release string check | closed |
| T-20-30 | Tampering | Debug install over the store copy | medium | mitigate | 20-12 | Separate fixture suites and read-only scans | closed |
| T-20-31 | Information disclosure | Debug surfaces in Release | medium | mitigate | 20-12 | Release binary had zero debug matches | closed |
| T-20-32 | Information disclosure | Leftover switch code or keys after the lock | medium | mitigate | 20-13 | Arrangement switch removed in 20-13 | closed |
| T-20-33 | Tampering | Upgrade from 1.6 | high | mitigate | 20-14 | Upgrade journey passed in 20-14 | closed |
| T-20-34 | Denial of service | Cold start | high | mitigate | 20-14 | Pooled 6582 ms within the 6794 ms margin | closed |
| T-20-35 | Tampering | Scratch worktrees | low | mitigate | 20-14 | Only the primary worktree remains | closed |
| T-20-36 | Tampering | Shipping before Phase 20.1 | medium | mitigate | 20-15 | No release note change or tag containing the fix | closed |
| T-20-37 | Tampering | CLAUDE.md §0.5 edited on main | low | mitigate | 20-15 | 20-15 recorded zero main code changes | closed |
| T-20-SC | Tampering | npm/pip/cargo installs | high | accept | 20-01 | No package manifest, lockfile or project dependency change | closed |

## Accepted risks

The plans already accepted T-20-06 for accessibility text and T-20-SC for unchanged dependencies. No new exceptions were made.

## Security audit 2026-12-13

38 distinct entries closed, including two previously accepted dispositions. Zero open. This Level 1 review used the planned scope and existing test evidence.
