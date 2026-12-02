---
phase: 20-personal-home
plan: 08
subsystem: pins, home, mode panel
status: complete
tags: [pins, home, pinned, mode-panel, sheet, accessibility, dynamic-type]
requires:
  - phase: 20-06
    provides: SavedGames snapshot (newestByGame, pinned), HomeContent.make(snapshot:), HomePiece, HomeContinueSection
  - phase: 20-07
    provides: PinID (route, isWholeGame, isKnown), PinStore (pin, unpin, contains, isFull), --reset-pins
provides:
  - HomeModeChip (mode chip plus a sibling 44 pt pin toggle)
  - HomeDetailPanel props headerFace, isPinned, canPinMore, onTogglePin; Pin game control; six-pin line; face header; one column at accessibility sizes
  - PinTap, PinnedPiece, HomeContent.pinned, HomeContent.make(snapshot:pins:), HomeContent.gameTitle(_:)
  - HomePinnedSection (Pinned on Home)
  - RootSheet.modePanel(GameKind) and pinned-mode rescans at the root
  - GameIconView deleted
affects: [20-09 long-press menu and Edit state on Pinned, 20-10 face playback on Home pieces, 20-11 fixture states (Home takes PinStore as a prop), 20-12 review with Gabe]
actuals:
  tokens: 17700
  tasks: 2
  commits: 2
plan_head_before: 48f8b7cf1d38a7291ceaa5ad08823fa452899dc3
plan_head_after: a88dd1f83ecc473fcfb4258645dea697b732203c
tech-stack:
  added: []
  patterns:
    - "Two sibling buttons inside one chip outline (launch and pin toggle), so VoiceOver reads two elements and neither tap can fire the other"
    - "Pin toggle labels are 'Pin '/'Unpin ' plus the full mode label, so they never begin with a mode name the UI tests match chips by"
    - "A cap stated in place: controls that would exceed it are disabled with a hint, plus one line of text; no modal"
    - "One panel component presented two ways: expanded in Library, as a root-owned sheet from Home; the sheet's chip closes the sheet and pushes on Home's path in one action"
    - "Grids drop to one column (panel) or two (Pinned) at accessibility text sizes rather than shrinking or hyphenating text"
    - "XCTest methods in a Swift extension in a second file are discovered on Darwin (PersonalHomeTests+Pins.swift, +Pinned.swift)"
key-files:
  created:
    - gamekit/gamekit/Screens/HomeModeChip.swift
    - gamekit/gamekit/Screens/HomePinnedSection.swift
    - gamekit/gamekitUITests/PersonalHomeTests+Pins.swift
    - gamekit/gamekitUITests/PersonalHomeTests+Pinned.swift
  modified:
    - gamekit/gamekit/Screens/HomeDetailPanel.swift
    - gamekit/gamekit/Screens/LibraryView.swift
    - gamekit/gamekit/Screens/HomeView.swift
    - gamekit/gamekit/Screens/RootTabView.swift
    - gamekit/gamekit/Core/HomeContent.swift
    - gamekit/gamekit/Core/BoardFace.swift
    - gamekit/gamekit/Core/MiniBoardView.swift
    - gamekit/gamekitTests/Core/HomeContentTests.swift
    - gamekit/gamekitUITests/PersonalHomeTests.swift
  deleted:
    - gamekit/gamekit/Screens/GameIconView.swift
key-decisions:
  - "A whole-game pin wears the game's newest saved face, still, captioned In progress; otherwise the opening, captioned All modes (Stack and Snake: no caption). Shown to Gabe in 20-12"
  - "At six pins every control that would add a pin is disabled with the hint 'Six pins is the most. Remove one on Home first.' and the panel shows one line; no alert, sheet or toast"
  - "Home takes the PinStore as a prop from the root; Library and the root read it from the environment"
  - "The mode panel's chip grids are adaptive at 140 pt minimum (two columns on iPhone, so the 44 pt pin toggle leaves room for the mode name), one column at accessibility sizes; Math Crossword and Minesweeper's three leaf chips now sit two plus one"
  - "Pinned is three to a row at 88 pt, two to a row at accessibility sizes; sizes are working values until 20-12"
  - "Pinned titles bind ' · ' to the preceding word so a wrapped title does not start a line with the dot (display only)"
  - "The panel header's face sits on a flat tile with no shadow, because it is not pressable (DESIGN.md §0 rule 2); the 1.6 accent glow is gone"
