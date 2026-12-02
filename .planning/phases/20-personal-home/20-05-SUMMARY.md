---
phase: 20-personal-home
plan: 05
subsystem: save-resume, home
status: complete
tags: [home, resume, save-slots, five-letter, word-grid, math-crossword]
requires:
  - phase: 20-01
    provides: SaveResumable, consumePendingSave, GameLaunch/SaveEntry, SaveSlotDescriptor.opens/launch, GameDestinationView
  - phase: 20-04
    provides: the six other saving games wired; SaveSlotCatalogRouteTests.swift
provides:
  - SaveResumable conformance for FiveLetterViewModel, WordGridViewModel, MathCrosswordViewModel
  - entry: SaveEntry = .ask on those three view model inits and on FiveLetterGameView, WordGridGameView, MathCrosswordGameView
  - opens on all Five Letter, Word Grid and Math Crossword slots; all 32 slots now carry a route
  - GameDestinationView passes launch.entry to all nine saving games, none to Stack or Snake
affects: [20-06 Continue row, 20-12 review with Gabe (Five Letter Daily decision, two deferred items)]
actuals:
  tokens: 7772
  tasks: 2
  commits: 2
plan_head_before: 7022c473f82f5a3f3e9ff815cc5ce683c3ffcc5f
plan_head_after: d458fd48c659e1bb7ecc3bf49a52efb3d4bc32c4
tech-stack:
  added: []
  patterns:
    - "Init-time consume: the view model's init takes entry and calls consumePendingSave(entry) as the step after its own read, so nothing is pending before the first frame"
key-files:
  created:
    - gamekit/gamekit/Games/Words/FiveLetter/FiveLetterViewModel+Resume.swift
    - gamekit/gamekit/Games/Words/WordGrid/WordGridViewModel+Resume.swift
    - gamekit/gamekit/Games/MathCrossword/MathCrosswordViewModel+Resume.swift
    - gamekit/gamekitTests/Core/SaveResumableInitTimeTests.swift
  modified:
    - gamekit/gamekit/Games/Words/FiveLetter/FiveLetterViewModel.swift
    - gamekit/gamekit/Games/Words/FiveLetter/FiveLetterGameView.swift
    - gamekit/gamekit/Games/Words/FiveLetter/FiveLetterFace.swift
    - gamekit/gamekit/Games/Words/WordGrid/WordGridViewModel.swift
    - gamekit/gamekit/Games/Words/WordGrid/WordGridGameView.swift
    - gamekit/gamekit/Games/Words/WordGrid/WordGridFace.swift
    - gamekit/gamekit/Games/MathCrossword/MathCrosswordViewModel.swift
    - gamekit/gamekit/Games/MathCrossword/MathCrosswordGameView.swift
    - gamekit/gamekit/Games/MathCrossword/MathCrosswordFace.swift
    - gamekit/gamekit/Screens/GameDestinationView.swift
    - gamekit/gamekitTests/Core/SaveSlotCatalogRouteTests.swift
    - gamekit/gamekitUITests/PersonalHomeTests.swift
    - .planning/phases/20-personal-home/deferred-items.md
key-decisions:
  - "Five Letter: an unfinished Daily from an earlier day appears in Continue and resumes exactly as the game resumes it (the game does not compare puzzleId). Continue mirrors the game and adds no rule (D-20); what Today means belongs to Phase 22. Shown to Gabe in 20-12, where he can overrule it"
  - "The init-time games' resume and catalog tests live in extension files (SaveResumableInitTimeTests.swift, and SaveSlotCatalogRouteTests.swift from 20-04), keeping SaveResumableTests.swift (329 lines) under the 500-line cap while staying inside the same -only-testing filters"
