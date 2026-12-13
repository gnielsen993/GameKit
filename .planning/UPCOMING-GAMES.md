# Upcoming Games — vetted backlog

**Created:** 2026-06-25 · Living list. Not committed scope — candidates
vetted for brand fit + spine fit, ordered roughly by readiness.

Spine fit = pure Foundation-only engine, MVVM, theme tokens, SwiftData
stats. Brand = calm / premium / ad-free.

---

## Arcade (after v1.5 proves the loop substrate)

Reuse the v1.5 real-time loop. These lean twitchier than the calm-only
v1.5 set — gate by mood, not capability.

- **Glide / Drift** *(working title — NOT "Flappy Bird")* — tap-to-rise,
  navigate gaps, score-until-death. The original idea, renamed. Twitchier
  brand fit, so it waits behind the calm pair. Strong "one more try" loop.
  Pick a clean geometric name (Glide / Drift / Updraft) over a bird theme.
- **Rhythm tile-tap** *(Piano-Tiles-like)* — tap falling tiles in time;
  calmer than Glide, theme-friendly. Could even ride the calm line.
- **Drop / falling blocks** *(Tetris-like)* — endless, beloved, but most
  "me-too" / legally cautious. Lower priority.

## Logic

### Next discussion after 2.0

Gabe wants both of these games (December 12, 2026). He loves LinkedIn’s
Tango and Queens and wants to choose **board size and difficulty independently**
in each. Revisit both when choosing the next game. Release timing, names,
rules and the ranges below are open. Neither game blocks 2.0.

- **Balance** (working title, Tango inspiration). Fill a grid with two
  distinct shapes. Balance each row and column and avoid three identical
  shapes in a row. Try edge clues giving the count of one shape in a short
  highlighted stretch. Explore 6×6, 8×8 and 10×10. Give placing and
  switching a piece distinct feedback so the player can read a change at a glance.
- **Crownlands** (working title, Queens inspiration). Place one crown per
  region, row and column, keeping crowns apart even diagonally. Explore
  5×5 through 9×9. Try tracing a region’s boundary when a crown lands.
  Keep regions readable without color and make pencil marks easy to undo.

**How to test the idea.** Offer Easy, Medium and Hard at the same size.
Compare two 6×6 boards in each game. Easy should yield to direct deductions,
while Hard should require linking several clues or ruling out competing
placements. Rate boards by the reasoning needed to solve them and check
ratings with players. Generate original puzzles offline, verify a unique
solution and keep a deduction path for hints. Use GameDrawer’s own art,
mini-boards and feedback. Check the largest sizes on a small phone beside
video before settling the range.

### Other candidates

- **Flow** — connect colored pipes to fill the grid. Pure engine, infinite
  generated levels, theme-gorgeous.
- **Pattern Memory** *(Simon)* — sequence/timing; a natural bridge between
  logic and the arcade loop (shares run-until-fail shape).
- **Chess puzzles** *(mate-in-N)* — highest value, heaviest lift: needs a
  legal-move engine + curated puzzle DB. **Own milestone, not an add-on.**
- **Lights Out · Pipes/rotate · Hashi (Bridges) · Kakuro** — small,
  spine-clean logic fillers. Kakuro pairs naturally with Sudoku.

## Depth on shipped games (the "go deep" phase)

- **Words:** Word Search · Anagram/Jumble · mini-Crossword · Hangman.
- **Solitaire:** Klondike + Spider (only FreeCell ships today).
- **Sudoku:** Killer Sudoku · variants · daily puzzle.
- **Minesweeper / Nonogram:** daily puzzle, larger boards, variants.

## Parked / declined

- **2048-style merge** — declined; Merge already owns merge math.
