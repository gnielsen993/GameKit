# Phase 20: Personal Home - Context

**Gathered:** 2026-11-29
**Status:** Ready for planning

<domain>
## Phase Boundary

**Split 2026-11-29 (Gabe, at plan time).** The mini-board moved to the
inserted Phase 19.2, which runs first on the existing drawer grid:
`.planning/phases/19.2-mini-board-faces/19.2-CONTEXT.md`. D-01 to D-05, the
first half of D-16, and the discretion items on the look of the faces and
where the mini-board lives are owned there and are marked below. This phase
is now HOME-20 only and uses the faces 19.2 builds. The text is otherwise
kept as discussed.

Returning players reach an unfinished game or a pinned mode in one tap, and
every game stays one tap away in Library.

In scope: Home and Library as two tabs (sketch 010 variant D) in the pieces
language from Phase 19.1; the mini-board component (a game's own board as the
face of its piece) for all eleven games; Continue derived from the existing
per-mode save slots; six ordered pins with backup round-trip; Featured and
Best While Watching; the mode panel reused from the 1.6 drawer.

Not in scope: converting the ten non-Sudoku game screens to pieces (Phase
20.1); onboarding and first-pin offer (Phase 21); the Today card (Phase 22);
iCloud sync of pins; a default-landing setting; DesignKit changes.

Built on a short-lived `feat/` branch off `2.0` (roadmap; this changes the
root). Nothing in the pieces language ships until Phase 20.1 is complete
(19.1 D-02).

**Size warning for the planner.** After discussion this phase holds: two tabs
and a new root, a resume path through nine games, pins with persistence and
backup, eleven save-to-face mappers, eleven scripted loops, and two
interaction patterns the app has never had (context menus, an edit and
reorder state). Plan it as vertical slices that each leave the line
buildable, and say so if it should be split into 20 and an inserted decimal
phase.

**Gate from Phase 19: waived 2026-12-01.** The roadmap used to require the
sketch 010 player walkthrough against variant D before this phase changed the
root. Gabe closed Phase 19 without it. Nothing is owed before execution. D-06
(pin a mode) is checked in this phase's own on-device verification instead of
the walkthrough's task 3.

</domain>

<decisions>
## Implementation Decisions

