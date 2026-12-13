---
phase: 20-personal-home
plan: 16
subsystem: home
status: complete
gap_closure: true
gap_ids: [G-20-8]
requirements: [HOME-20]
key-files:
  modified:
    - gamekit/gamekit/Core/HomeContent.swift
    - gamekit/gamekitTests/Core/HomeContentTests.swift
actuals:
  tasks: 2
---

# 20-16 | Featured skips pinned games

Commit `667b6ff` keeps the newest routed save first. Without one, Minesweeper Easy leads unless any known Minesweeper pin exists. Home then takes the first direct route for an unpinned game in catalog order. Discovery already excludes the lead. Pin order, visibility, storage and Daily handling are unchanged.

## Regression evidence

On iPhone 17, iOS 27.2 (`E550B6B2-B04A-4204-B8DA-B64796E9899B`), the new collision and catalog tests failed before the fix. Afterward all 44 tests in HomeContentTests, HomeFacesTests and HomePinHidingTests passed. Coverage includes whole, Easy and Hard pins, Merge 2048 when Math Crossword is also pinned, six pins, order, both discovery rows and pinned resume priority.

The full gamekitTests run on the same destination passed with 902 tests passed, one skipped and zero failures. Debug CloudKit schema initialization logged timeouts during the run.

## UAT 8 simulator evidence

On a disposable iPhone 17, iOS 27.2 (`994B2897-69B7-4FD3-AEE2-E7B8E2EAF6BC`), both PersonalHomeTests/testFirstVisitShowsFeaturedSuggestionsAndWatching and a temporary testGap208 passed with parallel testing disabled. The first-visit test ran on this device because it resets stats. Each journey began with no saves and no pins.

| Preset | Library pin | Home | After unpinning | After repinning and tapping Featured |
|---|---|---|---|---|
| Classic light | Minesweeper, all modes | Math Crossword Easy once above the pin | Minesweeper Easy | Math Crossword board directly |
| Voltage dark | Minesweeper Hard | Math Crossword Easy once above the pin | Minesweeper Easy | Math Crossword board directly |

Inspected all six replacement, restoration and board screenshots. The Easy label and both pin captions were legible. The board opened without a picker. Local evidence is in `/tmp/g208.xcresult` and `/tmp/g208shots` including the temporary test source. The disposable device was removed.

## Acceptance

Run `$gsd-verify-work 20` to recheck UAT 8. The eight other checks remain accepted. No merge, release note change or UAT sign-off in this plan.
