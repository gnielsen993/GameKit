---
phase: 20-personal-home
plan: 10
subsystem: ui
tags: [swiftui, home, mini-board, playback, curation, xcuitest]

requires:
  - phase: 20-personal-home
    provides: "20-09 pinning menus and Edit; 20-08 Pinned section and HomeContent struct; 19.2 FacePlayback, FacePlaybackLoop and face scripts"
provides:
  - "GameDescriptor.watchFriendly (Merge, Nonogram, Sudoku, FreeCell) and GameDescriptor.featured (Minesweeper Easy)"
  - "HomeContent.suggestions and watching, from catalog order only, with suggestionLimit 3 and watchingLimit 4"
  - "HomeDiscoverSections: Try something new and Best while watching shelves on Home"
  - "HomeFaces and HomePieceID: one-at-a-time playback of Home's unsaved faces under the shared motion gate, DEBUG probe homeFaces.playing"
  - "HomeView props isSelected and sheetUp from RootTabView"
  - "PRODUCT.md corrected: nine games save, Video Mode adapts every game"
affects: [20-11, 20-12, 20-13, 20-15]

actuals:
  tokens: 12950
  tasks: 2
  commits: 2
plan_head_before: 25083ca4be9b2a30badd6dd9408e23e58f3c3240
plan_head_after: 8c6ffc6daae2b304759ce82fdfe89caf0ca15240

tech-stack:
  added: []
  patterns:
    - "Curation as data: a Bool on GameDescriptor decides Best While Watching; no rule derives it and no play history shapes it"
    - "Playback ids per surface: HomePieceID keys FacePlayback so a game pinned whole and by mode plays as two pieces"

key-files:
  created:
    - gamekit/gamekit/Screens/HomeDiscoverSections.swift
    - gamekit/gamekitTests/Core/HomeFacesTests.swift
    - gamekit/gamekitUITests/PersonalHomeTests+Discover.swift
  modified:
    - gamekit/gamekit/Core/GameDescriptor.swift
    - gamekit/gamekit/Core/HomeContent.swift
    - gamekit/gamekit/Screens/HomeFaces.swift
    - gamekit/gamekit/Screens/HomeView.swift
    - gamekit/gamekit/Screens/HomePinnedSection.swift
    - gamekit/gamekit/Screens/RootTabView.swift
    - gamekit/gamekitTests/Core/HomeContentTests.swift
    - gamekit/gamekitUITests/PersonalHomeTests+Pinned.swift
    - PRODUCT.md

key-decisions:
  - "Best While Watching starts as Merge, Nonogram, Sudoku and FreeCell (sketch 010), held in GameDescriptor.watchFriendly; shown to Gabe in 20-12"
  - "Featured is Minesweeper Easy, shown only as the lead of a Home with no saves"
  - "Suggestions are the first three unsaved, unpinned games in Library order that are neither watch-friendly nor the Featured game, so no game is offered twice"

patterns-established:
  - "A shelf that overflows narrows its columns so the next piece peeks in from the edge"
  - "UI tests that need a save-free Home call resetStats(_:) after --reset-pins"

requirements-completed: [HOME-20]

coverage:
  - id: D1
    description: "First-visit Home shows the Featured lead, three suggestions and four Best While Watching games, and no Pinned or Continue section"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekitTests/HomeContentTests (26 cases)"
        status: pass
      - kind: automated_ui
        ref: "gamekitUITests/PersonalHomeTests/testFirstVisitShowsFeaturedSuggestionsAndWatching"
        status: pass
    human_judgment: false
  - id: D2
    description: "Suggestions and Best While Watching drop saved or pinned games, collapse when empty, and are stable for the same inputs"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekitTests/HomeContentTests#sudokuSave, noGameTwice, catalogCuration"
        status: pass
    human_judgment: false
  - id: D3
    description: "Home's unsaved faces take turns one at a time in on-screen order; saved faces never play"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekitTests/HomeFacesTests (7 cases)"
        status: pass
      - kind: automated_ui
        ref: "gamekitUITests/PersonalHomeTests/testHomeFacesTakeTurnsAndStop"
        status: pass
    human_judgment: false
  - id: D4
    description: "Home playback stops behind the Library tab, behind a sheet, and holds at none|0 with animations off"
    requirement: HOME-20
    verification:
      - kind: automated_ui
        ref: "gamekitUITests/PersonalHomeTests/testHomeFacesTakeTurnsAndStop"
        status: pass
      - kind: automated_ui
        ref: "gamekitUITests/PersonalHomeTests/testHomeFacesHoldStillWithAnimationsOff"
        status: pass
    human_judgment: false
  - id: D5
    description: "First-visit Home reads as put together on Classic and Dracula, and the pace of the turns feels calm on device"
    requirement: HOME-20
    verification:
      - kind: automated_ui
        ref: "gamekitUITests/PersonalHomeTests/testFirstVisitLooksOnPresets (screenshots looked at)"
        status: pass
    human_judgment: true
    rationale: "Composition, sizes and pace are Gabe's call on device in 20-12; the curation lists are Claude's discretion and can be overruled there"

