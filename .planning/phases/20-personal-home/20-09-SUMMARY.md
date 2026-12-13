---
phase: 20-personal-home
plan: 09
subsystem: pins, home, library
status: complete
tags: [pins, home, pinned, edit-state, drag, context-menu, accessibility, voiceover]
requires:
  - phase: 20-07
    provides: PinStore (pin, unpin, move(from:to:) leaving the pin AT `to`, contains, isFull), PinID, --reset-pins
  - phase: 20-08
    provides: HomePinnedSection, PinnedPiece, HomeContent.pinned, HomePiece, HomeGameTile, panel pin controls
provides:
  - PinReorder.targetIndex(from:translation:cellSize:columns:count:) (pure, tested)
  - Edit state on Pinned (isEditing, onToggleEdit, onRemove, onMove on HomePinnedSection; isEditingPins and isEditing in HomeView)
  - PieceAction, PieceAction.pinToggle(_:pinTitle:unpinTitle:store:), View.pieceActions(_:radius:)
  - actions prop on HomePiece, HomeGameTile, HomeContinueSection, HomePinnedSection
  - VoiceOver actions Move earlier, Move later, Remove pin, Unpin, Pin game, Unpin game, Pin/Unpin <mode>
affects: [20-10 playback keys on HomeView.isEditing, 20-11 fixture states, 20-12 review with Gabe]
actuals:
  tokens: 9900
  tasks: 2
  commits: 2
plan_head_before: bbc8ac7b63df27214e314a7fe89dc87258457eac
plan_head_after: 5de53eb38b7441f73f246c6af61c770ff9a60933
tech-stack:
  added: []
  patterns:
    - "Custom DragGesture(minimumDistance: 0, coordinateSpace: .global) as a highPriorityGesture masked off outside Edit; a GestureState flag notices a cancelled drag; only onEnded writes"
    - "Drop index from PinReorder is the final index, which PinStore.move expects as is; no insertion-offset conversion"
    - "One PieceAction list feeds both the context menu and accessibilityActions; disabled items show their reason in the menu and are left out for VoiceOver"
    - "Context menu preview shaped with .contentShape(.contextMenuPreview, RoundedRectangle(radius token))"
key-files:
  created:
    - gamekit/gamekit/Core/PinReorder.swift
    - gamekit/gamekitTests/Core/PinReorderTests.swift
    - gamekit/gamekitUITests/PersonalHomeTests+Edit.swift
    - gamekit/gamekitUITests/PersonalHomeTests+Menus.swift
  modified:
    - gamekit/gamekit/Screens/HomePinnedSection.swift
    - gamekit/gamekit/Screens/HomeView.swift
    - gamekit/gamekit/Screens/HomePiece.swift
    - gamekit/gamekit/Screens/HomeGameTile.swift
    - gamekit/gamekit/Screens/HomeContinueSection.swift
    - gamekit/gamekit/Screens/LibraryView.swift
key-decisions:
  - "One custom drag on every supported system (research Open Question 4): it passed the touch spike on iPhone 17 (iOS 27.2) and iPhone SE (iOS 18.5), so the stop condition did not apply"
  - "In Edit the drag starts on touch (minimum distance 0), so a touch that starts on a pin moves the pin and never scrolls the page; the page still scrolls from anywhere else"
  - "The remove control is neutral (surfaceElevated circle, textPrimary minus, border hairline), not red: it removes a shortcut, never a game (D-20). Shown to Gabe in 20-12"
  - "Move earlier and Move later are omitted at the ends rather than present and doing nothing"
  - "The drop haptic (.selection) fires only when a drop changed the order, gated on hapticsEnabled through sensoryFeedback's condition closure, so flipping the setting never fires it"
  - "A mode-less save (no modeKey) pins its whole game from the Continue menu"
