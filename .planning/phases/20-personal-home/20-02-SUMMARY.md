---
phase: 20-personal-home
plan: 02
subsystem: ui-tests, navigation-root
status: complete
tags: [ui-tests, tabview, launch-arguments, debug]
requires:
  - 20-01 two-tab root (AppTab, RootTabView selection, LibraryView)
provides:
  - DEBUG launch argument `--start-tab library` (RootTabView.initialTab)
  - Grid-entering UI helpers start on the Library tab
  - Root-pinned UI assertions expect the two-tab root (Home on a returning launch, Library after Back)
affects:
  - every later Phase 20 plan that runs Release16ClosureTests, MiniBoardFaceTests or MathCrosswordJourneyTests by name
tech-stack:
  added: []
  patterns:
    - "Test-only launch switch parsed inside #if DEBUG in a static initial-value property"
key-files:
  created:
    - .planning/phases/20-personal-home/deferred-items.md
  modified:
    - gamekit/gamekit/Screens/RootTabView.swift
    - gamekit/gamekitUITests/gamekitUITests.swift
    - gamekit/gamekitUITests/Release16ClosureTests.swift
    - gamekit/gamekitUITests/AppStoreMarketingCapture.swift
    - gamekit/gamekitUITests/VideoModeFitTests.swift
    - gamekit/gamekitUITests/MathCrosswordJourneyTests.swift
    - gamekit/gamekitUITests/PiecesSudokuTests.swift
    - gamekit/gamekitUITests/PiecesSudokuMatrixTests.swift
    - gamekit/gamekitUITests/MiniBoardFaceTests.swift
    - gamekit/gamekitUITests/MiniBoardFaceMatrixTests.swift
key-decisions:
  - "--start-tab library is read once by RootTabView.initialTab inside #if DEBUG; Release always starts on Home (D-15)"
  - "A returning launch asserts the Home tab is selected, not only that the tab bar exists"
  - "Back from a Library-launched game asserts the Library tab is selected and the Sudoku tile is visible"
requirements-completed: [HOME-20]
duration: 87 min
completed: 2026-12-01
commits: 2
plan_head_before: f23fabc66f352ebad0ddd161229d354ff9cbb380
plan_head_after: 6ed90e52a372fee1732bb1ba774fdc9c477b4490
actuals:
  tokens: 3000
  tasks: 2
  commits: 2
coverage:
  - deliverable: "DEBUG --start-tab library opens on Library; Release and no-argument launches open on Home"
    human_judgment: false
    verification:
      - kind: ui-test
        ref: "gamekitUITests/gamekitUITests#testReturningLaunchRoutesIntoHome (Home selected without the argument)"
        status: pass
      - kind: ui-test
        ref: "gamekitUITests/MiniBoardFaceTests, Release16ClosureTests#testSudoku (grid reached from Library with the argument)"
        status: pass
  - deliverable: "Grid-entering UI classes pass by name from the Library tab"
    human_judgment: false
    verification:
      - kind: ui-test
        ref: "VideoModeFitTests, PiecesSudokuTests, PiecesSudokuMatrixTests, MiniBoardFaceTests, MiniBoardFaceMatrixTests, MathCrosswordJourneyTests, AppStoreMarketingCapture (marketing simulator)"
        status: pass
  - deliverable: "Back from a Library-launched Sudoku lands on Library with the Sudoku tile visible"
    human_judgment: false
    verification:
      - kind: ui-test
        ref: "gamekitUITests/PiecesSudokuTests#testBackToDrawerLeavesSudoku, PiecesSudokuMatrixTests (tapSecondaryExpectingHome)"
        status: pass
  - deliverable: "Release has no --start-tab path"
    human_judgment: true
    rationale: "Judged by reading: the parse sits inside #if DEBUG. 20-13 proves it on the Release binary with strings -a."
---

# Phase 20 Plan 02: UI suite back on the two-tab root Summary

A DEBUG-only `--start-tab library` launch argument lets every grid-entering UI test start on the Library tab, and the three root-pinned assertions now expect Home on a returning launch and Library after Back; every listed class passes by name except one test that was already failing before Phase 20.

## Performance

