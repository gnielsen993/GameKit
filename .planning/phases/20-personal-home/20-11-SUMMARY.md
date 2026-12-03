---
phase: 20-personal-home
plan: 11
subsystem: ui
tags: [swiftui, home, debug, fixtures, arrangements, xcuitest]

requires:
  - phase: 20-personal-home
    provides: "20-10 Discover shelves and HomeFaces playback; 20-08/09 Pinned and Edit; 20-06 Continue; 19.2 FaceGalleryFixtures"
provides:
  - "HomeFixtures (DEBUG): First visit, Returning, Heavy in suites gamekit.debug.homeFixtures.<state>, seeded once, with a Source the root hands to Home"
  - "Root fixture wiring (DEBUG): Home reads the fixture suite, launches nothing and raises no mode panel; Library keeps real data"
  - "Home banner (DEBUG): 'Fixture: <state>. Taps do nothing.'"
  - "HomeArrangement (DEBUG): stacked, shelf, pinsFirst; HomeShelfArrangement, HomePinsFirstArrangement, HomeParts"
  - "HomeSectionStyle: per-section piece size, columns, heading and compact titles; .standard keeps Stacked as built"
  - "SettingsHomeArrangementSection (DEBUG): arrangement and data pickers"
  - "HomeFaces.order(for:arrangement:) (DEBUG)"
  - "HomeMatrixTests: matrix, largest text, fixture safety, Settings switch"
affects: [20-12, 20-13, 20-15]

actuals:
  tokens: 18399
  tasks: 2
  commits: 2
plan_head_before: 7834ab3268fad45fbc6d8c059b6cdedb33139459
plan_head_after: 0247dd8b3570d1329bef18d7cbc820eb5476514e

tech-stack:
  added: []
  patterns:
    - "DEBUG data states in their own UserDefaults suites, handed to the view by the root, never read from the player's domain"
    - "Arrangements compose the same section builders through a HomeParts value; Release compiles only Stacked"

key-files:
  created:
    - gamekit/gamekit/Core/HomeFixtures.swift
    - gamekit/gamekit/Screens/HomeArrangements.swift
    - gamekit/gamekit/Screens/SettingsHomeArrangementSection.swift
    - gamekit/gamekitTests/Core/HomeFixturesTests.swift
    - gamekit/gamekitUITests/HomeMatrixTests.swift
  modified:
    - gamekit/gamekit/Screens/RootTabView.swift
    - gamekit/gamekit/Screens/HomeView.swift
    - gamekit/gamekit/Screens/HomeFaces.swift
    - gamekit/gamekit/Screens/HomePiece.swift
    - gamekit/gamekit/Screens/HomePinnedSection.swift
    - gamekit/gamekit/Screens/HomeContinueSection.swift
    - gamekit/gamekit/Screens/HomeDiscoverSections.swift
    - gamekit/gamekit/Screens/SettingsView.swift
    - gamekit/gamekitTests/Core/HomeFacesTests.swift

key-decisions:
  - "Three Home arrangements for Gabe's on-device pick: Stacked (lead 120, sections at 88), Shelf (lead 140, flat Jump back in and Discover blocks, 72/76 pt grids), Pins first (lead 104 beside Continue at 72, Pinned 120 two across, shelves 104 two across)"
  - "Fixture states: Returning = 5 saves + pins Minesweeper Easy (saved), Sudoku Hard Lives (unsaved), Stack; Heavy = 9 saves (worst-case Minesweeper Hard and Nonogram Large) + pins Merge, Solitaire Easy, Sudoku Hard Lives, Word Grid whole, Stack, Snake"
  - "In a fixture state Home launches nothing and raises no mode panel; See all still opens (its resume is the same no-op)"
  - "Lead and Continue titles bind the middle dot to the word before it, as Pinned already did"

patterns-established:
  - "UI sweeps of scrolling screens use short slow drags and ask isHittable only once part of an element is on screen (iOS 18 throws otherwise)"

requirements-completed: [HOME-20]

duration: 91min
completed: 2026-12-03
status: complete
---

# Phase 20 Plan 11: Home Arrangements and Fixture States Summary

**A Debug build now offers three genuinely different Homes (Stacked, Shelf, Pins first) over four data states (Real, First visit, Returning, Heavy), picked in Settings; the fixture states live in their own suites, open nothing when tapped, and every combination was screenshotted on Classic and Dracula, on iPhone 17 and iPhone SE, and at AX XXXL, and looked at.**

## Performance

- **Duration:** about 91 min (2026-12-03T04:14:41Z to 05:46Z), most of it UI test runs
- **Tasks:** 2 of 2
- **Files:** 5 created, 9 modified

## Task Commits