requirements-completed: [HOME-20]
coverage:
  - id: D1
    description: "PinReorder.targetIndex: no movement keeps the index; one cell right or down moves one place or one row; under half a cell stays, over half moves; clamps past either end; one pin stays; zero cell size keeps the index; a drop down and up fed to PinStore.move lands where the index says"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekit/gamekitTests/Core/PinReorderTests.swift (7 tests); PinStoreTests (11) in the same run, 18 of 18"
        status: pass
    human_judgment: false
  - id: D2
    description: "Edit: dragging the first pin onto the third reorders to Merge, Sudoku, Minesweeper with no long press and no page scroll, and the order survives a relaunch, on iPhone 17 (iOS 27.2) and iPhone SE 2nd gen (iOS 18.5)"
    requirement: HOME-20
    verification:
      - kind: automated_ui
        ref: "gamekit/gamekitUITests/PersonalHomeTests+Edit.swift#testEditReordersPinsByDragging (iPhone 17 E550B6B2; iPhone SE 56119D72, run after both tasks)"
        status: pass
    human_judgment: false
  - id: D3
    description: "Removing the last pin in Edit removes the Pinned section and leaves Edit; a pin does not launch in Edit"
    requirement: HOME-20
    verification:
      - kind: automated_ui
        ref: "gamekit/gamekitUITests/PersonalHomeTests+Edit.swift#testEditRemovesPinsAndLeavesWhenEmpty, #testPinsDoNotLaunchInEdit"
        status: pass
    human_judgment: false
  - id: D4
    description: "Long-press menus: a Library tile pins its whole game (Stack, which then launches directly); the Continue lead pins its mode and the pin shows In progress; the pin's menu unpins it and the save still leads; no menu and no lift in Edit"
    requirement: HOME-20
    verification:
      - kind: automated_ui
        ref: "gamekit/gamekitUITests/PersonalHomeTests+Menus.swift#testLibraryTileMenuPinsStack, #testContinuePieceMenuPinsItsMode, #testNoMenusInEdit"
        status: pass
    human_judgment: false
  - id: D5
    description: "Regressions: all 24 PersonalHomeTests, MiniBoardFaceTests/testEveryGameTileIsAButtonNamedByItsTitle, Release16ClosureTests/testStack and testSnake; full unit suite"
    requirement: HOME-20
    verification:
      - kind: automated_ui
        ref: "27 of 27 on iPhone 17 after Task 2"
        status: pass
      - kind: unit
        ref: "-only-testing:gamekitTests: 854 cases, 853 passed, 0 failed, 1 skipped (xcresult)"
        status: pass
    human_judgment: false
  - id: D6
    description: "VoiceOver lists Unpin, Move earlier, Move later and Remove pin on a pin and Pin game or Unpin game on a Library tile, and Move earlier changes the order with the position announced"
    requirement: HOME-20
    verification: []
    human_judgment: true
    rationale: "XCUITest cannot invoke named accessibility actions, and the Accessibility Inspector check in the plan was not run by this executor"
  - id: D7
    description: "The menu's lifted preview keeps the piece's shape and corner radius on Classic and Dracula; the Edit state reads on both presets"
    requirement: HOME-20
    verification:
      - kind: other
        ref: "screenshots menu-home-lead-{classic,dracula}, menu-library-tile-{classic,dracula} (testMenuPreviewLooksOnPresets); home-pinned-edit-{classic,dracula} (testPinnedEditLooksOnPresets); home-pinned-edit and home-pinned-after-drag on iPhone 17 and iPhone SE"
        status: pass
    human_judgment: true
    rationale: "A visual judgment made from screenshots"
  - id: D8
    description: "A quick tap visibly sinks a Library tile and a Home piece (research A9)"
    verification:
      - kind: other
        ref: "simctl recordVideo during a temporary probe test, frames at 1/60 s: the Sudoku Library tile's face sinks for about 4 frames before the panel opens; on the Home lead the push begins within one frame of the tap and no sink is visible"
        status: unknown
    human_judgment: true
    rationale: "Library tile confirmed in the simulator; the Home piece could not be observed because navigation hides it. 20-12 confirms on device"
  - id: D9
    description: "No menu item or Edit control touches a saved game; Remove pin and Unpin remove a shortcut only"
    verification:
      - kind: other
        ref: "code reading plus grep: the new action paths call only PinStore.pin, unpin and move; no resetAll, clearSave or SaveSlot write in the changed files; testContinuePieceMenuPinsItsMode asserts the save still leads after Unpin"
        status: pass
    human_judgment: true
    rationale: "Prohibition verified by judgment per the plan"