duration: 400min
completed: 2026-12-02
status: complete
---

# Phase 20 Plan 10: Featured, Suggestions, Best While Watching and Home Playback Summary

**A first-visit Home now leads with Minesweeper Easy, offers Math Crossword, Solitaire and Five Letter under "Try something new" and Merge, Nonogram, Sudoku and FreeCell under "Best while watching", and every unsaved face takes its turn one at a time under the same motion gate as Library.**

## Performance

- **Duration:** about 6.7 h wall clock from 14:59 to 21:11 MST on 2026-12-02, including an interruption. The previous executor committed and pushed both tasks (15:13 and 16:59), then the machine went to sleep before it wrote this SUMMARY, and its verification results were lost. This continuation re-ran every verification step listed below.
- **Started:** 2026-12-02T21:59:30Z (after the 20-09 docs commit)
- **Completed:** 2026-12-03T04:11:18Z
- **Tasks:** 2 of 2
- **Files modified:** 12

## Accomplishments

- `GameDescriptor.watchFriendly` is set explicitly in all eleven entries, four of them `true`, and `GameDescriptor.featured` is `.minesweeper(.easy)`. `HomeContent.featuredRoute` reads it.
- `HomeContent.suggestions` and `watching` are built only from catalog order and the `watchFriendly` mark. The grep gate confirms the builder touches no stats, records or model context.
- `HomeDiscoverSections` draws the two shelves below Pinned and Continue. A game with modes raises its panel as a sheet, Stack and Snake launch directly, and a long press offers Pin game or Unpin game.
- `HomeFaces` with `HomePieceID` plays the Featured lead, unsaved pins, suggestions and Best While Watching in on-screen order. `RootTabView` tells Home whether it is selected and whether a sheet is up.
- `PRODUCT.md` lines 28 and 29 now say nine games save and Video Mode adapts every game, Stack and Snake included.

## Task Commits

1. **Task 1: Featured, suggestions and Best While Watching on Home**: `e065e63` (feat)
2. **Task 2: Home's faces take turns behind the motion gate**: `8c6ffc6` (feat)

**Plan metadata:** recorded in the docs commit that follows this SUMMARY.

## Verification (re-run by this continuation, iPhone 17, iOS 27.2, `E550B6B2`)

- **Unit, named suites** (`HomeFacesTests`, `FacePlaybackTests`, `HomeContentTests`): TEST SUCCEEDED, 48 passed and 0 failed (HomeContentTests 26, HomeFacesTests 7, FacePlaybackTests 14).
- **Unit, full suite** (`-only-testing:gamekitTests`): 868 cases, 867 passed, 1 skipped, 0 failed (xcresult `Test-gamekit-2026.12.02_21-09-07--0700`). Before this plan the counts were 854 cases, 853 passed and 1 skipped; the 14 new cases are this plan's.
- **UI** (all 28 `PersonalHomeTests` plus `MiniBoardFaceTests/testOpeningFacesTakeTurns` and `testFacesHoldStillWithAnimationsOff`, `-parallel-testing-enabled NO`): 29 of 30 passed on the first run. `testContinueShowsTheNextSavesAndSeeAll` failed with "Timed out while synthesizing event" after 1916 s. `pmset -g log` shows the Mac on battery at 17% and cycling through maintenance sleep from 19:08 until a full wake at 20:49. Every test that finished before the wake took between 150 and 1916 s, and every test after it ran in its usual 12 to 186 s. Re-run alone under `caffeinate -i`, the test passed in 54 s. No code changed between the two runs. The new tests all passed on the first run: `testFirstVisitShowsFeaturedSuggestionsAndWatching`, `testHomeFacesTakeTurnsAndStop`, `testHomeFacesHoldStillWithAnimationsOff` and `testFirstVisitLooksOnPresets`, as did the edited `testPinnedLooksOnPresets`.
- **Grep gates:** flags=4, fields=12, exempt=0, stats=0; probe=1, debug=1 (the probe sits inside `#if DEBUG`), loop=1, `HomeView.swift` 296 lines. RootTabView passes `isSelected: selection == .home` and `sheetUp: sheet != nil`.

## Screenshots looked at (first-visit Home, no saves, no pins)

