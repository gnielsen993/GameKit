# Phase 20 deferred items

Out-of-scope findings logged while executing plans. Each names who found it, the evidence, and a suggested owner.

## gamekitUITests/testSyncManagementRowsSurviveOrphanedKeychainUserID fails in Debug (pre-existing)

- Found during: 20-02 Task 2, per-class run of `gamekitUITests` on iPhone 17 (iOS 27.2).
- Failure: `gamekitUITests.swift` `XCTAssertTrue(signOut.isHittable)` after the two blind `app.swipeUp()` calls.
- Cause: the Settings sheet now scrolls to its bottom in two swipes, which carries the Sync rows ("Sign out of iCloud", "Delete account and iCloud data", frames y 39 to 128) up under the sheet's navigation bar. The Debug-only "Debug · Face gallery" section added in 19.2-07 (`fa1000c`, 2026-11-30) lengthened Settings. Release has no such section.
- Proof it predates Phase 20: the same test at `19a7b5e` (the commit before 20-01, run from a throwaway worktree) fails on the same assertion.
- Not caused by the tab root: Settings is a sheet, so the tab bar does not overlap it (screenshot and element tree from the 20-02 diagnostic run).
- Suggested fix (test only, does not change what it checks): scroll until `signOut.isHittable`, bounded, instead of two fixed swipes; or swipe once. Owner: whichever Phase 20 plan next touches Settings (20-03 moves Profile and Settings to the root).