- Duration: 87 min (2026-12-01 20:01 to 21:28 local), almost all of it UI test runtime
- Tasks: 2/2
- Files: 10 code files (1 app, 9 UI test), plus `deferred-items.md`

## Accomplishments

- `RootTabView.initialTab` (static, `#if DEBUG`): `--start-tab` followed by `library` gives `.library`, anything else `.home`. Documented in the file header beside the D-15 note. Nothing else in the root changed.
- The argument was added to the launch list of the grid-entering helpers in seven files: `Release16ClosureTests.open` and `testDeepProfileSettings`, `AppStoreMarketingCapture.launch` (used by `open`), `VideoModeFitTests.open`, `MathCrosswordJourneyTests.openMath`, `launchSudoku` in `PiecesSudokuTests.swift` (shared by `PiecesSudokuMatrixTests`), `MiniBoardFaceTests.launch`, `MiniBoardFaceMatrixTests.launch`. Relaunches inside tests (`app.launch()` after `terminate()`) reuse the same argument list.
- `gamekitUITests.swift`: the three `navigationBars["The Drawer"]` waits now wait for `tabBars.buttons["Home"]`; `testReturningLaunchRoutesIntoHome` also asserts Home is selected; the sync test taps the Library tab before Profile.
- `testBackToDrawerLeavesSudoku` and `tapSecondaryExpectingHome` assert the Library tab is selected and the Sudoku tile is visible. Nothing checked inside a game changed.

## Per-class UI results (iPhone 17, iOS 27.2, `-parallel-testing-enabled NO`)

1. `gamekitUITests`: Executed 6 tests, with 1 failure (0 unexpected) in 156.091 seconds. The failure is `testSyncManagementRowsSurviveOrphanedKeychainUserID`, which predates Phase 20 (see Issues). `testReturningLaunchRoutesIntoHome` and `testDelayedStartupShowsProgressFeedback` passed here and in the Task 2 verify run.
2. `Release16ClosureTests`: Executed 22 tests, with 1 failure (0 unexpected) in 604.833 seconds. The failure was `testDeepMinesweeperPlayHint` inside the game, after the grid was reached; rerun alone it passed (47.9 s). See Issues.
3. `AppStoreMarketingCapture`: on iPhone 17, Executed 3 tests, with 3 tests skipped and 0 failures in 0.319 seconds (the class skips itself off its marketing simulator). On "GameDrawer Marketing iPhone" (C61A5525): Executed 3 tests, with 0 failures (0 unexpected) in 170.082 seconds.
4. `VideoModeFitTests`: Executed 8 tests, with 1 test skipped and 0 failures (0 unexpected) in 1182.112 seconds. Skipped: `testTabletLandscapeFitAndDragging` (iPad only).
5. `MathCrosswordJourneyTests`: Executed 5 tests, with 0 failures (0 unexpected) in 230.704 seconds (whole class, inside the Task 1 verify xcodebuild).
6. `PiecesSudokuTests`: Executed 10 tests, with 0 failures (0 unexpected) in 455.008 seconds.
7. `PiecesSudokuMatrixTests`: Executed 13 tests, with 2 tests skipped and 0 failures (0 unexpected) in 684.052 seconds (whole class, inside the Task 2 verify xcodebuild). Skipped: the two Reduce Motion tests, which need the system switch on.
8. `MiniBoardFaceTests`: Executed 5 tests, with 0 failures (0 unexpected) in 95.124 seconds (whole class, inside the Task 1 verify xcodebuild).
9. `MiniBoardFaceMatrixTests`: Executed 9 tests, with 1 test skipped and 0 failures (0 unexpected) in 474.655 seconds. Skipped: `testReduceMotion` (system switch off).

Tests that needed more than the argument: `testReturningLaunchRoutesIntoHome`, `testDelayedStartupShowsProgressFeedback`, `testSyncManagementRowsSurviveOrphanedKeychainUserID` (Home tab wait; Library tap before Profile), `testBackToDrawerLeavesSudoku` and every `PiecesSudokuMatrixTests` test that ends through `tapSecondaryExpectingHome` (Library assertion).

## Verification (what was actually run)

