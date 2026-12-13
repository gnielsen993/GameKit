# DESIGN.md
## GameDrawer — Visual Design Constitution

Every game in GameDrawer must feel like it was built by the same team,
with the same care, from the same parts. A player switching from Minesweeper
to Sudoku to Nonogram should feel continuity — consistent chrome, familiar
gestures, predictable information hierarchy. This document is the binding
contract for how that consistency is achieved.

**Relation to other docs:**
- `CLAUDE.md` governs *what to build* and *how to code it* (`AGENTS.md` is a
  symlink to it).
- `DESIGN.md` (this file) governs *how it looks and behaves* — the visual
  and interaction language. When the two conflict on a non-functional detail,
  DESIGN.md wins.

---

## 0. Identity: less, with weight

Approved by Gabe 2026-11-26 from sketches 011 and 012
(`.planning/sketches/012-pieces-full-loop/`). The rest of this document keeps
eleven games consistent with each other. This section says what they are
consistent *as*.

The player owns the palette: the same screen ships cream, dark or bright
yellow depending on the preset. So nothing that makes GameDrawer recognizable
may depend on color. Identity lives in shape, feedback and restraint.

Few things on screen. Each one solid, and each one answering when touched.

1. **One thing first.** Every non-game screen leads with a single primary
   action. Home leads with the most recent unfinished game, or a first game
   when there is none. Everything else is one step back, not removed.
2. **Everything you press is a piece.** One signature object: a solid cap with
   a visible lower edge that sinks under the finger and springs back. Home
   tiles, pad and keyboard keys, hidden cells, and primary buttons are all
   pieces. Things that are not pressable are flat. This is §3.0's "depth marks
   interactivity" made strong enough to be felt, and it is the same on every
   preset, so it is not a Classic-only skin (CLAUDE.md §1 restomod policy is
   unaffected).
3. **Every move answers back.** A valid move lands with a visible response, a
   completed unit (row, line, set, clear) is acknowledged in sequence, and a
   rejected move says why. This is §1.4's triple, applied to ordinary moves and
   not only to wins.
4. **The game is the decoration.** A game is represented by its own board, not
   an icon: the face of a game's piece is a small board in theme tokens, and a
   saved game shows its real position. On a screen with several, at most one
   plays itself at a time, slowly. No ornament that is not a game.
5. **Endings are rewarded.** Finishing shows the result large, names a personal
   best when there is one, and offers the next game as the primary action.
   Never a countdown, a streak threat, or a prompt to buy.

What this is not: loud. No praise callouts, no particle bursts on ordinary
moves, no screen shake, no stimulation that competes with a video playing
beside the game. The reference is a well-made physical game set, not a
casino. Rules 1, 3 and 5 are borrowed from what large casual games do well;
their skin is deliberately not.

Settings still govern all of it: with animations off or Reduce Motion on,
pieces keep their shape and edge, moves still register visibly, and only the
travel, pops and sequences are removed (§10.4).

**How to read "less" (added 2026-11-27).** It limits how many things are on
screen and forbids interruption. It does not ask for a quiet or empty app.
Gabe's direction for 2.0 is life and excitement without overstimulation, and
the same day this section was approved he said the app had "no life" and that
"less is more" cannot mean nothing at all. So rules 2, 3 and 5 are where the
life comes from, and they should be felt strongly: a piece has real weight, a
move visibly and audibly lands, a finished unit is acknowledged in sequence,
an ending is an event. Turn those up before reaching for anything on the
"not loud" list below. How far to go is set on device through the 2.0 work;
New York Times Games is the leading reference and still open.

**Status.** The principles are binding for new 2.0 work. The piece's specs
(edge depth, press travel, timings, edge colors, haptic pairing) were set on
device in Phase 19.1 and are recorded in §3.8. The mini-board face was built
in Phase 19.2 and is recorded in §3.9.
Home and Library were built in Phase 20 and are recorded in §3.10 and §6.
Nothing in this language ships until Phase 20.1 converts the other ten games
(D-02). Do not invent piece styling ad hoc in a game view, and do not
retrofit shipped screens outside a planned phase.

---

## 1. Philosophy

### 1.1 One product, many games
Each game has a distinct board and mechanic. All game screens share the
same chrome, color system, component shapes, and motion language. The only
thing that changes per game is the board itself and its interaction verbs.
A new contributor should be able to look at a Sudoku screen and a Minesweeper
screen and instantly recognize they're the same app.

### 1.2 No bespoke exceptions
Do not invent new chip shapes, new button radii, new font pairings, or new
icon families for a specific game. If a game needs something not in this
document, propose it here first — don't silently diverge.

### 1.3 Token-only styling
Every color, radius, spacing, and typographic decision reads a DesignKit
semantic token. Never hardcode a hex, a point value for color, a radius
integer, or a raw font name in a game view. "Looks right on Classic" is not
a substitute for correct token usage — verify against at least one Loud/Moody
preset (Voltage or Dracula) per CLAUDE.md §8.12.

### 1.4 Haptics and animations are features, not fallbacks
The Settings screen has haptics and animations toggles because these are
meaningful enough to turn off — not because they are optional garnish that
can be ignored during design.

Design the full-feedback experience first. Every new game interaction must
have a specified haptic response and a specified animation or motion treatment
before any code ships. A game that ships with visual-only feedback is
incomplete in the same way a game with no sound design is incomplete on a
platform where sound matters.

The rule is: **design the triple**. Every significant interaction has three
simultaneous design decisions: (1) what changes visually, (2) what haptic
fires, (3) what animation plays. If any of the three is "nothing" — that
should be an explicit decision, not an omission.

The OFF state (haptics off, or animations off) must be fully functional and
clearly readable, but it should feel like the stripped version. ON should
feel like the real game. Players who disable these settings know what they're
trading off.

---

## 2. Color Semantics

These meanings are fixed across all games. Using a color for a different
purpose breaks the shared language.

| Token | Meaning | Examples |
|-------|---------|---------|
| `theme.colors.danger` | Threat · lives consumed · wrong move · destructive state | Heart glyphs when life spent, wrong-guess flash, mine explosion, flag icon active state |
| `theme.colors.success` | Win state · correct completion | Win-sweep overlay, correct row/column in Nonogram |
| `theme.colors.accentPrimary` | Player's active choice · selection · current mode | Selected Sudoku cell, active mode-pill segment, Nonogram cell fill highlight |
| `theme.colors.textPrimary` | Primary readable content | Board digit values, icon fills in toolbar buttons |
| `theme.colors.textSecondary` | Supporting readable content | Loading text, hint labels, empty-state copy |
| `theme.colors.textTertiary` | Exhausted / inactive state | Consumed lives (hearts dimmed), exhausted number-pad digits |
| `theme.colors.surface` | Chip / button background | All info chips, mode-pill background, toolbar button fills |
| `theme.colors.border` | Chip / button stroke | 1pt stroke on all chips and pills |
| `theme.colors.background` | Screen background | ZStack base layer |

### 2.1 Danger is not "red"
Use `danger` for all loss-state feedback. Never hardcode a red color. The
Classic preset maps `danger` to diner-red; Dracula maps it to a different
shade. Using the token keeps every preset correct automatically.

### 2.2 Accent is not "highlight"
`accentPrimary` signals an active player choice. It is not a generic
highlight for hover states or informational callouts. The selected Sudoku cell
uses `accentPrimary`; a peer cell uses a separate, lower-opacity overlay.

---

## 3. Component Dictionary

### 3.0 Depth rules
> §3.8 is the spec for everything pressable in a converted game: the piece
> from §0 rule 2 replaces the pressable treatments below (ambient shadow,
> raised sheen). The table describes what ships in 1.6. Sudoku's pad keys,
> erase, Value/Notes and end-card buttons are pieces since Phase 19.1, and
> the drawer's game tiles are pieces with mini-board faces (§3.9) since
> Phase 19.2; the table still describes the other ten games until Phase 20.1
> converts them.

Interactive surfaces carry a consistent, physical depth treatment from
`Core/SurfaceDepth.swift` — light always comes from the top, on every preset:

| Treatment | Helper | Applies to |
|-----------|--------|-----------|
| Ambient shadow | `.chipShadow()` — black 10%, radius 5, y 2 | Compact chrome, mode pills, pad keys, keyboard keys, board tiles that sit "on" the board |
| Raised sheen | `SurfaceDepth.raisedSheen` overlay — white 16% top edge → black 8% bottom edge | Tiles that read as pressable caps: Merge tiles, Minesweeper hidden cells, Home game tiles |
| Active glow | `.activeGlow(color, active:)` — accent 45%, radius 8 | The element currently under the player's finger (Word Grid trace) |

Rules:
- These are **lighting effects, not theme colors** — the white/black literals
  live only in `Core/SurfaceDepth.swift`. Game views consume the helpers and
  never write a color literal.
- Passive game information floats: full-size score, timer, mine-count, size,
  and lives readouts use `gameInfoReadout(theme:)` with no card, border, or
  shadow. Compact Video Mode rows pass `compact: true` and retain a bounded
  surface for separation in constrained chrome.
- Flat stays flat: board backgrounds, empty wells, and revealed cells carry
  no sheen or shadow — depth marks *interactivity*, not decoration.
- `VideoModeBanner` stays shadow-free by design (it is chrome, not a modal).
- One treatment per element: never stack `chipShadow` under `activeGlow`
  (the glow helper already carries the resting shadow in its inactive state).