### The mini-board
- **D-01 [informational]:** (moved to 19.2) A saved game's face shows real data, cropped to stay legible, never invented. Where the whole board fits at tile size, show the whole board (Merge 4x4, Five Letter's guess rows, Word Grid, small Nonograms). Where it does not, show a true crop of the real position (for example one real Sudoku 3x3 box with the player's digits, a 5x5 Minesweeper window on the edge being worked, the real top cards for Klondike and FreeCell). Rejected: the whole board always (unreadable specks for Sudoku and large Minesweeper) and a fixed face plus a progress mark (gives up `DESIGN.md` §0 rule 4).
- **D-02:** [informational] (moved to 19.2) Each game supplies a small pure function from its save state to a face model, with tests in the same commit (CLAUDE.md §5). One shared view draws every face. No new stored data: every save state already holds the full position.
- **D-03 [informational]:** (moved to 19.2) A face with no save shows a fixed, authored opening position for that game, and plays a short scripted loop (three to five moves, stored as data, as sketch 011 did). No engine runs on Home or Library. All eleven games get an opening and a script in this phase.
- **D-04:** (mapper side moved to 19.2; still binds how Home uses faces) A saved face never moves. It is the player's real board, and animating it would show moves they did not make. Self-play applies only to unsaved faces: suggestions, Featured, pins on a mode with no save, and Library tiles.
- **D-05:** (playback built in 19.2; still binds Home and Library) On any one screen at most one face plays at a time, slowly (`DESIGN.md` §0 rule 4). With animations off or Reduce Motion on, faces hold their opening position and nothing else changes.

### Pins and Continue
- **D-06:** Two kinds of pin, as sketch 010 drew them. A mode pin (for example Sudoku · Free · Medium) launches that exact mode directly. A whole-game pin opens that game's mode panel. Stack and Snake have no modes, so pinning either is a whole-game pin that launches the game. Claude recommended modes only; Gabe chose both. Sketch 010's notes flag the two as confusable, so the walkthrough's pin task is the check, and the two controls must be clearly labelled apart.
- **D-07:** Tapping a Continue piece resumes the saved board directly, with no prompt. This amends the roadmap sentence "leave the in-game Resume or New prompt as the only replacement decision": the prompt remains the only place a save is replaced, but it is not shown when the player's intent is already resume. Each of the nine saving games gains a resume-without-asking entry. — **Reversibility:** costly — it adds an entry intent to nine games' launch paths; removing it later touches all nine again.
- **D-08:** A mode pin and a Library mode chip keep the existing Resume or New prompt when that mode has a save. "Play this mode" is ambiguous when a save exists; the prompt is how the vision's "clearly offers Resume versus New" is met, with no new UI.
- **D-09:** Pinning lives in the game's mode panel: a pin toggle on each mode chip, and a "Pin game" control in the panel header. A long-press context menu on pieces is the shortcut (a Continue piece offers to pin its mode, a pin offers Unpin, a Library tile offers Pin game). VoiceOver exposes the same actions.
- **D-10:** Reorder and remove happen in an Edit state on the Pinned section (Edit and Done, as the sketch): pieces show a remove control and can be dragged; VoiceOver gets Move earlier and Move later. Not home-screen-style long-press drag, because long-press belongs to the context menu.
- **D-11:** A pinned mode that also has a save appears in both sections. The pin stays in its place, shows the real position (still, per D-04) with an "In progress" mark, and gives the prompt on tap (D-08). The save also appears in Continue when it is among the newest three, and resumes directly (D-07). Nothing is hidden or moved automatically.
- **D-12:** Pins are capped at six and never reordered by the app (vision §4.2). Pin order and membership survive relaunch.

### Library and app chrome
- **D-13:** One mode panel component, presented two ways. In Library it keeps the 1.6 drawer behavior: tap a piece and the panel expands in place. From Home (a whole-game pin, a suggested or featured game that has modes) the same panel rises as a sheet, and leaving the game returns to Home.
- **D-14:** The system `TabView` with exactly two tabs, Home and Library. Not a custom piece-styled switch: navigation chrome stays chrome (19.1 D-12). The Video Mode button and the profile menu (Stats, Settings) appear identically at the top of both tabs; neither becomes a tab. The tab bar is hidden while a game is open, because every game layout and every Video Mode zone assumes the full height.
- **D-15:** A cold launch always opens on Home. No "open to Library" setting in this phase (vision open decision 3 answered: not now; revisit only if the walkthrough or later testing shows demand). Within a session, returning from a game lands on the tab it was launched from.
- **D-16:** Library tiles are pieces whose faces are mini-boards (`DESIGN.md` §0 rules 2 and 4), in the retained grid. Library stays deterministic and complete, with no ranking (vision §4.4).
- **D-17:** Upcoming leaves Home. It becomes a quiet flat row at the bottom of Library that opens the existing list.

### Carried forward (already decided, do not reopen)
- **D-18:** Navigation is sketch 010 variant D (Gabe, 2026-11-26).
- **D-19:** `DESIGN.md` §0 in full, including rule 1: Home leads with one primary action, the most recent unfinished game, or a first game when there is none. Gabe chose not to discuss Home's composition; it follows this rule and the documents below.
- **D-20:** Continue is derived from the existing per-mode save slots and adds no second source of truth: newest three plus a full list, Math Crossword included, arcade runs (Stack, Snake) excluded. Removing an entry from Home never deletes game data.
- **D-21:** Empty sections collapse. A first-time Home shows Featured and suggestions, never blank Pinned or Continue placeholders (vision §4.1).
- **D-22:** The piece primitive, its specs and its motion gating are as built in Phase 19.1 (`DESIGN.md` §3.8). `PressableButtonStyle` is not restyled (19.1 D-20). Rounded type stays local to GameDrawer (19.1 D-06, D-07).
- **D-23:** Every delight layer respects the haptics, SFX and animations settings and Reduce Motion (CLAUDE.md §1).

### Design contract
- **D-24:** [informational] No separate UI-SPEC is generated (Gabe, 2026-11-29, at plan time; same call as 19.1 D-21). `DESIGN.md` §0 and §3.8, sketches 010 to 012, this file and the research are the design contract. Looks are chosen on device from real SwiftUI candidates, and `DESIGN.md` is amended in the same change that makes it untrue.

### Claude's Discretion
- **Home's composition and order** beyond D-19: how the lead resume piece, Pinned, the rest of Continue, Featured and Best While Watching are arranged on a compact Home. Three sources differ (DESIGN §0 rule 1 leads with resume; vision §4.1 lists Pinned first; sketch D merges saves and pins into one "Jump back in" shelf). `DESIGN.md` is the tiebreaker, so resume leads. Bring the arrangement to Gabe as real SwiftUI on device, not as a document.
- **The look of the faces** (moved to 19.2)**:** cell treatment, how the game's catalogue color is used, how the two arcade games are represented. Build two or three real SwiftUI treatments for Gabe to choose from on device, as the 19.1 strength switch did. Debug-only switch, removed after the pick.
- **Featured and Best While Watching selection rules.** Sketch D's rule is a starting point: at most three suggested games the player has no save or pin for, video-friendly ones first; Featured shown as "a good place to start" when there are no saves. Selection must be deterministic and must not read as engagement ranking.
- **The full saved-games list** ("See all"): its form, and its explicit empty state (CLAUDE.md §8.3; the sketch's copy was "No unfinished games. Anything you leave mid-play will wait here.").
- **Pin storage shape and backup.** Pins persist locally as a small ordered list (vision §4.2). They enter the export as an additive field; an import replaces pins, as it replaces stats today; a backup with no pins field leaves current pins untouched. — **Reversibility:** one-way — a pin's serialized identity (game kind plus mode identifier) enters the versioned backup format, a published contract; use raw values that are already stable serialization keys, and decide whether the envelope version changes before writing any.
- **What happens at a seventh pin** and how the cap is communicated, without a modal.
- **Where the mini-board lives** (moved to 19.2)**:** the shared view and face model in `Core/`, each game's mapper and script in its own `Games/<game>/` folder (CLAUDE.md §3).
- **How "resume without asking" is expressed** in routing (a route payload, an entry parameter, or another shape), provided all nine games behave the same.
- **A stale or undecodable save:** Home must not offer a Continue piece that cannot actually resume. Math Crossword already rejects a save whose schema version does not match.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### The language and the design contract
- `DESIGN.md` §0 — Identity: the five rules, "what this is not", "how to read less", and the status note saying the mini-board is specified in this phase
- `DESIGN.md` §3.8 — the piece's specs as set on device in Phase 19.1
- `DESIGN.md` §3.0, §3.7 — depth rules and the Game Choice Card
- `DESIGN.md` §6 — navigation rules, which this phase changes at the root; amend in the same change that makes them untrue
- `DESIGN.md` §9, §10, §11 — accessibility, animation vocabulary and the motion-off rule, empty states
- `PRODUCT.md` — product truth read by the `impeccable` skill

### Product direction
- `.planning/v2.0-VISION.md` §4 — Home, Pinned, Continue Playing and Library behavior contracts
- `.planning/v2.0-VISION.md` §7 — the Home and identity quality gate
- `.planning/v2.0-VISION.md` §9 — open decisions 2 and 3, answered here by D-06 and D-15
- `.planning/ROADMAP.md` — "Phase 20: Personal Home" and row 20 of the 2.0 delivery sequence table, including the walkthrough note under the table
- `.planning/REQUIREMENTS.md` — HOME-20 (LANG-20 closed 2026-12-01 when Phase 19.2 passed on device; not this phase's)

### Approved references (HTML sketches: take the decisions, build natively)
- `.planning/sketches/010-home-library-navigation/index.html` and `README.md` — variant D, the save-slot model, the walkthrough tasks and tap log
- `.planning/sketches/011-home-life/index.html` and `README.md` — the mini-boards and attract mode (variant A), and the "eleven renderers" risk note
- `.planning/sketches/012-pieces-full-loop/index.html` and `README.md` — pieces with board faces on Home and Library

### Prior phase
- `.planning/phases/19.1-design-language-pieces-inserted/19.1-CONTEXT.md` — D-02 (ship rule), D-06 and D-07 (rounded type), D-12 (chrome stays chrome), D-20 (do not restyle `PressableButtonStyle`)
- `.planning/phases/19.1-design-language-pieces-inserted/19.1-UAT.md` and `19.1-VERIFICATION.md` — what Gabe passed on device, and two open warnings

### Rules
- `CLAUDE.md` §1 (design constraints; cold start is a P0), §2, §3, §5, §8.1, §8.2, §8.3, §8.5, §8.12, §8.18, §8.19

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `gamekit/gamekit/Core/PieceButtonStyle.swift`, `PieceSpec.swift`, `PieceCTAButton.swift`, `RoundedType.swift`: the piece primitive and rounded type from Phase 19.1.
- `gamekit/gamekit/Core/MotionGate.swift`, `SurfaceDepth.swift`, `Haptics.swift`: gated animation, the only place lighting literals are allowed, gated haptics.
- `gamekit/gamekit/Core/GameDescriptor.swift`: `GameDescriptor.all` is the catalog; `GameModeChip` models leaf chips and parent chips with `subModes` (Sudoku and Nonogram are mode then difficulty). A pin's identity can be drawn from these.
- `gamekit/gamekit/Core/GameRoute.swift`: every route already carries an optional mode and difficulty, so a mode pin can launch its configuration with no new routing. `nil` falls back to the last-played mode.
- `gamekit/gamekit/Screens/HomeDetailPanel.swift`: the mode panel (D-13). Takes props only; gains pin toggles and an in-progress mark.
- `gamekit/gamekit/Screens/HomeView.swift` (438 lines): the 1.6 root, which becomes Library. It owns the `NavigationStack`, the `navigationDestination(for: GameRoute.self)` switch, the Video Mode button and the profile menu.
- `gamekit/gamekit/Screens/GameIconView.swift`: Canvas-drawn per-game glyphs. A precedent for drawing eleven games in one view; the mini-board replaces it as the face of a piece.
- `gamekit/gamekit/Screens/UpcomingGamesView.swift`, `HomeVideoModeSheet.swift`: reused as they are.
- `gamekit/gamekit/Core/StatsExporter.swift`, `StatsExportEnvelope.swift`: the versioned backup. Import validates `schemaVersion` first, then replaces records inside one transaction.

### Established Patterns
- Save states are `Codable` structs with a static `key(...)` per mode and a `savedAt` date: `MinesweeperSaveState`, `MergeSaveState`, `NonogramSaveState`, `SudokuSaveState`, `SolitaireSaveState`, `FreeCellSaveState` (single slot), `FiveLetterSaveState`, `WordGridSaveState`, `MathCrosswordSaveState`. Each holds the full position. Stack and Snake have none.
- All nine saving games show a "Resume game?" or "Resume puzzle?" `gameDrawerDialog` on entry when their slot has a save, driven by view-model state such as `pendingSaveState` (for example `Games/Sudoku/SudokuGameView.swift`, `Games/MathCrossword/MathCrosswordGameView.swift`). D-07 adds a path around it.
- Reusable views take props and never touch `modelContext` (CLAUDE.md §8.2). Views read `theme` tokens only; the pre-commit hook rejects color literals, numeric `cornerRadius:` and `.padding()` in `Games/` and `Screens/`.
- Files stay under 400 lines, 500 hard. `HomeView.swift` is already at 438, so it is split as part of becoming Library, not grown.
- Settings live in `Core/SettingsStore.swift` as UserDefaults-backed properties with `gamekit.`-prefixed keys.

### Integration Points
- `gamekit/gamekit/Screens/RootTabView.swift`: the scene root. Despite the name it holds no tab bar today (it was removed earlier); it routes between `IntroFlowView` and `HomeView` and carries the scenePhase and AuthStore side effects, which must keep firing exactly once at the root.
- The game destination switch in `HomeView` is the one place routes resolve to game views with `.videoModeAware`. With two tabs, both must reach the same destinations without duplicating the switch.
- No context menu, drag reorder or edit mode exists anywhere in the app today; D-09 and D-10 introduce them.
- Reading up to 32 save slots to build Home must not regress cold start (vision §7; CLAUDE.md §1). The roadmap exit asks for a comparison with 1.6.
- No source of truth for "works beside a video" was found on `GameDescriptor`. Research must establish where Best While Watching gets its list (the vision says eight games adopt Video Mode and two are deliberate exemptions).

</code_context>

<specifics>
## Specific Ideas

- The reason for real, cropped faces: a face the player recognizes as their own board is what makes the resume piece feel alive with no motion at all, and it is what stops Home reading as "a folder of eleven icons".
- Gabe chose sketch 011 A's "living faces" together with C's look. Self-play is that aliveness; it stays slow, one at a time, and never on a real saved position.
- A Continue piece says "Resume". A pin with a save says "In progress". That wording difference is part of keeping the two sections distinct (vision §7).
- Whole-game pins were Gabe's choice over the recommendation, for players who rotate difficulties and want the game, not one mode.
- Direction for 2.0 (CLAUDE.md §1): life and excitement without overstimulation. On Home that means weight in the pieces and one slowly living face, not badges, counters or prompts.
- Present every look decision as real SwiftUI in a `#Preview` or the simulator, on a Classic and a Loud preset. Never as HTML.

</specifics>

<deferred>
## Deferred Ideas

- iCloud sync of pins: later, under the existing preference-sync policy (vision §4.2).
- "Open to Library" as a setting: only if the walkthrough or testing shows demand (D-15).
- A custom piece-styled tab control: rejected for this phase (D-14); reconsider only if the system bar looks out of place on device.
- Folders or more than six pins: not until real use proves six too few (vision §4.2).
- Recently Played as its own section: the vision calls it optional and omits it where it duplicates Pinned or Continue.
- The Today card: Phase 22.
- An optional first pin during onboarding: Phase 21.

</deferred>

---

*Phase: 20-Personal Home*
*Context gathered: 2026-11-29*