requirements-completed: [HOME-20]
coverage:
  - id: D1
    description: "Panel pin controls: each mode chip has its own 44 pt pin toggle labelled 'Pin/Unpin <Game · Mode>'; header 'Pin game' labelled 'Pin/Unpin the whole game, <Game>'; a pin survives relaunch; toggling twice returns to the start"
    requirement: HOME-20
    verification:
      - kind: ui
        ref: "gamekit/gamekitUITests/PersonalHomeTests+Pins.swift#testPanelPinTogglePersists"
        status: pass
    human_judgment: false
  - id: D2
    description: "Seventh pin refused in place: mode toggle and Pin game disabled, the six-pin line shown, no alert and no sheet"
    requirement: HOME-20
    verification:
      - kind: ui
        ref: "gamekit/gamekitUITests/PersonalHomeTests+Pins.swift#testSeventhPinIsRefusedInPlace"
        status: pass
    human_judgment: false
  - id: D3
    description: "HomeContent.pinned: order kept, titles, taps (.launch with .ask, .openPanel), accessibility texts, captions, saved faces for mode and whole-game pins, unknown pins skipped, a game pinned whole and as a mode gives two pieces"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekit/gamekitTests/Core/HomeContentTests.swift (6 new Pinned tests; suite 20 tests)"
        status: pass
    human_judgment: false
  - id: D4
    description: "A pinned saved mode shows 'In progress', the same save still leads Home (D-11), and tapping the pin shows the game's Resume puzzle? prompt (D-08)"
    requirement: HOME-20
    verification:
      - kind: ui
        ref: "gamekit/gamekitUITests/PersonalHomeTests+Pinned.swift#testModePinWithSaveShowsInProgressAndAsks"
        status: pass
    human_judgment: false
  - id: D5
    description: "A whole-game pin raises the mode panel as a sheet over Home; a chip closes it and opens the game with no tab bar; Back returns to Home with no sheet"
    requirement: HOME-20
    verification:
      - kind: ui
        ref: "gamekit/gamekitUITests/PersonalHomeTests+Pinned.swift#testWholeGamePinRaisesThePanel"
        status: pass
    human_judgment: false
  - id: D6
    description: "Pins keep their order across a relaunch, in reading order on Home"
    requirement: HOME-20
    verification:
      - kind: ui
        ref: "gamekit/gamekitUITests/PersonalHomeTests+Pinned.swift#testPinsKeepTheirOrderAfterRelaunch"
        status: pass
    human_judgment: false
  - id: D7
    description: "Panel header wears the game's face, GameIconView deleted, no title truncation and no chip hyphenation at AX XXXL (19.2 deferred item)"
    requirement: HOME-20
    verification:
      - kind: other
        ref: "grep gate icon=0 file=0; screenshots panel-*-{classic,dracula}-{default,xxxl} on iPhone SE (375 pt, iOS 18.5) and iPhone 17 (testPanelLooksOnPresetsAndSizes)"
        status: pass
    human_judgment: true
    rationale: "Truncation and hyphenation were judged by looking at screenshots; no test asserts text layout"
  - id: D8
    description: "Mode pins and whole-game pins read as different at a glance on Home"
    requirement: HOME-20
    verification:
      - kind: other
        ref: "screenshots home-pinned-{classic,dracula}-{default,xxxl} and home-sheet-* on iPhone 17 (testPinnedLooksOnPresets)"
        status: pass
    human_judgment: true
    rationale: "A visual judgment; D-06 names the walkthrough's pin task in 20-12 as the real check"
  - id: D9
    description: "The app never reorders, adds or removes a pin on the player's behalf; the seventh pin interrupts nothing"
    verification:
      - kind: other
        ref: "code reading: HomeContent.make keeps pins order; only panel toggles call PinStore.pin/unpin; testSeventhPinIsRefusedInPlace asserts no alert or sheet"
        status: pass
    human_judgment: true
    rationale: "Prohibitions are verified by judgment per the plan"
duration: 76min
completed: 2026-12-02
---

# Phase 20 Plan 08: Pins from the panel, Pinned on Home Summary

**A player pins any mode, or a whole game, from the mode panel through a separate 44 pt toggle or the header's "Pin game". The pins appear on Home in the player's order. A mode pin opens its mode and still asks Resume or New. A whole-game pin raises the same panel as a sheet. At six pins the limit is stated in the panel, with no interruption.**

## Performance

- **Duration:** about 76 min (2026-12-02T18:23:04Z to 19:39:08Z). Most of it was waiting on UI runs. One run of the Home screenshot test took 26 minutes, against about 70 seconds in the full-class run. The cause was not investigated; it looks like the known Debug CloudKit stall.
- **Tasks:** 2, each committed once.
- **Files:** 4 created, 9 modified, 1 deleted.

