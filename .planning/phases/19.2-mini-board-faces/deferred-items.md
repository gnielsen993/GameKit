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
- **Card ranks and Five Letter letters vanish at 78 pt; empty foundations
  disappear (found in 19.2-04, `face-matrix-classic-closed` and
  `-dracula-closed`).** A 4x2 card face at 78 pt has cells of about 15.5 pt.
  Every card glyph is at least two characters (rank plus suit, "10" plus
  suit is three), so it would be drawn at about 6.8 pt or less and the 8 pt
  floor drops it: the seeded Solitaire and FreeCell saves read as four blank
  white cards in a row, with no rank, no suit and no red/black difference.
  The foundation row is all `open` (seeded deals have no foundations), and
  `open` has no fill in `FacePalette.current`, so the top row is invisible
  and the face looks like a strip. Five Letter's 5x6 opening keeps its mark
  tones (CRANE reads muted, soft, muted, muted, strong) but drops every
  letter (cells about 10 pt). The mappers emit the right tones and glyphs
  (tested); the fix is the shared view and palette (glyph floor or a
  card-specific glyph rule, a fill or stroke for `open`), for 19.2-06's
  look candidates and Gabe's on-device look. Not changed here:
  `FacePalette`, `FaceMetrics` and `MiniBoardView` are outside 19.2-04's
  files.
- **Math Crossword's digits vanish at 78 pt and its givens look like its
  blanks (found in 19.2-05).** The face is a 5x5 window (cells about
  11.7 pt), so every number, operator and "=" glyph falls under the 8 pt
  floor, as Minesweeper's counts do. In `FacePalette.current` `given` and
  `plain` share one fill (`onTint` at 0.22), so with the digits gone a
  given number and an unfilled blank are the same cell; only `entered`
  (0.40) and `muted` operators (0.12) stand apart. The tile reads as the
  game's lattice with three cells brightening in turn, not as sums. Word
  Grid's 4x4 letters are single glyphs on about 14.7 pt cells and should
  clear the floor as Merge's single digits do. The mappers emit the right
  tones and glyphs (tested); a distinct `given` fill and the glyph floor
  are for 19.2-06's look candidates. Not changed here: `FacePalette`,
  `FaceMetrics` and `MiniBoardView` are outside 19.2-05's files.
- **Every Debug launch in the simulator blocks on a CloudKit schema deploy
  (found in 19.2-08).** `AppStartupController.deployDebugCloudSchemaIfNeeded()`
  runs `CloudKitSchemaInitializer.deployDevelopmentSchema()`
  (`initializeCloudKitSchema()`) synchronously on the main thread before the
  drawer appears. Its "done" flag
  (`gamekit.debug.didDeployCloudKitSchemaOnce.v1`) is set only on success, and
  a simulator with no iCloud account never succeeds, so the deploy runs on
  every launch, including every UI-test launch and `--returning-launch` with
  `-gamekit.cloudSyncEnabled NO`. Normally it fails fast. Under heavy host
  load one launch waited 544 s in `dispatch_group_wait` (XCTest spindump,
  19.2-08 pre-review). This is the likely cause of "`xcrun simctl launch`
  sticks on the splash" (19.2-06). Pre-existing Phase 06 DEBUG tooling, absent
  from Release. Possible fix: skip it when cloud sync is off or no iCloud
  account is signed in, or gate it behind a launch argument.
