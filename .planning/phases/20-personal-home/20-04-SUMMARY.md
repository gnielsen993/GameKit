---
phase: 20-personal-home
plan: 04
subsystem: save-resume, home
status: complete
tags: [home, resume, save-slots, minesweeper, merge, nonogram, klondike, freecell]
requires:
  - phase: 20-01
    provides: SaveResumable, consumePendingSave, GameLaunch/SaveEntry, SaveSlotDescriptor.opens/launch, GameDestinationView
provides:
  - SaveResumable conformance for MinesweeperViewModel, MergeViewModel, NonogramViewModel, SolitaireViewModel, FreeCellViewModel
  - entry: SaveEntry = .ask on MinesweeperGameView, MergeGameView, NonogramGameView, SolitaireGameView, FreeCellGameView
  - opens on all Minesweeper, Merge, Nonogram, Klondike and FreeCell slots; FreeCell's launch route read from the save
  - GameDestinationView passes launch.entry to six games
affects: [20-05 (the remaining three saving games), 20-06 Continue row]
actuals:
  tokens: 8432
  tasks: 2
  commits: 2
plan_head_before: d38d009b185b0819227d752665c5a9771257e3a4
plan_head_after: b2d95af9b42a16c4e271414ca30e0b8f1a7ceed9
tech-stack:
  added: []
  patterns:
    - "Same as 20-01: one-line conformance file, consume right after the view's own save read, slot routes built from the key's loop variables"
key-files:
  created:
    - gamekit/gamekit/Games/Minesweeper/MinesweeperViewModel+Resume.swift
    - gamekit/gamekit/Games/Merge/MergeViewModel+Resume.swift
    - gamekit/gamekit/Games/Nonogram/NonogramViewModel+Resume.swift
    - gamekit/gamekit/Games/Solitaire/SolitaireViewModel+Resume.swift
    - gamekit/gamekit/Games/Solitaire/FreeCellViewModel+Resume.swift
    - gamekit/gamekitTests/Core/SaveSlotCatalogRouteTests.swift
  modified:
    - gamekit/gamekit/Games/Minesweeper/MinesweeperGameView.swift
    - gamekit/gamekit/Games/Minesweeper/MinesweeperFace.swift
    - gamekit/gamekit/Games/Merge/MergeGameView.swift
    - gamekit/gamekit/Games/Merge/MergeFace.swift
    - gamekit/gamekit/Games/Nonogram/NonogramGameView.swift
    - gamekit/gamekit/Games/Nonogram/NonogramFace.swift
    - gamekit/gamekit/Games/Solitaire/SolitaireGameView.swift
    - gamekit/gamekit/Games/Solitaire/SolitaireFace.swift
    - gamekit/gamekit/Games/Solitaire/FreeCellGameView.swift
    - gamekit/gamekit/Games/Solitaire/FreeCellFace.swift
    - gamekit/gamekit/Screens/GameDestinationView.swift
    - gamekit/gamekitTests/Core/SaveResumableTests.swift
key-decisions:
  - "FreeCell consumes the pending save after its Deal # check, not before: the check sees the save still pending, so no deal-entry sheet can open over a resumed board whatever route opened it"
  - "FreeCell's resume route comes from the save: a known difficulty gives .random(d); nil or an unknown string gives .deal(dealNumber); undecodable bytes give nil; never .enterDeal"
  - "Slot-route tests for the five games live in SaveSlotCatalogRouteTests.swift as an extension of SaveSlotCatalogTests, keeping that file (436 lines) under the 500-line cap and inside the same -only-testing filter"
