---
status: testing
phase: 20-personal-home
source: [20-VERIFICATION.md]
started: 2026-12-09T07:20:53Z
updated: 2026-12-09T07:20:53Z
---

## Current Test

number: 1
name: Install the phase build over the store build on Gabe's iPhone and open GameDrawer from cold several times; then do the same with the store build
expected: |
  Home appears with no delay Gabe can notice compared with the store build
awaiting: user response

## Tests

### 1. Install the phase build over the store build on Gabe's iPhone and open GameDrawer from cold several times; then do the same with the store build
expected: Home appears with no delay Gabe can notice compared with the store build
result: [pending]

### 2. On device, pin a mode (Sudoku Free Medium) and a whole game (Nonogram) from Library's panel, then look at Pinned on Home
expected: Gabe can tell the two pins apart and predict that the mode pin opens the mode and the whole-game pin raises the panel
result: [pending]

### 3. Export a backup in Settings on device, change the pins, import the backup
expected: Pins return in the exported order; stats restore; importing a 1.6 backup leaves current pins alone
result: [pending]

### 4. Accessibility Inspector over Home's long-press menus, Pinned in Edit (Move earlier, Move later, Remove pin) and the panel's pin toggles
expected: Every action is reachable, named as in DESIGN.md §3.10, and a move is announced
result: [pending]

### 5. Leave Home open on device for a minute on Classic and a Loud preset
expected: One face moves at a time at a calm pace; saved faces stay still; nothing feels busy
result: [pending]

### 6. Quick tap (no hold) on a Home piece and a Library tile on device
expected: The piece visibly sinks before springing back
result: [pending]

### 7. Product call (review IN-06): put a save in progress for every pinned game
expected: Gabe decides whether Pinned, and its Edit control, should disappear entirely, as the 20-13 rule makes it now, or keep a header so pins can still be reordered
result: [pending]

### 8. Product call (review IN-05): pin Minesweeper with no saves and look at Home
expected: Gabe decides whether the Featured lead (Minesweeper Easy) appearing beside a Minesweeper pin is acceptable
result: [pending]

### 9. Product call (20-15 open question): with an earlier day's unfinished Five Letter Daily, tap a Daily mode pin
expected: Gabe decides whether Five Letter's own prompt offering the earlier day's save is acceptable under 'Daily stays on its day', or the game itself should change (likely Phase 22)
result: [pending]

## Summary

total: 9
passed: 0
issues: 0
pending: 9
skipped: 0
blocked: 0

## Gaps