requirements-completed: [HOME-20]
coverage:
  - id: D1
    description: "Five Letter: .resume restores the stored save inside init with nothing pending; .ask keeps it pending; a second consume changes nothing; setMode rereads and keeps asking; restart never restores; an earlier-day Daily resumes with its own puzzleId; with today's Daily complete, .resume opens on Daily complete and the slot's bytes are unchanged; an empty slot gives the same fresh board under .resume and .ask"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekitTests/SaveResumableTests (fiveLetterResume, fiveLetterAsk, fiveLetterResumeIsIdempotent, fiveLetterModeSwitchAndRestartKeepAsking, fiveLetterEarlierDailyResumes, fiveLetterCompletedDailyKeepsSave, fiveLetterEmptyResumeEqualsAsk)"
        status: pass
    human_judgment: false
  - id: D2
    description: "Word Grid: .resume restores in init; .ask and setMode keep asking; a malformed save is never offered and its bytes are untouched; an empty slot gives the same fresh board under .resume and .ask"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekitTests/SaveResumableTests (wordGridResume, wordGridAskAndModeSwitch, wordGridMalformedNeverOffered, wordGridEmptyResumeEqualsAsk)"
        status: pass
    human_judgment: false
  - id: D3
    description: "Math Crossword: .resume restores the session in init; .ask keeps it pending; a save from another schema is never offered, is reported as today and keeps its bytes; an empty slot generates under .resume as under .ask"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekitTests/SaveResumableTests (mathCrosswordResume, mathCrosswordAsk, mathCrosswordUnreadableKept, mathCrosswordEmptyResumeEqualsAsk)"
        status: pass
    human_judgment: false
  - id: D4
    description: "All 32 slots carry a route: opens non-empty, every route labelled by GameDescriptor.modeLabel, one route per slot except FreeCell's with modeKey equal to the key suffix; each Five Letter, Word Grid and Math Crossword slot opens its own mode, and a stored save reads back with that route"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekitTests/SaveSlotCatalogTests (everySlotCarriesItsRoute, fiveLetterSlotsOpenTheirRoute, storedFiveLetterReadsBackWithRoute, wordGridSlotsOpenTheirRoute, storedWordGridReadsBackWithRoute, mathCrosswordSlotsOpenTheirRoute, storedMathCrosswordReadsBackWithRoute)"
        status: pass
    human_judgment: false
  - id: D5
    description: "From the Home tab, a Math Crossword left mid-puzzle resumes in one tap with no Continue button, and the placed tile is back"
    requirement: HOME-20
    verification:
      - kind: automated_ui
        ref: "gamekitUITests/PersonalHomeTests/testContinueResumesMathCrosswordWithoutPrompt (iPhone 17, iOS 27.2), with screenshots home-resume-math-crossword and math-crossword-resumed-from-home"
        status: pass
    human_judgment: false
  - id: D6
    description: "Entering Five Letter, Word Grid and Math Crossword from Library still behaves as in 1.6"
    requirement: HOME-20
    verification:
      - kind: automated_ui
        ref: "gamekitUITests/Release16ClosureTests testFiveLetter, testWordGrid; gamekitUITests/MathCrosswordJourneyTests (all five)"
        status: pass
    human_judgment: false
  - id: D7
    description: "Tapping Home's lead piece for a Five Letter or Word Grid save opens the board with no dialog frame, on the simulator"
    verification: []
    human_judgment: true
    rationale: "No UI test drives Home's Continue for these two games. The path is proven at the view-model level (the init consumes before the view exists) and by the GameDestinationView wiring compiling and passing the Math Crossword UI test through the same switch, not by a tap"
duration: 57min
completed: 2026-12-01
---

# Phase 20 Plan 05: Resume from Home for the init-time games Summary

**Five Letter, Word Grid and Math Crossword now resume from Home's piece with no dialog frame. Each view model takes `entry` and consumes on the step after its own read, inside `init`. All 32 save slots carry the route that opens them, and all nine saving games receive `launch.entry`.**

## Performance

- Duration: about 57 min (two long UI runs: the five Math Crossword journey tests took 26 min together)
- Tasks: 2/2
- Files: 17 (4 created, 13 modified, counting deferred-items.md)

## Accomplishments

Where each consume line went:

| Game | Consume line | Why there |
|------|--------------|-----------|
| Five Letter | `FiveLetterViewModel.init`, last statement, after `if !loadCompletedDailyIfNeeded() { loadPendingSave() }` | With today's Daily complete, nothing is pending and the call does nothing, which is the game's own behavior |
| Word Grid | `WordGridViewModel.init`, after `loadPendingSave()`, before `startTimerIfNeeded()` | A resumed Timed board starts its timer from the restored seconds, as the dialog's Continue does |
| Math Crossword | `MathCrosswordViewModel.init(initialDifficulty:userDefaults:entry:)`, after `loadPendingOrGenerate()` | The `init(session:userDefaults:)` test seam is unchanged |

- No game view calls `consumePendingSave`; consumption happens only in the inits. `setMode`, `setDifficulty`, `restart` and regeneration never consume, so entering from Library, switching mode in game, or restarting still asks.
- Slots: Five Letter `opens: [.fiveLetter(mode)]`, Word Grid `[.wordGrid(mode)]`, Math Crossword `[.mathCrossword(difficulty.rawValue)]`, each built from the loop variable that builds the key. A Math Crossword Continue therefore launches a concrete difficulty and never falls back to the stored last difficulty.
- **All-32 route test (`everySlotCarriesItsRoute`): passed.** It checks 32 descriptors, each `opens` non-empty, every route's kind matching its slot, every route labelled by `GameDescriptor.modeLabel(for:)`, and for the 31 slots other than FreeCell's, exactly one route whose `modeKey` equals the key's suffix after `.saveState.`.
- **Five Letter Daily decision taken as planned:** an unfinished Daily from an earlier day is offered by Continue and resumes with its own `puzzleId`, mirroring the game. If today's Daily is already complete while an older Daily save survives (not reachable through the game's single Daily slot), `.resume` opens on "Daily complete" and the save's bytes are unchanged (`fiveLetterCompletedDailyKeepsSave`). For Gabe in 20-12.

## Verification (what was actually run)

