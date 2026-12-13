---
phase: 20-personal-home
plan: 13
subsystem: ui
tags: [swiftui, home, pins, saves, design-contract, xcuitest]
status: complete

requires:
  - phase: 20-personal-home
    provides: "20-12 on-device pick (Stacked) and Gabe's calls; 20-11 fixtures and matrix; 20-06..10 Home sections"
provides:
  - "Stacked as Home's only layout; the arrangement switch, its Settings section and the alternative views deleted (1982ccf)"
  - "Daily stays on its day: SaveSlotDescriptor.day, SavedFace.day, HomeContent.today/isOffered, SavedGamesSnapshot.offeredByGame, SavedGames clock"
  - "Pins hide while in progress: PinnedPiece.isHidden, HomeContent.visiblePinned; Edit lists every pin"
  - "HomePieceTitle: titles break only between ' · ' parts; pins titled by game on one line with the mode as caption"
  - "Library Upcoming scrolls its last row clear of the tab bar on open"
  - "DESIGN.md §3.10 Home plus §0, §3.6, §3.9, §6, §9, §10.2"
affects: [20-14, 20-15]

actuals:
  tokens: 34029
  tasks: 2
  commits: 5
plan_head_before: 2f8f1cff2b8d6ee95a7aa81e473c0affddecc0f6
plan_head_after: 0d3cd2902b6f152436bb291ba82deee24d45a29d

tech-stack:
  added: []
  patterns:
    - "Offer rules applied while the snapshot reads, so a skipped save never shortens Continue or hides See all"
    - "Visibility as pure data (isHidden / visiblePinned) with the full list kept for Edit"
    - "ViewThatFits over precomputed line layouts to control where a title may break"

key-files:
  created:
    - gamekit/gamekit/Screens/HomePieceTitle.swift
    - gamekit/gamekitTests/Core/HomeDailyDayTests.swift
    - gamekit/gamekitTests/Core/HomePinHidingTests.swift
    - gamekit/gamekitTests/Core/HomePieceTitleTests.swift
  modified:
    - gamekit/gamekit/Core/HomeContent.swift
    - gamekit/gamekit/Core/SavedGames.swift
    - gamekit/gamekit/Core/SaveSlotCatalog.swift
    - gamekit/gamekit/Core/HomeFixtures.swift
    - gamekit/gamekit/Games/Words/FiveLetter/FiveLetterFace.swift
    - gamekit/gamekit/Games/Sudoku/SudokuEndStateCard.swift
    - gamekit/gamekit/Screens/HomeView.swift
    - gamekit/gamekit/Screens/HomePiece.swift
    - gamekit/gamekit/Screens/HomePinnedSection.swift
    - gamekit/gamekit/Screens/HomeContinueSection.swift
    - gamekit/gamekit/Screens/HomeDiscoverSections.swift
    - gamekit/gamekit/Screens/HomeDetailPanel.swift
    - gamekit/gamekit/Screens/HomeFaces.swift
    - gamekit/gamekit/Screens/LibraryView.swift
    - gamekit/gamekit/Resources/Localizable.xcstrings
    - DESIGN.md
  deleted:
    - gamekit/gamekit/Screens/HomeArrangements.swift
    - gamekit/gamekit/Screens/SettingsHomeArrangementSection.swift

key-decisions:
  - "Daily stays on its day is applied in the snapshot (newest, pinned, offeredByGame, See all); Library's newestByGame and the mode panel's header face keep every save"
  - "A pin is hidden while a save it would open is offered; hiding is data in HomeContent and never touches PinStore"
  - "Pin title is the game on one line (min scale 0.75 below accessibility sizes); the mode moves to the caption; a pin no longer says In progress (VoiceOver value only, visible in Edit)"
  - "Best while watching caption is Self-paced; VoiceOver keeps 'fits beside a video'"
  - "Panel text (Pin game, Stats) uses textPrimary; the game color marks only the glyph"
  - "Heavy fixture v2 holds six pins that show (unsaved modes, Stack, Snake)"

requirements-completed: [HOME-20]

duration: "about 4 h wall clock including a dropped connection after 1982ccf"
completed: 2026-12-06
---

# Phase 20 Plan 13: Lock Home and build Gabe's calls Summary

**Stacked locked as Home's only layout, an earlier day's Five Letter Daily left off Home, pins hidden while their game is in progress, Gabe's six fixes, and Home written into DESIGN.md §3.10.**