I looked at the screenshots from `testFirstVisitLooksOnPresets` on **Classic** (Chrome Diner) and **Dracula**.
- **It reads as put together, not sparse.** The Featured piece sits centered with its caption and title, and below it are two labelled shelves of filled, accented pieces with depth. Every face is legible on both presets. FreeCell peeks in from the right edge of Best While Watching, which shows the shelf continues.
- **Playback, observed order:** the probe's first turn was `featured.minesweeper` (`home-playing-featured.minesweeper`). On Dracula, two frames differ only in the Minesweeper lead revealing its top row. On Classic, the next frame shows Minesweeper back at its opening while Five Letter's guess row fills (`suggestion.fiveLetter`). One face moves at a time, and the turn passes in on-screen order.
- **For 20-12, not fixed here:** "Fits beside a video" wraps to two lines on every Best While Watching piece, and "Math Crossword" wraps under its piece, so the two shelves have uneven caption heights. The lead stands alone in a lot of horizontal space. Sizes and arrangement are settled with Gabe in 20-12.
- **Reduce Motion** was not toggled in the simulator. Home uses the same `FacePlaybackLoop` modifier as Library, which reads `accessibilityReduceMotion` and is covered by `FacePlaybackTests`. The animations-off UI test proves the gate at the UI level.

## Files Created/Modified

- `gamekit/gamekit/Core/GameDescriptor.swift`: `watchFriendly` field and `featured` route
- `gamekit/gamekit/Core/HomeContent.swift`: `suggestions`, `watching` and their limits
- `gamekit/gamekit/Screens/HomeDiscoverSections.swift`: the two shelves (new)
- `gamekit/gamekit/Screens/HomeFaces.swift`: `HomePieceID`, `HomeFaces`, `order(for:)`, `playingLabel`
- `gamekit/gamekit/Screens/HomeView.swift`: shelves, playback loop and DEBUG probe
- `gamekit/gamekit/Screens/HomePinnedSection.swift`: faces through the existing closure
- `gamekit/gamekit/Screens/RootTabView.swift`: passes `isSelected` and `sheetUp`
- `gamekit/gamekitTests/Core/HomeContentTests.swift`, `HomeFacesTests.swift`: 14 new cases
- `gamekit/gamekitUITests/PersonalHomeTests+Discover.swift` (new), `PersonalHomeTests+Pinned.swift`: first-visit, playback and preset tests
- `PRODUCT.md`: corrected operating context

## Decisions Made

All three curation decisions follow the plan: Best While Watching is Merge, Nonogram, Sudoku and FreeCell; Featured is Minesweeper Easy; suggestions are the first three remaining games in Library order. Each is a data change Gabe can overrule in 20-12.

## Deviations from Plan

1. **Interrupted run, verification re-run (process, not code).** The previous executor's session ended with the machine asleep after both task commits were pushed. This continuation did not re-implement anything and re-ran every verification step.
2. **UI tests split into an extension file.** The plan names `PersonalHomeTests.swift`. The new tests live in `PersonalHomeTests+Discover.swift`, which follows the file split 20-08 and 20-09 already use, so the class stays under the size caps. The edited `testPinnedLooksOnPresets` lives in `PersonalHomeTests+Pinned.swift`; it now scrolls its pin clear of the tab bar because Home scrolls.
3. **`Localizable.xcstrings` not changed.** As in 20-01 to 20-09, command-line builds do not extract new strings. "Try something new", "Best while watching", "Fits beside a video" and the accessibility strings resolve to their English keys. An Xcode IDE build would extract them; commit the catalog then.

**Total deviations:** 0 auto-fixed code issues; 3 process notes.
**Impact on plan:** none on behavior.

## Issues Encountered

- **Host sleep during the UI run.** The one UI failure came from the Mac sleeping, not from the app (evidence above). Long UI runs on battery should be wrapped in `caffeinate -i`.
- **Estimate versus actual.** The plan estimated 115,000 tokens with low confidence. The realized diff is about 51,800 characters, or about 12,950 tokens on the same chars/4 scale. If the files touched are counted whole, they come to about 26,900 tokens.

## User Setup Required

None.

## Next Phase Readiness

Every piece on both tabs now wears its face, and every unsaved face plays in turn. 20-11 adds Home's other arrangements. 20-12 brings the curation lists, sizes, caption wrapping and pace to Gabe on device.

---
*Phase: 20-personal-home*
*Completed: 2026-12-02*

## Self-Check: PASSED

Files: HomeDiscoverSections.swift, HomeFacesTests.swift, PersonalHomeTests+Discover.swift and this SUMMARY exist. Commits e065e63 and 8c6ffc6 are ancestors of HEAD.
