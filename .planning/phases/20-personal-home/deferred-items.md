# Phase 20 deferred items

Out-of-scope findings logged while executing plans. Each names who found it, the evidence, and a suggested owner.

## gamekitUITests/testSyncManagementRowsSurviveOrphanedKeychainUserID fails in Debug (pre-existing)

- Found during: 20-02 Task 2, per-class run of `gamekitUITests` on iPhone 17 (iOS 27.2).
- Failure: `gamekitUITests.swift` `XCTAssertTrue(signOut.isHittable)` after the two blind `app.swipeUp()` calls.
- Cause: the Settings sheet now scrolls to its bottom in two swipes, which carries the Sync rows ("Sign out of iCloud", "Delete account and iCloud data", frames y 39 to 128) up under the sheet's navigation bar. The Debug-only "Debug · Face gallery" section added in 19.2-07 (`fa1000c`, 2026-11-30) lengthened Settings. Release has no such section.
- Proof it predates Phase 20: the same test at `19a7b5e` (the commit before 20-01, run from a throwaway worktree) fails on the same assertion.
- Not caused by the tab root: Settings is a sheet, so the tab bar does not overlap it (screenshot and element tree from the 20-02 diagnostic run).
- Suggested fix (test only, does not change what it checks): scroll until `signOut.isHittable`, bounded, instead of two fixed swipes; or swipe once. Owner: whichever Phase 20 plan next touches Settings (20-03 moves Profile and Settings to the root).
- Resolved in 20-03: the test now swipes slowly, one at a time, until both rows are hittable (at most six), and opens Profile from Home. Passed alone on iPhone 17 (iOS 27.2).

## Sudoku's won card still says "Back to the drawer" (visible copy)

- Found during: 20-03 Task 2, while changing the back control's VoiceOver label to "Back".
- Where: `Games/Sudoku/SudokuEndStateCard.swift:79`, the secondary button on the won card (`sudoku.endCard.secondary`), asserted by `PiecesSudokuTests.swift:129`.
- Why it matters: with two tabs, that button returns to whichever tab launched the game, so "the drawer" is untrue when Sudoku was resumed from Home. It is visible copy, not the toolbar's accessibility label 20-03 owns, and D-18 (the end of a game offers the next game) reworks this card's secondary action anyway.
- Suggested owner: the plan that reworks the end-state card for D-18, or 20-12 for Gabe's call on the wording ("Back", "Done", or the tab's name).
- **Resolved 2026-12-06 in 20-13** (`f8b3543`): Gabe picked "Back". The card's button says Back; `PiecesSudokuTests` finds it by identifier, since the toolbar's back control is also Back.

## Word Grid's in-game mode switch removes the destination mode's save (pre-existing, data safety)

- Found during: 20-05 Task 1, reading `WordGridViewModel.setMode` to write the "a mode switch keeps asking" test.
- Where: `Games/Words/WordGrid/WordGridViewModel.swift`, `setMode(_:)` sets `mode = newMode` and then calls `restart()`, whose `clearSave()` removes `WordGridSaveState.key(mode: newMode)`; the `loadPendingSave()` that follows finds nothing. Switching in game to a mode that holds an unfinished board deletes that board without asking. `restart()` also leaves `pendingSaveState` as it was, so a prompt raised earlier can still show the old save.
- Why it matters: CLAUDE.md §1 says never delete user data automatically, and from 20-05 on Continue offers Word Grid saves, so the loss is easier to notice. Five Letter's `setMode` resets its state without clearing a save and rereads the slot. Follow that shape.
- Not caused by Phase 20: the code is unchanged since 1.6. 20-05 adds only `entry` to `init`. The 20-05 test asserts only what holds today: the prompt keeps asking and nothing is restored.
- Suggested fix (small, its own `fix/` commit with a test): in `setMode`, reset the board the way `restart()` does but without `clearSave()`, set `pendingSaveState = nil`, then `loadPendingSave()`. Owner: Gabe's call. It could ride with 20-12 or be a hotfix on the line.
- **Resolved 2026-12-02** on `feat/personal-home`, shipping with 2.0 (Gabe chose no 1.6.1 hotfix). `setMode` now resets the board through a private `resetBoard()` without `clearSave()`, clears `pendingSaveState`, then rereads the slot. New test `wordGridModeSwitchKeepsDestinationSave` failed on the old code and passes; `wordGridAskAndModeSwitch` now also asserts the stored bytes survive (it had passed only because the stale pending save was never cleared).