duration: 136min
completed: 2026-12-02
---

# Phase 20 Plan 09: Edit, drag and long-press pinning Summary

**Pinned now has Edit and Done. In Edit, a pin drags into a new place with no long press, using a custom `DragGesture` and tested `PinReorder` math. A neutral 44 pt control removes a pin, and a pin does not launch. A long press on any game piece, on Home or in Library, opens a pin or unpin menu. VoiceOver offers the same actions, plus Move earlier, Move later and Remove pin on every pin. Stack and Snake can now be pinned from their Library tiles.**

## Performance

- **Duration:** 136 min (2026-12-02T19:42:03Z to 21:58:14Z). Most of it was UI runs. The full 27-test UI run took 27.5 min, and the quick-tap probe sat about 4 min on the known Debug CloudKit stall before its first tap.
- **Tasks:** 2, each committed once.
- **Files:** 4 created, 6 modified.

## Accomplishments

- `Core/PinReorder.swift`: Foundation and CoreGraphics only (`import SwiftUI` count 0). Its header names `reorderable()` and `reorderContainer(for:isEnabled:move:)` as the iOS 27 replacement.
- `HomePinnedSection`:
  - The header gains Edit and Done (44 pt target).
  - In Edit, each pin has a remove control on its top-leading corner, labelled "Remove pin, <title>".
  - The drag follows the finger, raises the pin above the others, and reorders on drop. The settle animates only when motion is on, and the drop plays a selection haptic only when haptics are on.
  - VoiceOver gets Move earlier and Move later (left out at the ends) and Remove pin, in Edit or not. A move posts "Moved to position N of M".
- `HomeView` owns `isEditingPins`, exposes `isEditing` for 20-10, and leaves Edit when the last pin goes.
- `PieceAction` and `pieceActions(_:radius:)` turn one action list into a context menu with a shaped preview and into VoiceOver actions:
  - Home: the resumed lead and Continue pieces offer Pin or Unpin for their mode, the first-game lead offers Pin game, and pins offer Unpin. None of these appear in Edit.
  - Library: every tile offers Pin game or Unpin game. At six pins the adding item is disabled with "Six pins is the most".

## Task Commits

1. **Task 1: Edit, drag and remove on Pinned, with VoiceOver moves** - `9713b0e` (feat)
2. **Task 2: Long-press menus and matching VoiceOver actions on Home pieces and Library tiles** - `5de53eb` (feat)

## Verification

- **Unit:** the new `PinReorderTests` first ran red: the build failed with "cannot find 'PinReorder' in scope". They then passed with `PinStoreTests`, 18 of 18. Full suite from the xcresult: 854 cases, 853 passed, 0 failed, 1 skipped (847 before plus 7 new).
- **UI, Task 1 (iPhone 17, iOS 27.2):** the three plan tests passed (3 of 3). `testPinnedEditLooksOnPresets` passed.
- **Drag spike, iPhone SE 2nd gen (iOS 18.5):**
  - `testEditReordersPinsByDragging` passed after Task 1, and again after Task 2 together with `testLibraryTileMenuPinsStack` (2 of 2).
  - The screenshots on both simulators show the order changed with the header in place, so the page did not scroll. The stop condition was not triggered.
- **UI, Task 2 (iPhone 17):** the plan's command, all `PersonalHomeTests` plus the tile, Stack and Snake regressions, ran 27 of 27, TEST SUCCEEDED.
  - The first run of the four menu tests had one failure, in `testMenuPreviewLooksOnPresets`, a screenshot test added beyond the plan. Tapping the status bar area did not close the menu. The test now relaunches between the two shots instead, and passed in the 27-test run.
- **Grep gates:** Task 1 `swiftui=0`, `named=0` (see deviation 1), with three `Button` actions in `accessibilityActions`. Task 2 `menus=2 a11y=2 preview=1 home=234 lib=236` (see deviation 2).
- **Screenshots looked at:**
  - Edit on iPhone 17 (Classic, Dracula) and iPhone SE (Classic): the remove controls are legible on both presets, and the drag results are as expected.
  - Menus on Classic and Dracula: the lifted preview keeps the piece's rounded shape, edge included, on the Home lead and on the Library tile.
  - Long press in Edit: no menu and no lift.