Every game must draw its chrome from this set of shared primitives.
Do not build game-specific variants of these components unless the
game-specific behavior is genuinely different (e.g. Sudoku's erase button
is game-specific; `SudokuLivesChip` is not — it should look identical to
`NonogramLivesChip`).

### 3.1 Lives Chip
**Shape:** Horizontal row of N glyphs (N = `livesPerPuzzle`, typically 3).

| Property | Value |
|----------|-------|
| Glyph filled | `heart.fill` — `theme.colors.danger` |
| Glyph empty | `heart` — `theme.colors.textTertiary` |
| Font size (full) | 14pt semibold |
| Font size (compact) | 11pt semibold |
| Padding (full) | `theme.spacing.xs` H + V; no container surface |
| Padding (compact) | `theme.spacing.xs` H + V |
| Background | none when full; `theme.colors.surface` when compact |
| Corner radius | `theme.radii.chip` |
| Border | none when full; 1pt `theme.colors.border` when compact |
| Accessibility | Combined element, "X of Y lives remaining" |

**Rule:** Hearts everywhere, always. Never circles, dots, bars, X-marks, or
numeric counters as the primary lives indicator. The heart glyph is the
shared language for "a life" in this app.

### 3.2 Timer Chip
**Component:** Always `VideoModeTimerChip` (in `Core/`). Never duplicate
the `TimelineView` timer logic in a game-specific chip.

| Property | Value |
|----------|-------|
| Font (full) | `theme.typography.monoNumber` + `.monospacedDigit()` |
| Font (compact) | `theme.typography.caption` + `.monospacedDigit()` |
| Padding (full) | `theme.spacing.xs` H + V; no container surface |
| Padding (compact) | `theme.spacing.xs` H + V |
| Icon | `clock` system glyph |
| Background | none when full; `theme.colors.surface` when compact |
| Corner radius | `theme.radii.chip` |
| Border | none when full; 1pt `theme.colors.border` when compact |

**Rule:** Always pass `compact: true` when the chip appears inside any
compact control row (Video Mode large-zone bar). Never use the non-compact
variant in a row constrained to `theme.spacing.xl` height.

### 3.3 Generic Info Chip
All non-lives, non-timer info chips (score, best, mines-remaining, size,
difficulty) share the same shell:

| Property | Value |
|----------|-------|
| Background | none when full; `theme.colors.surface` when compact |
| Corner radius | `theme.radii.chip` |
| Border | none when full; 1pt `theme.colors.border` when compact |
| Padding (full) | `theme.spacing.xs` H + V; no container surface |
| Padding (compact) | `theme.spacing.xs` H + V |
| Typography | `theme.typography.body` full; `theme.typography.caption` compact |

### 3.4 Mode Pill
Two-segment interactive capsule for toggling between a game's two
interaction modes (e.g. Reveal/Flag, Place/Mark, Value/Notes).

| Property | Value |
|----------|-------|
| Outer shape | `Capsule` |
| Outer background | `theme.colors.surface` |
| Outer stroke | 1pt `theme.colors.border` |
| Sudoku | The pill is a capsule piece (§3.8): solid face over a lower edge, no outer stroke and no ambient shadow. The table describes the other games' pill until Phase 20.1 |
| Outer padding | `theme.spacing.xs` (wraps both segments) |
| Segment font (full) | `theme.typography.headline`, icon 16pt semibold |
| Segment font (compact) | `theme.typography.body`, icon 13pt semibold, `.lineLimit(1)` + `.minimumScaleFactor(0.7)` |
| Segment H-padding (full) | `theme.spacing.l` |
| Segment H-padding (compact) | `theme.spacing.s` |
| Segment V-padding (full) | `theme.spacing.s` |
| Segment V-padding (compact) | `theme.spacing.xs` |
| Segment min-height (full) | 44pt |
| Segment min-height (compact) | `theme.spacing.l` |
| Active segment fill | `theme.colors.accentPrimary` (or `danger` for destructive modes like Flag) |
| Active segment text | `theme.colors.background` |
| Inactive text | `theme.colors.textPrimary` |
| Accessibility | Each segment: `.isButton` + `.isSelected` when active |

**When to include a mode pill:**
The pill appears when a game has two distinct interaction verbs that apply
to the same board tap (e.g. reveal vs flag). If only one verb exists (Merge's
swipe), no pill is shown. If the game has modes that are better changed at
setup than during play (e.g. Win vs Infinite in Merge), the pill appears
in the full off-path layout but is **omitted from the Video Mode large-zone
compact row** — changing game mode mid-round doesn't make sense.

### 3.5 Compact Control Row (Video Mode Large Zone)
Shared component: `VideoCompactControlRow` in `Core/`.

| Property | Value |
|----------|-------|
| Height | Content-driven; wraps the picker onto a second row when the full row does not fit |
| H-padding | `theme.spacing.m` (inside the component) |
| Spacing between items | `theme.spacing.s` |
| Back button size | `theme.spacing.xl` × `theme.spacing.xl` |
| Restart button size | `theme.spacing.xl` × `theme.spacing.xl` |
| Button bg | `theme.colors.surface` |
| Button radius | `theme.radii.button` |

**Layout pattern:** `Back | primary-info-chip | [spacer] picker [spacer] | secondary-chip + restart`

**Rules:**
- All chips inside the row must use `compact: true`.
- Pass `EmptyView()` as the picker for games where mode-switching mid-game
  is semantically wrong. Do not omit the slot — pass empty.
- `onSettings: nil` (no gear icon) unless the game has no picker slot to
  carry the settings role.
- Use `compact: true` on sub-components. Do not force the container to a
  24pt height: the mode pill and larger text may need more room.
- Sudoku's large-zone row uses a minimum height (`theme.spacing.xl`) so
  compact pieces fit. Back, restart, hint and the settings menu in that row
  stay flat navigation chrome; only the mode pill and erase are pieces (§3.8).
- Measure the full row at its intrinsic width. When it does not fit, move the
  picker to a second row; never truncate a tool label to keep a single row.

### 3.6 End-State Banner
Shared component: `VideoModeBanner` in `Core/`.

**Layout:** centered card, always shown in both Video Mode on and off.

| Slot | Content |
|------|---------|
| Title | Win / Game Over |
| Subtitle | Elapsed time (win) or reason (loss) |
| Primary CTA | Next puzzle / Restart |
| Secondary CTA | Game-specific change (Change difficulty / Change size / Retry) |
| Tertiary | "View board" — dismisses banner so player can inspect final state |

**Rules:**
- Never use a full-screen `EndStateCard` as the primary win/loss surface.
  `VideoModeBanner` is the standard going forward.
- Primary CTA is ALWAYS a single button (`DKButton`; since Phase 19.1 Sudoku
  uses `PieceCTAButton` pieces, see below). Tapping the overlay backdrop
  does NOT trigger the primary action (D-11 lock).
- Delay before showing: 1500ms for win, 500ms for game over (when
  `settingsStore.animationsEnabled && !reduceMotion`). Show immediately
  if animations are off.
- Transition: `.opacity.combined(with: .scale(scale: 0.96))`. Collapses
  to `.identity` on Reduce Motion.
- Haptics on win: `.success` (if `hapticsEnabled`).

**Sudoku exception (Phase 19.1).** Sudoku's card uses `PieceCTAButton` pieces
(§3.8) instead of `DKButton`: Next puzzle (filled, large), Back (neutral,
large; "Back to the drawer" until 20-13, renamed because the game returns to
the tab it was opened from, §6) and View board (quiet text button, 44pt tall). The other ten
games keep the 1.6 buttons until Phase 20.1. The card stays one centered
overlay shared by all four layouts, not the sketch's bottom sheet (D-15).
At text sizes where the card is taller than the screen
its content scrolls inside the card: Next puzzle stays on screen and one tap
starts the next puzzle, while Back and View board may need a scroll.

Sudoku win content, top to bottom: title "Solved"; subtitle the difficulty,
followed by the hint disclosure when hints were used; the time, large and
counting up (§4, §10.2); the badge "Your best <difficulty> time" only when
`GameStats` reports a new best (a first unassisted win counts; assisted wins
never do); Next puzzle; Back; View board. No praise, countdown,
streak or purchase copy. Game over and practice-complete keep their existing
copy with the same piece actions and a static clock row.

### 3.7 Game Choice Card

Choices and safety messages use the shared `GameDrawerDialog` card, never a
system alert or confirmation dialog. This includes resuming a saved game,
confirming an in-progress reset, choosing a new board size or difficulty, and
Settings actions such as support, stats reset/import errors, or account deletion.

- Keep the game visible behind a token-colored scrim so the choice retains
  context and feels part of GameDrawer.
- Use one clear title, one short explanation, and full-width `DKButton`-style
  actions. The safest continuation is primary; irreversible reset actions use
  `theme.colors.danger`; cancellation is quiet text.
- The card blocks board interaction and cannot be dismissed by tapping the
  backdrop. Every path must make an explicit, accessible choice.
- Ordinary end-state primary actions such as **New puzzle** or **New board**
  happen immediately. Do not insert a second confirmation after a completed
  game; use a choice card only when the player explicitly asks to change size,
  difficulty, or another setup option.