## Arrangement locked

Stacked, picked by Gabe on his iPhone on 2026-12-06 (20-12). `1982ccf` (previous executor) made it the only layout and deleted `HomeArrangements.swift`, `SettingsHomeArrangementSection.swift`, the per-arrangement face orders and their tests; `testArrangementsAcrossStates` became `testHomeAcrossStates`.

## Calls

- Kept as built: 1, 2, 4, 5, 6, 7, 9, 10, 11, 12.
- Superseded: 3, by the pin-hiding rule below.
- Changed: 8, built below.

### Call 8: Daily stays on its day (`697a4c8`)

An unfinished Five Letter Daily from an earlier day is no longer the lead, in Continue or in See all, and is never resumed from Home; today's Daily still is. The Daily slot reports its puzzle's day (`SaveSlotDescriptor.day` from `puzzleId`), and `HomeContent.isOffered(_:today:)` is the rule, with `HomeContent.today(now:)` using Five Letter's own `dailyPuzzleId`. The snapshot applies the rule while it reads, so Continue and See all still fill from the next saves. Nothing is written or removed; Library and the Five Letter game behave as before. Tests: `HomeDailyDayTests` (7, fixed clock); the four rule tests failed with the rule stubbed to `true` and pass now.

One consequence worth knowing: a Five Letter Daily mode pin (entry `.ask`) still opens the game, and the game's own prompt can offer the stale save. Gabe said not to change the game's handling, so that stays.

### Pins hide while in progress (`451b541`)

