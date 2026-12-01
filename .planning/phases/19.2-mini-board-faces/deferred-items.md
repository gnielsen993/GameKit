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
- **Counts and long values vanish on 5x5 and 4x4 faces at 78 pt (found in
  19.2-03, from the drawer screenshots).** At 78 pt a 5x5 face has cells of
  about 11.7 pt, so a one-digit Minesweeper count would be drawn at 6.6 pt and
  is dropped by the 8 pt glyph floor (`FaceMetrics.minimumGlyphPointSize`);
  Merge's 4x4 cells (about 14.7 pt) keep "2" and "4" but drop every value of
  two or more digits. In `FacePalette.current`, `open` and `numbered` both
  have no fill and `flagged` is drawn like `raised`, so a saved Minesweeper
  face reads as caps around a blank area with no numbers and no visible flag,
  and Merge's empty slots disappear into the piece. The mappers emit the right
  tones and glyphs (tested); this is the shared view and palette, which the
  look candidates in 19.2-06 (Paper and Ink give `numbered` a stroke and
  `theme.gameNumber`, `flagged` its own glyph color) and Gabe's on-device
  look are meant to settle. Not changed here: `FacePalette`, `FaceMetrics`
  and `MiniBoardView` are outside 19.2-03's files.
