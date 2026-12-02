---
phase: 20-personal-home
plan: 07
subsystem: pins, backup
status: complete
tags: [pins, pin-identity, pin-store, backup, export-import, userdefaults]
requires:
  - phase: 20-01
    provides: GameRoute.kind, GameRoute.modeKey, GameDescriptor.modeLabel(for:)
  - phase: 20-06
    provides: SaveSlotCatalog.snapshot(pinned:continueLimit:) and key(opening:)
provides:
  - PinID (gameKindRaw + modeRaw, init(kind:), init?(route:), kind, isWholeGame, isKnown, route, catalog of 47)
  - PinStore (key gamekit.pins, capacity 6, pins, isFull, contains, pin, unpin, move(from:to:), replace(with:), validated) and EnvironmentValues.pinStore
  - one PinStore built in GameKitApp.init beside SettingsStore; DEBUG launch argument --reset-pins
  - StatsExportEnvelope.pins, StatsExporter.export(modelContext:pins:), StatsExporter.importing returning [PinID]?
  - Settings exports pins and applies a backup's pins after a successful import
affects: [20-08 pin UI on Home, 20-09 pin editing and reorder, 20-11 fixtures (--reset-pins), 20-12 review with Gabe]
actuals:
  tokens: 7774
  tasks: 3
  commits: 2
plan_head_before: 322b19214f0234e45c2de39c672ebed87e41e803
plan_head_after: 899fc5b7c9c467e810a8b76725c548246a30210f
tech-stack:
  added: []
  patterns:
    - "A stored identity is built from names already bound to save keys (GameKind raw value, GameRoute.modeKey), and its catalog is derived from GameDescriptor.all, never typed out"
    - "Lenient load that never writes: undecodable, unknown, duplicate and over-capacity entries are dropped and logged by count; the stored bytes change only on the next user change"
    - "Additive backup field with three states: absent (nil, says nothing), empty (none), list; a list that does not decode reads as absent so it cannot stop the stats import"
    - "The importer returns preferences instead of writing them; the caller applies them only after the import returned"
key-files:
  created:
    - gamekit/gamekit/Core/PinID.swift
    - gamekit/gamekit/Core/PinStore.swift
    - gamekit/gamekitTests/Core/PinIdentityTests.swift
    - gamekit/gamekitTests/Core/PinStoreTests.swift
    - gamekit/gamekitTests/Core/StatsExporterPinsTests.swift
  modified:
    - gamekit/gamekit/App/GameKitApp.swift
    - gamekit/gamekit/Core/SaveSlotCatalog.swift
    - gamekit/gamekit/Core/StatsExportEnvelope.swift
    - gamekit/gamekit/Core/StatsExporter.swift
    - gamekit/gamekit/Screens/SettingsView.swift
    - gamekit/gamekitTests/Core/StatsExporterTests.swift
key-decisions:
  - "Pin format: option A, confirmed by Gabe 2026-12-02. GameKind raw value plus the mode's save-slot suffix (dotted for Sudoku and Nonogram, deal for FreeCell's Deal #); backup version stays 3; chip ids are never stored"
  - "Pins are preferences: one UserDefaults key gamekit.pins, they survive Reset stats (GameStats.resetAll untouched), not synced to iCloud (deferred)"
  - "A backup is applied whole: stats first, then pins, and pins only when the stats import succeeded; a backup without a pins key leaves the current pins as they are"
  - "An imported or stored list longer than six keeps its first six known, distinct pins in order; the rest are logged by count and dropped"
  - "A backup pins list that does not decode at all reads as absent (pins untouched, stats still import) rather than failing the whole file"
  - "PinStore.move(from:to:) leaves the moved pin at index to (not SwiftUI onMove's insert-before offset); 20-09 converts if it uses onMove"
  - "SaveSlotCatalog.key(opening:) matches on game and save name, not the literal route, so Math Crossword's chip routes find their slot"
