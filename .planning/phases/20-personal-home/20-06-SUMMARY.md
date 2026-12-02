---
phase: 20-personal-home
plan: 06
subsystem: home, save-slots
status: complete
tags: [home, continue, see-all, snapshot, signpost, library]
requires:
  - phase: 20-05
    provides: all 32 slots carry a route; every saving game resumes from Home with entry .resume
  - phase: 20-03
    provides: root-owned sheets, shared chrome, Library tab
provides:
  - SavedGamesSnapshot, SaveSlotCatalog.snapshot(pinned:continueLimit:), the root-owned SavedGames store
  - AppLog.signposter, the interval savedGames.scan and the event home.firstContent
  - HomeContent as an Equatable struct with make(snapshot:), continueShown 3, continueReadLimit 4, title(for:)
  - GridFaces.apply(saved:) and gridFaces(_:isVisible:)
  - HomeContinueSection, SavedGamesView and SavedGamesRoute
  - Home's path as NavigationPath; HomeView takes savedGames and openSavedGames
affects: [20-08 pins (rescan pinned routes), 20-10 Home faces, 20-11 fixtures, 20-12 review with Gabe, 20-14 cold-start timing]
actuals:
  tokens: 14854
  tasks: 2
  commits: 2
plan_head_before: 7ee7d06ba5942377c8ba27b028bce44dd348ede7
plan_head_after: f959f321c1eb421c39cce14caff545471ced424d
tech-stack:
  added: []
  patterns:
    - "One read-only snapshot per rescan, owned at the root and handed to both tabs as a prop; tabs hold no scan of their own"
    - "A rescan writes an observable property only when its value changed (tested with withObservationTracking)"
    - "See all's full list lives on SavedGames only while the list is on screen (loadAll on appear, releaseAll on disappear)"
key-files:
  created:
    - gamekit/gamekit/Core/SavedGames.swift
    - gamekit/gamekit/Screens/HomeContinueSection.swift
    - gamekit/gamekit/Screens/SavedGamesView.swift
    - gamekit/gamekitTests/Core/SaveSlotCatalogSnapshotTests.swift
  modified:
    - gamekit/gamekit/Core/SaveSlotCatalog.swift
    - gamekit/gamekit/Core/AppLog.swift
    - gamekit/gamekit/Core/HomeContent.swift
    - gamekit/gamekit/Screens/GridFaces.swift
    - gamekit/gamekit/Screens/RootTabView.swift
    - gamekit/gamekit/Screens/LibraryView.swift
    - gamekit/gamekit/Screens/HomeView.swift
    - DESIGN.md
    - gamekit/gamekitTests/Core/SaveSlotCatalogTests.swift
    - gamekit/gamekitTests/Core/FacePlaybackTests.swift
    - gamekit/gamekitTests/Core/HomeContentTests.swift
    - gamekit/gamekitUITests/PersonalHomeTests.swift
key-decisions:
  - "SavedGamesSnapshot and SavedFace are main-actor isolated (not nonisolated): GameRoute's Equatable conformance is main-actor isolated, and every reader runs on the main actor"
  - "See all's list reloads on every appearance and is released on disappearance, so Back from a game launched from it and a tab switch after Reset stats both show current saves"
  - "Working sizes: lead piece 120 pt (unchanged from 20-01), Continue pieces 88 pt, See all rows 44 pt regular pieces; settled with Gabe in 20-12"