## Accomplishments

- `HomeModeChip`: the chip button keeps its 1.6 label (the UI tests still find chips by mode name), and a sibling pin toggle sits inside the same outline. The toggle is labelled "Pin Sudoku · Free · Medium" or "Unpin ...", and at six pins it is disabled with a hint.
- `HomeDetailPanel`: the header shows the game's face on a flat tile, then the title and meta, then "Pin game" / "Unpin game", with the VoiceOver label "Pin the whole game, Sudoku". Under the header, at six pins, one line reads "Six pins is the most. Remove one on Home to pin another." At accessibility sizes the header stacks and both grids become one column. The 1.6 font literals and the glyph tile's radius and shadow are now tokens.
- `GameIconView` is deleted; its two comment mentions in `BoardFace.swift` and `MiniBoardView.swift` were reworded.
- `HomeContent.pinned` and `HomePinnedSection`: Pinned sits below the lead, only when a pin exists. A mode pin is titled with its mode. A whole-game pin is titled with its game and captioned "All modes", or "In progress" when it wears a save.
- `RootSheet.modePanel`: medium and large detents, a visible drag indicator, the surface background. Choosing a chip closes the sheet and pushes the game on Home's stack. Stats switches the sheet to the game's stats. Every rescan passes the pinned mode routes, and a change of pins rescans.

## Task Commits

1. **Task 1: Pin a mode or the whole game from the panel** - `19a017e` (feat). Deletes `GameIconView.swift` on purpose.
2. **Task 2: Pinned on Home; whole-game pins raise the panel** - `a88dd1f` (feat)

`RootSheets.swift` was not needed: `RootTabView.swift` is 258 lines.

## Verification

Run on iPhone 17 (iOS 27.2) `E550B6B2` unless stated otherwise.

- **Build:** passed. The UI and unit runs below build first.
- **Unit:** `HomeContentTests` and `PinStoreTests`, 31 of 31 passed. Full suite (`-only-testing:gamekitTests`), counted from the xcresult: 847 cases, 846 passed, 0 failed, 1 skipped. That is 840 before, plus the Word Grid fix's test, plus 6 new Pinned tests.
- **UI, Task 1** (plan command plus the extension tests): `testPanelPinTogglePersists`, `testSeventhPinIsRefusedInPlace`, `Release16ClosureTests/testSudoku`, `testNonogram`, `testFreeCell` and `MiniBoardFaceMatrixTests/testOpenStrip` all passed (6 tests, TEST SUCCEEDED).
- **UI, Task 2:** first full-class run of `PersonalHomeTests`: 16 tests, 15 passed. The one failure was `testPinnedLooksOnPresets`, a screenshot test written for this plan. At AX XXXL the Minesweeper Hard chip was below the fold, so the lazy grid had not built it. Fixed in the test helper (scroll until hittable). The pin tests and both screenshot tests were then rerun after the fix: 6 of 6 passed, and the Home screenshot test passed alone after the two-column change. All 11 tests that predate this plan passed in the first run, along with every plan-named test.
- **Grep gates:** Task 1 `icon=0 file=0 chips=1 panel=282 lib=227`. Task 2 `panelSheet=1 homeSheets=0 root=258 home=178`. On chips=1, see deviation 1.
- **Screenshots looked at:**
  - Panel: Sudoku, Nonogram and Math Crossword on Classic and Dracula, at the default size and AX XXXL, on iPhone SE 2nd gen (375 pt, iOS 18.5, `56119D72`) and iPhone 17. No title truncates: "Math Crossword" wraps to two lines in the stacked header. No chip label hyphenates: at AX XXXL "Medium", "Extreme" and "15×15" each sit on one line in a single column.
  - Home: four pins on Classic and Dracula, at the default size and AX XXXL, on iPhone 17: a saved Sudoku Free Easy mode pin, a whole Nonogram pin with no save, a saved whole Minesweeper pin, and an unsaved Minesweeper Hard mode pin. Also the panel sheet raised from Home.
- **Mode pin versus whole-game pin at a glance:** they read differently. A mode pin's title names the mode ("Sudoku · Free · Easy", "Minesweeper · Hard"). A whole-game pin's title is the game alone, captioned "All modes" or "In progress". The weakest pair is a saved whole-game pin next to a saved mode pin of another game: both read "In progress", and only the title tells them apart. 20-12's walkthrough pin task is the real check (D-06).
- **Not run:** Home screenshots on iPhone SE (only the panel was shot there); a device run.
- **Push:** `feat/personal-home` pushed after Task 2.

