---
phase: 20-personal-home
plan: 03
subsystem: navigation-root, library, accessibility
status: complete
tags: [tabview, sheets, toolbar, upcoming, voiceover, design-doc]
requires:
  - 20-01 two-tab root (RootTabView, HomeView, LibraryView)
  - 20-02 DEBUG --start-tab library for UI tests
provides:
  - "View.appChrome(theme:onVideoMode:onStats:onSettings:) in Screens/AppChrome.swift"
  - "RootSheet (settings, videoMode, stats(GameKind?)) with one .sheet(item:) owner on the TabView"
  - "LibraryUpcoming: the quiet Upcoming row and its in-place list"
  - "Back control VoiceOver label \"Back\" in every game; DESIGN.md §6 Root paragraph"
affects:
  - later Phase 20 plans that add RootSheet cases or tab chrome
  - 20-12 (Gabe's on-device review of the row, the label and the chrome)
tech-stack:
  added: []
  patterns:
    - "Tabs hand sheet requests up through a present closure; the root is the single sheet owner"
    - "Shared toolbar as a ViewModifier applied at each tab root"
key-files:
  created:
    - gamekit/gamekit/Screens/AppChrome.swift
    - gamekit/gamekit/Screens/LibraryUpcoming.swift
  modified:
    - gamekit/gamekit/Screens/RootTabView.swift
    - gamekit/gamekit/Screens/HomeView.swift
    - gamekit/gamekit/Screens/LibraryView.swift
    - gamekit/gamekit/Screens/HomeSupportingTypes.swift
    - gamekit/gamekit/Games/Sudoku/SudokuGameView.swift
    - gamekit/gamekit/Games/Minesweeper/MinesweeperGameView+VideoMode.swift
    - gamekit/gamekit/Games/Merge/MergeGameView+VideoMode.swift
    - gamekit/gamekit/Games/Nonogram/NonogramGameView+VideoMode.swift
    - gamekit/gamekit/Games/Words/FiveLetter/FiveLetterGameView.swift
    - gamekit/gamekit/Games/Words/WordGrid/WordGridGameView.swift
    - gamekit/gamekit/Games/MathCrossword/MathCrosswordGameView.swift
    - gamekit/gamekit/Games/Stack/StackGameView+Chrome.swift
    - gamekit/gamekit/Games/Snake/SnakeGameView+Chrome.swift
    - gamekit/gamekit/Resources/Localizable.xcstrings
    - DESIGN.md
    - gamekit/gamekitUITests/PersonalHomeTests.swift
    - gamekit/gamekitUITests/gamekitUITests.swift
    - .planning/phases/20-personal-home/deferred-items.md
  deleted:
    - gamekit/gamekit/Screens/UpcomingGamesView.swift
key-decisions:
  - "The back control's VoiceOver label is plain \"Back\": true from either tab, no new plumbing (Claude's discretion, shown to Gabe in 20-12)"
  - "The Upcoming row opens homeUpcomingGames in place below it, flat, with a divider above; it opens no screen and is not a piece (D-17)"
  - "RootSheet uses itself as its Identifiable id; StatsRequest is removed as dead code"
requirements-completed: [HOME-20]
duration: 18 min
completed: 2026-12-01
commits: 3
plan_head_before: ffc05f38cb6003c98c31693beb78b5d8987f5cbf
plan_head_after: 5bb25fe9354da0dc754a78c85e42a3907449f569
actuals:
  tokens: 11600
  tasks: 2
  commits: 3
coverage:
  - deliverable: "Same chrome (Video Mode, Profile) on Home and Library; neither is a tab; exactly two tabs"
    human_judgment: false
    verification:
      - kind: ui-test
        ref: "gamekitUITests/PersonalHomeTests#testBothTabsShowTheSameChrome"
        status: pass
  - deliverable: "Every sheet owned once at the root; Settings opens from Home and from Library"
    human_judgment: false
    verification:
      - kind: ui-test
        ref: "gamekitUITests/PersonalHomeTests#testBothTabsShowTheSameChrome (Settings from Home); Release16ClosureTests#testDeepProfileSettings (from Library)"
        status: pass
      - kind: command
        ref: "grep gate: chrome=2 libSheets=0 homeSheets=0 rootSheet=1"
        status: pass
  - deliverable: "Upcoming is a quiet row below the last tile that opens the planned games in place"
    human_judgment: false
    verification:
      - kind: ui-test
        ref: "gamekitUITests/PersonalHomeTests#testUpcomingIsARowAtTheBottomOfLibrary; MiniBoardFaceTests#testEveryGameTileIsAButtonNamedByItsTitle"
        status: pass
  - deliverable: "The row reads as quiet and finished on Classic and a Loud preset"
    human_judgment: true
    rationale: "Looked at screenshots (Classic open and closed, Dracula light and dark closed); whether the row is the right weight is Gabe's call in 20-12"
  - deliverable: "Back control reads \"Back\" in every game; DESIGN.md §6 and §9 match"
    human_judgment: false
    verification:
      - kind: command
        ref: "grep gate: old=0 design=0 math=475 root=1"
        status: pass
      - kind: ui-test
        ref: "PersonalHomeTests#testContinueResumesSudokuWithoutPrompt (taps Back), Release16ClosureTests#testStack, MathCrosswordJourneyTests, VideoModeFitTests#testMinesweeperToolsFit"
        status: pass
---

# Phase 20 Plan 03: Shared chrome, root-owned sheets, Upcoming row, true back label Summary

Home and Library now share one toolbar (`appChrome`: Video Mode leading, Profile menu with Stats and Settings trailing), every sheet is presented once by a `RootSheet` `.sheet(item:)` on the TabView, Upcoming is a flat row under the Library grid that opens the planned games in place, and every game's back control tells VoiceOver "Back".

## Performance

- Duration: 18 min of wall time on record (22:05 to about 22:24 local, 2026-12-01), most of it UI test runtime
- Tasks: 2/2, plus one test-only fix from deferred-items
- Files: 2 created, 1 deleted, 18 modified

## Accomplishments

- `Screens/AppChrome.swift`: the toolbar moved verbatim from Library into a `ViewModifier`, with `accessibilityLabel(Text("Profile"))` unchanged and the existing `.font(.system(size: 22))` carried as is (the hook does not flag it).
- `RootTabView`: `enum RootSheet { settings, videoMode, stats(GameKind?) }`, `@State sheet`, one `.sheet(item: $sheet)` on the TabView presenting `SettingsView()`, `HomeVideoModeSheet()` or `StatsView(focusedKind:)`. Home and Library get `present: (RootSheet) -> Void`; Library also gets `sheetUp`, which feeds `facesVisible` so playback still pauses under a sheet.
- `LibraryView` lost its three sheet flags, three `.sheet` modifiers, toolbar, both Upcoming tiles and the Upcoming panel: 366 lines to 202. The panel's Stats link calls `present(.stats(kind))`.
- `Screens/LibraryUpcoming.swift` (100 lines): divider, then a full-width plain row (sparkles symbol, "Upcoming games", chevron that turns 90 degrees when open), `theme.typography.body`, `textSecondary`, 44 pt minimum, label "Upcoming games" with value Expanded or Collapsed. Opening shows the three `homeUpcomingGames` rows below it (symbol, title, lock), each labelled by its title with the hint "Coming soon", tapping shows the existing coming-soon overlay. Animated with `expansionSpring`, which is nil with animations off or Reduce Motion. Tapping the background or a game tile closes it.
- `UpcomingGamesView.swift` deleted (no caller; stale list with Solitaire). `StatsRequest` deleted from `HomeSupportingTypes.swift` (replaced by `RootSheet.stats`).

### Back label: every file changed

"Back to The Drawer" became "Back" at ten sites in nine files:

1. `Games/Sudoku/SudokuGameView.swift`
2. `Games/Minesweeper/MinesweeperGameView+VideoMode.swift`
3. `Games/Merge/MergeGameView+VideoMode.swift`
4. `Games/Nonogram/NonogramGameView+VideoMode.swift`
5. `Games/Words/FiveLetter/FiveLetterGameView.swift`
6. `Games/Words/WordGrid/WordGridGameView.swift`
7. `Games/MathCrossword/MathCrosswordGameView.swift` (two: the compact row's `label:` argument and the toolbar's accessibility label; still 475 lines)
8. `Games/Stack/StackGameView+Chrome.swift`
9. `Games/Snake/SnakeGameView+Chrome.swift`

Solitaire, FreeCell and Sudoku's Video Mode chrome already said "Back". The stale catalog entry is removed from `Localizable.xcstrings`; "Back" was already there. `PersonalHomeTests` now taps "Back".

### DESIGN.md text added

§6, above the table:

> **Root.** Two system tabs, Home and Library (sketch 010 variant D, approved 2026-11-26). A cold launch always opens on Home; the selected tab is never remembered across launches. Each tab keeps its own navigation stack, so Back returns to the tab the game was launched from. The tab bar is hidden while a game is open, because every game layout and every Video Mode zone assumes the full height. The Video Mode button (leading) and the profile menu with Stats and Settings (trailing) sit at the top of both tabs, identical on each, and are never tabs. Their sheets are presented once, from the root, never from a tab's content. Because Back can lead to either tab, the back control names no place: its label is "Back" (§9).

§9 table: the Back button row now reads `"Back"` (true from either tab, §6).

## Verification (what was actually run)

All on iPhone 17 (iOS 27.2, `E550B6B2`), `-parallel-testing-enabled NO`, by name:

1. Build: `xcodebuild ... build` clean, no errors.
2. Task 1 verify (`PersonalHomeTests` whole class, `MiniBoardFaceTests/testEveryGameTileIsAButtonNamedByItsTitle`, `Release16ClosureTests/testDeepProfileSettings`, `gamekitUITests/testReturningLaunchRoutesIntoHome`): Executed 8 tests, with 0 failures (0 unexpected) in 182.513 seconds, `** TEST SUCCEEDED **`. Both new tests passed.
3. Task 2 verify (`PersonalHomeTests/testContinueResumesSudokuWithoutPrompt`, `Release16ClosureTests/testStack`, `MathCrosswordJourneyTests` whole class) plus `VideoModeFitTests/testMinesweeperToolsFit` (it asserts a "Back" button on Minesweeper, whose label changed): Executed 8 tests, with 0 failures (0 unexpected) in 207.503 seconds, `** TEST SUCCEEDED **`.
4. `gamekitUITests/testSyncManagementRowsSurviveOrphanedKeychainUserID` after the test fix: Executed 1 test, with 0 failures, `** TEST SUCCEEDED **` (it failed before Phase 20).
5. Grep gates: Task 1 `chrome=2 libSheets=0 homeSheets=0 rootSheet=1 dead=0 lib=202`; `grep -rn UpcomingGamesView gamekit/gamekit` empty; `"Profile"` count in AppChrome 1. Task 2 `old=0 design=0 math=475 root=1`.
6. Screenshots looked at: Classic Home and Library chrome, Library with Upcoming open (test attachments); Dracula in light and dark appearance, Library closed (simulator launch with `-designkit.theme.preset dracula`, `simctl io screenshot`). The chrome is identical on both tabs; the row and chevron are legible on all; the open list sits flat under the row.
7. Every commit passed the pre-commit hook. `feat/personal-home` pushed, up to date with origin.
8. No unit tests run: no engine or model code changed.

## Deviations from Plan

**1. [Rule 3 - Blocking/test] Applied the deferred Settings sync test fix**
- Found during: plan start (deferred-items named 20-03 as owner)
- Issue: `testSyncManagementRowsSurviveOrphanedKeychainUserID` failed on `signOut.isHittable` after two blind swipes; it also detoured to Library for Profile, which this plan made unnecessary.
- Fix: slow swipes until both rows are hittable, bounded at six; Profile opened from Home. Test-only; what it checks is unchanged.
- Files: `gamekit/gamekitUITests/gamekitUITests.swift`, `deferred-items.md` (marked resolved)
- Commit: 5bb25fe

**2. [Rule 1 - Dead code] Removed `StatsRequest`**
- Found during: Task 1. Its only user was Library's Stats sheet, now `RootSheet.stats`. `HomeSupportingTypes.swift` was not in the plan's file list.
- Commit: 73ba025

**3. [Test scope] `testUpcomingIsARowAtTheBottomOfLibrary` measures against Snake, not "the last game tile" by guess**
- Snake is last in `GameDescriptor.all`. The test also asserts the list closes again and sits below the row.

**4. [Verify scope] Added `VideoModeFitTests/testMinesweeperToolsFit` to the Task 2 run** because it asserts a "Back" button on Minesweeper, one of the changed files. Passed.

`MiniBoardFaceTests` needed no change: it finds "Upcoming games" as a button, which the row still is.

**Total deviations:** 2 auto-fixed (1 test fix, 1 dead-code removal), 2 scope notes. **Impact:** none on the plan's outcome.

## Issues Encountered

- Debug launches outside the test runner sat on the startup screen for about 40 s (the known CloudKit schema deploy stall, 19.2 deferred items) before Library appeared. No code change.
- New strings ("Expanded", "Collapsed", "Coming soon") were not written into `Localizable.xcstrings` by the command-line build; they fall back to their keys in English. An Xcode IDE build normally extracts them; commit the catalog then if it changes.

## Deferred

- Logged to `deferred-items.md`: Sudoku's won card (`SudokuEndStateCard.swift:79`) still shows the visible button "Back to the drawer", which is untrue when the game came from Home. It is copy, not the toolbar label this plan owns, and D-18 reworks that card's secondary action. Owner: the D-18 plan or 20-12.

## For Gabe in 20-12

- The back label "Back" and the in-place Upcoming list are Claude's calls from the plan's Rules; both can be overruled.
- When the Upcoming list opens on iPhone 17 the last row sits partly under the floating tab bar until the player scrolls; it does not scroll itself into view. Worth a look on device.

## Known Stubs

None.

## Next

Ready for 20-04.

## Self-Check: PASSED

- FOUND: gamekit/gamekit/Screens/AppChrome.swift, gamekit/gamekit/Screens/LibraryUpcoming.swift
- GONE (intended): gamekit/gamekit/Screens/UpcomingGamesView.swift
- FOUND commits on HEAD: 73ba025, 331be77, 5bb25fe