requirements-completed: [HOME-20]
coverage:
  - id: D1
    description: "Pin identity: catalog of 47 (11 whole games, 36 modes, all distinct and known), each mode pin's route launches its chip, has a mode label and opens exactly one save slot; Stack and Snake whole-game pins launch the game; written form {\"gameKindRaw\":\"sudoku\",\"modeRaw\":\"easy.free\"} and {\"gameKindRaw\":\"stack\"}; unknown game or mode (including a chip id) decodes as not known"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekit/gamekitTests/Core/PinIdentityTests.swift (7 tests)"
        status: pass
    human_judgment: false
  - id: D2
    description: "PinStore: empty at first, append in order, duplicates, unknown and seventh refused, unpin, move with out-of-range no-op, same order in a new instance, damaged list loads as first six known distinct with bytes untouched, garbage loads as none, validated and replace idempotent"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekit/gamekitTests/Core/PinStoreTests.swift (11 tests)"
        status: pass
    human_judgment: false
  - id: D3
    description: "Pins in the backup: version stays 3; export carries pins in order and an empty list when none; import returns them validated; a 1.6 backup (no pins key) restores stats and returns nil; unknown, duplicate and oversize pins dropped; malformed pins never stop the stats import; a rejected version throws and changes nothing; export deterministic"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekit/gamekitTests/Core/StatsExporterPinsTests.swift (7 tests), StatsExporterTests (7), MathCrosswordStatsTests (1)"
        status: pass
    human_judgment: false
  - id: D4
    description: "Settings export writes the store's pins and a real file import puts them back on device"
    verification:
      - kind: other
        ref: "grep gate: pins: pinStore.pins and pinStore.replace(with: in SettingsView.swift"
        status: pass
    human_judgment: true
    rationale: "The Files-app export and import round trip through the Settings sheet was not run in the simulator in this plan; the codec and the wiring are covered by unit tests and grep only. 20-12 reviews it with Gabe."
duration: 14min
completed: 2026-12-02
---

# Phase 20 Plan 07: Pin identity, store and backup Summary

**Pins now have a permanent written form (game raw value plus the mode's save name, Gabe's option A), a six-pin ordered store that survives relaunch and Reset stats, and a place in the version-3 backup that 1.6 still reads.**

## Pin format confirmed