## Decisions Made

See key-decisions in the front matter. The plan's four discretion calls were built as written and go to Gabe in 20-12: the whole-game pin face, the seventh pin, the captions, and Home taking `PinStore` as a prop. Three layout calls were made while building and go to him too: an adaptive panel grid, two Pinned columns at accessibility sizes, and dot binding in Pinned titles.

## Deviations from Plan

### Auto-fixed Issues

**1. [Structure] One chip builder serves both grids, so the `chips` gate reads 1, not 2 or more**
- **Found during:** Task 1
- **Issue:** The plan's gate counts `HomeModeChip(` call sites and expects one per grid. With the pin toggle added, the leaf grid and the difficulty grid became identical except for column count, which is now shared too.
- **Fix:** One `chipGrid(_:)` builds every leaf and difficulty chip through one `modeChip(_:route:)`, which calls `HomeModeChip(`. Every chip in both grids is a `HomeModeChip`, so the gate's intent holds. Splitting the builder only to raise the count would duplicate code.
- **Commit:** `19a017e`

**2. [Rule 1 - Layout] Leaf grid is adaptive (two columns on iPhone), not three**
- **Found during:** Task 1
- **Issue:** Three columns on a 375 pt screen leave about 54 pt per mode name once the 44 pt pin toggle is in, too little for "Medium" or "Unlimited".
- **Fix:** `GridItem(.adaptive(minimum: 140))` for both grids, and one column at accessibility sizes.
- **Commit:** `19a017e`

**3. [Rule 1 - Layout] Pinned uses two columns at accessibility sizes, and its titles bind the middle dot**
- **Found during:** Task 2, in the AX XXXL screenshots
- **Issue:** In three columns, "Minesweeper" and "Nonogram" hyphenated, and long titles began a line with "·".
- **Fix:** Two columns when `dynamicTypeSize.isAccessibilitySize`; `HomePinnedSection.wrappable` replaces " · " with a no-break space before the dot. Seen fixed in the rerun's screenshots.
- **Commit:** `a88dd1f`

**4. [Structure] UI tests live in two extension files**
- `PersonalHomeTests.swift` would have passed 400 lines. The new tests are `extension PersonalHomeTests` in `PersonalHomeTests+Pins.swift` and `+Pinned.swift`, so the plan's test names (`PersonalHomeTests/<test>`) still run. The shared helpers in the main file went from `private` to internal. Two screenshot tests were added beyond the plan: `testPanelLooksOnPresetsAndSizes` and `testPinnedLooksOnPresets`.
- **Commits:** `19a017e`, `a88dd1f`

**5. [Process] TDD order**
- Task 2's unit tests were written before `HomeContent.pinned`, but they were not run red first: the first run was after the implementation, and it passed. Every behavior in the plan's list is a test.

**Total deviations:** 3 layout or structure fixes, 1 test-file structure change, 1 process note. **Impact:** no change to behavior or stored data. The layout changes are what kept text from truncating or hyphenating.

## Issues Encountered

- Logged to `deferred-items.md` for 20-12: Continue titles (20-06) still start a line with "· Easy" at AX XXXL, and even Pinned breaks "Minesweeper · Hard" before its dot when the whole unit cannot fit. The panel's "Pin game" and "Stats" use the game's accent as text, and Math Crossword's purple on Dracula is low contrast. That matches the 1.6 Stats link but has not been measured.
- The Library panel's header face and the 96 pt strip tile can differ for the same game (Math Crossword): at 64 pt the 8 pt glyph floor drops the equation glyphs. This follows the face rule (19.2) and is not a bug.
- `Localizable.xcstrings` was not rewritten by command-line builds, as in 20-01 to 20-07. The new strings resolve to their English keys.

## Known Stubs

None. Pinned pieces that show an opening show frame 0 until playback arrives in 20-10, as the plan states.

## Next Phase Readiness

Ready for 20-09. It can add the long-press menus to `HomePinnedSection` and the Library tiles, and the Edit state on Pinned, using `PinStore.move(from:to:)`. Note from 20-07: `move` leaves the pin at index `to`.

## Self-Check: PASSED

- FOUND: HomeModeChip.swift, HomePinnedSection.swift, PersonalHomeTests+Pins.swift, PersonalHomeTests+Pinned.swift
- DELETED as planned: GameIconView.swift
- FOUND: 19a017e, a88dd1f (ancestors of HEAD)
- Commit count measured from the ledger: 2 (`48f8b7c..a88dd1f`)