## MathCrosswordJourneyTests depends on the Easy save left by earlier runs (pre-existing, test only)

- Found during: 20-05 Task 2, running `MathCrosswordJourneyTests` with the new Home test on iPhone 17 (iOS 27.2).
- Failure: `testHintResumeUndoAndComplete` at `MathCrosswordJourneyTests.swift:35`, where "Show the numbers" is not found. The element tree showed the Easy board resumed with 12 in a blank, "part of a conflicting board", so the hint card offered no "Show the numbers".
- Cause: `openMath` taps Continue on whatever Easy save the simulator holds. `testManualPlacementEraseAndUndo` places an arbitrary bank tile and leaves it saved, and it runs after `testHintResumeUndoAndComplete` alphabetically. The next run's hint test therefore resumes a board whose placed tile can conflict. Library entry uses `.ask`, and the board on screen is the old save, so the 20-05 change is not involved.
- Suggested fix (test only): in `openMath`, tap "New puzzle" instead of Continue when the prompt appears, as `PersonalHomeTests/testContinueResumesMathCrosswordWithoutPrompt` now does. Owner: the next plan that touches Math Crossword UI tests.

## Home piece titles wrap before the middle dot, and the panel's Pin game reads dim on Dracula (found in 20-08)

- Found during: 20-08 Task 2, Home screenshots on iPhone 17 (iOS 27.2), Classic and Dracula, default text size and AX XXXL.
- Continue (20-06): at AX XXXL, "Solitaire · Easy" and "FreeCell · Easy" wrap as "Solitaire" / "· Easy", starting a line with the dot. Pinned binds each " · " to the word before it (`HomePinnedSection.wrappable`); Continue and the lead were not changed in 20-08 because they belong to 20-06's files and their sizes are settled in 20-12. Even Pinned breaks "Minesweeper · Hard" as "Minesweeper" / "· Hard" in a two-column row at AX XXXL, because the whole unit does not fit.
- The mode panel's "Pin game" control and its "Stats" link use the game's accent color as text. On Dracula, Math Crossword's purple on the dark surface is low contrast (screenshot `panel-Math Crossword-dracula-xxxl`). Same treatment as the 1.6 Stats link; not measured against a contrast ratio.
- Suggested owner: 20-12, with the arrangement and sizes Gabe settles on device.
- **Resolved 2026-12-06 in 20-13** (`f8b3543`): titles and captions on Home break only between their " · " parts and drop the dot at a break (`HomePieceTitle`), for the lead, Continue and pins; pins show the game on one line with the mode as the caption. The panel's Pin game and Stats text use `textPrimary`; only the glyph keeps the game's color. Checked in screenshots on Classic and Dracula, default and AX XXXL, iPhone 17 and SE.

## Long-press menu titles wrap before the middle dot (found in 20-09)

- Found during: 20-09 Task 2, menu screenshots on iPhone 17 (iOS 27.2), Classic and Dracula (`menu-home-lead-*`).
- What: the menu item "Pin Sudoku · Free · Easy" wraps as "Pin Sudoku · Free" / "· Easy", starting its second line with the dot. Same family as the 20-08 item above. Binding the dot with a no-break space would change the item's accessibility name, which the UI tests and VoiceOver users match on, so it was left alone.
- Suggested owner: 20-12, with the other title-wrapping calls.
- **Still open after 20-13.** Gabe's fix 3 was built for Home's own titles; the system context menu draws its items itself, and binding the dot would change the item's accessibility name, which VoiceOver users and the UI tests match on. Suggested owner: a later polish pass, if Gabe wants the menu item shortened (for example "Pin this mode").