1. **Task 1: DEBUG Home fixture states in their own suites**: `5976072` (feat)
2. **Task 2: three Home arrangements behind a DEBUG switch**: `0247dd8` (feat)

Both pushed to `origin/feat/personal-home`.

## The three arrangements (piece sizes for 20-13's DESIGN.md §3.9)

| Arrangement | Lead | Pinned | Continue | Discover |
|---|---|---|---|---|
| Stacked (default, as built) | 120 | 88, three across | 88, one row, See all row | two sideways shelves, 88, three across plus a peek |
| Shelf (sketch 010 D) | 140 | 72, three across, in "Jump back in" under a small "Pinned" label | 72, three across, in "Jump back in" under a small "Continue" label with See all at its end | one "Discover" block, one fixed grid of 76, three across, Best While Watching under a small label |
| Pins first (vision §4.1) | 104, beside Continue | 120, two across | 72, beside the lead, bottoms in line; See all row under the row | two sideways shelves, 104, two across plus a peek |

All three use two columns at accessibility text sizes; Pins first stacks the lead above Continue there.

How each reads (iPhone 17, both presets):
- **Stacked** reads as one calm column: the lead clearly first, then labelled sections of equal-weight pieces. Heavy is long but even.
- **Shelf** is the densest and most grouped: the big lead stands alone, then two flat cards hold everything else, so Heavy fits Continue and all six pins in one block and the first visit's seven discover games sit in one grid with no sideways scrolling.
- **Pins first** reads as "your things, large": the top row puts the newest three saves side by side, and the pins and shelves are the biggest pieces in the app, so faces show real detail (Math Crossword's numbers, Merge's tiles). It is the longest to scroll.

## Verification

- **Unit, named suites:** `HomeFixturesTests` + `FaceGalleryFixturesTests` 15 of 15 passed; `HomeFacesTests` + `HomeContentTests` 37 of 37 passed.
- **Unit, full suite** (`-only-testing:gamekitTests`, iPhone 17): 879 cases, 878 passed, 1 skipped, 0 failed. Before this plan 868; the 11 new cases are 8 in `HomeFixturesTests` and 3 arrangement-order cases in `HomeFacesTests`.
- **UI, iPhone 17 (iOS 27.2):** `HomeMatrixTests` (3 tests then) plus all 28 `PersonalHomeTests`: 31 of 31 passed in 1699 s, under `caffeinate -i`. `testSettingsSwitchesHome`, added after that run, passed alone (84 s).
- **UI, iPhone SE 2nd gen (iOS 18.5, 375 pt):** `HomeMatrixTests` 3 of 3 passed (430 s), on the final layout.
- **Grep gates:** debugFirst=1, standard=1, rootDebug=4; cases=1, debugFiles=2, HomeView 386 lines, SettingsView 387 lines.
- **Build:** every test run built the Debug app. No Release build was run here; 20-12 and 20-13 do the Release `strings` check (T-20-29).
- **Simulator launch:** `xcrun simctl launch` sat on the branded splash for over a minute with and without the fixture argument. This is the startup stall already known from 19.2 and not this plan's code. So Task 1's acceptance check ran as a UI test instead: `testHeavyFixtureOpensNothingAndLeavesLibraryReal`.

## Screenshots looked at

Export folders (scratchpad; regenerate by re-running `HomeMatrixTests`):
- iPhone 17: `/private/tmp/claude-501/-Users-gabrielnielsen-Developer-GameKit/943489a4-faad-40ed-bfd9-cee7214e49d4/scratchpad/home-matrix-iphone17` (from the final 31-test run)
- iPhone SE: `/private/tmp/claude-501/-Users-gabrielnielsen-Developer-GameKit/943489a4-faad-40ed-bfd9-cee7214e49d4/scratchpad/home-matrix-iphoneSE`

Names are `home-<arrangement>-<state>-<preset>[-<page>]`, plus `-shelf` frames after a sideways swipe, `home-<arrangement>-heavy-xxxl-*`, `fixture-heavy-*` and `settings-*`. I looked at the first page of every arrangement in every state on both presets on both phones, the scrolled pages for Heavy, every AX XXXL page on both phones, and the Settings section. What I saw:
- **Fixture safety (Task 1):** Heavy showed its banner, the Sudoku lead and six pins. Tapping the lead and a whole-game pin opened nothing. Library after a real Reset stats showed every tile on its opening, with no "In progress", so it reads the player's data and not the fixture's nine saves.
- **Classic and Dracula:** every face, caption and title is legible on both. The flat blocks in Shelf read as a surface on both presets: white on cream, lifted grey on Dracula.
- **iPhone SE:** nothing is clipped. Shelves peek as intended, and the three-column grids keep "Minesweeper ·" whole.

## Fixes made after looking

