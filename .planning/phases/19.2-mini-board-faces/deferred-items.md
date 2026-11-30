# Phase 19.2 deferred items

Out-of-scope findings logged during execution. Not fixed here.

- **HomeDetailPanel at the largest text sizes (found in 19.2-01 Task 2).** At
  `UICTContentSizeCategoryAccessibilityXXXL` the expanded drawer's detail panel
  truncates the game title ("Nonogr...") on iPhone SE and hyphenates mode and
  difficulty buttons ("Medi-um", "Ex-treme") on iPhone 17. Pre-existing 1.6
  panel layout, not touched by this phase. Screenshots: `face-matrix-classic-xxxl-open`
  and `-strip` in the 19.2-01 matrix runs.
- **The Nonogram detail panel showed an empty DIFFICULTY section** in the
  `face-matrix-*-strip` captures, taken 0.5 s after tapping Nonogram in the
  strip. Likely mid-transition; not investigated.