All runs used iPhone 17 (iOS 27.2) `E550B6B2-B04A-4204-B8DA-B64796E9899B`.

- Task 1 unit suites (`SaveResumableTests`, `SaveSlotCatalogTests`, `FiveLetterViewModelTests`, `FiveLetterFaceTests`, `WordGridFaceTests`, `WordHintTests`): RED first (compile failure: `extra argument 'entry' in call`), then `** TEST SUCCEEDED **`, 98 passed; all 15 new tests confirmed by name in the log.
- Task 1 UI: `Release16ClosureTests/testFiveLetter`, `testWordGrid`, `-parallel-testing-enabled NO`: `Executed 2 tests, with 0 failures`.
- Task 2 unit suites (`SaveResumableTests`, `SaveSlotCatalogTests`, `MathCrosswordViewModelTests`, `MathCrosswordFaceTests`, `HomeContentTests`): RED first (compile failure), then 2 failures in my own tests (see Deviations), then `** TEST SUCCEEDED **`, 98 passed, 0 failed.
- Task 2 UI, combined run of `PersonalHomeTests/testContinueResumesMathCrosswordWithoutPrompt` and `MathCrosswordJourneyTests`: 6 executed, 2 failed, both on a leftover conflicting Easy save on the simulator (see Deviations). After the test fix: `testContinueResumesMathCrosswordWithoutPrompt` alone passed (1 test, 0 failures), then `MathCrosswordJourneyTests/testHintResumeUndoAndComplete` alone passed. The other four journey tests passed in the combined run.
- Screenshots from the Home test were looked at. Home leads with "Resume · Math Crossword · Easy", its mini-board showing the placed 3. After one tap the board shows that 3 placed, 1 / 5, the timer running, and no dialog. Classic preset only; this plan changes no visible UI, so no preset pass was due.
- Full unit suite (`-only-testing:gamekitTests`): exit 0, 1755 test cases passed, 0 failed.
- Gates: `entries=9 arcade=0 math=475 conformances=9`; `consumePendingSave(entry)` count 1 in each of the three view models, 0 in each of the three game views; the five size-capped view models unchanged since PB.
- Pushed `feat/personal-home` after Task 2.
- Not run: a Home tap for Five Letter or Word Grid (coverage D7, human judgment).

## Deviations from Plan

**1. [Rule 3 - Blocking] Resume tests in an extension file**
- Found during: Task 1
- Issue: `SaveResumableTests.swift` was 329 lines; three games' tests would pass the 500-line hard cap the hook enforces.
- Fix: `gamekitTests/Core/SaveResumableInitTimeTests.swift` (275 lines) holds them as `extension SaveResumableTests`, so `-only-testing:gamekitTests/SaveResumableTests` runs them. Catalog tests went into 20-04's `SaveSlotCatalogRouteTests.swift` (now 211 lines) the same way, not into `SaveSlotCatalogTests.swift`.
- Commits: 6e3efe0, d458fd4.

**2. [Rule 1 - Bug, test only] Math Crossword session compared by value, not bytes**
- Found during: Task 2
- Issue: `mathCrosswordResume` and `mathCrosswordAsk` compared encoded bytes. `MathCrosswordSession` holds `[GridPos: Int]` maps, which encode as arrays in hash order, so an equal decoded session can encode differently.
- Fix: compare placements, puzzle seed and solution, history count and `savedAt`.
- Commit: d458fd4.

**3. [Rule 1 - Bug, test only] The Home test starts from a fresh puzzle**
- Found during: Task 2, combined UI run
- Issue: the plan said to tap Continue if the prompt appeared. The simulator's Easy slot held a save with a conflicting tile, left by `MathCrosswordJourneyTests/testManualPlacementEraseAndUndo`. On that board the hint offers no "Fill it in", so the test failed at its hint step. `testHintResumeUndoAndComplete` failed the same way in the same run, before this plan's test ran.
- Fix: the Home test taps "New puzzle" on the prompt, so leftover saves cannot steer it. The journey suite's own dependence is pre-existing and logged in deferred-items.md.
- Commit: d458fd4.

**Total deviations:** 3 (1 file-size split, 2 test-only fixes). **Impact:** product code is exactly as planned.

## Deferred Items

Both are logged in `deferred-items.md` with evidence and a suggested fix. Neither was caused by this plan.

- **Word Grid's in-game mode switch removes the destination mode's save (data safety, pre-existing since 1.6).** `setMode` calls `restart()`, whose `clearSave()` removes the new mode's slot before `loadPendingSave()` rereads it. Switching in game to a mode with an unfinished board deletes that board without asking. Continue now offers Word Grid saves, so the loss is easier to hit. Not fixed here: it is outside the resume path and this plan's scope. It is a small `fix/` with a test, and the call is Gabe's.
- **`MathCrosswordJourneyTests` depends on the Easy save earlier runs leave** (test only).

## Known Stubs

None.

## Next

Ready for 20-06 (Continue row). All nine saving games now resume from Home, and every slot carries its route.

## Self-Check: PASSED