- Respect the Animations setting and Reduce Motion for card transitions.
- In scrolling Settings screens, present the card inline beneath the section
  that caused it. Keep the triggering control and consequence in one context.

### 3.8 Piece

The piece is §0 rule 2 made concrete: a solid face over a visible lower edge.
The face sinks by `travel` under the finger and springs back. One style,
`PieceButtonStyle` in `Core/`, is the only source of depth for a converted
control; game views carry no depth literals. It is identical on every preset
and in light and dark (no per-preset branch).

Set on device by Gabe, 2026-11-27, strength Medium. He compared Subtle, Medium
and Bold on his phone in Phase 19.1, picked Medium and asked for no changes
(D-04). These are the only piece constants (`PieceSpec.current` in `Core/`);
the other two strengths and the switch that chose between them are deleted.
The pick settles the strength. Frame cost on the pad and the ripples was not
measured in that review, and it is not claimed here.

Sizes:

| Size | Edge depth | Travel | Used for |
|------|-----------|--------|----------|
| compact | 2.5pt | 1.5pt | Video Mode controls and pad |
| regular | 4pt | 3pt | Off-path pad keys, erase, Value/Notes; the drawer's 44 pt strip tiles (§3.9) |
| large | 6pt | 5pt | Primary and secondary call-to-action buttons (`PieceCTAButton`); the drawer's 78 pt grid tiles and 96 pt selected tile (§3.9) |

Travel is depth minus one, so a pressed face still leaves 1pt of edge.

- **Press in** 0.05s ease-out; **release** spring, response 0.2, damping 0.55.
- **Edge color.** Neutral: opaque `surface` with `textPrimary` at 28% on top,
  which reads lighter than the face on dark presets and darker on light ones.
  Filled: the fill with a 32% black shade (`SurfaceDepth`). Never "darken the
  face": it is invisible on Dracula and Voltage dark.
- **Contact shadow** on large pieces only; the nine pad keys carry none. It is
  cast by the edge itself (black 22%, radius 3, y 2), so it reads as the edge
  resting on the surface. A softer shadow cast from the face position read as
  a halo around the whole button and smeared into the next one.
- **Disabled** pieces sit flat on their edge: no travel, dimmed, and a strike
  or other mark where meaning would otherwise rest on opacity.
- **Motion off or Reduce Motion:** the face does not travel; a pressed piece
  shows the `fillPressed` fill, and shape and edge stay.
- **Hit region** is the un-offset frame including the edge, so the top of a
  key does not flicker as the face sinks.
- **Labels** are rounded (`RoundedType`, local to GameDrawer): pad digits,
  mode pill labels, titles and primary buttons only.
- **Video Mode** uses compact pieces.

#### Haptic pairing

Pressing a piece fires no haptic of its own. The haptic belongs to the board
event the press causes (§8.2), so a press is felt through the move it makes.
All of it is gated on `settingsStore.hapticsEnabled` and none of it depends on
the animations setting.

| What the player did | Haptic | §8.2 class |
|---------------------|--------|-----------|
| Pressed a piece (pad key, erase, Value/Notes, an end-card button) | none of its own | n/a |
| Placed a digit | `.impact(weight: .light, intensity: 0.7)` | Normal move |
| Correctly completed a row, column or box | `.impact(weight: .medium, intensity: 0.85)` | Milestone completion |
| Used up a digit (all nine placed) | `.impact(weight: .heavy, intensity: 1.0)` | Sudoku only, no §8.2 row |
| Made a wrong move | `.error` | Wrong move |
| Won | `.success` | Win |

These are Sudoku's values as shipped in 1.6; Phase 19.1 changed when the
milestone fires (only for a full and correct unit), not its weight. Two things
were left as they were and are not settled by this table: Sudoku's milestone
runs at intensity 0.85 where §8.2 lists 1.0, and the winning move still stacks
its haptics (placement, unit, digit used up and win can fire together), which
§8.2's "never two haptics for the same event" forbids. Both are unchanged
from 1.6 and were not part of this phase.

### 3.9 Mini-board face

The mini-board face is §0 rule 4 made concrete: the face of a game's piece is
that game's own board. A drawer tile is a piece (§3.8) wearing a small grid of
the game's cells. A game left unfinished shows its real position; any other
game shows an authored opening that plays a few moves.

One model and one view, both in `Core/`: `BoardFace` (a grid of cells, each a
glyph and a tone) and `FaceScript` (an opening and its moves) in
`BoardFace.swift`, drawn by `MiniBoardView`. A game supplies a pure mapper, an
opening and a script in its own `<Game>Face.swift`; no game ships its own face
view. A mapper says what a cell means (its tone) and never picks a color. The
one place colors are decided is `FacePalette.style(for:ink:)`.

Set on device by Gabe, 2026-12-01, look Color: white cells and digits on the
game's color, over a piece filled with that color. He compared Color, Paper
and Ink on Classic, Dracula and Voltage (simulator drawers; the on-device
check follows the phase) and asked for three changes at the 78 pt drawer
size, all built: one suit per card, a 3x3 Merge window and a 4x4 Minesweeper
window (below). Paper, Ink and the debug switch that chose between the three
are deleted; every build reads the one palette.

Tones, as the Color look draws them. `onTint` is the ink on the game's color
(`GameKind.inkOnAccent`, white in every theme), `tint` the game's color
(`GameKind.accentColor(theme:)`). Both are per-game brand constants, so a face
reads the same on every preset; only the red suit follows the theme.

| Tone | Means | Fill | Stroke | Glyph |
|------|-------|------|--------|-------|
| `none` | No cell | none | none | n/a |
| `plain` | An ordinary empty cell | `onTint` 22% | none | `onTint` |
| `given` | Content fixed by the puzzle | `onTint` 22% | none | `onTint` |
| `entered` | The player's own entry | `onTint` 40% | none | `onTint` |
| `raised` | A hidden cap | `onTint` | none | `tint` |
| `flagged` | A hidden cap with the player's flag | `onTint` | none | `tint` |
| `open` | A revealed empty cell or an empty slot | none | none | `onTint` |
| `numbered` | A revealed cell showing its count | none | none | `onTint` |
| `crossed` | A cell the player ruled out | `onTint` 22% | none | `onTint` |
| `strong` | Full emphasis | `onTint` | none | `tint` |
| `soft` | Half emphasis | `onTint` 50% | none | `onTint` |
| `muted` | De-emphasised; an empty foundation | `onTint` 12% | none | `onTint` 70% |
| `cardRed` | A face-up heart or diamond | `onTint` | none | `colors.danger` |
| `cardBlack` | A face-up spade or club | `onTint` | none | `GameKind.faceCardBlack` |
| `cardBack` | A face-down card | `onTint` 50% | none | `onTint` |

`GameKind.faceCardBlack` is a near-black defined beside `inkOnAccent`: the
card under it is white in every theme, so its ink is theme-independent too.

What each face shows:

| Game | Saved game | Rule that picks it | 78 pt and smaller |
|------|-----------|--------------------|-------------------|
| Sudoku | One 3x3 box | The box holding the most player entries; a tie to the lowest box number | Same |
| Minesweeper | A 5x5 window | The most frontier cells (hidden or flagged next to a revealed cell), then the most revealed | The best 4x4 inside that 5x5, same rule |
| Merge | The whole 4x4 board | n/a | The 3x3 with the most tiles, then the larger total; also at 96 pt |
| Nonogram | The whole 5x5, or a 5x5 window of a larger board | The most filled plus marked cells, then the most filled | Same |
| Klondike | The four foundations over the top card of the four leftmost non-empty columns (4 by 2) | Fixed | Same, one suit per card |
| FreeCell | As Klondike; free cells are not drawn | Fixed | Same, one suit per card |
| Five Letter | The whole board (5 by 6) | n/a | Same, shape only |
| Word Grid | The whole 4x4 letter board | n/a | Same |
| Math Crossword | A window of at most 5x5 | The most placed cells, then the most equation cells | Same, shape only |
| Stack | No save; authored 5x5 only | n/a | Same |
| Snake | No save; authored 6x6 only | n/a | Same |

The shared window rule: score every window that fits on the board, take the
highest, break a tie by the second measure and then by the first window in
row-major order. The origin is clamped so the window never leaves the board.
An opening carries its own small window, chosen by the same rule (Minesweeper
columns 2 to 5 of rows 1 to 4; Merge rows 2 to 4, columns 1 to 3, at 78 and
96 pt).

What a saved face may never show: Sudoku's solution; a Minesweeper mine under
a hidden cell; Nonogram's solved picture; the rank or suit of a face-down
card, the stock or the waste in Klondike; Five Letter's answer; a Word Grid word the player has not
found; a Math Crossword blank's answer. Each mapper reads only what the player
can already see on the board, and a malformed save gives no face (the tile
falls back to the opening) and never traps.