requirements-completed: [HOME-20]
coverage:
  - id: D1
    description: "One snapshot per rescan: one header pass, each slot read in full at most once, newestByGame and newest equal newestFaceByGame() and resumable(limit: 4); pinned routes resolve to their slot (two FreeCell routes share one read); a missing or broken pinned slot is absent and keeps its bytes; ties keep ascending key"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekitTests/SaveSlotCatalogTests (snapshotEmpty, snapshotOneSudoku, snapshotMatchesTheTwoReads, snapshotPinnedMissingOrBroken, snapshotTwoFreeCellPins, snapshotKeepsTieBreak)"
        status: pass
    human_judgment: false
  - id: D2
    description: "All 32 slots filled plus six pins on the six oldest slots: no slot read twice, at most 19 full reads, under 0.25 s. Measured: 17 reads, 5.5 ms (iPhone 17 simulator, Debug)"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekitTests/SaveSlotCatalogTests/snapshotAllSlotsWithSixPins"
        status: pass
    human_judgment: false
  - id: D3
    description: "Idempotency: two snapshots over unchanged defaults are equal and every slot's bytes are unchanged; a second SavedGames.rescan with no change fires no observation; loadAll / rescan / releaseAll keep the See all list current"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekitTests/SaveSlotCatalogTests (snapshotIsIdempotentAndReadOnly, savedGamesRescanIsQuiet, savedGamesAllList)"
        status: pass
    human_judgment: false
  - id: D4
    description: "Library's tiles still show saved faces, take turns playing, and clear after Reset stats, now fed by the root's rescan on sheet close"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekitTests/FacePlaybackTests/rescanInterleavedWithTicks (ported to apply(saved:))"
        status: pass
      - kind: automated_ui
        ref: "gamekitUITests/MiniBoardFaceTests (5), MiniBoardFaceMatrixTests/testResetStatsClearsSavedFaces"
        status: pass
    human_judgment: false
  - id: D5
    description: "HomeContent.make: empty, one, three, four saves; Math Crossword leads; no Stack or Snake; routeless skipped; ties kept"
    requirement: HOME-20
    verification:
      - kind: unit
        ref: "gamekitTests/HomeContentTests (makeEmpty, makeOneSave, makeThreeSaves, makeFourSaves, makeMathCrosswordLeads, makeSkipsRouteless, makeKeepsTieOrder)"
        status: pass
    human_judgment: false
  - id: D6
    description: "Home leads with Sudoku, Continue shows Solitaire and FreeCell, See all lists five saves; a row resumes Merge with no prompt; Back returns to the list, then Home"
    requirement: HOME-20
    verification:
      - kind: automated_ui
        ref: "gamekitUITests/PersonalHomeTests/testContinueShowsTheNextSavesAndSeeAll (iPhone 17, iOS 27.2)"
        status: pass
    human_judgment: false
  - id: D7
    description: "Saves cleared from the Library tab while See all is open on Home: the list shows its empty state, Continue and See all are gone, the lead is the first game (Classic and Dracula)"
    requirement: HOME-20
    verification:
      - kind: automated_ui
        ref: "gamekitUITests/PersonalHomeTests/testSeeAllShowsItsEmptyStateAfterReset"
        status: pass
    human_judgment: false
  - id: D8
    description: "Home and See all look right on Classic and Dracula"
    requirement: HOME-20
    verification:
      - kind: screenshot
        ref: "PersonalHomeTests attachments home-continue-classic, home-continue-dracula, see-all-classic, see-all-dracula, see-all-empty-classic, see-all-empty-dracula, looked at"
        status: pass
    human_judgment: true
    rationale: "Sizes and arrangement are working values; Gabe settles them on device in 20-12"
  - id: D9
    description: "The savedGames.scan interval and home.firstContent event appear in a signpost log"
    verification: []
    human_judgment: true
    rationale: "Compiled and called on every rescan and first draw, but no run read the signpost stream; 20-14 reads it when timing cold start"
duration: 28min
completed: 2026-12-02
---

# Phase 20 Plan 06: Continue on Home, one snapshot for both tabs Summary

**Both tabs now read one root-owned, read-only snapshot per rescan (17 full reads and 5.5 ms with all 32 slots filled and six pins). Home leads with the newest save, Continue shows the next two as "Resume" pieces, and See all pushes the full list, which says "No unfinished games." when empty.**

## Performance

- Duration: about 28 min of wall time for the plan, most of it in two UI runs (7.3 min and 6.7 min)
- Tasks: 2/2
- Files: 16 (4 created, 12 modified)

## Accomplishments

- `SaveSlotCatalog.snapshot(pinned:continueLimit:)` makes one `headers()` pass and reads a slot in full only when it can still supply `newest` or a game's first face. Pinned routes reuse reads through a memo. `SavedGames` (Core/SavedGames.swift) wraps it in the `savedGames.scan` signpost interval and writes only what changed.
- `RootTabView` owns the one `SavedGames` and rescans it in five places: `.task` on the TabView, Home's path emptying, Library's path emptying, the sheet closing, and the scene becoming active. Home, Library and GridFaces no longer read slots on their own (ownScan=0, rootScan=5).
- Library feeds `GridFaces.apply(saved:)` from `snapshot.newestByGame`. The modifier keeps only playback and the DEBUG probe.
- Home draws nothing but its background until the first scan, so the first-game lead never flashes before a returning player's save. On its first content it emits `home.firstContent`.
- `HomeContent.make(snapshot:)` returns the lead, `continueRest` (the next two) and `showsSeeAll` (a fourth save exists). `HomeContinueSection` and `SavedGamesView` are props-only and show no timestamps, badges or remove controls.
- DESIGN.md §11 lists the See all empty-state copy and says Home itself has no empty state.

## Task Commits

1. Task 1: `da53f21` feat(20-06): one saved-games snapshot per rescan for both tabs
2. Task 2: `f959f32` feat(20-06): Continue on Home with See all and its empty state

## What was run

