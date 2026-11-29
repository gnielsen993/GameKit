# Phase 20: Personal Home - Research

**Researched:** 2026-11-29
**Domain:** SwiftUI root navigation (TabView over NavigationStacks), UserDefaults save-slot enumeration, versioned JSON backup, Canvas mini-boards, grid interaction (context menu, reorder)
**Confidence:** HIGH for in-repo facts (read this session, cited by file and line). MEDIUM for iOS runtime behavior (spiked on simulators for iOS 18.5, 26.2 and 27.2, not on a device, and not for touch-driven interaction). LOW items are in the Assumptions Log.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

#### The mini-board
- **D-01:** A saved game's face shows real data, cropped to stay legible, never invented. Where the whole board fits at tile size, show the whole board (Merge 4x4, Five Letter's guess rows, Word Grid, small Nonograms). Where it does not, show a true crop of the real position (for example one real Sudoku 3x3 box with the player's digits, a 5x5 Minesweeper window on the edge being worked, the real top cards for Klondike and FreeCell). Rejected: the whole board always (unreadable specks for Sudoku and large Minesweeper) and a fixed face plus a progress mark (gives up `DESIGN.md` §0 rule 4).
- **D-02:** Each game supplies a small pure function from its save state to a face model, with tests in the same commit (CLAUDE.md §5). One shared view draws every face. No new stored data: every save state already holds the full position.
- **D-03:** A face with no save shows a fixed, authored opening position for that game, and plays a short scripted loop (three to five moves, stored as data, as sketch 011 did). No engine runs on Home or Library. All eleven games get an opening and a script in this phase.
- **D-04:** A saved face never moves. It is the player's real board, and animating it would show moves they did not make. Self-play applies only to unsaved faces: suggestions, Featured, pins on a mode with no save, and Library tiles.
- **D-05:** On any one screen at most one face plays at a time, slowly (`DESIGN.md` §0 rule 4). With animations off or Reduce Motion on, faces hold their opening position and nothing else changes.

#### Pins and Continue
- **D-06:** Two kinds of pin, as sketch 010 drew them. A mode pin (for example Sudoku · Free · Medium) launches that exact mode directly. A whole-game pin opens that game's mode panel. Stack and Snake have no modes, so pinning either is a whole-game pin that launches the game. Claude recommended modes only; Gabe chose both. Sketch 010's notes flag the two as confusable, so the walkthrough's pin task is the check, and the two controls must be clearly labelled apart.
- **D-07:** Tapping a Continue piece resumes the saved board directly, with no prompt. This amends the roadmap sentence "leave the in-game Resume or New prompt as the only replacement decision": the prompt remains the only place a save is replaced, but it is not shown when the player's intent is already resume. Each of the nine saving games gains a resume-without-asking entry. — **Reversibility:** costly — it adds an entry intent to nine games' launch paths; removing it later touches all nine again.
- **D-08:** A mode pin and a Library mode chip keep the existing Resume or New prompt when that mode has a save. "Play this mode" is ambiguous when a save exists; the prompt is how the vision's "clearly offers Resume versus New" is met, with no new UI.
- **D-09:** Pinning lives in the game's mode panel: a pin toggle on each mode chip, and a "Pin game" control in the panel header. A long-press context menu on pieces is the shortcut (a Continue piece offers to pin its mode, a pin offers Unpin, a Library tile offers Pin game). VoiceOver exposes the same actions.
- **D-10:** Reorder and remove happen in an Edit state on the Pinned section (Edit and Done, as the sketch): pieces show a remove control and can be dragged; VoiceOver gets Move earlier and Move later. Not home-screen-style long-press drag, because long-press belongs to the context menu.
- **D-11:** A pinned mode that also has a save appears in both sections. The pin stays in its place, shows the real position (still, per D-04) with an "In progress" mark, and gives the prompt on tap (D-08). The save also appears in Continue when it is among the newest three, and resumes directly (D-07). Nothing is hidden or moved automatically.
- **D-12:** Pins are capped at six and never reordered by the app (vision §4.2). Pin order and membership survive relaunch.

#### Library and app chrome
- **D-13:** One mode panel component, presented two ways. In Library it keeps the 1.6 drawer behavior: tap a piece and the panel expands in place. From Home (a whole-game pin, a suggested or featured game that has modes) the same panel rises as a sheet, and leaving the game returns to Home.
- **D-14:** The system `TabView` with exactly two tabs, Home and Library. Not a custom piece-styled switch: navigation chrome stays chrome (19.1 D-12). The Video Mode button and the profile menu (Stats, Settings) appear identically at the top of both tabs; neither becomes a tab. The tab bar is hidden while a game is open, because every game layout and every Video Mode zone assumes the full height.
- **D-15:** A cold launch always opens on Home. No "open to Library" setting in this phase (vision open decision 3 answered: not now; revisit only if the walkthrough or later testing shows demand). Within a session, returning from a game lands on the tab it was launched from.
- **D-16:** Library tiles are pieces whose faces are mini-boards (`DESIGN.md` §0 rules 2 and 4), in the retained grid. Library stays deterministic and complete, with no ranking (vision §4.4).
- **D-17:** Upcoming leaves Home. It becomes a quiet flat row at the bottom of Library that opens the existing list.

#### Carried forward (already decided, do not reopen)
- **D-18:** Navigation is sketch 010 variant D (Gabe, 2026-11-26).
- **D-19:** `DESIGN.md` §0 in full, including rule 1: Home leads with one primary action, the most recent unfinished game, or a first game when there is none. Gabe chose not to discuss Home's composition; it follows this rule and the documents below.
- **D-20:** Continue is derived from the existing per-mode save slots and adds no second source of truth: newest three plus a full list, Math Crossword included, arcade runs (Stack, Snake) excluded. Removing an entry from Home never deletes game data.
- **D-21:** Empty sections collapse. A first-time Home shows Featured and suggestions, never blank Pinned or Continue placeholders (vision §4.1).
- **D-22:** The piece primitive, its specs and its motion gating are as built in Phase 19.1 (`DESIGN.md` §3.8). `PressableButtonStyle` is not restyled (19.1 D-20). Rounded type stays local to GameDrawer (19.1 D-06, D-07).
- **D-23:** Every delight layer respects the haptics, SFX and animations settings and Reduce Motion (CLAUDE.md §1).

#### Design contract
- **D-24:** [informational] No separate UI-SPEC is generated (Gabe, 2026-11-29, at plan time; same call as 19.1 D-21). `DESIGN.md` §0 and §3.8, sketches 010 to 012, this file and the research are the design contract. Looks are chosen on device from real SwiftUI candidates, and `DESIGN.md` is amended in the same change that makes it untrue.

### Claude's Discretion
- **Home's composition and order** beyond D-19: how the lead resume piece, Pinned, the rest of Continue, Featured and Best While Watching are arranged on a compact Home. Three sources differ (DESIGN §0 rule 1 leads with resume; vision §4.1 lists Pinned first; sketch D merges saves and pins into one "Jump back in" shelf). `DESIGN.md` is the tiebreaker, so resume leads. Bring the arrangement to Gabe as real SwiftUI on device, not as a document.
- **The look of the faces:** cell treatment, how the game's catalogue color is used, how the two arcade games are represented. Build two or three real SwiftUI treatments for Gabe to choose from on device, as the 19.1 strength switch did. Debug-only switch, removed after the pick.
- **Featured and Best While Watching selection rules.** Sketch D's rule is a starting point: at most three suggested games the player has no save or pin for, video-friendly ones first; Featured shown as "a good place to start" when there are no saves. Selection must be deterministic and must not read as engagement ranking.
- **The full saved-games list** ("See all"): its form, and its explicit empty state (CLAUDE.md §8.3; the sketch's copy was "No unfinished games. Anything you leave mid-play will wait here.").
- **Pin storage shape and backup.** Pins persist locally as a small ordered list (vision §4.2). They enter the export as an additive field; an import replaces pins, as it replaces stats today; a backup with no pins field leaves current pins untouched. — **Reversibility:** one-way — a pin's serialized identity (game kind plus mode identifier) enters the versioned backup format, a published contract; use raw values that are already stable serialization keys, and decide whether the envelope version changes before writing any.
- **What happens at a seventh pin** and how the cap is communicated, without a modal.
- **Where the mini-board lives:** the shared view and face model in `Core/`, each game's mapper and script in its own `Games/<game>/` folder (CLAUDE.md §3).
- **How "resume without asking" is expressed** in routing (a route payload, an entry parameter, or another shape), provided all nine games behave the same.
- **A stale or undecodable save:** Home must not offer a Continue piece that cannot actually resume. Math Crossword already rejects a save whose schema version does not match.

### Deferred Ideas (OUT OF SCOPE)
- iCloud sync of pins: later, under the existing preference-sync policy (vision §4.2).
- "Open to Library" as a setting: only if the walkthrough or testing shows demand (D-15).
- A custom piece-styled tab control: rejected for this phase (D-14); reconsider only if the system bar looks out of place on device.
- Folders or more than six pins: not until real use proves six too few (vision §4.2).
- Recently Played as its own section: the vision calls it optional and omits it where it duplicates Pinned or Continue.
- The Today card: Phase 22.
- An optional first pin during onboarding: Phase 21.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| HOME-20 | Library, Featured, Best While Watching, ordered pins, and newest-first resumable games (read from the existing per-mode save slots) work offline. Replacing a saved board stays an explicit choice, made in the prompt each game already shows. Pins survive relaunch and backup. | Q1 (Best While Watching source), Q2 (resume entry through nine games), Q3 (32 slots, enumeration, cost), Q4 (root), Q5 (pin identity and backup), Q6 (context menu, Edit, VoiceOver), Q8 (tests that break) |
| LANG-20 (mini-board half) | The mini-board primitive exists: a game's own board as the face of its piece. | Q7 (per-game save contents, shared face model, script format, one-at-a-time playback) and the split recommendation |
</phase_requirements>

## Summary

The phase needs no new dependency. Everything it reads already exists and is regular: all nine saving games name their prompt state `pendingSaveState` and their restore `restoreState(_:)`, each has exactly one function where a save read from disk becomes a prompt, the 32 save slots live in `UserDefaults.standard` under one key scheme, and the backup decoder already ignores keys it does not name, so pins can enter the export without a version bump.

Three things the context did not know are now settled by evidence. First, there is no source of truth for Best While Watching, and the documents that describe Video Mode adoption are stale: all eleven routes apply `.videoModeAware(minBoardHeight: 480)`, so "works beside a video" cannot be derived and a curated field has to be added to `GameDescriptor`. Second, the root: a throwaway spike on iOS 18.5, 26.2 and 27.2 simulators compared one `NavigationStack` per tab against one stack wrapping the `TabView`. Both hide the tab bar and give the game the full height; on iPad the per-tab form puts the floating tab bar in the navigation row between the Video Mode button and the profile menu, while the wrapping form drops it to its own row under the title. Per-tab stacks win. Third, cold start has never been measured for 1.6 (the only record is a subjective 200 ms estimate from v1.5), and the existing launch test cannot see a Home save scan, so this phase has to create the baseline it is asked to compare against.

The phase is two phases' worth of work behind one verification boundary. Five baseline-capped view models sit exactly at their line caps and must be edited; nine games need a mapper and eleven need an opening and a script; two interaction patterns are new to the app; one external gate (the walkthrough) blocks only the half that changes the root.

**Primary recommendation:** Split at the requirement seam and reverse the order: build the mini-board first (LANG-20: face model, shared view, nine mappers, eleven scripts, save-slot catalog, look picked by Gabe) on the existing drawer grid, then build Home (HOME-20: two tabs, Continue with resume entry, pins and backup, Featured, Best While Watching) on a `feat/` branch once the walkthrough has run. If Gabe keeps one phase, plan the same order as waves.

## Architectural Responsibility Map

Tiers are this app's own layers (CLAUDE.md §3), not web tiers.

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Two tabs, tab selection, per-tab paths | Screens (`RootTabView`) | — | Already the single scene root that owns intro routing and the scenePhase and AuthStore side effects |
| Route to game view | Screens (new `GameDestinationView`) | Core (`GameRoute`, new `GameLaunch`) | One switch, registered by both stacks |
| What "resumable" means for a save | `Games/<game>` (on each `*SaveState`) | Core (catalog iterates) | Each game owns its predicate today, privately; Home must use the same one |
| Save-slot enumeration | Core (new `SaveSlotCatalog`) | UserDefaults | Cross-game, pure, injected defaults |
| Resume without asking | `Games/<game>` view model | Core (`GameLaunch.entry`) | The prompt lives in the game; the intent is consumed where the prompt is raised |
| Pins: identity, order, cap | Core (new `PinStore`, `PinID`) | UserDefaults | Preference-shaped; `SettingsStore` pattern |
| Pins in backup | Core (`StatsExportEnvelope`, `StatsExporter`) | Screens (`SettingsView` call site) | Codec stays Foundation-only |
| Face model, shared face view, playback | Core | — | Cross-game, props-only (CLAUDE.md §8.2) |
| Save to face mapper, opening, script | `Games/<game>` | — | D-02; CLAUDE.md §3 |
| Home content selection | Core (pure builder) | Screens (`HomeView`) | Deterministic and unit-testable without SwiftUI |
| Mode panel, in place and as a sheet | Screens (`HomeDetailPanel`) | — | Props-only today; presentation differs by host |
| Context menu, Edit state, VoiceOver actions | Screens (piece tile) | Core (reorder index math) | Interaction in views, arithmetic pure and tested |

## Size and Split Recommendation

**Recommendation: split.** The seam is the requirement boundary, and the mini-board goes first.

Evidence:

| Fact | Source |
|------|--------|
| Phase 19.1 took 9 plans (7 plus 2 gap-closure) to convert one game's pad and end card | `.planning/STATE.md` per-plan table |
| This phase has six workstreams, three with a per-game multiplier: 9 view-model entry edits, 9 mappers, 11 openings, 11 scripts | 20-CONTEXT.md size warning; Q2 and Q7 below |
| Estimated new source files: about 31 for the mini-board half (6 Core, 11 per-game, 14 tests) and about 23 for the Home half (15 source, 8 tests), plus about 55 edited files | Counted from the structure in "Recommended Project Structure" [ASSUMED: estimate] |
| Two separate human decisions on device (face look, Home arrangement) and one external gate (the walkthrough) | Success criterion 7; 20-CONTEXT.md "Gate still owed" |
| The walkthrough blocks only the root change. Nothing in the mini-board, the save-slot catalog or the mappers depends on the navigation variant | Roadmap line 32: "run it against D before Phase 20 changes the root" |
| 68 UI test functions enter through the Home grid and break when the root changes | `grep -c "func test" gamekit/gamekitUITests/*.swift` = 3+5+13+8+6+1+10+22 |
| Requirements separate cleanly: HOME-20 never mentions faces; LANG-20's open half is only the mini-board | `.planning/REQUIREMENTS.md:9-10` |

Proposed seam:

| | Mini-board phase (insert before 20; GSD numbering makes it 19.2) | Phase 20: Personal Home |
|---|---|---|
| Requirement | LANG-20, mini-board half | HOME-20 |
| Contains | `BoardFace` model and shared view; `SaveSlotCatalog` and the per-game resumable predicate; nine mappers; eleven openings and scripts; one-at-a-time playback; drawer tiles become pieces with faces; a debug gallery of real saved faces; Gabe picks the look | Walkthrough gate; two-tab root and Library; resume entry through nine games; Home (lead resume, Continue, See all); pins, panel toggles, context menus, Edit state, backup; Featured, suggestions, Best While Watching; Upcoming row; Gabe picks the arrangement; verification matrix and cold-start comparison |
| Surface it is proven on | The existing 1.6 drawer grid (`HomeView.swift:136-145`), which D-16 keeps as the Library grid, so nothing is thrown away | The new root |
| Root changes | None | Yes, on `feat/` per CLAUDE.md §8.18 |
| Blocked on the walkthrough | No | Yes |
| Why this order | Home's arrangement is then judged once, with real faces. Judging it with icon tiles and re-judging after faces arrive is the alternative | |

Costs of splitting: the roadmap's success criteria 4 and 7 (first half) move to the inserted phase, and the ship rule ("nothing ships until 20.1") is unaffected because the inserted phase precedes 20.

If the phase is not split, use the same order as waves: catalog and face model, mappers and scripts in three batches, playback and drawer adoption, look checkpoint, then root, resume entry, pins, context menu and Edit, backup, curation, arrangement checkpoint, verification.

## Project Constraints (from CLAUDE.md)

| Directive | Where | Consequence for this phase |
|-----------|-------|----------------------------|
| No hard-coded colors, radii or spacing; DesignKit tokens only | §1, §2, §8.19 | The hook scans `Games/`, `Screens/`, `Core/` and `App/` (`.githooks/pre-commit:59`), so the Core face view is covered too. Only three Core files are color-exempt (`:45`) |
| Missing token: add it to DesignKit, never a local constant | §2 | DesignKit changes are out of scope here (20-CONTEXT.md domain), so the faces must work with existing tokens: `theme.colors.*`, `theme.catalogueColor(_:)`, `theme.colors.gameNumber(_:)`, `SurfaceDepth` |
| File cap 400 soft, 500 hard, with a ratchet | §8.1, §8.5, §8.19 | Five view models are on the baseline exactly at their cap (see Pitfall 1). `HomeView.swift` is 438 and must be split, not grown |
| Reusable views are props-only | §8.2 | Piece tile, face view, mode panel and section views take props; `HomeView` and `LibraryView` own the stores |
| Every data-driven view has an explicit empty state | §8.3 | Saved-games list; Home sections collapse (D-21) |
| Engines and services pure, tests in the same commit | §4, §5 | Mappers, catalog, pin store, home builder, reorder math |
| Never delete user data automatically | §1 | Home must not clear a save it cannot read; the resume entry must never trigger a discard path (Pitfall 4) |
| Cold-start latency is a P0 | §1 | `GameKitApp.swift:26`: "App.init performs no persistence or network work". The save scan belongs to Home's first appearance, not `App.init` |
| Delight respects haptics, SFX, animations and Reduce Motion | §1 | Playback loop and any reorder lift go through the `MotionGate` gate |
| Design natively, look before done, Classic plus one Loud preset | §1, §8.12 | Candidates are `#Preview`s or simulator builds; never HTML |
| Branching: code on the release line, risky work on `feat/<slug>`, docs on `main` | §8.18 | Root change on a `feat/` branch off `2.0`. Planning docs are committed on `main` by the orchestrator |
| Release log per `MARKETING_VERSION`, never mutate a shipped file | §0.3, §8.14 | `MARKETING_VERSION` is still 1.6 and `Docs/releases/v1.6.md` is shipped. Follow 19.1: keep the release-note bullets in the phase summary for the version-bump commit |
| `os.Logger` through `AppLog`, no `print()` | §8.17 | `AppLog.storage` exists for save decode failures (`Core/AppLog.swift:27-28`) |
| UI tests by name with `-parallel-testing-enabled NO` | §0.5 | See Validation Architecture |
| §0.1 facts update in the same commit | §8.13 | The root change makes "Current milestone" and the §0.5 UI test count (says 45; the tree has 68) worth correcting when touched |
| `impeccable`: native references only, never `live` | §11 | `reference/ios.md:14`: "Tab bar for 2–5 top-level sections (sections, never actions)"; `:20`: 44×44 pt targets |

## Standard Stack

No external package is added. The stack is what the repo already uses.

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| SwiftUI | iOS 27.2 SDK, deployment target 17.0 | `TabView`, `NavigationStack`, `Canvas`, `contextMenu`, accessibility actions | Project stack (CLAUDE.md §1) [VERIFIED: `xcodebuild -version` = Xcode 27.2; `project.pbxproj` `IPHONEOS_DEPLOYMENT_TARGET = 17.0`] |
| Foundation | same | `UserDefaults`, `JSONDecoder`, `JSONEncoder` | Saves and backup already use them |
| SwiftData | same | Stats rows, untouched by pins | Existing |
| DesignKit | local package at `../DesignKit`, HEAD `4ab0447` | Tokens | CLAUDE.md §2 |
| Swift Testing, XCTest | toolchain 6.4.2, `SWIFT_VERSION = 6.0` | Unit and UI tests | Existing (`gamekitTests` use `import Testing`) |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| `.tabItem` | `Tab` | `Tab` is iOS 18.0+ in the SDK interface; the target is 17.0. `tabItem` is only soft-deprecated (`deprecated: 100000.0`) [VERIFIED: SwiftUI.swiftinterface:13826-13830, 18569] |
| `.toolbar(.hidden, for: .tabBar)` | `.toolbarVisibility(.hidden, for: .tabBar)` | The rename is iOS 18.0+; the old name is iOS 16.0+ and soft-deprecated [VERIFIED: SwiftUI.swiftinterface:12588-12595] |
| Custom drag reorder | `reorderable()` plus `reorderContainer(for:isEnabled:move:)` | Native, with an `isEnabled` that maps onto the Edit state, but iOS 27.0+ only [VERIFIED: SwiftUI.swiftinterface:12662-12675] [CITED: developer.apple.com/documentation/swiftui/reordering-items-in-lists-stacks-grids-and-custom-layouts] |

**Installation:** none.

## Package Legitimacy Audit

This phase installs no external packages. Nothing to audit.

**Packages removed due to [SLOP] verdict:** none
**Packages flagged as suspicious [SUS]:** none

## Research Answers

### Q1. Where Best While Watching gets its list

**There is no source of truth, and one must be added to `GameDescriptor`.**

- `GameDescriptor` has eight stored fields: `kind`, `titleKey`, `captionKey`, `symbol`, `accent`, `route`, `modes`, `shortMeta` [VERIFIED: Core/GameDescriptor.swift:65-95]. None describes Video Mode.
- A search of the Swift sources for `videoFriendly`, `worksBesideVideo`, `bestWhileWatching`, `supportsVideoMode`, `videoModeSupported`, `isVideoModeAware` and `videoExempt` returns nothing [VERIFIED: grep over `gamekit/`].
- Video Mode adoption does not discriminate. Every one of the eleven cases in the destination switch applies `.videoModeAware(minBoardHeight: 480)` [VERIFIED: Screens/HomeView.swift:361-414]. The comment at `:402-406` records Stack adopting on 2026-07-02 and Snake and Klondike on 2026-07-09; `DESIGN.md:995` says of Snake "Video Mode: **adopted**".
- Three documents are stale on this point: the vision's "eight games adopt it and two are deliberate exemptions" (`.planning/v2.0-VISION.md:47-48`, written at ten games), `PRODUCT.md:29` ("Arcade games (Stack, Snake) are deliberate exemptions"), and `18-COLD-START-BASELINE.md`, which still shows Snake without the modifier. The code is right.
- The only list that exists is a literal in the sketch: `video:true` on Merge, Nonogram, Sudoku and FreeCell [VERIFIED: .planning/sketches/010-home-library-navigation/index.html:166-170].

So Best While Watching is editorial, which matches the vision's wording, "a small curated Video Mode row" (`v2.0-VISION.md:101`).

**Prescription.** Add one Foundation-only field to `GameDescriptor`, for example `watchFriendly: Bool`, set per entry in `GameDescriptor.all`, and derive the row as `GameDescriptor.all.filter(\.watchFriendly)` in catalog order. Featured belongs beside it as a static on the same type. Correct `PRODUCT.md:29` in the same change. Which games carry the flag is a product choice for Gabe (Open Questions, 2); the sketch's four are the starting list [ASSUMED].

### Q2. Resume without asking through nine games

All nine games use the same two names, which is what makes a uniform shape possible: `pendingSaveState` and `restoreState(_:)` [VERIFIED: grep, 9 view models]. Each raises the prompt with `gameDrawerDialog(isPresented: <vm>.pendingSaveState != nil, …)`. Each has exactly one function where a decoded save is assigned to `pendingSaveState`.

| Game | The one check site | Runs | Offers a save when | A bad save | Notes |
|------|-------------------|------|--------------------|-----------|-------|
| Minesweeper | `checkAndLoadOrRestoreState` `MinesweeperViewModel.swift:500-507`, called from `attachGameStats` `+Persistence.swift:33-37` | view `.task` | it decodes | not offered, left in place | File on the size baseline at 568 |
| Merge | `MergeViewModel.swift:260-266`, from `attachGameStats` `:83-88` | view `.task` | it decodes | `restoreState` discards on an unknown mode (`:269`) | |
| Nonogram | `NonogramViewModel+SaveState.swift:5-16`, from `attachGameStats` `NonogramViewModel.swift:373-382` | view `.task` | it decodes and `isRestorable` (`:92-104`) | **the key is removed** (`:12`) | Main file on the baseline at 793; the extension is uncapped |
| Sudoku | `SudokuViewModel+SaveState.swift:59-70`, from `attachGameStats` `SudokuViewModel.swift:167-173` | view `.task` | it decodes | `restoreState` discards and loads a new puzzle if givens or solution are malformed (`:20-24`) | Main file on the baseline at 636. With no save the same function loads a fresh puzzle |
| Klondike | `SolitaireViewModel.swift:454-460`, called from the view, `SolitaireGameView.swift:81-86` | view `.task` | it decodes | not offered | Reads `UserDefaults.standard` directly, not injectable. Baseline at 503 |
| FreeCell | `FreeCellViewModel.swift:696-702`, called from the view, `FreeCellGameView.swift:75-81` | view `.task` | it decodes | not offered | **Single slot**, `"freeCell.saveState.current"`. Reads `UserDefaults.standard` directly. Baseline at 748 |
| Five Letter | private `loadPendingSave` `FiveLetterViewModel.swift:259-265`, from `init` (`:33-35`) and the restart path (`:150-152`) | **view-model init** | it decodes, `!saved.guesses.isEmpty`, and today's Daily is not already complete | `restoreState` discards on an unknown mode (`:216-219`) | The write predicate is wider than the read: a save with no guesses but an assist is written (`:239`) and never offered |
| Word Grid | private `loadPendingSave` `WordGridViewModel.swift:286-292`, from `init` (`:32`) and `setMode` (`:213`) | **view-model init** | it decodes and `foundWords` or `revealedWords` is non-empty | `restoreState` discards on an unknown mode or wrong board size (`:217-225`) | Write predicate also accepts a selection in progress (`:249-250`) |
| Math Crossword | private `loadPendingOrGenerate` `MathCrosswordViewModel.swift:323-341`, from `init` (`:48`) and `setDifficulty` (`:251`) | **view-model init** | it decodes and `saved.schemaVersion == MathCrosswordSaveState.schemaVersion` | **kept**: `hasUnreadableSave = true` and `.failed("This saved puzzle belongs to a newer version. It has been kept unchanged.")`; undecodable data gives `.failed("This saved puzzle could not be read. It has been kept unchanged.")` | Route payload is `String?` (`GameRoute.swift:38`) |

Stack and Snake have no save state [VERIFIED: no `*SaveState` file under `Games/Stack` or `Games/Snake`].

**The smallest uniform shape: a parameter on the one function that reads the save, defaulting to "ask".** No stored property anywhere.

1. Core: `enum SaveEntry { case ask, resume }` and `struct GameLaunch: Hashable, Sendable { let route: GameRoute; var entry: SaveEntry = .ask }`. The navigation paths become `[GameLaunch]`. `GameRoute` and the 47 route literals in `GameDescriptor.swift` do not change.
2. Each of the nine game views gains `entry: SaveEntry = .ask` in its `init`.
3. The six `.task`-time games pass it down the existing call: `attachGameStats(stats, entry: entry)` into `checkAndLoadOrRestoreState(entry:)` (Klondike and FreeCell: the view calls `vm.checkAndLoadOrRestoreState(entry: entry)` directly). They are one-shot by construction: `attachGameStats` returns early when `gameStats` is already set, and the two card views guard on `didInjectStats`.
4. The three init-time games pass it into the view-model `init`, which passes it to the load function as an argument. The later callers (`setMode`, `setDifficulty`, restart) use the default, so an in-game mode switch still asks, which D-08 requires.
5. In the check site, the single change is: on `.resume`, call `restoreState(saved)` in place of assigning `pendingSaveState`.

Why not the alternatives. A route payload (`resume: Bool` on each `GameRoute` case) rewrites eleven cases and every route literal. An environment value cannot reach the three init-time view models, because the view constructs its model in `init` before any environment exists; resuming later from `.task` would show the dialog for a frame. A stored `resumeOnEntry` property must be declared in the main view-model file, and five of those are at their line cap.

**Per-game differences the planner must carry:**

- **FreeCell's single slot.** A Continue piece for FreeCell launches `.freeCell(nil)`; the destination already maps `nil` to `.random(.easy)` (`HomeView.swift:391`) and the restore replaces the freshly dealt board. Its label comes from the save: `difficulty` is `String?` with "nil = custom deal" (`FreeCellSaveState.swift:6`) and `dealNumber` is there for the custom case. Every FreeCell pin, mode or whole-game, has the same save behind it [ASSUMED: all FreeCell pins show "In progress"].
- **Math Crossword's rejection** must not be reachable from a Continue piece. The catalog's reader applies the same schema check, so Home never offers that slot. `restoreState` re-checks anyway (`:255-260`).
- **Nonogram deletes** an unrestorable save at check time. Home's reader must only read; it never removes a key.
- **Sudoku and Nonogram** can restore into a game-over or practice state (`continuationState` `"gameOver"` / `"practice"`, `SudokuViewModel+SaveState.swift:43-47`). Those saves are resumable by the game's own definition, so a Continue piece may open onto the end card.
- **Five Letter Daily** from an earlier day is still offered: `loadPendingSave` does not compare `puzzleId` with today's (`:259-265`), and `restoreState` adopts the saved `puzzleId` (`:222`). Home mirroring the game means yesterday's Daily appears in Continue (Open Questions, 4).

**One predicate, two callers.** Today each "is this save offered" rule is private to its view model. Move it onto the save type as a pure static (for example `static func resumable(from data: Data) -> Self?`), have the view model's check call it, and have the catalog call it. That is how "Home must not offer a Continue piece that cannot actually resume" stays true without a second copy of nine rules. It also moves lines out of the capped files.

### Q3. Save slots: keys, storage, enumeration, staleness, cost

**The 32 keys.** All in `UserDefaults.standard`, each a JSON `Data` blob from a default `JSONEncoder()`.

| Game (`GameKind` raw) | Key, verbatim | Source | Slots | Suffix values |
|---|---|---|---|---|
| `minesweeper` | `"mines.saveState.\(difficulty.rawValue)"` | `MinesweeperSaveState.swift:11-13` | 3 | `easy`, `medium`, `hard` (`MinesweeperDifficulty.swift:22-25`) |
| `merge` | `"merge.saveState.\(mode.rawValue)"` | `MergeSaveState.swift:10-12` | 2 | `win`, `infinite` (`MergeMode.swift:18-20`: `case winMode = "win"`, `case infinite`) |
| `nonogram` | `"nonogram.saveState.\(difficulty.rawValue).\(gameMode.rawValue)"` | `NonogramSaveState.swift:22-24` | 8 | `tiny`, `small`, `medium`, `large` (`NonogramDifficulty.swift:13-17`) by `free`, `lives` (`NonogramGameMode.swift:18-20`) |
| `sudoku` | `"sudoku.saveState.\(difficulty.rawValue).\(gameMode.rawValue)"` | `SudokuSaveState.swift:34-36` | 8 | `easy`, `medium`, `hard`, `extreme` (`SudokuDifficulty.swift:17-21`) by `free`, `lives` (`SudokuGameMode.swift:21-23`) |
| `klondike` | `"solitaire.saveState.\(difficulty.rawValue)"` | `SolitaireSaveState.swift:22-24` | 3 | `easy`, `medium`, `hard` (`SolitaireDifficulty.swift:3-6`) |
| `freeCell` | `"freeCell.saveState.current"` | `FreeCellSaveState.swift:17` | 1 | none |
| `fiveLetter` | `"fiveLetter.saveState.\(mode.rawValue)"` | `FiveLetterSaveState.swift:19-21` | 2 | `daily`, `unlimited` (`FiveLetterMode.swift:3-5`) |
| `wordGrid` | `"wordGrid.saveState.\(mode.rawValue)"` | `WordGridSaveState.swift:14-16` | 2 | `timed`, `relaxed` (`WordGridMode.swift:3-5`) |
| `mathCrossword` | `"mathCrossword.saveState.\(difficulty.rawValue)"` | `MathCrosswordSaveState.swift:17-19` | 3 | `easy`, `medium`, `hard` (`MathCrosswordDifficulty.swift:4-7`) |

3 + 2 + 8 + 8 + 3 + 1 + 2 + 2 + 3 = 32. Two key prefixes differ from the `GameKind` raw value: `mines` for `minesweeper` and `solitaire` for `klondike`. A catalog must take each key from the game's own `key(...)` function, never rebuild it from `GameKind`.

Every save struct has `savedAt: Date` [VERIFIED: the nine `*SaveState.swift` files]. `"fiveLetter.dailyResult"` (`FiveLetterSaveState.swift:39`) is a completed-day record, not a slot.

All nine games write the save on every move, not only on backgrounding [VERIFIED: grep of `saveCurrentState()` call sites], so a game left with Back is already in its slot when Home reappears. Every view model also clears its slot at several points (three to six call sites each by grep), which is how a finished or replaced game leaves Continue; the exact set of points per game was not traced here and belongs in the "replaced and completed boards" check of criterion 6. `GameStats.resetAll()` clears all nine (`Core/GameStats.swift:223-231`).

**Enumerating cheaply.** A local benchmark with shapes that mirror the synthesized Codable layouts (not the app's own types), release build, Apple M1 Pro:

| Operation | Time |
|---|---|
| Presence check of 32 keys (`object(forKey:) != nil`) | 0.016 ms |
| Decode only `savedAt` from a 23.8 KB Minesweeper Hard save (384 cells) | 0.10 ms |
| Full decode of the same | 1.02 ms |
| Decode only `savedAt` from a 98 KB Klondike save (board plus 20 undo boards) | 0.32 ms |
| Full decode of the same | 2.27 ms |
| All 32 slots filled, `savedAt` only | 3.9 ms |
| All 32 slots filled, full decode | 35 ms |

[VERIFIED: local benchmark, scratchpad `bench/bench.swift`, approximated shapes] A phone is slower than this Mac; treat a factor of two to three as the planning number [ASSUMED].

**Prescription: two passes.**
1. For each of the 32 descriptors, read the `Data` and decode a one-field header (`struct { let savedAt: Date }`). Missing key or failed decode: skip. Sort newest first.
2. Walk that order and fully decode only what is drawn: stop when three resumable saves are found, plus any slot a pin points to. The See all list decodes the rest when it opens.

That bounds first-appearance work to about nine full decodes, under 10 ms on the benchmark machine, and never reaches the 35 ms worst case.

**Stale or undecodable.** There is no expiry anywhere; a save is stale only by its game's own rule (table in Q2). A save is offered by Home only if (a) the key exists, (b) it decodes, (c) the game's resumable predicate passes, and (d) its mapper returns a face. Anything else is skipped silently and logged through `AppLog.storage`; the key is never removed.

**Where the scan runs.** Not in `App.init` (`GameKitApp.swift:26`). `RootTabView` is only constructed after the branded first frame, when the startup controller reports `.ready` (`AppEntryRootView.swift:25-43`), so a synchronous scan in Home's model costs nothing before the first frame. Rescan when a tab's path returns to empty and when `scenePhase` becomes `.active`.

**How cold start was measured for 1.6: it was not.**
- The only record is `18-COLD-START-BASELINE.md:80-94`, dated 2026-07-06 for v1.5: "This baseline was NOT obtained from a formal Instruments App Launch session", a "subjective self-estimate" of roughly 200 ms with no device or iOS version.
- `testLaunchPerformance` exists (`gamekitUITests/gamekitUITests.swift:109-114`) and uses `XCTApplicationLaunchMetric()`, but no `.xcbaseline` file is in the repo, and it measures to the first frame, which is the branded entry view. It cannot see a Home save scan.

**How this phase can compare.** Three layers, cheapest first:
1. A unit test that fills all 32 slots with worst-case saves in an isolated suite and times the Home scan. Deterministic and in the normal suite.
2. An `OSSignposter` interval around the scan (new `AppLog` category), read in Instruments or `log stream` on Gabe's phone for the real number.
3. An A/B on one simulator with the same seeded defaults: build the `v1.6` tag in a detached sibling worktree, install, seed, time launch to the first Home element over at least five runs; install the phase build over it and repeat. The save format is identical in both, so the same data serves as the "upgrade from 1.6 with saves" fixture. DesignKit's HEAD (2026-08-29) predates the `v1.6` tag (2026-09-10), so the tag builds against the sibling as it stands [VERIFIED: `git log -1` in both repos]. `ScreenshotSeeder` already writes five saves and exists at the tag [VERIFIED: `git show v1.6:…/ScreenshotSeeder.swift`].

### Q4. The new root

**What exists.** `RootTabView` (82 lines) switches between `IntroFlowView` and `HomeView` on `settingsStore.hasSeenIntro` and carries `.tint`, `.animation`, `.onChange(of: scenePhase)` (calls `authStore.validateOnSceneActive()` on `.active`) and `.onChange(of: authStore.isSignedIn)` (turns sync off on revocation) [VERIFIED: Screens/RootTabView.swift:48-81]. `HomeView` owns `@State private var path: [GameRoute]` (`:29`), the `NavigationStack` (`:49`), the toolbar with `HomeVideoModeButton` leading and `profileMenu` trailing (`:92-101`), the only `navigationDestination(for: GameRoute.self)` in the app (`:102-104`), three sheets (`:105-113`), and the destination switch (`:358-416`). No game pushes further [VERIFIED: grep of `navigationDestination` and `NavigationLink` under `Games/`].

**Spike.** A throwaway SwiftUI app built against the installed SDK, launched on simulators with a scripted push after 3 s and pop after 5 s.

| | A: `TabView` containing one `NavigationStack` per tab; game hides the bar | B: one `NavigationStack` containing the `TabView` |
|---|---|---|
| iPhone, iOS 27.2 | Floating bar at the bottom. Pushed game 402×724, bottom inset 34, no bar. Bar back after pop | Identical |
| iPhone, iOS 26.2 | Game 390×709, bottom inset 34, no bar; same with Reduce Transparency on (readout confirmed ON) | Identical |
| iPhone, iOS 18.5 | Classic bottom bar. Game 390×719, bottom inset 34, no bar. Bar back after pop | Identical |
| iPad, iOS 27.2 | Bar floats at the top **in the navigation row**, centered between the leading and trailing toolbar buttons. Game 820×1074, no bar | Bar drops to **its own row below the large title**. Game identical |
| iPad, iOS 18.5 | Same as 27.2. Game 820×1081 | Same as 27.2 |

[VERIFIED: local spike, scratchpad `tabspike/`, simulators iPhone 17 (27.2), iPhone 16e (26.2, 18.5), iPad A16 (27.2, 18.5)] The spike observed states before and after an animated push and pop. It did not observe touch-driven transitions or the transition frames themselves.

**Prescription: A.**

- **Two tabs, one switch.** Move the switch verbatim into a `GameDestinationView(launch:)` in `Screens/`. Each tab's stack registers it through one shared modifier (`.navigationDestination(for: GameLaunch.self) { GameDestinationView(launch: $0) }`). One switch, registered twice. Destinations stay lazily built, which is the structural half of the v1.5 cold-start argument.
- **Hiding the tab bar on iOS 17+.** `.toolbar(.hidden, for: .tabBar)` once, on the outside of `GameDestinationView`, so all eleven games get it and none is edited for it. The API is iOS 16.0+.
- **Returning to the launching tab** falls out: the game is pushed on that tab's own path and popped from it, and `TabView` selection never changes. A Home sheet launch (D-13) appends to Home's path.
- **Always Home on cold launch** (D-15): the selection is `@State` initialised to `.home` in `RootTabView`, never persisted.
- **What must keep firing once.** Leave `.tint`, `.animation`, both `.onChange` modifiers and the intro branch on `RootTabView`'s outer `Group` exactly where they are. Do not put a `scenePhase` observer in tab content: both tabs are alive at once and it would fire twice. `RootTabView` stays the one view under `.id(startupController.containerToken)` (`AppEntryRootView.swift:35-42`).
- **Shared chrome** (D-14). The Video Mode button and profile menu are toolbar items, so each tab's root declares the same toolbar through one shared modifier. The three sheets (Settings, Video Mode, Stats) get one owner at the `TabView` level; two tabs each declaring them would be two presenters.
- **iPad.** With the `tabItem` API and the default style, iPadOS 18 and later draw a floating top bar, and A is the form in which it shares the navigation row. No sidebar appears unless `.sidebarAdaptable` is requested (iOS 18.0+), and D-14 does not want one.

**Known reports against A, and what the spike says.**
- A white bar where the hidden tab bar was, with Reduce Transparency on, iOS 26; a DTS engineer wrote that it "appears to be resolved in a 27 beta release" [CITED: developer.apple.com/forums/thread/828566]. The spike did not reproduce it on the iOS 26.2 simulator with Reduce Transparency on. Keep it as a device check, not a design driver.
- A root `ScrollView` jumping during an **interactive** pop while the bar is hidden, iOS 26.3.1 [CITED: developer.apple.com/forums/thread/843894]. Games disable the interactive pop (`Core/SwipeBackDisabler.swift`), so the reported trigger is absent. Check the scroll position after Back in the long Library grid.

B stays the fallback if a device check fails: it needs no tab-bar API at all, at the cost of the iPad row.

### Q5. Pins: identity, storage, backup

**Identity.** A pin is a game plus an optional mode.

- Game: `GameKind.rawValue`. The file calls the raw values "the canonical serialization key written to GameRecord.gameKindRaw / BestTime.gameKindRaw and to the JSON export envelope" and "Renaming = data break". The eleven cases: `minesweeper`, `merge`, `nonogram`, `sudoku`, `freeCell`, `klondike`, `fiveLetter`, `wordGrid`, `stack`, `snake`, `mathCrossword` [VERIFIED: Core/GameKind.swift:5-13, 24-37].
- Mode: **not** `GameModeChip.id`. Those are view identifiers with no stability promise and uneven naming: Minesweeper's are bare `"easy"`, `"medium"`, `"hard"`, others are prefixed (`"sol-easy"`, `"fc-deal"`, `"math-easy"`, `"sudoku-free-easy"`, `"wordgrid-timed"`) [VERIFIED: Core/GameDescriptor.swift:139-270].
- Mode: the enum raw values, which are already frozen twice over. They key the save slots (renaming one orphans a player's save) and most of them key stats rows (`difficulty: difficulty.rawValue` in the record calls). The stats vocabulary alone is not enough, because it does not separate Sudoku Free from Lives; the save-slot suffix does.

**Prescription.** `PinID { gameKindRaw: String; modeRaw: String? }`, where `modeRaw` is `nil` for a whole-game pin and otherwise the save-slot suffix for that mode. A pure function maps each leaf chip's `GameRoute` to its `PinID`, so the table is derived, not typed twice.

| Game | Leaf chips | `modeRaw` values |
|---|---|---|
| `mathCrossword` | `GameDescriptor.swift:139-141` | `easy`, `medium`, `hard` |
| `minesweeper` | `:153-155` | `easy`, `medium`, `hard` |
| `merge` | `:167-168` | `win`, `infinite` |
| `nonogram` | `:181-190` | `tiny.free` … `large.lives` (8) |
| `sudoku` | `:204-213` | `easy.free` … `extreme.lives` (8) |
| `klondike` | `:226-228` | `easy`, `medium`, `hard` |
| `freeCell` | `:240-244` | `easy`, `medium`, `hard`, `expert` (`FreeCellMode.swift:3-4`), and one new literal for the Deal # chip |
| `fiveLetter` | `:256-257` | `daily`, `unlimited` |
| `wordGrid` | `:269-270` | `timed`, `relaxed` |
| `stack`, `snake` | `modes: []` (`:282`, `:292`) | whole-game only |

36 mode pins and 11 whole-game pins are possible. The dotted pair for the two-axis games and the literal for FreeCell's Deal # are proposals: `FreeCellMode` is not raw-representable (`case random(FreeCellDifficulty)`, `case deal(Int)`, `case enterDeal`, `FreeCellMode.swift:16-20`), so that one value is new [ASSUMED: format]. The app never splits `modeRaw`; it looks it up in the table built from `GameDescriptor.all`. A value not in the table is dropped, never defaulted. That differs from how the importer treats an unknown game kind today (`GameKind(rawValue: r.gameKindRaw) ?? .minesweeper`, `StatsExporter.swift:162`), and it should.

**Storage.** A new `PinStore` in `Core/`, in the `SettingsStore` shape: `@Observable @MainActor final class`, an injected `UserDefaults`, a custom `EnvironmentKey`, constructed in `GameKitApp.init` beside the other stores [VERIFIED pattern: Core/SettingsStore.swift:34-36, 138-139, 161-170]. One key in the existing namespace (existing keys read `"gamekit.cloudSyncEnabled"`, `"gamekit.hapticsEnabled"`, `:117-134`), holding the ordered list as JSON `Data`. The store enforces the cap of six, rejects duplicates, and filters unknown identities on load. A separate class, not more properties on `SettingsStore`: pins are a list with rules, and the store needs its own tests.

`GameStats.resetAll()` clears saves, not preferences. Pins are preferences and should survive "Reset stats" [ASSUMED].

**How the backup versions and validates.**
- `StatsExporter.envelopeSchemaVersion` is `3`; `acceptedSchemaVersions` is `[1, 2, 3]` [VERIFIED: Core/StatsExporter.swift:50, 55]. The shipped 1.6 build has the same two values, and both files are unchanged since the tag [VERIFIED: `git show v1.6:…/StatsExporter.swift`; `git diff --stat v1.6 2.0` on both files is empty].
- Import order is decode, then validate the version, then one transaction that deletes and re-inserts, then `save()` (`:128-202`). A version outside the set throws `schemaVersionMismatch` before anything is deleted; the player reads "This file was exported from a newer GameKit. Update the app and try again." (`StatsImportError.swift:34`).
- The envelope decodes through a hand-written `init(from:)` over five named keys: `schemaVersion, exportedAt, gameRecords, bestTimes, bestScores` (`StatsExportEnvelope.swift:128-142`). A key it does not name is never read.
- Precedent for additive fields: `bestScores` uses `decodeIfPresent(...) ?? []` (`:139-141`); the v1.6 record fields are optionals (`:72-74`).

**Does `schemaVersion` have to change? No. Recommendation: leave it at 3.**

| File | Read by | Result |
|---|---|---|
| v3 with `pins` (from this phase) | 1.6 | Stats import as today. `pins` is never read |
| v3 without `pins` (from 1.6 or earlier) | this phase | Stats import. `decodeIfPresent` gives `nil`, so current pins are untouched, as the context asks |
| v3 with `"pins": []` | this phase | Pins are replaced by none, consistent with replace-on-import |
| v4, if it were bumped | 1.6 | Rejected whole: the player cannot restore stats onto a device that has not updated |

A bump buys nothing here. The two earlier bumps guarded data whose silent loss changed meaning (a dropped assist count can turn an assisted win into a record). Dropping pins on an old build loses shortcuts and nothing else. The irreversible part is the identity format above, not the version number.

**Shape of the change.**
- `StatsExportEnvelope` gains an optional `pins`, a sixth coding key, `decodeIfPresent` on read, and always encodes the key. `StatsExporterTests.envelopeKeysMatchSwiftProperties` only asserts that listed keys are present (`:273-277`), so it keeps passing.
- `export(modelContext:)` gains a `pins` parameter with a default, so `roundTripFifty` and `encoderDeterministic` are untouched.
- `importing(_:modelContext:)` returns the decoded pins (discardable) and stays free of `PinStore`. `SettingsView.handleImport` (`SettingsView.swift:286-295`) applies them after the call returns, so a failed import changes nothing. Validation (known identity, no duplicates, at most six) happens before the destructive transaction, in the same place as the version check.

### Q6. Context menus, Edit with reorder, VoiceOver actions on a grid of pieces

No part of this exists in the app today [VERIFIED: grep for `contextMenu`, `.onDrag`, `editMode`, `EditButton`, `.draggable`, `onMove` under `gamekit/gamekit` returns nothing]. No authoritative source covers the exact combination, and touch behavior could not be spiked from this session. Everything in this answer except API availability is MEDIUM or LOW and belongs in an interactive spike before the plan that depends on it.

**Context menu.**
- `.contextMenu { … }` on the `Button`, outside `.buttonStyle(.piece(…))`. It is the platform control the project's design reference asks for (`impeccable/reference/ios.md:37`). The menu items are plain `Button`s with SF Symbols.
- Give the preview the piece's shape with `.contentShape(.contextMenuPreview, …)` using the same token radius, or the lifted preview is a rectangle. `PieceButtonStyle` reserves the edge inside the button's frame (`.padding(.bottom, depth)` then `.contentShape(Rectangle())`, `PieceButtonStyle.swift:77-78`), so the preview includes the edge [ASSUMED: appearance].
- Disable it in Edit state by emitting no items from the builder; that keeps the view's identity, where a conditional modifier would not [ASSUMED].
- Seventh pin (discretion): show the Pin item disabled with the reason in its title, disable the panel toggles the same way, and put one line in the panel header. No modal.

**How it meets `PieceButtonStyle`.** The style reads only `configuration.isPressed` (`PieceButtonStyle.swift:57`). Two things to watch on device:
- During a long press the button reports pressed first, so the face sinks, then the system lifts the preview. Whether the preview is captured sunk is unknown [ASSUMED: acceptable].
- A report with no Apple reply says `isPressed` does not change on a quick tap when the `Button` is inside a `ScrollView`, only on tap-and-hold [CITED: developer.apple.com/forums/thread/774542]. Home and Library are scroll views; Sudoku's pad, where the piece was proven, is not. If it holds, a quick tap on a Home piece launches without the sink that defines the piece. The 1.6 tiles have the same exposure with `.pressableSubtle` (`HomeView.swift:211`), unnoticed because a scale press is subtle. This is the single most important thing to look at in the spike.

**Edit state.**
- A plain `@State` flag on the Pinned section with an Edit and Done control; SwiftUI's `EditMode` environment is for `List`.
- In Edit, a pin is not a launch button: the remove control is a separate button overlaid at a corner with a 44×44 pt target, and the piece itself only drags.
- Reorder, three options:

| Option | Works on | Notes |
|---|---|---|
| Custom `DragGesture` with pure index math | iOS 17+ | Drag starts at once, the lift and settle are ours to gate, the index function is unit-testable. Must take priority over scrolling while editing |
| `onDrag` plus `onDrop(of:delegate:)` | iOS 17+ | System drag: needs a long press to lift even in Edit, carries an `NSItemProvider`, and leaves a stuck state when dropped outside unless a container delegate resets it [CITED: danielsaidi.com/blog/2023/08/30/enabling-drag-reordering-in-swiftui-lazy-grids-and-stacks]. One unanswered report of it failing on an iOS 18 beta [CITED: developer.apple.com/forums/thread/758015] |
| `reorderable()` plus `reorderContainer(for:isEnabled:move:)` | iOS 27.0+ only | The right long-term answer; `isEnabled` is the Edit flag |

**Prescription:** one path, the custom `DragGesture`, for at most six items, with the target-index function in `Core/` under test. Note the iOS 27 API in the file header as the replacement when the deployment target reaches 27. If the spike shows the custom drag fighting the scroll view, the alternative is the native API on iOS 27 with Move earlier and Move later buttons below it, which departs from D-10 on older systems and needs Gabe's agreement (Open Questions, 5).

**VoiceOver.**
- `accessibilityAction(named:_:)` and `accessibilityActions { }` are in the SDK interface and usable at this target [VERIFIED: SwiftUI.swiftinterface:253-283, 267]. Put the same actions the menu offers on each piece explicitly; do not rely on VoiceOver surfacing the context menu.
- Pinned pieces get "Move earlier", "Move later" and "Remove pin". Offer them whenever the piece is a pin, not only in Edit; it costs nothing and spares a mode switch.
- Each piece is one element with a composed label that carries game, mode and action, which vision §4.2 requires ("Every pin has an accessibility label that includes game, mode, and action") and `DESIGN.md` §9 describes (`.accessibilityElement(children: .ignore)` plus one label). The face is decoration: hide it from accessibility.
- Announce the new position after a move.

**The mode panel.** D-09 puts a pin toggle on each mode chip. A chip is a `Button` today (`HomeDetailPanel.swift:118-134`), and a button cannot hold another button, so a chip becomes a container with two sibling buttons. The leaf grid is three columns (`:128`); on a 375 pt phone that is about 100 pt per chip, which does not fit a label and a 44 pt toggle, and breaks at accessibility text sizes. The panel layout has to change where toggles appear. The panel is 196 lines and will need splitting as it gains toggles, the in-progress mark and the Pin game control.

### Q7. The mini-board

**What each save holds.**

| Game | Position data | Whole or crop | The mapper must |
|---|---|---|---|
| Minesweeper | `board`: `rows`, `cols`, `cells` with `isMine`, `adjacentMineCount`, `state` (`hidden`, `revealed`, `flagged`, `mineHit`) (`MinesweeperBoard.swift:30-35`, `MinesweeperCell.swift:30-52`) | Crop to a 5×5 window (D-01) | Never use `isMine` for a hidden cell. Bounds-check: decoding does not run the `cells.count == rows*cols` precondition, which lives in the designated init (`:45-46`) |
| Merge | `board.cells`: 16 optional tiles with `value` (`MergeBoard.swift:18-27`) | Whole 4×4 | Fit values of four or more digits |
| Nonogram | `cells` of `empty`, `filled`, `marked`, and `size` (`NonogramSaveState.swift:7-8`, `NonogramCell.swift:20-24`) | 5×5 whole; larger sizes cropped | Not use `puzzleGrid`, which is the solution |
| Sudoku | 81 `cells`: `given(Int)`, `user(Int)`, `empty(notes:)` (`SudokuSaveState.swift:22`, `SudokuCell.swift:18-22`) | One 3×3 box | Not use `solution`. Choose the box by a fixed rule |
| Klondike | `board`: `tableau` (7 columns), `foundations`, `stock`, `waste` (`SolitaireBoard.swift:4-11`) | Top cards | Draw a back for `isFaceUp == false` (`CardModel.swift:41-45`), never its rank; never the stock order |
| FreeCell | `board`: `columns` (8), `freeCells` (4), `foundations` (`FreeCellBoard.swift:5-11`) | Top cards | All cards are face up |
| Five Letter | `guesses`: `word` plus `marks` of `correct`, `present`, `absent` (`FiveLetterSaveState.swift:3-10`, `FiveLetterFeedback.swift:3-7`) | Whole, up to 6 rows of 5 | Not use `answer` |
| Word Grid | `boardRows`, 4 strings of 4 (`WordGridSaveState.swift:4`; `size = 4`, `WordGridEngine.swift:9`) | Whole 4×4 | |
| Math Crossword | `session.puzzle.equations` (positions `a`, `opCell`, `b`, `eqCell`, `r`), `givens`, `session.placements` (`MathCrosswordSession.swift:41-44`, `CoreTypes.swift:41-48, 88-97`) | Crop; a grid may be up to 64 wide (`CoreTypes.swift:91`) | Not use `puzzle.solution` |
| Stack, Snake | None | Opening and script only | Snake's real grid is 20×32 (`SnakeConfig.swift:30-31`); the face is an authored small grid |

Every save carries something the game screen hides: a solution, mine positions, an answer, face-down cards. A face that leaks it is a spoiler on Home. That is a test, not a review note.

**What a shared model must express.** Sketch 011 already drew all eleven with one shape: `{n, init, steps}`, a flat grid `n` columns wide whose cells are a text and a kind, with kinds `''`, `'empty'`, `'hid'`, `'open'`, `'on'`, `'near'`, `'fill'`, `'card'`, `'card red'` [VERIFIED: .planning/sketches/011-home-life/index.html:116-130]. Cards were cells whose text is a rank followed by a suit glyph; Stack was rows of filled cells; Snake was a 6×6 grid. So one model covers grid, cards, letters and arcade:

- a face: `columns`, `rows`, row-major `cells`, and whether it is a crop;
- a cell: a short glyph (empty, a digit, a letter, a tile value, a rank with its suit) and a tone;
- a tone: a small closed set of meanings the shared view maps to tokens (no cell, plain, raised, sunk, strong, soft, entered, given, three guess marks, red card, black card, card back, numbered).

Non-square faces are required (Five Letter is 5 wide and up to 6 tall). The tone set is where the look candidates differ, so keep it semantic and let the treatments restyle it [ASSUMED: exact tone list].

**How sketch 011 stored its loops.** `steps` is a list of moves; each move is a list of `[index, cell]` replacements applied to the current cells. After the last move the face resets to `init` [VERIFIED: index.html:135-139]. One timer ticks every 900 ms; the playing tile advances one move per tick and the turn passes to the next tile after `steps.length + 1` ticks; saved boards never play; nothing runs with animations off or under reduced motion [VERIFIED: index.html:198-207]. In Swift this is static data per game (an opening face and an array of change lists), type-checked and free at launch. The sketch's own README says its boards are "illustrative start positions and scripted moves, not engine output", so the authored data needs checking for legality; tests may use the real engines for that even though Home may not.

**One at a time, with the motion gate.**
- A per-screen playback value: the ordered list of faces allowed to play (unsaved, currently on screen), the active one, and its step. Advancing it is a pure function of a tick count, so "at most one" is a unit test.
- One loop per screen, started with `.task(id:)` keyed on everything that should stop it: motion allowed (`settingsStore.animationsEnabled && !reduceMotion`, the same two reads as `Core/MotionGate.swift:27`), `scenePhase == .active`, this tab selected, this tab's path empty, and not editing. When the key says stop, the task is cancelled and nothing runs, which is also what keeps Home from competing with a video.
- Faces stay props-only: the playing one is handed the frame for the current step, the rest their opening. A saved face is never in the list (D-04).
- With motion off the loop never starts, so faces hold their openings and nothing else changes (D-05).

**Drawing.** `Canvas`, as `GameIconView` already does for eleven glyphs (`Screens/GameIconView.swift:20-41`). One layer per face, no accessibility elements, cheap for eleven Library tiles. Glyphs scale with the tile, not with Dynamic Type; the face is hidden from accessibility and the label carries the meaning. A face needs a rule for small sizes: the open drawer strip shrinks tiles to 44 pt (`HomeView.swift:154`), where glyphs cannot be read.

**Cost.**

| Item | Count | Each needs |
|---|---|---|
| Save mappers | 9 | A pure function, a crop rule where cropped, tests for truth, bounds, malformed input and no leak |
| Openings | 11 | An authored legal position |
| Scripts | 11 | Three to five legal moves as change lists, plus a validity test |
| Shared | 1 model, 1 view, 1 playback, 1 debug look switch | |

Eleven per-game files and eleven test files, before the two or three look treatments. This is the bulk of the phase and the reason for the split.

### Q8. Tests that pin the current root

No unit test references `HomeView`, `RootTabView`, `GameDescriptor`, `GameRoute` or `GameModeChip` [VERIFIED: grep over `gamekit/gamekitTests`]. The breakage is all in UI tests, and it is nearly all of them: every flow starts with `--returning-launch` and expects a game's tile on the first screen. After this phase the first screen is Home.

| File | Tests | What pins the root |
|---|---|---|
| `gamekitUITests.swift` | 6 | `app.navigationBars["The Drawer"]` at `:40`, `:50`, `:86`; `app.buttons["Profile"]` at `:87` |
| `Release16ClosureTests.swift` | 22 | `open(_:choices:args:)` at `:19-34` taps `app.buttons[game]` then chips; direct taps at `:81`, `:191`; `"Profile"` at `:203` |
| `AppStoreMarketingCapture.swift` | 3 | `launch` waits for `app.buttons["Math Crossword"]` (`:24`); `open` at `:36-48`; `"Profile"` at `:98`, `:120` |
| `VideoModeFitTests.swift` | 8 | `open` at `:9-35`, including the all-games sweep `testZAllGamesVideoZones` |
| `MathCrosswordJourneyTests.swift` | 5 | `openMath` at `:7-11`; direct tap at `:42` |
| `PiecesSudokuTests.swift` | 10 | `launchSudoku` at `:209-224`; "back on Home" expects `app.buttons["Sudoku"]` at `:168` |
| `PiecesSudokuMatrixTests.swift` | 13 | Uses `launchSudoku`; `tapSecondaryExpectingHome` at `:100-115` |
| `gamekitUITestsLaunchTests.swift` | 1 | None; it only screenshots the launch |

68 functions, reached through five helpers and about eight direct sites.

Also pinned, outside tests:
- The mode chips are found by label (`label == %@ OR label BEGINSWITH %@`), so a chip that becomes two buttons, or a pin toggle whose label starts with the mode name, changes what those predicates match.
- `"Back to The Drawer"` is the back label in ten places across the games and is listed in `DESIGN.md` §9.
- App Store screenshot capture enters through the same grid.

**Prescription.** A DEBUG launch argument that selects the starting tab (the repo already has `--fresh-launch`, `--returning-launch`, `--screenshots`, `--launch-entry-delay`, `--sudoku-near-win`), added to the five helpers' argument lists, keeps the 68 on the Library path with a one-line change each. The three "The Drawer" assertions and the two "back on Home" assertions are rewritten to the new truth. One new UI test taps the real tab bar. Returning from a game to Library still satisfies the "back on Home" checks, because the game returns to the tab it was launched from.

## Architecture Patterns

### System Architecture Diagram

```
 cold launch
     |
 AppEntryRootView  -- branded first frame; container prepared; then .ready
     |
 RootTabView  (one instance: intro branch, scenePhase, AuthStore, tint)
     |
     +-- IntroFlowView                (first run only)
     |
     +-- TabView(selection = .home on every cold launch)
           |
           +-- Home tab:    NavigationStack(homePath)    --+
           |      HomeView                                 |   both register the same
           |        reads SavedGames snapshot, PinStore    |   destination for GameLaunch
           |                                               |
           +-- Library tab: NavigationStack(libraryPath) --+
                  LibraryView (retained grid, panel in place, Upcoming row)

 UserDefaults (32 slots) --header pass--> newest-first order --full decode of what is drawn-->
     game's resumable predicate --> game's mapper --> SavedGame(savedAt, face, launch)
                                                         |
 PinStore (ordered, max 6) -------------------------+    |
 GameDescriptor.all (catalog, watchFriendly, featured) --+--> HomeContent builder (pure)
                                                              |
        lead resume | Pinned | Continue (+ See all) | Featured or suggestions | Best While Watching

 tap Continue piece   --> GameLaunch(route, .resume) --> path.append --> GameDestinationView
 tap mode pin / chip  --> GameLaunch(route, .ask)    --> path.append --> GameDestinationView
 tap whole-game pin   --> mode panel as a sheet --> chip --> GameLaunch(route, .ask)
                                                              |
                               GameDestinationView: switch on route, pass entry,
                               .videoModeAware, .disableInteractivePop, tab bar hidden
                                                              |
                                  game view model: one check site
                                    .resume -> restoreState(saved)     (no prompt)
                                    .ask    -> pendingSaveState = saved (existing prompt)

 Back --> pop on the same path --> same tab --> snapshot rescanned
```

### Recommended Project Structure
```
Core/
├── GameLaunch.swift            # SaveEntry, GameLaunch (Foundation only)
├── SaveSlotCatalog.swift       # 32 descriptors, two-pass scan, SavedGame
├── PinID.swift, PinStore.swift # identity table from GameDescriptor; ordered store, cap 6
├── PinReorder.swift            # pure target-index math
├── HomeContent.swift           # pure builder: lead, pinned, continue, featured, suggestions, watching
├── BoardFace.swift             # face, cell, tone, script
├── MiniBoardView.swift         # the one Canvas view
└── FacePlayback.swift          # one-at-a-time state and its tick function
Games/<game>/
├── <Game>SaveState.swift       # gains the resumable predicate
└── <Game>Face.swift            # mapper (nine games), opening and script (eleven)
Screens/
├── RootTabView.swift           # becomes the real tab view
├── GameDestinationView.swift   # the switch, moved from HomeView
├── AppChrome.swift             # shared toolbar and the three sheets
├── LibraryView.swift (+ parts) # the 1.6 grid, strip and panel, split under the cap
├── HomeView.swift (+ sections) # the personal Home
├── SavedGamesView.swift        # See all, with its empty state
├── PieceTile.swift             # piece + face + label + menu + accessibility actions
└── HomeDetailPanel.swift (+ chip view)
```
New files in existing folders register themselves (CLAUDE.md §8.8). Do not edit `project.pbxproj`.

### Pattern 1: An entry parameter on the one function that reads the save
**What:** see Q2. **When:** all nine saving games. **Example:** Code Examples.

### Pattern 2: A pure builder between stores and views
**What:** `HomeContent.make(saves:pins:catalog:)` returns the sections; views only draw them. **When:** every rule in D-19 to D-21 and the curation rules. **Why:** the vision's gate asks for "first-time, empty, partially populated, and heavily populated states" (`v2.0-VISION.md:434`), which become four unit tests and four debug fixtures. Sketch 010 has the fixtures already: first visit, returning (5 saves, 3 pins), heavy (9 saves, 6 pins) (`index.html:182-190`).

### Pattern 3: Debug-only candidates, removed after the pick
**What:** the 19.1 strength switch, twice: once for the face look, once for Home's arrangement. **When:** success criterion 7. The 19.1 plan required "A Release build contains no trace of the strength switch"; repeat it.

### Anti-Patterns to Avoid
- **A second destination switch.** Two tabs, one `GameDestinationView`.
- **`scenePhase` or sheets declared in tab content.** Both tabs are alive; they double.
- **Rebuilding a save key from `GameKind`.** Two of nine prefixes differ.
- **A second copy of a resumable rule in Core.** Call the game's.
- **Decoding all 32 saves in full at first appearance.** 35 ms on a fast Mac.
- **A mapper that traps.** It runs at launch; a crash there is a crash loop (Pitfall 3).
- **Running an engine to animate a face.** D-03.
- **`GameModeChip.id` in the backup.** It is a view identifier.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Two-section navigation | A piece-styled switch | System `TabView` | D-14; and the iPad placement comes for free |
| Hiding the bar in a game | Offsetting or covering the bar | `.toolbar(.hidden, for: .tabBar)` | Spiked on three OS generations |
| Long-press actions | A custom long-press gesture and popover | `.contextMenu` | Platform control; a custom long press fights the scroll view |
| VoiceOver reordering | A custom rotor | `accessibilityAction(named:_:)` | In the SDK at this target |
| The resume prompt | Any new dialog on Home | Each game's existing `gameDrawerDialog` | D-08; `DESIGN.md` §3.7 |
| A notice at the seventh pin | A modal | A disabled control that says why | Discretion: "without a modal" |
| Seeding saves for states and tests | A new mechanism | Extend `ScreenshotSeeder`'s pattern | It already writes five save types under a launch argument |
| Motion gating | Per-view checks | `feedbackAnimation` and the two environment reads in `MotionGate` | `DESIGN.md` §10.2 |
| Timing the scan on device | Print statements | `OSSignposter` through `AppLog` | CLAUDE.md §8.17 |

**Key insight:** the one place hand-rolling is unavoidable is drag reorder below iOS 27. Keep it to six items, one gesture and one tested function, and name its replacement in the file.

## Runtime State Inventory

The phase turns the root screen into something else and reads stored state it never read at launch before, so the categories are answered.

| Category | Items Found | Action Required |
|----------|-------------|------------------|
| Stored data | 32 save keys in `UserDefaults.standard` written by 1.6 (table in Q3); last-mode keys such as `"merge.lastMode"`, `"mines.lastDifficulty"`, `"mathCrossword.lastDifficulty"`; `"fiveLetter.dailyResult"`; SwiftData stats rows | None migrated. Home reads the 32 as they are; formats do not change. New: one pins key. Code edit only |
| Live service config | CloudKit container `iCloud.com.lauterstar.gamekit` syncs SwiftData stats only; saves and pins are local | None. Pin sync is deferred |
| OS-registered state | None: no widgets, shortcuts, scheduled tasks or notifications [VERIFIED: grep for `import AppIntents`, `import WidgetKit`, `UNUserNotificationCenter`, `BGTaskScheduler` over `gamekit/` and `Packages/` returns nothing] | None |
| Secrets and env vars | Keychain row for the Sign in with Apple user id, untouched | None |
| Build artifacts | Simulators holding a 1.6 install with an older store; the test runner can crash in `NSStagedMigrationManager` after schema changes (CLAUDE.md §8.9). This phase changes no SwiftData schema, so it should not arise | None expected. Export files already in players' hands at versions 1 to 3 must keep importing: covered by leaving the version at 3 |

**The canonical question, answered:** after the code changes, the only pre-existing runtime state the new Home depends on is the 32 save blobs, and it must accept every one of them exactly as 1.6 wrote it, including the ones 1.6 wrote and would never have offered.

## Common Pitfalls

### Pitfall 1: The five capped view models cannot grow by one line
**What goes wrong:** the commit is rejected by the hook.
**Why:** `MinesweeperViewModel.swift` (568), `NonogramViewModel.swift` (793), `FreeCellViewModel.swift` (748), `SolitaireViewModel.swift` (503) and `SudokuViewModel.swift` (636) are on the baseline at exactly their current length [VERIFIED: `wc -l` against `.githooks/file-size-baseline.txt`]. The hook fails any of them that "grew … over its baseline".
**How to avoid:** the parameter shape in Q2 changes lines without adding any in Sudoku and Nonogram (their check sites are already in uncapped extensions). For Minesweeper, FreeCell and Klondike, move the save-state block into a `+SaveState.swift` extension as Sudoku and Nonogram did; that requires `pendingSaveState` to stop being `private(set)` in those three, which is the convention the Sudoku extension documents (`SudokuViewModel+SaveState.swift:8-11`). Klondike then falls under 500; run `scripts/refresh-size-baseline.sh`.
**Warning signs:** a plan task that says "add a property to the view model".

### Pitfall 2: Home's idea of "resumable" drifts from the game's
**What goes wrong:** a Continue piece opens a new game, or a prompt, or an error card.
**Why:** nine private rules, some wider on write than on read (Five Letter, Word Grid).
**How to avoid:** one static per save type, called by both. A test per game that builds a save the game would not offer and asserts the catalog skips it.
**Warning signs:** a predicate written inside `Core/`.

### Pitfall 3: A malformed save crashes the app at launch
**What goes wrong:** in 1.6 a corrupt save affects one game when opened. Once Home maps saves at first appearance, an out-of-range index in a mapper is a crash on every launch.
**Why:** synthesized decoding skips invariants the designated initializers enforce (Minesweeper's cell count); Math Crossword positions can be anywhere up to 64.
**How to avoid:** mappers are total and return `nil` on any inconsistency. Each has a malformed-input test.
**Warning signs:** a subscript without a bounds check in a `*Face.swift`.

### Pitfall 4: The resume entry reaches a discard path
**What goes wrong:** tapping Continue deletes the save.
**Why:** `restoreState` in Sudoku, Merge, Five Letter and Word Grid calls `discardSaveAndLoadNew()` on a bad save; Nonogram's check removes the key.
**How to avoid:** Home only offers what passed the same validation, so those branches stay unreachable from Continue. Assert it in the resume tests.

### Pitfall 5: A face shows what the game hides
**What goes wrong:** a mine, the answer, a face-down card or a solution digit on Home.
**How to avoid:** the "must not use" column in Q7, each as a test.

### Pitfall 6: Sixty-eight UI tests fail the moment the root changes
**How to avoid:** land the starting-tab argument and the helper edits in the same plan as the root change. Run UI tests by name with `-parallel-testing-enabled NO` (CLAUDE.md §0.5).

### Pitfall 7: The launch metric cannot see the regression it is meant to catch
**Why:** it stops at the branded first frame.
**How to avoid:** the three-layer comparison in Q3.

### Pitfall 8: The scan blocks the first Home frame for a heavy player
**How to avoid:** two passes; a unit test with all 32 slots filled.

### Pitfall 9: A piece on Home does not sink on a quick tap
**Why and how to avoid:** Q6. Spike it before building Home's sections, on a simulator with touch input.

### Pitfall 10: Pin toggles do not fit the chip grid
**Why:** three columns on a small phone leave about 100 pt per chip. **How to avoid:** design the panel's toggle layout at 375 pt wide and at the largest text size first.

### Pitfall 11: Self-play keeps running where nobody sees it
**What goes wrong:** the loop ticks under a pushed game, in the other tab or in the background, against "no stimulation that competes with a video" (`DESIGN.md:54-56`).
**How to avoid:** the `.task(id:)` key in Q7. Unit-test the gate.

### Pitfall 12: Three stale documents get copied into the plan
**What:** the vision, `PRODUCT.md` and the v1.5 cold-start note all describe Video Mode exemptions that no longer exist; CLAUDE.md §0.5 says 45 UI tests. **How to avoid:** take Q1 and Q8 as the facts and correct the documents where the phase touches them.

### Pitfall 13: Simulator destination by name
**What:** `iPhone 17` is now installed under three runtimes (26.2, 27.0, 27.2) and `iPhone 17 Pro` under two [VERIFIED: `xcodebuild -showdestinations`]. CLAUDE.md §0.5 records `iPhone 16` failing to resolve for exactly that reason.
**How to avoid:** address simulators by `id=` in plans (Environment Availability).

## Code Examples

Shapes for the planner. Names of new types are proposals; quoted strings and existing calls are from the files cited.

### Root with two stacks and one destination
```swift
// Screens/RootTabView.swift — inside the existing `if settingsStore.hasSeenIntro` branch.
// The outer Group keeps .tint, .animation and both .onChange modifiers (RootTabView.swift:58-80).
TabView(selection: $selection) {                       // @State selection = AppTab.home (D-15)
    NavigationStack(path: $homePath) {
        HomeView(launch: { homePath.append($0) })
            .navigationDestination(for: GameLaunch.self) { GameDestinationView(launch: $0) }
    }
    .tabItem { Label(String(localized: "Home"), systemImage: "house") }
    .tag(AppTab.home)

    NavigationStack(path: $libraryPath) {
        LibraryView(launch: { libraryPath.append($0) })
            .navigationDestination(for: GameLaunch.self) { GameDestinationView(launch: $0) }
    }
    .tabItem { Label(String(localized: "Library"), systemImage: "square.grid.2x2") }
    .tag(AppTab.library)
}
```
Source: structure verified by the local spike; `tabItem` at the iOS 17 target per the SDK interface.

### The destination, moved once
```swift
// Screens/GameDestinationView.swift — the switch from HomeView.swift:358-416, unchanged except `entry`.
struct GameDestinationView: View {
    let launch: GameLaunch
    var body: some View {
        destination
            .toolbar(.hidden, for: .tabBar)            // D-14, all eleven games at once
    }
    @ViewBuilder private var destination: some View {
        switch launch.route {
        case .sudoku(let difficulty, let mode):
            SudokuGameView(initialDifficulty: difficulty, initialMode: mode, entry: launch.entry)
                .videoModeAware(minBoardHeight: 480)
                .disableInteractivePop()
        // … the other ten cases, as they are today
        }
    }
}
```

### The one change in each game
```swift
// .task-time games (Minesweeper, Merge, Nonogram, Sudoku, Klondike, FreeCell).
// Sudoku shown: SudokuViewModel+SaveState.swift:59-70 today assigns pendingSaveState.
func checkAndLoadOrRestoreState(entry: SaveEntry = .ask) {
    let key = SudokuSaveState.key(difficulty: difficulty, gameMode: gameMode)
    if let data = userDefaults.data(forKey: key),
       let saved = SudokuSaveState.resumable(from: data) {      // the shared predicate
        if entry == .resume { restoreState(saved) }             // D-07: no prompt
        else { pendingSaveState = saved }                       // D-08: existing prompt
    } else {
        Task { @MainActor in await loadFreshPuzzle() }
    }
}
```
The three init-time games take `entry` in `init` and pass it to their private load function the same way; later callers use the default.

### Pins in the envelope, version unchanged
```swift
// Core/StatsExportEnvelope.swift — existing keys verbatim from :128-130, plus one.
private enum CodingKeys: String, CodingKey {
    case schemaVersion, exportedAt, gameRecords, bestTimes, bestScores, pins
}
// init(from:)  — nil means "this file says nothing about pins": leave the store alone.
self.pins = try c.decodeIfPresent([PinID].self, forKey: .pins)
// encode(to:)  — always emitted, as bestScores is, so round trips stay byte-stable.
try c.encode(pins ?? [], forKey: .pins)
```

### A face and a script, after sketch 011
```swift
// Core/BoardFace.swift (Foundation only)
struct FaceCell: Equatable, Sendable { var glyph = ""; var tone: FaceTone = .plain }
struct BoardFace: Equatable, Sendable {
    let columns: Int, rows: Int
    let cells: [FaceCell]                    // row-major; count == columns * rows
    let isCropped: Bool
}
struct FaceScript: Sendable {
    let opening: BoardFace
    let steps: [[(index: Int, cell: FaceCell)]]   // the sketch's `steps`
    func frame(after played: Int) -> BoardFace { /* fold steps[..<played] onto opening */ }
}
```

### A piece with a menu and the same actions for VoiceOver
```swift
Button(action: launch) { MiniBoardView(face: face, theme: theme) /* + label */ }
    .buttonStyle(.piece(theme: theme, role: .filled(tint), shape: .rounded(theme.radii.card), size: .large))
    .contextMenu { if !isEditing { Button(String(localized: "Unpin"), systemImage: "pin.slash", action: unpin) } }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(label)                               // game, mode, action
    .accessibilityAction(named: Text("Unpin"), unpin)
    .accessibilityAction(named: Text("Move earlier"), moveEarlier)
    .accessibilityAction(named: Text("Move later"), moveLater)
```
`.piece(theme:role:shape:size:)` is the existing factory (`PieceButtonStyle.swift:126-133`). Which piece size a tile uses is not in `DESIGN.md` §3.8's table and is set on device.

### Playback that stops when it should
```swift
.task(id: PlaybackKey(motion: settingsStore.animationsEnabled && !reduceMotion,
                      active: scenePhase == .active, visible: isSelectedTab && pathIsEmpty,
                      editing: isEditingPins)) {
    guard key.allowsPlayback else { return }
    while !Task.isCancelled {
        try? await Task.sleep(for: .milliseconds(900))        // the sketch's tick
        playback.advance()
    }
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `tabItem` | `Tab` | iOS 18 | Not usable at a 17.0 target; `tabItem` remains and compiles without a warning |
| `toolbar(_:for:)` for visibility | `toolbarVisibility(_:for:)` | iOS 18 | Same; keep the old name |
| Bottom tab bar on iPad | Floating top tab bar | iPadOS 18 | Verified on 18.5 and 27.2; sits in the navigation row with per-tab stacks |
| Opaque bottom bar on iPhone | Floating glass bar | iOS 26 | Verified on 26.2 and 27.2; the project has no `UIDesignRequiresCompatibility` key, so it applies |
| `onDrag` and `DropDelegate` for grids | `reorderable()` and `reorderContainer` | iOS 27 | Not usable below 27 |

**Deprecated or outdated in the project's own documents:** "eight games adopt Video Mode and two are deliberate exemptions"; "45 UI tests".

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Best While Watching starts as Merge, Nonogram, Sudoku, FreeCell, the sketch's list | Q1 | Wrong games promoted; a one-line data change |
| A2 | The lead resume piece is the newest save and counts as one of the newest three | Summary, Q3 | Continue shows two or three beside the lead; layout only |
| A3 | `modeRaw` is the save-slot suffix, dotted for two-axis games, with one new literal for FreeCell's Deal # | Q5 | One-way: it enters the backup format. Confirm before any export is written |
| A4 | The envelope version stays 3 | Q5 | If Gabe prefers a bump, 1.6 rejects new files instead of ignoring pins |
| A5 | Every FreeCell pin shows "In progress" when the single slot is filled | Q2 | A pin for Hard showing an Easy deal may confuse |
| A6 | A phone decodes two to three times slower than the benchmark Mac | Q3 | The two-pass design holds regardless; only the margin moves |
| A7 | A custom drag reorder feels right inside a scroll view | Q6 | Fall back to the native API on iOS 27 plus buttons, which departs from D-10 on older systems |
| A8 | A context menu on a `PieceButtonStyle` button previews acceptably, and an empty builder disables it | Q6 | A different attachment point or a preview shape fix |
| A9 | `isPressed` on a quick tap inside a scroll view may not fire, as one forum report says | Q6 | If true, Home pieces need a way to show the press; if false, nothing |
| A10 | Canvas faces at tile size are legible and cheap for eleven tiles | Q7 | A view-based face; more accessibility hiding |
| A11 | The tone set listed in Q7 is enough for all eleven | Q7 | Add a tone; no structural change |
| A12 | The mode panel's chips become pieces in this phase | Q6 | Panel keeps its 1.6 chip styling until 20.1 |
| A13 | Pins survive "Reset stats" | Q5 | One extra call in `resetAll()` |
| A14 | File counts in the split table | Size and Split | Estimates only |
| A15 | Featured is Minesweeper Easy, as the sketch has it (`index.html:227`) | Q1 | A one-line data change |

## Open Questions

**Needs exploring with Gabe (one at a time, with the evidence above):**

1. **Split and order.** Evidence and seam are in "Size and Split Recommendation". Recommendation: split, mini-board first.
2. **Which games are Best While Watching.** No rule can derive it. Recommendation: start from the sketch's four and decide on device.
3. **Is the envelope left at version 3.** Recommendation: yes. The identity format (A3) is the part that cannot be undone.
4. **Yesterday's unfinished Daily in Continue.** The game resumes it today, so Home would offer it. Recommendation: mirror the game now; Phase 22 owns what Today means.
5. **Drag on systems below iOS 27.** Recommendation: custom drag everywhere, confirmed by the spike; the fallback changes D-10 for older systems.
6. **Home tab title.** The sketch titles Home "The Drawer" and the second tab "Library"; ten back buttons say "Back to The Drawer". Recommendation: bring both titles with the arrangement candidates.

**Needs building (can be closed inside the plan):**

7. **An interactive spike** for Q6: piece press in a scroll view, context menu preview, custom drag against scrolling, on iOS 18.5 and 27.2 simulators with touch input. Do it before Home's sections are built.
8. **The 1.6 baseline number.** Capture it from the `v1.6` tag before the root changes.
9. **Deterministic crop rules** (which Sudoku box, which Minesweeper window, which top cards). Each is a pure function; pick, test, and show Gabe the result in the gallery.
10. **iOS 17 verification.** No iOS 17 runtime is installed (Environment Availability).

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Xcode and iOS SDK | Everything | Yes | Xcode 27.2 (27B52), SDK 27.2, Swift 6.4.2 | — |
| iOS 27.2 simulators | Primary checks | Yes | iPhone 17 `id=E550B6B2-B04A-4204-B8DA-B64796E9899B`; iPad (A16) `id=EFDCE748-7510-4298-BD83-720A7363F37B` | — |
| iOS 26.2 simulators | Glass tab bar, Reduce Transparency check | Yes | iPhone 17 `id=82FBCB79-5A7B-4627-8CFD-F72BBF7A3C81`; iPhone 16e `id=F4C427D6-5989-4A2E-B091-7E482958AE2B` (needed a reboot before it accepted app commands) | — |
| iOS 18.4 and 18.5 simulators | Lowest installed system; small phone | Yes | iPhone SE (2nd generation) 18.5 `id=56119D72-B9E6-48BD-88E9-1CF32AA0784B` (375 pt wide); iPad (A16) 18.5 `id=F53E7CBD-E7F0-4BBD-A05C-DA66AD6DC35E` | — |
| iOS 17 simulator runtime | The deployment target | **No** | — | Verify on 18.4 as the floor and say so, or install a 17 runtime (a download; Gabe's call) |
| Tag `v1.6` | Cold-start baseline, upgrade test | Yes | builds against DesignKit HEAD `4ab0447` | — |
| DesignKit at `../DesignKit` | Build | Yes | HEAD `4ab0447`, 2026-08-29 | — |
| Gabe's iPhone | Both look decisions, the real cold-start number | Not checked from here | — | Simulator for everything but the decisions |
| Knowledge graph | Research step | Disabled (`graphify is not enabled`) | — | Skipped |
| Context7 | Documentation lookup | Not available in this session | — | SDK interface, Apple pages, local spike |

**Missing with no fallback:** none.
**Missing with fallback:** the iOS 17 runtime.

Machine state from this research: five simulators were booted for the spike and shut down again, and the spike app was uninstalled. The iPhone 17 Pro simulator (`C4F04A59-…`) was booted when the session began and is shut down now; no command here addressed it, and the cause was not established.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Swift Testing and XCTest (unit, `gamekitTests`), XCUITest (UI, `gamekitUITests`) |
| Config file | None; the scheme `gamekit` in `gamekit/gamekit.xcodeproj` |
| Quick run command | `xcodebuild -project gamekit/gamekit.xcodeproj -scheme gamekit -destination 'platform=iOS Simulator,id=E550B6B2-B04A-4204-B8DA-B64796E9899B' -quiet -only-testing:gamekitTests/<Suite> test` |
| Full suite command | the same with `-only-testing:gamekitTests` (about five minutes per CLAUDE.md §0.5) |
| UI tests | by name, `-only-testing:gamekitUITests/<Class>/<test>` with `-parallel-testing-enabled NO` |

No command in this project returns in under thirty seconds from cold: every run builds and boots a simulator. The quick command is one suite.

### Phase Requirements → Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| LANG-20 | Face invariants: cell count, script indices in range, replay reaches the expected frame | unit | `…/BoardFaceTests` | No, Wave 0 |
| LANG-20 | Each of nine mappers: every drawn cell equals its source; crops stay in bounds; malformed input gives `nil`; nothing hidden is drawn | unit | `…/<Game>FaceTests` (nine suites) | No, Wave 0 |
| LANG-20 | Eleven openings and scripts are well-formed and legal | unit | `…/FaceScriptCatalogTests` | No, Wave 0 |
| LANG-20 | Playback: at most one active; a saved face is never active; motion off means none | unit | `…/FacePlaybackTests` | No, Wave 0 |
| HOME-20 | 32 descriptors equal the games' own keys; scan is newest first; undecodable and non-resumable slots are skipped and never removed | unit | `…/SaveSlotCatalogTests` | No, Wave 0 |
| HOME-20 | The scan with all 32 slots filled stays within its budget | unit | `…/SaveSlotCatalogTests` | No, Wave 0 |
| HOME-20 | `.resume` restores without setting `pendingSaveState`; `.ask` is unchanged; a later mode switch still asks; no discard path is reached | unit, nine games | existing view-model suites, extended | Partly (Klondike and FreeCell read `UserDefaults.standard` directly and need injection first) |
| HOME-20 | Pin store: order kept, cap of six, no duplicates, survives a new instance, unknown identities dropped | unit | `…/PinStoreTests` | No, Wave 0 |
| HOME-20 | Pin identity: 36 unique mode pins and 11 game pins from the catalog; `modeRaw` equals the save-key suffix | unit | `…/PinIdentityTests` | No, Wave 0 |
| HOME-20 | Backup: pins round-trip; a file without the key leaves pins; an unknown pin is dropped; more than six are refused or cut; an unknown top-level key still decodes; existing byte-determinism holds | unit | `…/StatsExporterTests` | Yes, extend |
| HOME-20 | Home builder: first-time, partial and heavy states; Stack and Snake never in Continue; Math Crossword included; lead is the newest; suggestions are deterministic | unit | `…/HomeContentTests` | No, Wave 0 |
| HOME-20 | Reorder target index | unit | `…/PinReorderTests` | No, Wave 0 |
| HOME-20 | Opens on Home; Library lists eleven; the tab bar is gone in a game; Back returns to the launching tab | UI | `gamekitUITests/PersonalHomeTests/…` | No, Wave 0 |
| HOME-20 | A Continue piece opens the board with no dialog; a Library chip on a saved mode shows it | UI | same class | No, Wave 0 |
| HOME-20 | Pins and their order survive relaunch | UI | same class | No, Wave 0 |
| Criterion 6 | Upgrade from 1.6 with saves; cold start against 1.6; small phone; iPad; largest text; Classic and one Loud or Moody preset | scripted plus manual | install the `v1.6` build, seed, install over it; screenshots per device | Manual |
| Criterion 7 | Gabe picks the face look and the arrangement | human, on device | — | Manual, by design |
| Gate | The sketch 010 walkthrough against variant D, with its tap log | human | — | Manual, before the root changes |

### Sampling Rate
- **Per task commit:** the suite for the file touched.
- **Per wave merge:** the full unit suite.
- **Phase gate:** full unit suite, the new UI class and the existing UI classes whose helpers changed, by name; then `/gsd-verify-work`.

### Wave 0 Gaps
- [ ] `gamekitTests/Helpers/SaveFixtures.swift`: builds a valid and a malformed save for each of nine games
- [ ] The suites marked "No, Wave 0" above
- [ ] A debug fixture for Home states (first visit, returning, heavy), after `ScreenshotSeeder`
- [ ] A DEBUG launch argument for the starting tab, and the five UI helpers that use it
- [ ] The cold-start baseline from the `v1.6` tag
- [ ] `UserDefaults` injection for the Klondike and FreeCell view models, so their resume path can be tested in isolation

## Security Domain

`security_enforcement` is absent from `.planning/config.json`, so this section applies. The app is local-only; the surfaces are a file the player picks and data the app wrote itself.

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | Unchanged (Sign in with Apple, optional) |
| V3 Session Management | no | — |
| V4 Access Control | no | — |
| V5 Input Validation | yes | Imported pins: known identity, no duplicates, at most six, checked before the destructive transaction. Saves read at launch: total mappers, no trapping |
| V6 Cryptography | no | — |

### Known Threat Patterns

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| A crafted or damaged backup file carrying pins | Tampering | Decode, validate, then write; drop what the catalog does not know; keep the existing order in `StatsExporter.importing` |
| An oversized pins array | Denial of service | Cap at six on decode |
| A malformed save blob read at launch | Denial of service (crash loop) | Mappers return `nil`; header decode failures skip the slot; tests with malformed fixtures |
| A face revealing hidden game state | Information disclosure (to the player, about their own puzzle) | The "must not use" rules in Q7, tested |
| Loss of a save through the new entry | Tampering with user data | Home never writes or removes a slot; the resume entry cannot reach a discard branch |

## Sources

### Primary (HIGH confidence)
- The repository, read this session: `Core/` (`GameDescriptor`, `GameRoute`, `GameKind`, `StatsExporter`, `StatsExportEnvelope`, `StatsImportError`, `SettingsStore`, `PieceButtonStyle`, `PieceSpec`, `MotionGate`, `AppLog`, `VideoModeAware`), `Screens/` (`HomeView`, `RootTabView`, `HomeDetailPanel`, `GameIconView`), `App/` (`GameKitApp`, `AppEntryRootView`), the nine `*SaveState.swift` files and their view models, the eight UI test files, `.githooks/pre-commit` and its baseline
- Tag `v1.6`: `StatsExporter.swift` and `ScreenshotSeeder.swift`
- iOS 27.2 SDK, `SwiftUI.swiftinterface`: `tabItem`, `Tab`, `toolbar(_:for:)`, `toolbarVisibility`, `sidebarAdaptable`, `tabBarOnly`, `reorderable`, `reorderContainer`, `accessibilityAction(named:)`
- Local spike (scratchpad `tabspike/`): two root structures on iOS 18.5, 26.2 and 27.2 simulators, iPhone and iPad
- Local benchmark (scratchpad `bench/`): save-shaped JSON decode costs
- `DESIGN.md` §0, §3.7, §3.8, §6, §9, §10, §11; `.planning/v2.0-VISION.md` §4, §7, §9; sketches 010, 011, 012 (source and READMEs); `18-COLD-START-BASELINE.md`

### Secondary (MEDIUM confidence)
- developer.apple.com/documentation/swiftui/reordering-items-in-lists-stacks-grids-and-custom-layouts (matches the SDK interface)

### Tertiary (LOW confidence)
- developer.apple.com/forums/thread/828566 (tab bar and Reduce Transparency on iOS 26; not reproduced locally)
- developer.apple.com/forums/thread/843894 (scroll jump during interactive pop)
- developer.apple.com/forums/thread/774542 (`isPressed` in a scroll view; no Apple reply)
- developer.apple.com/forums/thread/758015 (`DropDelegate` on an iOS 18 beta; unresolved)
- developer.apple.com/forums/thread/841926 (buttons in a horizontal scroll view ignored on an iOS 27 beta; one report of a fix in the next beta). Relevant if Home uses a horizontal strip; check on the shipping 27.x
- danielsaidi.com/blog/2023/08/30/enabling-drag-reordering-in-swiftui-lazy-grids-and-stacks

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH. Nothing is added; API availability read from the installed SDK.
- In-repo answers (Q1, Q2, Q3 keys, Q5, Q7 contents, Q8): HIGH. Read from source with line citations.
- Root architecture (Q4): MEDIUM to HIGH. Spiked on three OS generations for resting states; transitions and a device are unchecked.
- Cost figures (Q3): MEDIUM. Measured on a Mac with approximated shapes.
- Interaction (Q6): LOW to MEDIUM. APIs verified; touch behavior needs the spike.
- Face model and look (Q7): MEDIUM. Derived from an approved sketch; the look is Gabe's to choose.

**Research date:** 2026-11-29
**Valid until:** 2026-12-29 for in-repo facts while `2.0` does not move under them; 7 days for anything about iOS 27 point-release behavior.