**The small-size rule.** A glyph is drawn only at 8pt or larger
(`FaceMetrics.minimumGlyphPointSize`); one under the floor is dropped and its
cell keeps its tone, so a small tile still shows the board's shape. There is
no separate small-size face and no icon fallback. Glyph size is a fraction of
the cell side by length (one character 0.56, two 0.44, three 0.34, four or
more 0.27). Tiles of 78 pt and smaller (`FaceMetrics.compactTileSide`) draw a
face's compact window when it has one, so Minesweeper counts and Merge values
up to two digits clear the floor; Merge values of 128 and up are still
dropped there. A window can raise that limit for its own face
(`FaceWindow.maxTileSide`). Merge raises it to 96 pt
(`MergeFace.compactTileSide`), because the whole 4x4 on the 96 pt selected
tile would draw 16, 32 and 64 at 7.97 pt and drop them as the tile grew; its
window there draws two digits at 10.7 pt and three at 8.3 pt, and drops only
four-digit values. Minesweeper's whole 5x5 keeps its counts at 96 pt, so it
keeps the 78 pt limit. A face-up card whose rank and suit together fall under the
floor draws its suit alone at 0.76 of the cell, red or black. At 78 pt Five
Letter and Math Crossword drop their letters and numbers and read by shape
and tone. The 44 pt strip shows tones only: every glyph falls under the
floor there.

The tile (`HomeGameTile`, `Screens/`):

| Tile | Where | Piece | Radius |
|------|-------|-------|--------|
| 78 pt | The drawer grid, with the title below | large, filled with the game's color | `radii.card` |
| 96 pt | The selected game in the open strip, with its title | large, filled | `radii.card` |
| 44 pt | The other games in the open strip, no title | regular, filled | `radii.chip` |
| 120 pt | Home's lead (§3.10), caption and title below | large, filled | `radii.card` |
| 88 pt | Home's Continue pieces, two in a row | large, filled | `radii.card` |
| 88 pt | Home's pins, three to a row (two at accessibility sizes) | large, filled | `radii.card` |
| 88 pt | Try something new and Best while watching, three across a horizontal shelf | large, filled | `radii.card` |
| 44 pt row | Home's See all row: not a piece, flat, full width, `body` text and a chevron | none | n/a |

The face is inset by a tenth of the tile on each side. The title is
`RoundedType` caption, semibold, `textPrimary`, at most two lines, one word
per line, scaling up to the first accessibility size and shrinking after.

**Self-play.** An unsaved face shows its authored opening; its three to five
scripted moves are stored as data, and no game engine runs on the drawer. One
face plays at a time, one move per 900 ms (`FacePlaybackTiming.tick`); after
its last move it rests one tick and the turn passes to the next game in
drawer order, which starts from its opening. A saved face never plays. The
loop stops whenever the grid is not on screen: a game open, the drawer
expanded, a sheet up, or the app in the background. No haptic and no sound.

**Motion off or Reduce Motion:** the loop never starts and every face holds
its opening. Saved faces are unaffected.

**Accessibility:** the face is hidden from VoiceOver. The tile is one button
labelled with the game's title, and a tile showing a saved position has the
value "In progress". A saved face carries no timestamp, badge or dot.

### 3.10 Home

Home is §0 rule 1 made concrete: one thing first, the player's own things
next, the rest one step back. It is the first tab and a cold launch always
opens on it (§6). Everything on it is a piece (§3.8) wearing a mini-board face
(§3.9); section headers and the See all row are flat.

Set on device by Gabe, 2026-12-06, arrangement Stacked. He compared three
built arrangements (Stacked, Shelf, Pins first) on his iPhone in 20-12 and
picked Stacked, with these changes, all built in 20-13: a pin hides from Home
while its game is in progress; a Five Letter Daily from an earlier day is not
offered (Daily stays on its day); a pin's title is the game on one line, its
mode in the caption above; titles never start a line with the middle dot;
"Fits beside a video" became "Self-paced"; the panel's Pin game reads in the
theme's text color. Shelf, Pins first and the switch between them are
deleted; every build draws Stacked.

**Sections, in order.** One column, `spacing.xl` between sections, `spacing.m`
margins. A section with nothing in it is absent, header and all; Home never
shows an empty section or a placeholder (D-21). Until the first scan of the
saves finishes Home draws only its background, so a returning player never
sees the first-game lead flash before their save.

