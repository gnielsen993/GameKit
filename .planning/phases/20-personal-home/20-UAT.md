---
status: complete
phase: 20-personal-home
source: [20-VERIFICATION.md]
started: 2026-12-09T07:20:53Z
updated: 2026-12-13T20:22:53Z
---

## Current Test

[testing complete]

## Tests

### 1. Install the phase build over the store build on Gabe's iPhone and open GameDrawer from cold several times; then do the same with the store build
expected: Home appears with no delay Gabe can notice compared with the store build
result: pass

### 2. On device, pin a mode (Sudoku Free Medium) and a whole game (Nonogram) from Library's panel, then look at Pinned on Home
expected: Gabe can tell the two pins apart and predict that the mode pin opens the mode and the whole-game pin raises the panel
result: pass

### 3. Export a backup in Settings on device, change the pins, import the backup
expected: Pins return in the exported order; stats restore; importing a 1.6 backup leaves current pins alone
result: pass

### 4. Accessibility Inspector over Home's long-press menus, Pinned in Edit (Move earlier, Move later, Remove pin) and the panel's pin toggles
expected: Every action is reachable, named as in DESIGN.md §3.10, and a move is announced
result: pass

### 5. Leave Home open on device for a minute on Classic and a Loud preset
expected: One face moves at a time at a calm pace; saved faces stay still; nothing feels busy
result: pass

### 6. Quick tap (no hold) on a Home piece and a Library tile on device
expected: The piece visibly sinks before springing back
result: pass

### 7. Product call (review IN-06): put a save in progress for every pinned game
expected: Gabe decides whether Pinned, and its Edit control, should disappear entirely, as the 20-13 rule makes it now, or keep a header so pins can still be reordered
result: pass
decision: Keep Pinned and Edit hidden when all pins are in progress. Avoid an empty section. Long-press Unpin remains available and reordering resumes when any pin is visible. Accepted by Codex at Gabe’s request.

### 8. Product call (review IN-05): pin Minesweeper with no saves and look at Home
expected: With no saves or other pins, pinning Minesweeper moves Featured to Math Crossword Easy. Minesweeper appears only in Pinned. Unpinning restores Minesweeper Easy.
result: pass
confirmed: Gabe confirmed the pin and unpin behavior on 2026-12-13.
decision: By delegation, Featured should skip any pinned game. Keep Minesweeper Easy when eligible, otherwise use the first eligible game in catalog order.

### 9. Product call (20-15 open question): with an earlier day's unfinished Five Letter Daily, tap a Daily mode pin
expected: Gabe decides whether Five Letter's own prompt offering the earlier day's save is acceptable under 'Daily stays on its day', or the game itself should change (likely Phase 22)
result: pass
decision: By delegation, keep the Five Letter prompt. Home excludes previous days from Continue. Inside the game, Continue protects the unfinished puzzle and New Puzzle makes replacement explicit (HOME-20).

## Summary

total: 9
passed: 9
issues: 0
pending: 0
skipped: 0
blocked: 0

## Gaps

- gap_id: G-20-8
  truth: "With no saves, Featured offers a game that has no whole-game or mode pin."
  status: resolved
  resolved_by: 20-16-PLAN.md
  resolved_at: 2026-12-13
  reason: "Gabe delegated the decision. Featured always offers Minesweeper Easy, duplicating an Easy pin and repeating the game for any other Minesweeper pin."
  severity: minor
  test: 8
  root_cause: "HomeContent.make selects the lead from routed saves alone. With none, lead always returns GameDescriptor.featured. Only the later discover step excludes pinned kinds."
  artifacts:
    - path: "gamekit/gamekit/Core/HomeContent.swift"
      issue: "The no-save branch cannot see pins."
    - path: "gamekit/gamekitTests/Core/HomeContentTests.swift"
      issue: "noGameTwice checks pin exclusion for discovery rows only."
  missing:
    - "Exclude whole-game and mode pin kinds when picking Featured, preserving save priority."
    - "Cover direct launch, catalog order and discovery exclusions for the replacement."