A pin is hidden from Home while a save it would open is offered: a mode pin for its mode's save, a whole-game pin for any of its game's offered saves (so an earlier day's Daily hides nothing). `PinnedPiece.isHidden` and `HomeContent.visiblePinned` are pure; `HomeView` draws `visiblePinned`, or every pin in Edit; with every pin hidden there is no Pinned section. Hiding never touches `PinStore`, its order, the cap or the backup. Tests: `HomePinHidingTests` (7; five failed with `isHidden` stubbed false). UI tests rewritten: `testModePinWithSaveHidesWhileInProgress` (was the In progress pin test), `testContinuePieceMenuPinsItsMode`, and the Heavy fixture test. The Heavy fixture moved to version 2 with six pins that show.

## Gabe's six fixes (`f8b3543`)

1. Sudoku's won card says "Back". DESIGN.md §3.6 updated; the UI test finds the button by identifier because the toolbar's back control is also "Back".
2. The panel's "Pin game" reads in `textPrimary` with the pin glyph in the game's color. I applied the same treatment to the panel's Stats link, which had the same problem.
3. No title starts a line with the middle dot. `HomePieceTitle` tries one line, then "Sudoku" over "Free · Easy", then one part per line, and drops the dot where it breaks. It covers the lead, Continue, pins and captions. Continue at AX XXXL now reads "Minesweeper" over "Hard".
4. Opening Library's Upcoming scrolls the list so its last row clears the tab bar. The UI test checks the frame; it failed before the fix (889 against 791) and passes now.
5. Best while watching pieces are captioned "Self-paced", which fits on one line on iPhone 17 and SE. VoiceOver still says "fits beside a video".
6. A pin is titled with its game on one line and its mode sits in the caption above ("Lives · Hard" over "Sudoku"). A long name shrinks to at most 0.75 below the accessibility sizes. Try something new and Best while watching use the same one-line rule. The screenshots are listed below.

## Release leftovers check

`xcodebuild -configuration Release` on a generic iOS Simulator, then `strings` on the binary: **control=8, debug=0**. xcodebuild printed two "command failed with exit code 0 but produced no further output" lines. The binary was rebuilt at 19:37 and contains `HomePieceTitle`. Source grep: switch=0, files=0, gallery=1, fixtures=1.

## DESIGN.md (`0d3cd29`)

- §0: added the status sentence.
- New §3.10 Home covers:
  - Stacked as set on device on 2026-12-06, with Gabe's changes
  - the sections in order, and when each is absent
  - which saves Home offers
  - Pinned: the two kinds, one-line titles, hiding, Edit and the six-pin limit
  - the panel
  - the menus
  - playback per tab
  - how titles break
  - accessibility labels
  - what Home never shows
- §3.9: added rows for Home's piece sizes.
- §6: the panel sheet.
- §9: Home piece and pin rows.
- §10.2: the pin drag settle.

To check the facts I read `HomeView`, `HomePiece`, `HomePinnedSection`, `HomeContinueSection`, `HomeDiscoverSections`, `HomeDetailPanel`, `SavedGamesView`, `HomeFaces`, `FacePlayback`, `HomeContent`, `PinStore` and `RootTabView`.

## Verification (what was run)

- **Unit:** the full `gamekitTests` suite on iPhone 17 (iOS 27.2). Per the xcresult: 879 cases, 878 passed, 1 skipped, 0 failed.
- **UI on iPhone 17:**
  - `testModePinWithSaveHidesWhileInProgress`, `testContinuePieceMenuPinsItsMode`, `testHeavyFixtureOpensNothingAndLeavesLibraryReal`, `testPinnedEditLooksOnPresets`: 4/4 passed
  - `testUpcomingIsARowAtTheBottomOfLibrary`: failed before fix 4, passes after
  - `testNearWinReachesRewardedWin`, `testWonCardBackLeavesSudoku` (renamed from `testBackToDrawerLeavesSudoku`), `testPanelLooksOnPresetsAndSizes`, `testFirstVisitShowsFeaturedSuggestionsAndWatching`, `testFirstVisitLooksOnPresets`, `HomeMatrixTests/testHomeAcrossStates`, `testLargestText`, `testPinnedLooksOnPresets`: 8/8 passed
- **UI on iPhone SE (iOS 18.5):** `HomeMatrixTests/testHomeAcrossStates` and `testLargestText`, 2/2 passed.
- **Not run:** the full UI suite, and `PersonalHomeTests` as a whole class.
- **Screenshots I looked at:**
  - iPhone 17:
    - Heavy on Dracula (simctl): one-line pin titles; "Math Crossword" slightly shrunk
    - Heavy at AX XXXL on Classic: Continue reads "Minesweeper" over "Hard", no line starts with a dot; pins wrap at accessibility sizes, which is allowed
    - Returning on Classic: the Minesweeper Easy pin is hidden while its save is in Continue
    - First visit on Dracula: "Self-paced" sits on one line
    - Math Crossword panel on Dracula: "Pin game" is legible
    - Library with Upcoming open: Chess Puzzles sits above the tab bar
    - Sudoku win card: "Back"
  - iPhone SE: Heavy on Classic and Dracula. All six pin titles are on one line, and "Math Crossword" is shrunk to fit.
  - Kept in the xcresults (scratchpad):
    - `home-heavy-*`, `home-returning-*`, `home-firstVisit-*`
    - `panel-*`, `home-pinned-*`
    - `library-upcoming-open`, `win-card`
- Not on device: Gabe checks on device at `/gsd-verify-work`.

## New or changed user-facing strings

- Added: "Self-paced". I added it to `Localizable.xcstrings` by hand, because CLI builds do not extract strings.
- Removed: "Fits beside a video" and "Back to the drawer".
- Visible copy that now appears in new places: "Back" on the won card, and pin captions built from existing mode labels.

## Deviations from Plan

1. **[Rule 2, consistency] Stats link.** Fix 2 applied to the panel's Stats link too. It used the same accent-as-text treatment and was just as low-contrast. Committed in `f8b3543`.
2. **[Rule 2, consistency] Discover titles.** Discover pieces use the one-line title rule from fix 6. "Math Crossword" was wrapping to two lines in Try something new. Committed in `f8b3543`.
3. **[Rule 1] Heavy fixture.** Moved to version 2 with six pins that show. Under the hiding rule its old pins (on saved games) would have hidden, which broke the fixture's purpose and its UI test. Committed in `451b541`.
4. **Commit shape.** The plan asked for one Task 1 commit. Call 8, pin hiding and the six fixes went into their own commits, as the continuation instructions directed.

## Known Stubs

None.

## Deferred

The long-press menu item "Pin Sudoku · Free · Easy" can still wrap before the dot. The system draws the menu, and changing its title would change the item's accessibility name. This is noted in `deferred-items.md`.

## Self-Check: PASSED

- All four created files are present, and both deleted files are gone.
- Commits `1982ccf`, `697a4c8`, `451b541`, `f8b3543` and `0d3cd29` are on `feat/personal-home` and pushed.
