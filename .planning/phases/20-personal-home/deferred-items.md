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