requirements-completed: [HOME-20]
coverage:
  - id: D1
    description: "Minesweeper, Merge and Nonogram: the view's read then .resume restores the save with nothing pending; .ask leaves it pending; Merge and Nonogram keep an offered save's bytes"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekitTests/SaveResumableTests (minesweeperResume, minesweeperAsk, mergeResume, mergeAsk, mergeOfferedSaveIsKept, nonogramResume, nonogramAsk, nonogramOfferedSaveIsKept)"
        status: pass
    human_judgment: false
  - id: D2
    description: "Klondike and FreeCell: the view's read then .resume restores the save; .ask leaves it pending"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekitTests/SaveResumableTests (klondikeResume, klondikeAsk, freeCellResume, freeCellAsk)"
        status: pass
    human_judgment: false
  - id: D3
    description: "Every slot of the five games opens its own route; stored saves read back with that route; FreeCell's route follows the save and is never .enterDeal"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekitTests/SaveSlotCatalogTests (extension in SaveSlotCatalogRouteTests.swift)"
        status: pass
    human_judgment: false
  - id: D4
    description: "Entering any of the five games from Library still behaves as in 1.6, including FreeCell's in-game resume prompt"
    requirement: HOME-20
    verification:
      - kind: automated_ui
        ref: "gamekitUITests/Release16ClosureTests testMinesweeper, testMerge, testNonogram, testSolitaire, testFreeCell, testDeepFreeCellApplyUndoResume"
        status: pass
    human_judgment: false
  - id: D5
    description: "Tapping Home's lead piece for one of these five games opens the board with no prompt, on the simulator"
    verification: []
    human_judgment: true
    rationale: "No UI test drives Home's Continue for these games and the device-interaction tools were not available to this executor; the path is proven at the view-model level and by the GameDestinationView wiring compiling, not by a tap"
duration: 20min
completed: 2026-12-01
---

# Phase 20 Plan 04: Resume from Home for five more games Summary

