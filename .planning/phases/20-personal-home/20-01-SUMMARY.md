---
phase: 20-personal-home
plan: 01
subsystem: navigation-root, home, save-resume
status: complete
tags: [home, library, tabview, resume, save-slots, tracer]
requires:
  - 19.2 mini-board faces (BoardFace, MiniBoardView, PieceButtonStyle, SaveSlotCatalog)
provides:
  - GameLaunch / SaveEntry route payload (Core/GameLaunch.swift)
  - GameRoute.kind, GameRoute.modeKey, GameDescriptor.modeLabel(for:)
  - SaveResumable protocol and consumePendingSave(_:) (Core/SaveResumable.swift)
  - SaveSlotDescriptor.opens / launchRoute / explicit init; make(...opens:launch:...); SavedFace.route
  - HomeLead, HomeContent.featuredRoute, HomeContent.lead(from:)
  - GameDestinationView(launch:) and View.gameDestinations()
  - AppTab and the two-stack TabView root
  - LibraryView (the 1.6 drawer as the Library tab)
  - HomeView (lead piece) and HomePiece
affects:
  - every existing grid-entering UI test class (waits for the old root; 20-02 moves them to Library)
tech-stack:
  added: []
  patterns:
    - "Route payload beside the route: GameLaunch(route:entry:), GameRoute untouched"
    - "Resume intent consumed in the game's existing .task right after the save read, same main-actor turn"
    - "One destination switch registered by both tabs through a View extension"
key-files:
  created:
    - gamekit/gamekit/Core/GameLaunch.swift
    - gamekit/gamekit/Core/SaveResumable.swift
    - gamekit/gamekit/Core/HomeContent.swift
    - gamekit/gamekit/Games/Sudoku/SudokuViewModel+Resume.swift
    - gamekit/gamekit/Screens/GameDestinationView.swift
    - gamekit/gamekit/Screens/LibraryView.swift
    - gamekit/gamekit/Screens/HomePiece.swift
    - gamekit/gamekitTests/Core/SaveResumableTests.swift
    - gamekit/gamekitTests/Core/HomeContentTests.swift
    - gamekit/gamekitUITests/PersonalHomeTests.swift
  modified:
    - gamekit/gamekit/Core/SaveSlotCatalog.swift
    - gamekit/gamekit/Core/GameRoute.swift
    - gamekit/gamekit/Games/Sudoku/SudokuGameView.swift
    - gamekit/gamekit/Games/Sudoku/SudokuFace.swift
    - gamekit/gamekit/Screens/RootTabView.swift
    - gamekit/gamekit/Screens/HomeView.swift
    - gamekit/gamekitTests/Core/SaveSlotCatalogTests.swift
key-decisions:
  - "Resume without asking is a GameLaunch payload (route + SaveEntry) plus a SaveResumable protocol whose consumePendingSave(.resume) runs the prompt's Continue action verbatim"
  - "A slot with no `launch` closure resumes through opens.first without decoding its bytes a second time; with `launch`, a decode failure gives nil"
  - "Home lead piece working size 120 pt; caption Resume / A good place to start; featured fallback Minesweeper Easy"
  - "Work committed on the 2.0 release line, not feat/personal-home (orchestrator instruction; branch creation was denied)"
requirements-completed: [HOME-20]
duration: 15 min
completed: 2026-12-01
commits: 1
plan_head_before: 19a7b5eef8bdd28c73d086aeb16658dde38a0bb6
plan_head_after: 9cfdc48dca104c8402ddbd05b8ee7dde6ef0b478
actuals:
  tokens: 19600
  tasks: 1
  commits: 1
coverage:
  - deliverable: "Cold launch opens on Home in a two-tab system bar"
    human_judgment: false
    verification:
      - kind: ui-test
        ref: "gamekitUITests/PersonalHomeTests#testColdLaunchOpensOnHome"
        status: pass
  - deliverable: "Saved Sudoku leads Home and resumes in one tap with no prompt and no tab bar; Back returns to Home"
    human_judgment: false
    verification:
      - kind: ui-test
        ref: "gamekitUITests/PersonalHomeTests#testContinueResumesSudokuWithoutPrompt"
        status: pass
  - deliverable: "Library chip on a saved mode still shows Resume puzzle?"
    human_judgment: false
    verification:
      - kind: ui-test
        ref: "gamekitUITests/PersonalHomeTests#testLibraryChipWithSaveStillAsks"
        status: pass
  - deliverable: "consumePendingSave semantics, slot routes, HomeContent.lead, modeKey, modeLabel"
    human_judgment: false
    verification:
      - kind: unit-test
        ref: "gamekitTests/SaveResumableTests, SaveSlotCatalogTests, HomeContentTests, FaceGalleryFixturesTests"
        status: pass
  - deliverable: "Home lead piece look and size"
    human_judgment: true
    rationale: "Working values; the arrangement and sizes are chosen with Gabe on device in 20-12"
---

# Phase 20 Plan 01: Personal Home tracer Summary

A saved Sudoku now resumes from a new Home tab in one tap with no prompt, through a two-tab `TabView` root (Home, Library) whose single `GameDestinationView` hides the tab bar in-game, while Library chips still show the game's own Resume or New prompt.

## Performance

- Duration: about 15 min (start 2026-12-01 19:38, end 19:53 local)
- Tasks: 1/1 (tracer)
- Files: 17 in the code commit (10 created, 7 modified; `HomeView.swift` was moved to `LibraryView.swift` and a new `HomeView.swift` written)