- Task 1 verify (Release16 `testSudoku`, `testFreeCell`, `testStack`, `testDeepProfileSettings`, `MiniBoardFaceTests`, `MathCrosswordJourneyTests`): Executed 14 tests, with 0 failures (0 unexpected) in 394.801 seconds, `** TEST SUCCEEDED **`. This build also proves the app compiles.
- Task 2 verify (`testReturningLaunchRoutesIntoHome`, `testDelayedStartupShowsProgressFeedback`, `testBackToDrawerLeavesSudoku`, `PiecesSudokuMatrixTests`): Executed 16 tests, with 2 tests skipped and 0 failures (0 unexpected) in 724.842 seconds, `** TEST SUCCEEDED **`.
- Per-class runs above, one xcodebuild per class for six classes; three classes taken from the whole-class runs inside the verify commands.
- Grep gates: `arg=7 root=1` (Task 1), `drawer=0` (Task 2). `--start-tab` sits inside `#if DEBUG` in `RootTabView.swift` (read).
- Both commits passed the pre-commit hook. `feat/personal-home` pushed; up to date with origin.
- No unit tests run: no app logic changed beyond the DEBUG argument.

## Deviations from Plan

**1. [Plan count] Seven files carry the argument, not eight**
- Found during: Task 1
- Issue: the grep gate expects at least 8 files. `PiecesSudokuMatrixTests` has no launch of its own; every test in it calls the shared `launchSudoku` in `PiecesSudokuTests.swift`, which carries the argument.
- Fix: none needed; adding a line to the matrix file only to satisfy the count would be dead code. The class passes from Library (result 7 above).
- Commit: 3586357

**2. [Rule 2 - Missing check] Returning launch asserts Home is selected**
- Found during: Task 2
- Issue: waiting for the Home tab button proves the tab bar exists, not that the app landed on Home, which the plan's truth requires.
- Fix: `XCTAssertTrue(app.tabBars.buttons["Home"].isSelected, ...)` in `testReturningLaunchRoutesIntoHome`.
- Commit: 6ed90e5

**3. [Verification] AppStoreMarketingCapture also run on its marketing simulator**
- On iPhone 17 the class skips itself, so a pass there exercises nothing. It was also run on "GameDrawer Marketing iPhone", which it is built for; all three tests passed.

**4. [Verification] Three classes not given their own xcodebuild**
- `MathCrosswordJourneyTests`, `MiniBoardFaceTests` and `PiecesSudokuMatrixTests` ran as whole classes inside the Task 1 and Task 2 verify commands, and their files did not change after those runs. They were not rerun separately.

**Total deviations:** 4 (1 plan count, 1 Rule 2, 2 verification notes). **Impact:** none on behavior; the checks are stricter than planned.

## Issues Encountered

- `testSyncManagementRowsSurviveOrphanedKeychainUserID` fails on `signOut.isHittable`: two fixed swipes scroll the Settings sheet to its bottom and carry the Sync rows under the sheet's header. The Debug-only face gallery section added in 19.2-07 lengthened Settings. The same test fails identically at `19a7b5e` (before 20-01), run from a throwaway worktree, so it is not caused by this phase. Logged in `deferred-items.md` with a test-only fix for 20-03, which moves Settings to the root.
- `Release16ClosureTests.testDeepMinesweeperPlayHint` failed once in the full class run: the helper resumed a Minesweeper save left by an earlier test, tapped a random unrevealed cell, and the hint button was gone (most likely a mine). It passed alone. Navigation worked; the flake is in the test's in-game random tap, which this plan does not change.
- `AppStoreMarketingCapture` now starts on Library, so its `home-dracula` and `home-voltage` captures show the Library tab. That matches 1.6's drawer, but the App Store set will want a Home capture once Home is finished (20-15 or the store refresh).

## Next Phase Readiness

Ready for 20-03. `Release16ClosureTests`, `MiniBoardFaceTests` and `MathCrosswordJourneyTests` pass by name from the Library tab (one known Minesweeper flake noted above).

## Self-Check: PASSED

- `RootTabView.swift` contains `"--start-tab"` inside `#if DEBUG`; `deferred-items.md` exists.
- Commits 3586357 and 6ed90e5 are ancestors of HEAD.