Option A, approved by Gabe on 2026-12-02 (put to him by the orchestrator with the plan's own context and options; his reply: "A: game + save name, v3").

- The backup stays at version 3, so GameDrawer 1.6 still restores stats from a new backup and ignores the pins.
- A pin is written as the game's `GameKind` raw value plus, for a mode pin, the mode's save-slot suffix: dotted for Sudoku and Nonogram (`easy.free`), `deal` for FreeCell's Deal #, the mode's raw value elsewhere. A whole-game pin has no mode.
- Chip ids are never stored.

## Performance

- **Duration:** about 14 min of execution after reading (started 2026-12-02T18:02:06Z, completed 2026-12-02T18:16:35Z)
- **Tasks:** 3 (Task 1 the decision, resolved by Gabe before dispatch; Tasks 2 and 3 built)
- **Files:** 5 created, 6 modified

## Accomplishments

- `PinID` with the confirmed format and a 47-entry catalog derived from `GameDescriptor.all`. A value not in the catalog is dropped, never turned into another game or mode.
- `PinStore`: six at most, in the player's order, no duplicates or unknown identities, lenient load that never rewrites stored bytes, environment key, built once in `GameKitApp.init`; DEBUG `--reset-pins` sits inside the existing `#if DEBUG` block.
- Backup carries the pins: `export(modelContext:pins:)`; `importing` returns the validated pins (nil for a 1.6 file) and Settings applies them only after the import returned.
- In `StatsExporter.importing`, the version guard is at line 158, pins validation at line 169, `modelContext.transaction` at line 172 (pins returned at line 219, after `save()`).

## Task Commits

1. **Task 1: Pin format checkpoint** - no commit (resolved by Gabe via the orchestrator: option A)
2. **Task 2: Pin identity and an ordered store of six** - `e5b5fe2` (feat)
3. **Task 3: Pins in the stats backup** - `899fc5b` (feat)

## Files Created/Modified

- `gamekit/gamekit/Core/PinID.swift` - the identity, its catalog, route resolution; header states the backup contract
- `gamekit/gamekit/Core/PinStore.swift` - ordered capped store, lenient load, environment key
- `gamekit/gamekit/App/GameKitApp.swift` - builds and injects the store; `--reset-pins`
- `gamekit/gamekit/Core/SaveSlotCatalog.swift` - `key(opening:)` matches on game and save name (deviation 1)
- `gamekit/gamekit/Core/StatsExportEnvelope.swift` - optional `pins`, sixth coding key
- `gamekit/gamekit/Core/StatsExporter.swift` - pins parameter on export; importing returns pins
- `gamekit/gamekit/Screens/SettingsView.swift` - export passes pins; import applies them after success (386 lines)
- Tests: `PinIdentityTests`, `PinStoreTests`, `StatsExporterPinsTests` (new), `StatsExporterTests` (mismatch test carries pins)

## Verification

What was run, on iPhone 17 (iOS 27.2) `E550B6B2-B04A-4204-B8DA-B64796E9899B`:

- Unit, Task 2: `PinIdentityTests` 7, `PinStoreTests` 11, `SettingsStoreFlagsTests` 6, `SaveSlotCatalogTests` 50 (includes the Snapshot and Route extensions), `HomeContentTests` 14. All passed.
- Unit, Task 3: `StatsExporterTests` 7, `StatsExporterPinsTests` 7, `MathCrosswordStatsTests` 1, `PinStoreTests` 11. All passed.
- Full unit suite (`-only-testing:gamekitTests`): TEST SUCCEEDED. From the xcresult (`xcresulttool get test-results summary`): 840 test cases, 839 passed, 0 failed, 1 skipped; 811 Swift Testing and 29 XCTest.
- On the count question: the xcresult figure is the right one. The console prints one "Test case ... passed" line per argument of a parameterized Swift Testing test (each `BoardGeneratorTests/mineCountAlwaysExact_*(seed:)` prints 100), so grepping the log gives 1797 lines today for 838 distinct names. Earlier plans' 1755 was that log-line count; 814 was the xcresult count. 814 plus this plan's 25 new tests is 839, plus the skipped one is 840.
- Grep gates: Task 2 `chipIds=0 reset=0 env=3 debugArg=1`, `import SwiftUI` in PinID.swift 0; Task 3 `version=3 key=1 optional=1 applied=1 settings=386`.
- Not run: UI tests, simulator run, screenshots. No UI changed in this plan; the Settings file-picker round trip is left to 20-12 (coverage D4).

## Decisions Made

See key-decisions in the front matter. The three CONTEXT discretion calls (pins survive Reset stats and are not synced; backup applied stats-then-pins; over six keeps the first six) were built as the plan stated and are shown to Gabe in 20-12.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Math Crossword mode pins did not open their save slot**
- **Found during:** Task 2
- **Issue:** The plan's behavior "exactly one descriptor has the route in opens" cannot hold for Math Crossword: its chips route `.mathCrossword("Easy")` while its slots open `.mathCrossword("easy")`, and `SaveSlotCatalog.key(opening:)` compared routes literally. A pinned Math mode would never have shown its saved face in 20-08.
- **Fix:** `key(opening:)` now matches on the route's game and `modeKey` (the save name), returning nil for a route with no mode. This also lets FreeCell's numbered `.deal(n)` routes find the Deal # slot. The test asserts exactly one slot opens a route with the pin's game and save name, and that `key(opening:)` returns that slot.
- **Files modified:** `gamekit/gamekit/Core/SaveSlotCatalog.swift` (not in the plan's file list)
- **Verification:** `PinIdentityTests/modePinsOpenOneSlot`, all 50 `SaveSlotCatalogTests`, full unit suite
- **Commit:** `e5b5fe2`

**2. [Rule 2 - Data safety] A malformed pins list in a backup does not stop the stats import**
- **Found during:** Task 3
- **Issue:** A strict `decodeIfPresent([PinID].self, ...)` would fail the whole file on one bad pins entry, which contradicts the plan's own "a bad pins list can never stop a stats import".
- **Fix:** The envelope decodes pins with `try?`, so a pins list that does not decode reads as absent: stats import, current pins stay. Tested with `[42]`, a string, and an entry missing `gameKindRaw`.
- **Commit:** `899fc5b`

**3. [Rule 2 - Robustness] Element-level leniency in the stored pins list**
- **Found during:** Task 2
- **Issue:** One undecodable entry in `gamekit.pins` would have dropped every pin.
- **Fix:** `PinStore` loads through a private lossy wrapper, so one bad entry drops only itself. Bytes are still never rewritten on load.
- **Commit:** `e5b5fe2`

**4. [Structure] Backup pin tests in their own suite**
- `StatsExporterTests.swift` would have passed ~400 lines (CLAUDE.md §8.1), so the new tests live in `StatsExporterPinsTests.swift`; the existing mismatch test was extended in place as the plan asked.

**Total deviations:** 3 auto-fixed (1 bug, 2 data safety and robustness) and 1 structural. **Impact:** no change to the confirmed format; the fixes make a mode pin find its save and keep a damaged file from costing stats or pins.

## Issues Encountered

None open. Compile fixes during Task 2 (a `@MainActor` initializer reference passed to `compactMap`, a missing `import os` for `AppLog`, a rethrows key path in `#expect`) were settled before the commit.

## Next Phase Readiness

Ready for 20-08: `PinID.route` feeds `SavedGames.snapshot(pinned:)`, `pinStore` is in the environment, and `--reset-pins` gives UI tests a clean start.

## Self-Check: PASSED

- FOUND: PinID.swift, PinStore.swift, PinIdentityTests.swift, PinStoreTests.swift, StatsExporterPinsTests.swift
- FOUND: e5b5fe2, 899fc5b (ancestors of HEAD)
- Commit count measured from the ledger: 2 (`322b192..899fc5b`)