1. **Pins first, uneven top row:** Continue's 72 pt pieces sat top-aligned beside the 104 pt lead, so the three "Resume" captions were at different heights. Continue now takes top padding equal to the size difference, which puts the board bottoms and the captions on one line.
2. **Dot starting a line:** lead and Continue titles wrapped as "Sudoku · Free" / "· Easy". They now use `HomePinnedSection.wrappable`, as Pinned already did. Display only; VoiceOver names are unchanged. This affects all three arrangements and closes part of the 20-08 deferred item. Continue at AX XXXL in Stacked still breaks "Minesweeper" / "· Hard", because the whole unit does not fit in its column; that stays with 20-12.
3. **Shelf at AX XXXL on SE:** "Continue" and "See all" shared a line and "See all" wrapped into two lines. A `ViewThatFits` now drops See all under the label when both do not fit.

## Deviations from Plan

1. **[Rule 3 - Blocking] Section views gained a style parameter.** The plan lists only the new files, `HomeView` and `HomeFaces`, but an arrangement cannot set its own piece sizes unless `HomePiece`, `HomePinnedSection`, `HomeContinueSection` and `HomeDiscoverSections` accept them. Each of these gained a `style: HomeSectionStyle = .standard` parameter (plus `sharesGrid` on Discover and `compactTitle` on the piece). The defaults reproduce Stacked exactly, and all 28 PersonalHomeTests pass unchanged. Commit `0247dd8`.
2. **[Rule 3 - Blocking] HomeMatrixTests was created in Task 1.** `simctl` launches stall at the splash (above), so the fixture acceptance check became the UI test `testHeavyFixtureOpensNothingAndLeavesLibraryReal`, committed with Task 1 (`5976072`). Task 2 added the matrix tests to the same file.
3. **[Rule 2 - Missing] Fixture taps also raise no mode panel.** The plan asked for a no-op `launch`. A whole-game pin or a Discover piece asks the root for `.modePanel` instead, and choosing a chip there pushes a game against the real slots. The root's `presentFromHome` drops that request while a fixture is active. See all is allowed, because its resume goes through the same no-op launch.
4. **[Rule 1 - Bug] Matrix sweep on iOS 18.** The first SE run failed for two reasons: `isHittable` throws on iOS 18 for an element entirely off a sideways shelf, and `swipeUp` momentum skipped AX rows past the viewport. The sweep now swipes along the shelf before asking, asks only once part of the element is on screen, and scrolls in short slow drags.
5. **Added `testSettingsSwitchesHome`** (not in the plan). It proves the Settings pickers switch Home when Settings closes and restores Stacked and Real afterwards. Without it, the "selectable in Settings" acceptance had no test.
6. **Playback order is the same in all three arrangements.** `HomeFaces.order(for:arrangement:)` spells out each arrangement's order, but on screen the unsaved pieces come in the same sequence in all three: lead, pins, suggestions, Best While Watching. The tests pin each order.
7. **`Localizable.xcstrings` not changed.** As in earlier plans, command-line builds do not extract strings. "Jump back in" and "Discover" resolve to their English keys. The DEBUG-only strings are `verbatim`.

**Total deviations:** 4 auto-fixed (Rules 1 to 3), 3 notes. **Impact:** none on Release behavior apart from fix 2, the dot binding.

## Threat Model

- T-20-27: own suites, `defaults(for:)` traps on nil, and `playerDataUntouched` compares the 32 save keys and `gamekit.pins` before and after seeding. Mitigated.
- T-20-28: no-op launch, no mode panel, banner, Library real (UI test). Mitigated.
- T-20-29: both new files are `#if DEBUG` from their first line (grep gate). The Release `strings` check is 20-12/20-13's. Mitigated here as far as this plan goes.
- No new surface beyond the register.

## Known Stubs

None. Empty captions on pins without a save are the built rule (D-06), not stubs.

## Next Phase Readiness

On Gabe's phone, in a Debug build: Settings, then "DEBUG · HOME ARRANGEMENT", pick an arrangement and a data state, and close Settings. 20-12 brings the pick and the sizes to him; 20-13 writes them into DESIGN.md and deletes `HomeArrangements.swift`, `SettingsHomeArrangementSection.swift` and the arrangement plumbing. `HomeFixtures` can stay for 20-12's other judgments or go with them. The deferred items still open for 20-12: Continue titles at AX XXXL, Pin game contrast on Dracula, long-press menu wrapping, Fits beside a video wrapping in Stacked.

---
*Phase: 20-personal-home*
*Completed: 2026-12-03*

## Self-Check: PASSED

Files: HomeFixtures.swift, HomeArrangements.swift, SettingsHomeArrangementSection.swift, HomeFixturesTests.swift and HomeMatrixTests.swift exist. Commits 5976072 and 0247dd8 are ancestors of HEAD.