- **Quick tap (research A9):** recorded with `xcrun simctl io recordVideo` while a temporary probe test ran. The probe was deleted and never committed. Frames were extracted at 1/60 s.
  - Library: the Sudoku tile's face visibly sinks (its lower edge thins) for about 4 frames before the panel opens.
  - Home: the lead's push begins within one frame of the tap, so a sink could not be seen. Unconfirmed; 20-12 checks it on device.
- **Not run:** the Accessibility Inspector check of the named actions (human-check, D6). No device run.
- **Push:** `feat/personal-home` pushed after both tasks (`bbc8ac7..5de53eb`).

## Decisions Made

See key-decisions. The neutral remove control and the drag's touch-start behavior go to Gabe in 20-12. In Edit, a touch that starts on a pin moves the pin and does not scroll.

## Deviations from Plan

### Auto-fixed Issues

**1. [Gate] `accessibilityAction(named` count is 0 in HomePinnedSection, not 3 or more**
- **Found during:** Task 1
- **Issue:** The plan asks for the first and last move actions to be omitted at the ends. Separate `.accessibilityAction(named:)` modifiers cannot be added conditionally without wrapping the piece in an `if`, which changes its view identity on every move and breaks the settle animation.
- **Fix:** The three actions are `Button`s inside one `accessibilityActions { }` builder, which leaves them out at the ends. The gate's intent holds: three named actions exist, and the UI behavior is the plan's.
- **Commit:** `9713b0e`

**2. [Gate] One shared menu modifier, so `contextMenuPreview` counts 1, not 2**
- **Found during:** Task 2
- **Issue:** The plan's gate counts `.contextMenu` and `contextMenuPreview` once per file in `HomePiece.swift` and `HomeGameTile.swift`.
- **Fix:** `View.pieceActions(_:radius:)` in `HomePiece.swift` holds the menu and the preview shape once, and both pieces call it (`.pieceActions(` count 2, `accessibilityActions` count 2). The tile passes its own radius token (card at 64 pt and up, chip below). Same reasoning as 20-08's shared chip builder.
- **Commit:** `5de53eb`

**3. [Structure] UI tests live in extension files**
- `PersonalHomeTests.swift` is 296 lines, so the new tests are in `PersonalHomeTests+Edit.swift` and `+Menus.swift`, following 20-08. The plan's names still run as `PersonalHomeTests/<test>`.
- Added beyond the plan: `testPinnedEditLooksOnPresets`, `testMenuPreviewLooksOnPresets`, and the unit test `dropFeedsTheStore`. The last covers moving down and up through `PinStore.move`, as the prior-wave warning asked.
- **Commits:** `9713b0e`, `5de53eb`

**4. [Process] TDD only where the plan marks it**
- Task 1's math ran red before it was written. Task 2 is not TDD, so its UI tests were written with the code.

**Total deviations:** 2 gate-shape deviations, 1 test-file structure change, 1 process note. **Impact:** no change to behavior; every behavior the gates stand for exists and is tested.

## Issues Encountered

- Logged to `deferred-items.md` for 20-12: the menu item "Pin Sudoku · Free · Easy" wraps before its last dot. Binding the dot would change the item's accessibility name.
- `Localizable.xcstrings` was not rewritten by command-line builds, as in 20-01 to 20-08. The new strings resolve to their English keys.
- `simctl recordVideo` writes frames only when the screen changes, so the recording's timeline (160 s) is shorter than wall time (310 s). Events were found by frame differencing.

## Known Stubs

None.

## Next Phase Readiness

Ready for 20-10. Home exposes `isEditing`, which playback should key on so pieces in Edit do not self-play. Pieces take `actions:`, and 20-10 should keep passing them through.

## Self-Check: PASSED

- FOUND: PinReorder.swift, PinReorderTests.swift, PersonalHomeTests+Edit.swift, PersonalHomeTests+Menus.swift
- FOUND: 9713b0e, 5de53eb (ancestors of HEAD)
- Commit count measured from the ledger: 2 (`bbc8ac7..5de53eb`)