## Accomplishments

- `GameLaunch` / `SaveEntry` carry the resume intent beside the route; `GameRoute` cases and `GameDescriptor.all` literals are unchanged.
- `SaveResumable.consumePendingSave(.resume)` runs the dialog's Continue action; Sudoku conforms in a one-line file, and `SudokuGameView` calls it right after `attachGameStats` in its existing `.task`. `SudokuViewModel.swift` and the other four capped view models have no diff against PB.
- Save slots know their route: `SaveSlotDescriptor.opens` and `launchRoute`, `SavedFace.route`, Sudoku's eight slots filled. The catalog still holds no write call (grep gate `writes=0`).
- `HomeContent.lead(from:)` picks the first save with a route, else Minesweeper Easy.
- Root: `TabView(selection:)` with `@State selection = .home` (never persisted), one `NavigationStack` per tab over `[GameLaunch]`, both registering `.gameDestinations()`. Outer `Group` keeps `.tint`, `.animation`, both `.onChange` modifiers and the intro branch.
- `LibraryView` is the drawer without its stack, path or switch (366 lines); chips launch with `.ask`; faces pause when the tab is not selected.
- `HomeView` shows one `HomePiece` (120 pt, `PieceButtonStyle` `.large`, `MiniBoardView`), rescanned on `.task`, on returning to root and on `.active`.

## Verification (what was actually run)

- Build: `xcodebuild ... -quiet build` on iPhone 17 (iOS 27.2) passed, no warnings in the new files.
- Unit suites: `SaveResumableTests`, `SaveSlotCatalogTests`, `HomeContentTests`, `FaceGalleryFixturesTests`: `** TEST SUCCEEDED **`, 38 test cases passed, 0 failed.
- Full unit suite (`-only-testing:gamekitTests`): exit 0, 1709 passing test cases, 0 failures.
- UI: `PersonalHomeTests` on iPhone 17, `-parallel-testing-enabled NO`: `Executed 3 tests, with 0 failures (0 unexpected) in 138.810 (138.815) seconds`, `** TEST SUCCEEDED **`.
- Screenshots looked at: Home with the resume piece (Classic light, from the UI run), the resumed Sudoku board with no prompt and no tab bar, the Library tab with all eleven games and Upcoming, and Home on Dracula dark (simulator launch with `-designkit.theme.preset dracula -designkit.theme.mode dark --screenshots`). The piece, caption and title are legible on both; the tab bar picks up the accent on both.
- Plan grep gate: `tabs=1 dest=1 switchLeft=0 consume=1 lib=366 writes=0 capped=0`. Acceptance greps: no SwiftUI import in `GameLaunch.swift` or `HomeContent.swift`; one `toolbar(.hidden, for: .tabBar)`; no `toolbarVisibility`; no `Tab(` in `RootTabView.swift`.
- The existing grid-entering UI classes were not run, as the plan directs (20-02).

## Interface notes

- All names match "Interfaces this plan creates". One addition: `SavedFace` has an explicit `init(slot:face:route: GameRoute? = nil)`, so existing call shapes keep compiling.
- `make(...launch:)`: with no `launch` closure, `launchRoute` returns `opens.first` without decoding; with one, it decodes and returns nil on failure. Both are total (T-20-02).
- Lead piece size used: 120 pt.
- Featured accessibility text is "Play " plus the mode label (the plan named only the resume text).

## Deviations from Plan

**1. [Orchestrator instruction] Committed on `2.0`, not `feat/personal-home`**
- Found during: setup
- Issue: the plan creates `feat/personal-home` from `2.0` (CLAUDE.md §8.18, root-navigation change). The orchestrator's dispatch said to stay on `2.0`, and the `git checkout -b feat/personal-home` command was denied by the permission classifier.
- Fix: all work committed on `2.0`. Later plans in this phase say `git checkout feat/personal-home`; that branch does not exist. Gabe or the orchestrator should decide whether to cut it now from `9cfdc48` (and reset `2.0`), or keep the phase on `2.0`.
- Commit: 9cfdc48

**2. [Rule 3 - minor] `SaveSlotCatalogTests.swift` grew to 436 lines**
- The new route tests sit in an extension in the same file, as the plan names it. Under the 500-line hard cap; the hook passed.

**3. Git records the move as a rewrite, not a rename**
- `git mv` then writing a new `HomeView.swift` at the old path makes git show `HomeView.swift` modified and `LibraryView.swift` added. `git log --follow` on `LibraryView.swift` will not trace back to the drawer's history; `git log -- gamekit/gamekit/Screens/HomeView.swift` before 9cfdc48 holds it.

**Total deviations:** 3 (1 orchestrator-driven branch change, 2 minor). **Impact:** code and behavior as planned; only the branch differs.

## Known Stubs

None that block the goal. Home shows only the lead piece by design (D-21); Continue, Pinned and suggestions arrive in 20-06, 20-08 and 20-10. Home has no toolbar (Video Mode, profile menu) until 20-03 moves them to the root; they remain on the Library tab.

## Issues Encountered

- A Debug launch after a simulator cold boot sat on the branded splash for about 30 s (the known CloudKit schema deploy stall, 19.2 deferred items) before Home appeared.

## Next Phase Readiness

Ready for 20-02 (move the grid-entering UI tests onto the Library tab). Until it lands those classes fail waiting for the old root. Resolve the branch question above first.

## Self-Check: PASSED

- All created files exist on disk; commit 9cfdc48 is an ancestor of HEAD.