**Minesweeper, Merge, Nonogram, Klondike and FreeCell now resume from Home's piece with no prompt, through one-line SaveResumable conformances and an `entry` on each view; every one of their slots knows its route, and FreeCell's route is read from the save (Hard random deal or a numbered deal, never Deal #).**

## Performance

- Duration: about 20 min
- Tasks: 2/2
- Files: 18 (6 created, 12 modified)

## Accomplishments

Per game, where the consume line went and how the test built the view model:

| Game | Consume line | Test view model |
|------|--------------|-----------------|
| Minesweeper | `MinesweeperGameView` `.task`, after `viewModel.attachGameStats(stats)` | `MinesweeperViewModel(difficulty: .easy, userDefaults: isolated)`, fixture under `mines.saveState.easy`, `attachGameStats` with an in-memory `GameStats` |
| Merge | `MergeGameView` `.task`, after `viewModel.attachGameStats(stats)` | `MergeViewModel(mode: .winMode, userDefaults: isolated)`, fixture under `merge.saveState.win`, `attachGameStats` |
| Nonogram | `NonogramGameView` `.task`, after `viewModel.attachGameStats(stats)` | `NonogramViewModel(difficulty: .tiny, mode: .free, userDefaults: isolated)`, 5x5 fixture under `nonogram.saveState.tiny.free`, `attachGameStats` |
| Klondike | `SolitaireGameView` `.task`, after `vm.checkAndLoadOrRestoreState()` | `SolitaireViewModel(difficulty: .easy)`, which reads `UserDefaults.standard`; fixture written under `solitaire.saveState.easy`, previous bytes restored (or key removed) in a `defer`; `wire(stats:)` then `checkAndLoadOrRestoreState()` |
| FreeCell | `FreeCellGameView` `.task`, after the `.enterDeal` check (see Deviations) | `FreeCellViewModel(mode: .random(.easy))`, standard defaults, fixture under `freeCell.saveState.current`, restored in a `defer`; `gameStats` set then `checkAndLoadOrRestoreState()` |

- Slots: Minesweeper `opens: [.minesweeper(difficulty)]`, Merge `[.merge(mode)]`, Nonogram `[.nonogram(difficulty, mode)]`, Klondike `[.klondike(difficulty)]`; FreeCell opens all four random routes plus `.freeCell(.enterDeal)`, and its `launch:` returns `.random(d)` for a known difficulty, else `.deal(save.dealNumber)`.
- `GameDestinationView` passes `entry: launch.entry` to all six saving games done so far.
- None of the five capped view models changed (gate `capped=0`); `FreeCellGameView.swift` went 467 to 470 lines.

## Verification (what was actually run)

- Task 1 unit suites (`SaveResumableTests`, `SaveSlotCatalogTests`, `MinesweeperFaceTests`, `MergeFaceTests`, `NonogramFaceTests`) on iPhone 17 (iOS 27.2): RED first (compile failure, `consumePendingSave` missing on the three view models), then `** TEST SUCCEEDED **`, 71 passed, 0 failed; all 14 new tests confirmed in the result bundle.
- Task 1 UI: `Release16ClosureTests` `testMinesweeper`, `testMerge`, `testNonogram`, `-parallel-testing-enabled NO`: `Executed 3 tests, with 0 failures`, `** TEST SUCCEEDED **`.
- Task 2 unit suites (`SaveResumableTests`, `SaveSlotCatalogTests`, `SolitaireFaceTests`, `FreeCellFaceTests`): RED first (compile failure for Solitaire and FreeCell), then 65 passed, 0 failed.
- Task 2 UI: `testSolitaire`, `testFreeCell`, `testDeepFreeCellApplyUndoResume`: `Executed 3 tests, with 0 failures`, `** TEST SUCCEEDED **`.
- Full unit suite (`-only-testing:gamekitTests`): exit 0, 1734 test cases passed, 0 failed.
- Gates: `consumePendingSave(entry)` count 1 in each of the five views; `capped=0 fc=470 enter=1`; key-link grep for `FreeCellGameView(initialMode: ... entry: launch.entry)` matches.
- Not run: a tap on Home's piece for any of these five games (no UI test covers it, and the device-interaction tools were not available here). No screenshots: this plan changes no visible UI.
- Pushed `feat/personal-home` after Task 2.

## Deviations from Plan

**1. [Rule 1 - Bug] FreeCell consumes after the Deal # check, not before it**
- Found during: Task 2
- Issue: the plan places `consumePendingSave(entry)` before `if initialMode == .enterDeal && vm.pendingSaveState == nil { showingDealEntry = true }`. Consuming first clears `pendingSaveState`, so a `.resume` launch on `.enterDeal` would open the deal-entry sheet over the restored board, the opposite of the plan's own truth. It is unreachable today only because `launch` never returns `.enterDeal`.
- Fix: the consume line sits right after the check (same `.task`, same main-actor turn, no render between). With a pending save the check sees it and keeps the sheet down; with no save, Deal # still opens the sheet. No extra lines.
- Files: `Games/Solitaire/FreeCellGameView.swift`. Commit: b2d95af.

**2. [Rule 3 - Blocking] Slot-route tests in a new file**
- Found during: Task 1
- Issue: `SaveSlotCatalogTests.swift` is 436 lines; five games' route tests would pass the 500-line hard cap the hook enforces.
- Fix: `gamekitTests/Core/SaveSlotCatalogRouteTests.swift` (132 lines) holds them as `extension SaveSlotCatalogTests`, so `-only-testing:gamekitTests/SaveSlotCatalogTests` still runs them. Commit: 95a84a9.

**3. [Rule 2] Extra FreeCell route tests**
- An unknown difficulty string resumes as `.deal(n)` and undecodable bytes give a nil route, both from T-20-07's mitigation, which the behavior block did not list.

**Total deviations:** 3 (1 bug avoided, 1 file-size split, 1 added test). **Impact:** behavior as planned; FreeCell's sheet guard is stronger than the plan's ordering.

## Known Stubs

None. Math Crossword, Five Letter and Word Grid slots have no routes yet; that is 20-05.

## Next

Ready for 20-05 (the other three saving games).

## Self-Check: PASSED