- Build: yes, through every test run below (iPhone 17, iOS 27.2, `E550B6B2`).
- Unit tests, Task 1: `SaveSlotCatalogTests`, `FacePlaybackTests`, `HomeContentTests`: 72 of 72 passed. Running `snapshotAllSlotsWithSixPins` alone gave the measurement: 17 reads, 0.0055 s.
- UI tests, Task 1: `MiniBoardFaceTests` (5), `MiniBoardFaceMatrixTests/testResetStatsClearsSavedFaces`, `PersonalHomeTests` (6): 12 of 12 passed.
- Unit tests, Task 2: `HomeContentTests`, `SaveSlotCatalogTests`: 65 of 65 passed.
- UI tests, Task 2, with the app uninstalled first: `PersonalHomeTests` (9, including the 3 new ones), `Release16ClosureTests/testSudoku`, `MiniBoardFaceMatrixTests/testResetStatsClearsSavedFaces`: 11 of 11 passed.
- Full unit suite `gamekitTests`: 814 passed, 0 failed, 1 skipped (the skip predates this plan), 815 total.
- Screenshots I looked at: Home with the `--screenshots` saves, the See all list, and the empty list, each on Classic (`classicMuted`, light) and Dracula (dark). All text was legible on both presets. Section spacing and the divider above See all look as intended. At 44 pt the list rows show the boards abstracted, the same as Library's 44 pt open strip.
- Grep gates: Task 1 gave ownScan=0 rootScan=5 writes=0 signpost=3 lib=209. Task 2 gave empty=1 design=1 first=2 home=146 stamps=0.
- Pushed `feat/personal-home` to origin.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Snapshot types are main-actor isolated, not `nonisolated`**
- Found during: Task 1 build
- Issue: `nonisolated struct SavedGamesSnapshot: Equatable` failed with "main actor-isolated conformance of 'GameRoute' to 'Equatable' cannot be used in nonisolated context". `SavedFace` hit the same error once it was marked `nonisolated`.
- Fix: both are plain (main-actor default) structs with `Equatable, Sendable`. Every reader, including the test suites, is on the main actor.
- Files: Core/SavedGames.swift, Core/SaveSlotCatalog.swift. Commit: da53f21.

**2. [Rule 3 - Blocking] Snapshot tests in a new extension file instead of SaveSlotCatalogTests.swift**
- Issue: SaveSlotCatalogTests.swift was 436 lines, and the snapshot tests would have taken it past the 500-line hook cap.
- Fix: `SaveSlotCatalogSnapshotTests.swift` is an extension of the same suite, so the `-only-testing:.../SaveSlotCatalogTests` filter still covers it. `AllSlotsFilled` is now internal rather than private, exposes its `defaults`, and its counting descriptors keep the real `opens` and `launchRoute` so pinned routes resolve. `SaveFixtures.swift` is unchanged.
- Commit: da53f21.

**3. [Rule 2 - Correctness] See all reloads on appear and releases on disappear**
- Issue: the plan releases the list on disappear only. `onDisappear` also fires when a game is pushed over the list and when the tab is switched, so Back would have returned to an empty list.
- Fix: `.onAppear { loadAll() }` beside `.onDisappear { releaseAll() }`. See all's tap still calls `loadAll()` before the push, as planned. The reset-while-open UI test exercises this path.
- Files: Screens/HomeView.swift. Commit: f959f32.

**4. [Rule 3] `openSavedGames` prop and `HomeContent.title(for:)`**
- HomeView only had `launch: (GameLaunch) -> Void`, so the root now passes `openSavedGames`, which appends `SavedGamesRoute()` to Home's `NavigationPath`.
- The mode-title helper moved from a private static on HomeView to `HomeContent.title(for:)`, because three views use it.
- HomeView keeps its `isAtRoot` prop even though it no longer reads it: 20-10 uses it.

**5. Localizable.xcstrings not changed**
- The command-line builds did not rewrite the catalog. Like 20-01 to 20-05 (for example "A good place to start" has no entry), the new keys are left for Xcode's catalog sync. They are "Continue", "See all", "See all unfinished games", "Unfinished games", "No unfinished games." and "Anything you leave mid-play will wait here." The English strings render from their keys, as the screenshots show.

## Notes for later plans

- 20-08: pass `pinned:` to every `savedGames.rescan` in RootTabView (five call sites). `snapshot.pinned` is keyed by route.
- 20-14: the `savedGames.scan` interval and the `home.firstContent` event are on the `storage` category of subsystem `com.lauterstar.gamekit`.
- Prohibitions held: no control hides or removes a Continue entry, and no timestamp, badge, count or dot appears (stamps=0; checked by reading the code and the screenshots).

## Self-Check: PASSED

- Files: SavedGames.swift, HomeContinueSection.swift, SavedGamesView.swift and SaveSlotCatalogSnapshotTests.swift all exist.
- Commits: da53f21 and f959f32 are ancestors of HEAD.