1. **The lead**, no header. The newest unfinished game, captioned "Resume" and
   titled with its mode ("Sudoku · Free · Easy"); a tap resumes it with no
   prompt. With nothing to resume, the Featured game (Minesweeper Easy, the
   catalog's `featured`) captioned "A good place to start".
2. **Pinned**, header "Pinned" with Edit. Present when at least one pin shows.
3. **Continue**, header "Continue". The lead counts as one of the newest
   three: Continue holds the next two, captioned "Resume", each resumed with
   no prompt. Below them a quiet See all row only when a fourth save exists.
   See all pushes "Unfinished games", every offered save newest first, each
   row resumed with no prompt; empty, it says "No unfinished games." and
   "Anything you leave mid-play will wait here."
4. **Try something new**: up to three games in Library order that have no
   save, no pin, are not watch-friendly and are not the Featured lead.
   Captioned with the game's short description.
5. **Best while watching**: up to four of the watch-friendly games (Merge,
   Nonogram, Sudoku, FreeCell, a fixed mark in the catalog) with no save and
   no pin, in Library order, captioned "Self-paced".

Discover (4 and 5) comes from the catalog's order and marks only, never from
play history, so the same saves and pins always give the same Home. No game
appears twice among the lead, Try something new and Best while watching. Both
are horizontal shelves, three across (two at accessibility sizes); a shelf
with more games than fit narrows its columns so the next one peeks in.

**Which saves Home offers.** A save is offered when its slot knows the route
that resumes it, so Home never shows a piece that cannot open its board.
Stack and Snake have no saves. A daily save is offered only on its own day:
an unfinished Five Letter Daily from an earlier day is not the lead, not in
Continue or See all, and never resumed from Home; today's is. Gabe's reason:
the product is moving toward streaks, a reward for playing that day. Home
only leaves it out; the save is untouched, Library still shows it, and the
game handles it as before.

**Pinned.** Up to six pins (`PinStore.capacity`), in the player's order;
the app never adds, removes or reorders one. Three to a row, two at
accessibility sizes.

- A **mode pin** is titled with its game and captioned with its mode ("Free ·
  Medium"); a tap launches that mode and the game asks about any save, as a
  Library chip does (D-08).
- A **whole-game pin** is titled with its game and captioned "All modes"; a
  tap raises the game's panel as a sheet (D-13). Stack and Snake, with no
  modes, have no caption and launch directly.
- The title stays on one line below the accessibility sizes, shrinking to at
  most 0.75 for a long name ("Math Crossword" on a 375 pt screen); Try
  something new and Best while watching follow the same rule. At
  accessibility sizes a title may wrap.
- **Pins hide while in progress.** A pin is hidden from Home while a save it
  would open is offered: a mode pin for its mode's save, a whole-game pin for
  any of its game's saves. The game shows once, through the lead, Continue or
  See all, and the pin returns when that game is finished. Hiding changes no
  pin, order, cap or backup. With every pin hidden there is no Pinned section.
- **Edit.** The header's Edit and Done switch the section into Edit, which
  lists every pin, hidden ones included, each wearing its saved board when it
  has one. In Edit a pin does not launch and carries no menu; a remove control
  sits on its top-leading corner, and dragging a pin moves it from the first
  touch, with no long press. Removing the last pin ends Edit with the section.
  Removing a pin never touches a save.
- **Six pins.** At six, every control that would add a pin is disabled; the
  panel shows one line, "Six pins is the most. Remove one on Home to pin
  another.", and a menu's Pin item is disabled with "Six pins is the most".
  Nothing pops up.

**The panel.** The mode panel is one component shown two ways: a sheet from
Home (medium and large detents) for a whole-game pin or a suggested game, and
in place under the selected tile in Library. Its header wears the game's face
on a flat tile, its Pin game control pins the whole game, and each mode chip
carries its own pin toggle. Words in the panel are in the theme's text color;
the game's color marks only glyphs, because a game color as text was
unreadable on dark presets (Math Crossword's purple on Dracula).

**Long-press menus.** The lead and each Continue piece offer "Pin" or "Unpin"
with their mode ("Pin Sudoku · Free · Easy"); a pin offers "Unpin"; the Featured lead and every Discover
piece offer "Pin game" or "Unpin game". The same items are the piece's
VoiceOver actions (enabled ones only). None while Pinned is in Edit. They
edit pins only, never a save.

**Faces and playback.** Saved faces (the resumed lead, Continue, a pin in
Edit) hold still (D-04). Every unsaved face takes its turn, one at a time, in
on-screen order: the Featured lead, the shown pins, Try something new, Best
while watching; one move per 900 ms, as in the drawer (§3.9). Each tab runs
its own loop, so at most one face plays per tab. Home's stops when Home is not
the selected tab, a game is open, Pinned is in Edit, a sheet is up, the app is
not active, or animations are off or Reduce Motion is on.

**Words.** A piece's caption sits above its title; an empty caption keeps its
line so titles in a row line up. Captions and titles break only between their
" · " parts, and a line never starts or ends with the dot (`HomePieceTitle`): "Sudoku · Free · Easy"
on one line when it fits, else "Sudoku" over "Free · Easy", else one part per
line. Text scales to the first accessibility size.

**Accessibility.** Each piece is one button. Labels: a save "Resume
<mode>", a mode pin or a game that launches "Play <name>", a game with modes
that opens its panel "Choose a mode for <game>", a Best while watching piece
adds ", fits beside a video". A saved face adds the value "In progress". The
face itself is hidden (§3.9). See all reads "See all unfinished games".

**Never on Home:** timestamps, badges, counts, dots, streak or purchase
prompts, or anything that interrupts.

---

## 4. Typography Rules

| Use case | Token |
|----------|-------|
| Board numbers / given values | `theme.typography.title` or `theme.typography.headline` + `.weight(.semibold)` |
| Player-placed values | `theme.typography.title` (same size — board must stay visually consistent) |
| Pencil notes / marks | `theme.typography.caption` |
| Timer (all contexts) | `theme.typography.monoNumber` full; `theme.typography.caption` compact — always `.monospacedDigit()` |
| Chip labels | `theme.typography.body` full; `theme.typography.caption` compact |
| Mode pill labels | `theme.typography.headline` full; `theme.typography.body` compact |
| Win time (Sudoku end card) | `RoundedType.winTime` (largeTitle, heavy, rounded) with `.monospacedDigit()`, `accentPrimary`; the only timer that is not `monoNumber` |
| Number pad digits (Sudoku) | title size, bold, rounded (`RoundedType`), one line. At accessibility text sizes the digit and its remaining count scale down to fit the key, to no less than 0.4 (the default-size digit at the largest setting); at standard sizes they never scale. The label scales for width only, so the key keeps its height |
| Mode pill labels (Sudoku) | rounded (`RoundedType`), headline full, body compact |
| Screen titles (nav bar) | Default `navigationBarTitleDisplayMode(.inline)` |
| Empty state copy | `theme.typography.body` or `.callout` |
| Loading text | `theme.typography.body` |

**Rule:** Never use a monospaced font for anything except timers and numeric
game values where digit-width jitter would be visually disruptive. Avoid
bold weights on secondary content — weight communicates hierarchy.

---

## 5. Layout Rules

### 5.1 Standard game-screen structure
Every game view uses this ZStack / VStack skeleton:

```
ZStack {
    theme.colors.background.ignoresSafeArea()       // 1. background

    VStack(spacing: theme.spacing.s) {
        gameInfoRow                                  // 2. timer + lives (if applicable)
        boardView                                    // 3. board, layoutPriority(1)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, theme.spacing.m)
            .layoutPriority(1)
        modePillRow                                  // 4. mode pill + action buttons
        numberPadOrControls                          // 5. number pad or extra controls (if applicable)
    }
    .padding(.bottom, theme.spacing.l)

    endStateOverlay                                  // 6. win/loss banner (conditional)
}
```

### 5.2 Info row
- Timer is always on the **left**.
- Lives chip is always on the **right**.
- `Spacer()` between them so they hug their respective edges.
- No third element between timer and lives — if a game has a score/count,
  it goes in the toolbar or a separate header row.

### 5.3 Board
- Always `layoutPriority(1)` so the board wins any height conflict with chrome.
- Always `.padding(.horizontal, theme.spacing.m)` — the board must never
  bleed to the screen edges.
- Always `.frame(maxWidth: .infinity, maxHeight: .infinity)` — fill the
  available square.
- Fit the whole board to both the offered width and height. Preferred cell
  sizes never force content outside the viewport or beneath another control.
- Neither games nor their shared hint container impose a minimum viewport
  height or scroll the whole game. Only long hint explanations may scroll.

### 5.4 Mode pill row
When a game has a mode pill, it lives in a dedicated row between the board
and the number pad (or as the bottom control if no numpad). Structure:

```
ZStack(alignment: .center) {
    modePill                                         // truly centered
    HStack {
        Spacer()
        actionButton                                 // erase or flag button, trailing
    }
    .padding(.horizontal, theme.spacing.m)
}
.frame(maxWidth: .infinity)
```

The ZStack centers the pill regardless of the action button's width.

### 5.5 Number pads
- Digits or controls span the full available width (no 10th button off-axis).
- Remove/erase actions float **outside** the pad row so the pad items can
  space evenly.
- Exhausted digits dim to `theme.colors.textSecondary` and become `.disabled`.
  Show remaining count as a sub-label to spare the player mental tracking.

---

## 6. Navigation Rules

**Root.** Two system tabs, Home and Library (sketch 010 variant D, approved
2026-11-26). A cold launch always opens on Home; the selected tab is never
remembered across launches. Each tab keeps its own navigation stack, so Back
returns to the tab the game was launched from. The tab bar is hidden while a
game is open, because every game layout and every Video Mode zone assumes the
full height. The Video Mode button (leading) and the profile menu with Stats
and Settings (trailing) sit at the top of both tabs, identical on each, and
are never tabs. Their sheets are presented once, from the root, never from a
tab's content. Because Back can lead to either tab, the back control names no
place: its label is "Back" (§9).

A whole-game pin or a suggested game raises the game's mode panel as a sheet
from Home (medium and large detents); Library opens the same panel in place
(§3.10). Back from a game returns to the tab it was launched from.

| Element | Placement | Size | Icon |
|---------|-----------|------|------|
| Back | `topBarLeading` | 44 × 44pt hit target | `chevron.backward` 18pt semibold |
| Restart | `topBarLeading` (paired with Back) | 44 × 44pt | `arrow.counterclockwise` 18pt semibold |
| Game menu (difficulty / mode) | `topBarTrailing` | 44 × 44pt | `ellipsis.circle` or `gearshape` |

**Rules:**
- `navigationBarBackButtonHidden(true)` on every game screen — always use
  the custom back chevron (the system back button doesn't match the app chrome).
- `.navigationBarTitleDisplayMode(.inline)` — no large titles on game screens.
- The game menu at trailing handles difficulty/mode selection. Never put
  difficulty chips or mode selection inline in the nav bar title area.
- Compact (Video Mode small zone) toolbar: difficulty menu collapses to icon-only
  (`compact: true` on toolbar menus) so it fits beside the PiP corner.

### 6.1 Assist entry points
- During normal play, every game with an assist exposes a dedicated 44 × 44pt
  `lightbulb` toolbar button. Do not hide the primary help path inside Settings
  or make the player infer that the overflow menu contains it.
- Present help in the shared in-game coach card: one plain-language instruction,
  optional progress, one direct action, and a dismiss action. The card persists
  until dismissed or until every highlighted action is complete.
- Dismissing the coach card hides only its words. Board guidance persists until
  the player completes the specific hinted action: reveal the named square,
  place the named digit, finish every Fill/X target, trace the word, or make
  the suggested card move. Unrelated moves never consume a board hint.
- The coach card is layout content, never a board overlay. It reserves space
  through the shared assist inset so the highlighted cell/card and its
  destination stay visible while the explanation is open.
- The instruction names the action the board expects. For example, Nonogram
  says **Fill** and **mark X**; it never describes a result only by color.
- A direct cell reveal is a fallback after an honest deduction is unavailable,
  not the first response. Using it counts as an assist under the same record
  rules as a talkthrough.

---

## 7. Video Mode Rules

### 7.1 Large zones (.largeTop / .largeBottom)
- **`.largeTop`** (band covers the nav bar): hide the nav bar entirely
  (`.toolbar(.hidden, for: .navigationBar)`) and replace it with
  `VideoCompactControlRow` or a game-specific equivalent following the §3.5
  rules exactly. Compact row at the **bottom** edge (opposite the band).
- **`.largeBottom`** (band covers only the bottom): render the **off-path
  chrome unchanged** — nav bar, full header/score, full mode pill. The
  `videoModeAware` band inset alone shrinks the board (§7.7 necessity
  principle, 2026-07-09). Consolidate into a compact row ONLY when keeping
  the off-path chrome would push the board below its §7.5 floor or make a
  bottom input surface unusable — show the arithmetic in the file header
  when invoking this (current escape-hatch holder: Sudoku, whose board +
  number pad + pill stack genuinely doesn't fit under a nav bar + header).
- Key game info that would be hidden in the compact row (e.g. lives, timer)
  moves to **board corner overlays** — `topLeading` for lives, `topTrailing`
  for timer — padded inside the board's horizontal margin.
- Board overlays are always `allowsHitTesting(false)`.

### 7.2 Small zones — info chips
- Show **at most 2 chips**: lives (if applicable) + timer.
- Never show the size/difficulty chip in small zones — the board makes the
  size apparent. Strip it out.
- Pack chips to the corner **opposite** the PiP:
  - PiP on left → chips on right (trailing)
  - PiP on right → chips on left (leading)

### 7.3 Small zones — mode picker
- Full-size mode pill in top-corner small zones (player taps it frequently;
  the vertical space is available).
- Compact mode pill in bottom-corner small zones (packed in the chrome cluster,
  vertical space is tight).

### 7.4 Small zones — shared reservation
- `VideoModeAware` reserves a 200pt band at the selected top or bottom edge.
  This is the existing conservative PiP footprint, now owned in one place.
- Board, controls, and hints all lay out inside the remaining area. Moving
  chips aside alone does not protect a full-width board from the video.
- Never add another per-game 200pt bottom padding; that double-reserves space.
- Corner-specific toolbar routing remains opposite the selected PiP corner.

### 7.5 Preferred cell sizes (board games)
- Prefer the normal game-specific size (Minesweeper 18pt, Nonogram 14pt), or
  12pt in Video Mode, whenever the available viewport permits it.
- The entire board must still fit when a video and a hint share a small
  screen. Fit to the actual bounds rather than enforcing a floor that hides
  rows. Minesweeper retains its existing user-controlled pinch zoom.
- Keep complete accessibility labels for every cell, including row/column.

### 7.6 Off-path contract
- `videoModeStore.isEnabled == false` must be byte-identical to the non-Video
  Mode layout. No size changes, no layout shifts, no chip changes.

### 7.7 Necessity principle (2026-07-09)
User directive; overrides §7.1's original unconditional consolidation and the
`VideoModeSlotRouter` blanket anchors wherever they conflict:

> **Chrome may only change from its off-path form when the selected PiP zone
> actually covers it, or when keeping it would push the board below its
> documented floor.**

- Bottom-PiP zones (`.largeBottom`, `.smallBottomLeft`, `.smallBottomRight`)
  cover no top chrome — nav bar, back chevron, and top-anchored score/header
  elements stay byte-identical to off-path there.
- Top-PiP zones cover no bottom chrome; same logic mirrored (bottom-anchored
  inputs like Sudoku's numpad or the word-game keyboards ARE threatened by
  bottom zones — that's a legitimate reason to adapt them).
- Never demote a premium element (full-size score overlay, full header, full
  mode pill) to a compact variant in a zone where its off-path position is
  unobstructed and space isn't needed.
- Apply per-corner in small zones: `.smallTopLeft` covers only leading top
  chrome; `.smallTopRight` covers only trailing top chrome. Move the covered
  element, leave its neighbor alone. Per-game divergence from the router's
  anchors happens in the game view (the router encodes the common case).
- Exception: small-zone layouts that were explicitly user-tuned in the
  2026-05-14 feedback rounds (Minesweeper / Merge / Nonogram compact
  small-zone chrome) predate this principle and stay as shipped.

### 7.8 Assists in Video Mode
- Every assisted game keeps a visible lightbulb action in Video Mode. Large
  zones use a compact icon action in the control row; small zones place the
  standard toolbar action at the same router anchor as the menu, opposite the
  PiP. Do not rely on an overflow menu that a Video layout may remove.
- The coach card reserves layout space at the vertical edge opposite the PiP:
  bottom for top zones, top for bottom zones. It never overlays the board or
  the highlighted target. The card is temporary coaching, not a persistent
  info chip, and must still respect the §7.5 board floor.

---

## 8. Haptic Design

### 8.1 Haptics carry information, not just feeling
Each haptic pattern in the vocabulary maps to a distinct event class. A
player who has played for ten minutes can close their eyes and feel the
difference between a safe cell reveal, a wrong move, and a win. That
differentiation is intentional and must be preserved — do not reuse the
same haptic for events that have different meanings or severity.

The haptic vocabulary is a shared language across all games. "This weight
means a normal move" is a promise the app makes to the player. Breaking that
promise in one game undermines trust in the whole suite.

### 8.2 Haptic vocabulary

All haptic events are gated on `settingsStore.hapticsEnabled`. Never fire
a haptic without checking this first.

| Class | Pattern | Meaning |
|-------|---------|---------|
| Normal move | `.impact(weight: .light, intensity: 0.7)` | Standard board interaction — placing a digit, revealing a safe cell, filling a Nonogram cell |
| Secondary action | `.selection` | A distinct but lesser interaction — adding a pencil note, flagging a cell, marking a Nonogram cell |
| Milestone completion | `.impact(weight: .medium, intensity: 1.0)` | A meaningful sub-goal reached — completing a Nonogram row/column, correctly completing a Sudoku row, column or box. Sudoku fires it only when the unit is full and correct; a full unit with a wrong digit fires nothing |
| Wrong move | `.error` | An incorrect action with a consequence — wrong digit, hitting a mine, wrong fill |
| Mode toggle | `.impact(weight: .light)` | UI state change with no board consequence — switching Reveal/Flag, Value/Notes |
| Win | `.success` | Game complete — always exactly once per win, fires before the end banner appears |

**Rules:**
- Never fire two haptics simultaneously for the same event. If an event could
  map to two patterns, use the one that best represents the consequence
  (e.g. a cell that triggers both a placement AND a row completion fires
  `.medium` for the milestone, not both).
- The trigger is always an incrementing view-model counter (`placeCount`,
  `wrongAttemptCount`, `winCount`, etc.), never a Bool toggle. Booleans miss
  rapid double-fires; counters do not.
- Attach `.sensoryFeedback` to the board view, not to individual cells or
  buttons. One attachment point per event class per game view.

### 8.3 Designing new haptics
When adding a new game interaction, answer these questions before writing code:

1. **What class does this event fall into?** (normal move, secondary, milestone,
   wrong, toggle, win) — use the existing vocabulary, don't invent new weights.
2. **Is the haptic fired once per user action, or once per event outcome?**
   (e.g. if the user places a digit that happens to complete a box, fire the
   milestone haptic, not both milestone + placement)
3. **Does the player expect physical confirmation for this action?** If yes,
   it must fire even without animation. Haptics and animations are independent
   — turning off animations must not silence haptics.
4. **Can this fire on rapid repeat?** If so, test that the counter-trigger
   approach handles it correctly and doesn't coalesce haptics.

---

## 9. Accessibility

Every interactive element must have an `.accessibilityLabel`. Every
informational view that contains multiple sub-elements should use
`.accessibilityElement(children: .ignore)` plus a single composed label.

| Component | Rule |
|-----------|------|
| Back button | `"Back"` (true from either tab, §6) |
| Restart button | `"Restart puzzle"` / `"Restart game"` (game-specific) |
| Erase button | `"Erase"` |
| Lives chip | `.accessibilityElement(children: .ignore)`, label `"X of Y lives remaining"` |
| Timer chip | label `"Time elapsed"`, value spoken as "X minutes Y seconds" |
| Mode pill segments | `.isButton` + `.isSelected` on the active segment |
| Number pad digits | `"Place N, M remaining"` |
| Board cells | Game-specific, includes cell state (empty / given / placed / flagged) |
| Home piece | One button, label composed of the action and the game and mode: "Resume Sudoku · Free · Easy", "Play Stack", "Choose a mode for Merge", plus ", fits beside a video" in Best while watching; value `"In progress"` when its face is a saved position; the face hidden (§3.10) |
| Home pin | As a Home piece, labelled with the pin's full name; named actions Move earlier, Move later and Remove pin (in Edit or not, the first pin has no Move earlier and the last no Move later) and Unpin outside Edit; a move announces "Moved to position N of M" |
| Drawer game tile | One button labelled with the game's title; value `"In progress"` when its face is a saved position, empty otherwise; the mini-board face is `.accessibilityHidden(true)` (§3.9) |

Dynamic Type: all text views must respond to Dynamic Type scaling unless
the view is inside a fixed-height chip that would break layout. In those
cases, use `minimumScaleFactor` rather than disabling Dynamic Type entirely.

---

## 10. Animation Design

### 10.1 Animations explain causality, not just change state
An animation is not decoration. It is an explanation: "this happened,
and it led to that." The win-sweep wash says "you won." The board shake
says "that move was wrong." Confetti says "celebrate." Without these, state
changes are abrupt and cold — the banner just appears, no story.

Design animations as the visual counterpart to haptics. A wrong move is:
haptic (`.error`) + animation (shake) + visual state (lives decrement).
All three reinforce the same message. No single element carries the full
weight — they work as a layer.

### 10.2 Animation vocabulary

All animations that are not strictly functional (i.e., all animations that
exist to express delight, consequence, or mood) must be completely suppressed
when `accessibilityReduceMotion == true` OR `settingsStore.animationsEnabled == false`.
Use a Bool gate on the trigger. Hard-cutting is correct — do not substitute
a "softer" or "reduced" animation. Skip it entirely.

Counter-triggered keyframe animators are the exception to "gate on the
trigger". Sudoku's unit wave, win wave and wrong-cell shake keep a plain
counter as their trigger and put the gate on the keyframe values, so a gated
run plays a flat track and nothing moves. A gate inside the trigger expression
(`motion ? count : 0`) changes the trigger's value when the setting flips,
which replays the animation at the moment the player turned motion off.

| Class | Animation | When | Gate |
|-------|-----------|------|------|
| Wrong move | 4-keyframe horizontal shake, 8pt magnitude, 0.1s/frame. **Sudoku:** only the wrong cell shakes (offsets -4, +4, -3, 0 pt over 0.35s), never the board or screen, and the wrong digit is not shown | Immediately on wrong action | `reduceMotion` + `animationsEnabled` |
| Win wash | `.phaseAnimator([0, 0.25, 0])` easeInOut `theme.motion.slow`, success tint | Immediately on win, before banner | both |
| Confetti | `ConfettiView`, `.opacity` transition, fires before banner | Win only | both |
| End-state appear | `.easeOut(duration: 0.3)` + `.opacity.combined(with: .scale(0.96))` | After win/loss pre-roll delay | `animationsEnabled` only (the overlay itself is functional) |
| Mode pill transition | Active-segment thumb slides via `matchedGeometryEffect`, `.spring(response: 0.3, dampingFraction: 0.82)` | Mode toggle | both (hard-cut to instant) |
| Chip count update | Numeric roll via `.contentTransition(.numericText(value:))` + `theme.motion.ease` | Any counter change (score, best, mines, found words) | both (hard-cut to instant) |
| Press feedback | `PressableButtonStyle` (`Core/`) — scale 0.94 (0.97 large surfaces) + slight dim, spring back on release. Sudoku's pad, erase and Value/Notes use the piece (§3.8) instead; other games keep this until Phase 20.1 | Finger down on pads, keyboards, Home tiles | both (dim stays; scale cuts) |
| Tile slide (Merge) | Position glide keyed by `MergeTile.id`, `.spring(response: 0.24, dampingFraction: 0.9)`; spawn scales in delayed 90ms; merged tile pops 1.15× keyframe | Every swipe | both (hard-cut to instant) |
| Placement pop | Placed value scales in (`.scale(0.55) + .opacity` transition, spring ~0.25s) — Five Letter typing (1.12× keyframe). **Sudoku:** digits scale in from 0.3 scale and 0.2 opacity on a 0.45s spring (`response 0.45`, `damping 0.6`, slight overshoot); removal cuts | On placement / letter entry | both |
| Used-up digit pulse (Sudoku) | The pad key of a digit whose ninth copy was just placed scales to 1.12 for 350ms on a spring (`response 0.25`, `damping 0.5`). Motion off: no scale at all, the key sits flat with its strike (§3.8) | On the placement that uses up the digit | both, and the scale itself is gated, not only its animation |
| Unit wave (Sudoku) | A correctly completed row, column or box ripples out from the placed cell: 45ms per step, 0.7s per cell, peak at 35% with accent fill, background-colored digit and 1.08 scale. A full unit holding a wrong digit does not ripple. Motion off: static 22% accent glow for 1.2s | On the placement that completes the unit | both |
| Win wave (Sudoku) | All 81 cells ripple by distance from the final placement, same per-cell curve; at most 16 steps, so it finishes inside the 1500ms pre-roll. Motion off: the success wash only | On win, before the banner | both |
| Win count-up (Sudoku) | The end-card time counts 0 to the final time over 1.1s, cubic ease-out, starting 0.3s after the card appears. Motion off or Reduce Motion: the final time at once. VoiceOver always hears the final time | When the win card appears | both |
| Guess reveal (Five Letter) | Mark colors sweep the row left→right, `theme.motion.normal` easeInOut, 60ms/column stagger | On guess submit | both |
| Pin drag settle (Home) | A dragged pin follows the finger from the first touch; on a drop it settles into its new place, and a cancelled drag settles back, on `.spring(response: theme.motion.normal, dampingFraction: 0.82)`; a VoiceOver move uses the same settle. It explains where the pin went. A completed drop that moved a pin fires `.selection` | On drop, cancel or a VoiceOver move | both: instant with animations off or Reduce Motion on; the haptic only with haptics on |
| Face self-play (drawer) | One unsaved mini-board face at a time plays its three to five scripted moves, one per 900 ms, rests one tick, and the turn passes (§3.9). A saved face never plays | While the drawer grid is on screen and the app is active | both: the loop does not start and every face holds its opening |

The shared gate idiom is `feedbackAnimation(_:value:)` (`Core/MotionGate.swift`)
— it reads both gates from the environment so props-only leaf views stay
prop-driven. Imperative `withAnimation` call sites read the same two
environment values and pass `nil` when gated.

### 10.3 Pre-roll sequencing
Significant end states have a deliberate delay before the banner appears.
This gives the animation a moment to breathe and the player a moment to
absorb what happened before being prompted to act.

| Outcome | Pre-roll | What plays during |
|---------|----------|-------------------|
| Win | 1500ms | Win wash + confetti (Sudoku: the win wave ripples the board outward from the final cell) |
| Game over | 500ms | Board settle (no wash or confetti) |

If animations are disabled, pre-roll is skipped — the banner appears
immediately. Never add a `Task.sleep` for the sole purpose of artificial
delay when animations are off.

### 10.4 Animation does not carry exclusive information
A player with animations disabled must still understand everything that
happened. Meaning must always exist in the visual state (color, icon,
text) independently of animation. Examples:
- Wrong-move shake: the lives chip already decrements and the cell may flash
  `danger` color — the shake is additional emphasis, not the only signal.
- Win wash: the end banner fully communicates the win — the wash is a mood
  layer.
- Confetti: purely celebratory — no information content.

If removing an animation would leave the player unable to understand what
happened, the animation is carrying information it shouldn't. Fix the static
visual state first, then add the animation on top.

### 10.5 Designing new animations
When adding a new game state or interaction, answer these questions:

1. **Is this a consequential state change?** (wrong move, milestone, win, loss)
   — It should have an animation. Lightweight UI state changes (mode toggle,
   press feedback) get the short micro-motions in the §10.2 vocabulary —
   never longer than ~0.3s, never blocking input. Anything beyond that
   (flourishes on simple taps) is decoration and should be cut.
2. **What does the animation communicate?** Write the sentence. "This
   animation says: ___." If you can't fill in the blank, the animation
   is decoration and should be cut.
3. **What is the Reduce Motion / animations-off fallback?** State it
   explicitly. Usually: immediate cut to the new state.
4. **Does it compound with haptics?** Map the animation to its haptic
   counterpart in §8.2 — they should fire as a unit.
5. **Does it respect the pre-roll sequence?** If it plays before the end
   banner, confirm it completes before the banner appears.

### 10.6 The compound rule
Every significant event gets a feedback triple — visual state change,
haptic, animation. Document all three when designing a new event.

| Event | Visual | Haptic | Animation |
|-------|--------|--------|-----------|
| Normal move | Cell fills / digit appears | `.light(0.7)` | Placement pop (§10.2) |
| Wrong move | Cell flashes `danger`, lives decrement | `.error` | Board shake |
| Correctly completed row, column or box | Accent ripple from the placed cell (Sudoku); hint row/col dims or highlights elsewhere | `.medium(1.0)` | Ripple (§10.2 Unit wave) |
| Win | Board locks, end banner queues | `.success` | Wash + confetti → banner |
| Loss | Board locks, end banner queues | None (error already fired on last wrong move) | Banner only |
| Mode toggle | Pill segment activates | `.light` | Thumb slides (§10.2) |

---

## 11. Empty States and Loading

Every screen that loads data asynchronously must have an explicit loading
and empty state — no blank white rectangles, no silent spinner.

**Loading pattern:**
```swift
if viewModel.board != nil {
    boardView
} else {
    Spacer()
    Text(String(localized: "Loading puzzle…"))
        .font(theme.typography.body)
        .foregroundStyle(theme.colors.textSecondary)
    Spacer()
}
```

**Empty fallback (no content bundled):**
```
"No puzzles bundled yet"   — Nonogram / Sudoku style
"No games played yet."     — Stats screens
"No best times for Hard."  — Per-difficulty best-time cards
"No unfinished games."     — Home's See all list, over the secondary line
                             "Anything you leave mid-play will wait here."
```

Home itself has no empty state: with nothing saved it leads with a first
game and shows no Continue section at all (D-21).

Spacer() above and below centered text, so it appears vertically centered
in the available space. Never show an empty container.

---

## 12. Game-Specific Rules

These rules capture decisions that are specific to individual games but
must remain consistent across updates, Video Mode changes, and new phases.
When in doubt, check these before changing chrome for a specific game.

### 12.1 Minesweeper
- No lives chip — Minesweeper has no lives mode; first touch is always safe.
- Mode pill: Reveal / Flag. Always present during active play; hidden on terminal state.
- Difficulty changes via toolbar menu (restartWithOverflowMenu in Video Mode).
- Preferred cells: 18pt off-path, 12pt in Video Mode; actual viewport bounds take precedence (§7.5).
- The MagnifyGesture / pinch-zoom stack in `MinesweeperBoardView` must never
  be touched when making Video Mode or layout changes (D-17 contract).
- First-tap safety: mine placement deferred until after first tap; tapped cell
  + 8 neighbors excluded. A first-tap loss is a P0 bug.
- A hint first explains a provably safe square and marks any mines inferred by
  that proof. Only when no deduction exists may it offer a safe square reveal;
  never present a guess as logic.

### 12.2 Merge
- Mode pill (Win / Infinite): shown in full off-path layout.
- **Video Mode large-zone compact row: no mode picker.** Switching Win/Infinite
  mid-game doesn't make sense — the mode picker is omitted (pass `EmptyView()`
  as the picker slot). Mode change remains accessible via the Restart overflow menu.
- No timer chip — Merge has no timed play.
- No lives chip — Merge has no lives mode.
- Swipe-driven board: the `MergeBoardView` swipe gesture stack must never be
  modified when making Video Mode or layout changes (D-MG-17 contract).

### 12.3 Nonogram
- Lives chip: `NonogramLivesChip`, hearts, only when `gameMode == .lives`.
- A talkthrough carries separate Fill and X target sets. Each target gets an
  action marker on its cell, and completed targets disappear individually;
  dismissing the coach card leaves those markers in place until the full step
  is resolved.
- At zero lives, record the loss once and freeze the timer. **Keep Solving**
  preserves the board and turns the lives chip into a Practice indicator;
  further mistakes are corrected without another life loss. Completing the
  board in Practice creates no second result.
- Row hints: render as one trailing-aligned proportional-digit sequence with
  centered-dot clue boundaries (`1·5·11`, never ambiguous whitespace such as
  `1 5 11`). The separator uses `textTertiary`; each clue independently keeps
  its normal, targeted, or crossed-off styling. Column hints remain vertically
  stacked because line breaks already provide explicit boundaries.
- Hint cross-off: an exact completed run may cross immediately when its clue
  value occurs only once in that line. Repeated values cross only when a
  player-visible chain of fills and X separators connects the run to the left
  or right edge. Do not expose a duplicate clue's identity solely because the
  internal solver can prove its position; completing the full line crosses all.
- Board targeting: touch-down previews the candidate cell with an accent
  outline and accents its row/column hints; touch-up commits. Before the
  gesture crosses the smear threshold, sliding adjusts the candidate without
  mutating the board so dense 20×20 cells can be corrected safely.
- Swipe-to-fill: once movement crosses the cell-aware threshold, the gesture
  axis-locks and interpolates every crossed cell from the touch-down origin.
  Fast samples must never be rejected solely for landing near a cell edge.
- Small Video Mode zones: show lives + timer only — NOT the size chip.
- Large Video Mode zones: single-slot size↔lives swap in compact row slot 2
  (D-NG-01). In Free mode: size chip. In Lives mode: lives chip. Never stack
  them.
- The slide gesture / super-cell rules / hint geometry in `NonogramBoardView`
  must never be touched when making Video Mode or layout changes (D-NG-17).

### 12.4 Sudoku
- Lives chip: `SudokuLivesChip`, hearts (`heart.fill`/`heart`), only when
  `gameMode == .lives`. Identical visual treatment to `NonogramLivesChip`.
- At zero lives, use the same Keep Solving contract as Nonogram: preserve the
  board, freeze the recorded run, label the lives slot Practice, reject wrong
  values with feedback, and never record a second result.
- Large Video Mode zones: lives chip overlays board **top-leading** corner;
  timer chip overlays board **top-trailing** corner. Both `compact: true`,
  both `allowsHitTesting(false)`, padded inside the board's horizontal margin.
- Mode pill: Value / Notes. Always present during active play. A capsule
  piece (§3.8).
- Number pad: digits span full pad width; erase floats trailing in the mode-pill
  row, NOT as a 10th pad button. Pad keys, erase and Value/Notes are pieces
  (§3.8); Video Mode layouts use compact pieces.
- Remaining-count badge under each digit: dims to `textSecondary` and disables
  when count reaches 0.

### 12.6 Stack
- Video Mode: adopted (15-VIDEO-MODE-ADR.md amendment 2026-07-02). `StackGameView`
  carries `.videoModeAware(minBoardHeight: 480)`. Stack's engine is pure
  normalized-coordinate — the canvas rescales per frame, so a PiP reflow cannot
  desync state (amendment rationale).
- Video Mode zone map (§7.7 necessity principle, 2026-07-09): `.largeTop` →
  compact row at bottom (score/streak as compact chips). `.largeBottom` +
  both small-bottom zones → off-path chrome unchanged (nav bar + premium
  `.topTrailing` score overlay; the band inset alone shrinks the canvas).
  `.smallTopLeft` → only the back chevron moves (to `.topBarTrailing`);
  `.smallTopRight` → only the score overlay moves (to `.bottomTrailing`).
- No lives chip. No timer chip. Score chip: `StackScoreChip` (compact: true in
  Video Mode compact row slot 2, alongside `StackStreakChip`).
- Per-layer accent ramp (16-CONTEXT D-05/D-07): block color cycles through
  `accentPrimary → accentSecondary → success → …` via `StackPalette` — never
  hardcoded. Board background = `background` token (DESIGN.md §2).
- Perfect-drop celebration (16-CONTEXT D-08): color pulse/glow + light haptic tick
  + animated combo-streak counter. Gated by `hapticsEnabled` + `feedbackAnimation`.
  Reduce Motion: pulse collapses to instant fill; no glow.
- Game-over choreography (16-CONTEXT D-09): ~0.5 s slow-mo on losing final block +
  tower fade + banner. Game-over banner = `danger` token (DESIGN.md §2: danger =
  errors/game-over). Reduce Motion: instant cut to `danger`-token banner. No screen
  shake (brand rule). View-tier `@Environment(\.accessibilityReduceMotion)` only —
  engine/VM never read the accessibility flag.
- Haptic vocabulary: normal block land = `.impact(weight: .light)`; perfect drop =
  distinct `.light` tick; game over = `.error`. No per-frame haptics ever.
- Stats shape: `StackStatsCard` (Phase 18 D-08). Hero = High Score; rows = Average
  Score + Runs Played + Best Streak (Stack-only, persisted via `"perfectStreak"`
  BestScore row, 16-CONTEXT D-10/D-11).

### 12.7 Snake
- Video Mode: **adopted** (exemption lifted 2026-07-09; 15-VIDEO-MODE-ADR.md
  amendment 2). The original "pixel-derived grid cells" rationale was stale —
  `SnakeConfig` fixes a logical 20×32 grid and `SnakeBoardCanvas` derives
  cellSize from its own size per frame, so a PiP reflow only rescales the
  render (same property that lifted Stack's exemption). `SnakeGameView`
  carries `.videoModeAware(minBoardHeight: 480)` in HomeView; branch layouts
  in `SnakeGameView+VideoMode.swift`.
- Video Mode zone map (§7.7 necessity principle): `.largeTop` → nav bar
  hidden, compact row at bottom (compact `SnakeScoreChip` + row-height
  wall-mode menu). `.largeBottom` + both small-bottom zones → off-path chrome
  unchanged (the band inset compresses the stack; the centered ~140pt D-pad
  clears the ~108pt corner PiP on both sides). `.smallTopLeft` → back + wall
  menu re-anchor trailing, score chip stays; `.smallTopRight` → wall menu
  joins back at leading, score chip packs leading. The D-pad stays fully
  visible and tappable in every zone.
- No lives chip. No timer chip. Score chip: `SnakeScoreChip` (compact: true
  in the large-top compact row; full-size everywhere else).
- Body ramp (17-CONTEXT D-02): head = `accentPrimary`; body segments fade toward
  `surface` via opacity steps. Food = `success` (green) or `accentPrimary` fallback.
  Board background = `background` token (DESIGN.md §2).
- Direction input (17-CONTEXT D-04): swipe gesture + optional D-pad overlay. One
  direction lock per tick — reversal rejected silently (no haptic for rejected input).
- Haptic vocabulary (17-CONTEXT D-07/D-08/D-09/D-10): valid direction = `.selection`;
  food eaten = `.impact(weight: .light)`; new high score mid-run = `.success` once
  per run (17-CONTEXT D-09); game over = `.error`. Per-frame haptics: none.
- Death + eat animations gated by `feedbackAnimation` / `hapticsEnabled`. Reduce
  Motion: death drain + eat animations cut instantly to banner/state (no screen
  shake — brand rule). View-tier `@Environment(\.accessibilityReduceMotion)` only.
- Stats shape: `SnakeStatsCard` (Phase 18 D-08). Hero = High Score; rows = Average
  Score + Runs Played. No streak row (streak is Stack-only per 16-CONTEXT D-10).


### Math Crossword — fitting and placement
- The full equation grid fits both dimensions of its available area without
  scrolling. The number bank stays visible below it and wraps when necessary.
- Drag a bank tile directly onto an editable square, with a tile following the
  finger and the destination highlighted. Tapping a blank then a bank tile
  remains supported. Given numbers and equation symbols reject drops.
- Drag a placed tile back to the number bank to return it, including when the
  bank is empty. The tile follows the finger and the bank gains an accent
  outline on hover; release returns the tile with light placement feedback.
  Invalid drops cancel without mutation. Erase remains the tap/VoiceOver
  alternative. Returning a tile is one saved, undoable action.
- Match Solvara's equation feedback: incomplete equations remain neutral.
  Red highlights and error feedback appear only when all three numbers of an
  equation are filled and its arithmetic fails. Never compare placements to
  the stored answer or expose a global completion check during gameplay.
  Any complete arrangement satisfying every equation wins. Explicit hints
  may check feasibility internally and must respect valid alternatives.
- Placement uses the same session validation, inventory counts, save, hint
  invalidation, feedback, and Undo path as tapping.
- All Video Mode positions use compact controls opposite the video band.
  Erase and Undo join the toolbar, and shorter bank tiles preserve board
  height when a hint is open on the smallest iPhone.

### 12.5 Future games
When adding a new game, verify against this checklist:
- [ ] Lives chip uses hearts if the game has a lives mode.
- [ ] Timer uses `VideoModeTimerChip` from `Core/`.
- [ ] Mode pill (if applicable) follows the §3.4 spec.
- [ ] End state uses `VideoModeBanner`.
- [ ] Video Mode: `videoModeAware` modifier applied; compact row uses §3.5 rules.
- [ ] Board has `layoutPriority(1)` and `m` horizontal padding.
- [ ] Wrong move fires `.error` haptic; win fires `.success`.
- [ ] All interactive elements have `accessibilityLabel`.
- [ ] Verified legible on Classic (Chrome Diner) AND at least one Loud preset
      (Voltage or Dracula) per CLAUDE.md §8.12.
- [ ] No hardcoded colors, radii, or spacing literals.

---

## 13. What Does NOT Go Here

This document governs visual and interaction design. It does not duplicate:
- Code architecture rules → `CLAUDE.md`
- Release process → `Docs/releases/`
- Phase plans → `.planning/phases/`
- Token definitions → `DesignKit`

Changes to component shapes, color semantics, or layout patterns defined
here must update this document in the same commit as the code change. Stale
design rules mislead every future session.
