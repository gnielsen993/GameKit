# Phase 20: Personal Home - Research

**Researched:** 2026-11-29; **refreshed 2026-12-01** after Phase 19.2 (mini-board faces) was built and passed on device, and Phase 19 closed with the sketch 010 walkthrough waived.
**Domain:** SwiftUI root navigation (TabView over NavigationStacks), resume entry through nine games, ordered pins with versioned backup, Home curation, grid interaction (context menu, edit and reorder), consuming the 19.2 face pipeline
**Confidence:** HIGH for in-repo facts (read this session on branch `2.0`, cited by file and line). MEDIUM for iOS runtime behavior (spiked on simulators for iOS 18.5, 26.2 and 27.2 on 2026-11-29, not on a device, and not for touch-driven interaction). LOW items are in the Assumptions Log.

**What changed in this refresh.** The mini-board half (old Q7, the split recommendation, LANG-20) is delivered and is now a short "What 19.2 delivered" section that names exactly what Home consumes and the three gaps it leaves for Phase 20. The walkthrough gate is gone. Every file path, line number and symbol below was re-read on `2.0` at `a9edc06`. New findings: the resume entry can be added to the six `.task`-time games with zero view-model lines (every one of the nine resume dialogs runs the identical Continue action); the catalog's slots carry no route, so Continue cannot launch anything yet; `UpcomingGamesView` is dead code with a stale list; the UI-test count is now 82; DesignKit has moved past the `v1.6` tag, so the cold-start baseline needs a pinned DesignKit; Debug launches block on a CloudKit schema deploy, so launch timing must use Release.

<user_constraints>
## User Constraints (from CONTEXT.md)

Copied verbatim from `20-CONTEXT.md` (updated 2026-12-01). Items marked "moved to 19.2" are delivered and informational here.

### Locked Decisions

#### The mini-board
- **D-01:** [informational] (moved to 19.2) A saved game's face shows real data, cropped to stay legible, never invented. Where the whole board fits at tile size, show the whole board (Merge 4x4, Five Letter's guess rows, Word Grid, small Nonograms). Where it does not, show a true crop of the real position (for example one real Sudoku 3x3 box with the player's digits, a 5x5 Minesweeper window on the edge being worked, the real top cards for Klondike and FreeCell). Rejected: the whole board always (unreadable specks for Sudoku and large Minesweeper) and a fixed face plus a progress mark (gives up `DESIGN.md` §0 rule 4).
- **D-02:** [informational] (moved to 19.2) Each game supplies a small pure function from its save state to a face model, with tests in the same commit (CLAUDE.md §5). One shared view draws every face. No new stored data: every save state already holds the full position.
- **D-03:** [informational] (moved to 19.2) A face with no save shows a fixed, authored opening position for that game, and plays a short scripted loop (three to five moves, stored as data, as sketch 011 did). No engine runs on Home or Library. All eleven games get an opening and a script in this phase.
- **D-04:** (mapper side moved to 19.2; still binds how Home uses faces) A saved face never moves. It is the player's real board, and animating it would show moves they did not make. Self-play applies only to unsaved faces: suggestions, Featured, pins on a mode with no save, and Library tiles.
- **D-05:** (playback built in 19.2; still binds Home and Library) On any one screen at most one face plays at a time, slowly (`DESIGN.md` §0 rule 4). With animations off or Reduce Motion on, faces hold their opening position and nothing else changes.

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
- **The look of the faces** (moved to 19.2)**:** cell treatment, how the game's catalogue color is used, how the two arcade games are represented. Build two or three real SwiftUI treatments for Gabe to choose from on device, as the 19.1 strength switch did. Debug-only switch, removed after the pick.
- **Featured and Best While Watching selection rules.** Sketch D's rule is a starting point: at most three suggested games the player has no save or pin for, video-friendly ones first; Featured shown as "a good place to start" when there are no saves. Selection must be deterministic and must not read as engagement ranking.
- **The full saved-games list** ("See all"): its form, and its explicit empty state (CLAUDE.md §8.3; the sketch's copy was "No unfinished games. Anything you leave mid-play will wait here.").
- **Pin storage shape and backup.** Pins persist locally as a small ordered list (vision §4.2). They enter the export as an additive field; an import replaces pins, as it replaces stats today; a backup with no pins field leaves current pins untouched. — **Reversibility:** one-way — a pin's serialized identity (game kind plus mode identifier) enters the versioned backup format, a published contract; use raw values that are already stable serialization keys, and decide whether the envelope version changes before writing any.
- **What happens at a seventh pin** and how the cap is communicated, without a modal.
- **Where the mini-board lives** (moved to 19.2)**:** the shared view and face model in `Core/`, each game's mapper and script in its own `Games/<game>/` folder (CLAUDE.md §3).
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
| HOME-20 | Library, Featured, Best While Watching, ordered pins, and newest-first resumable games (read from the existing per-mode save slots) work offline. Replacing a saved board stays an explicit choice, made in the prompt each game already shows. Pins survive relaunch and backup. | Q1 (Best While Watching source), Q2 (resume entry through nine games), Q3 (slots, routes, snapshot, cost), Q4 (root), Q5 (pin identity and backup), Q6 (context menu, Edit, VoiceOver), Q7 (faces on Home and Library), Q8 (tests that break), Q9 (how Gabe picks the arrangement) |

LANG-20 is not this phase's any more. Its mini-board half was built in 19.2 and passed UAT 5/5 on device (`19.2-UAT.md`, 2026-12-01). `REQUIREMENTS.md:9` still reads "it is not built, so this stays open"; that note is stale and is the orchestrator's to close, not Phase 20's. `20-CONTEXT.md`'s canonical refs still say "the mini-board half is still open and closes here"; same correction.
</phase_requirements>

## Summary

Phase 20 adds no dependency. Everything it reads already exists, and since 19.2 more of it is built than the original research assumed: a read-only 32-slot catalog with each game's own resumable rule (`SaveSlotCatalog`, including `resumable(limit:)` "what Phase 20's Continue reads"), one face model and view, generic one-at-a-time playback behind the motion gate, and the drawer tile as a piece wearing its game's face. Home consumes those; it does not rebuild them.

Three gaps in what 19.2 handed over are now the first things to close. The catalog's `SavedSlot` carries only `kind`, `key` and `savedAt`, so a Continue piece has no route to launch, no mode label, and no way to match a pin to its slot; each game's `slots` builder already iterates its own mode enums and can attach the route at no cost. `GridFaces` keys playback by `GameKind`, which is right for Library and wrong for Home, where one game can appear as a pin, a suggestion and a Continue piece at once; `FacePlayback` is already generic over its id, so Home gets its own id type. And both tabs would each run their own header pass over the 32 slots; one snapshot at the root avoids that and gives one rescan trigger.

The resume entry is smaller than first planned. All nine games' "Resume?" dialogs run the identical Continue action, `if let saved = vm.pendingSaveState { vm.restoreState(saved) }`. For the six games that read their save from the view's `.task`, the entry is that same line run right after the read, in the view, which adds no line to any of the five view models sitting at their size-ratchet caps. The three games that read the save in their view model's `init` take an `entry` parameter there.

**Primary recommendation:** keep Phase 20 as one phase, sliced vertically on a `feat/` branch off `2.0`: (1) root, Library and test migration; (2) resume entry; (3) slot routes, snapshot and Continue; (4) pin identity, store and backup, behind a Gabe confirmation of the one-way identity format; (5) pin UI in the panel and context menus; (6) Edit and reorder after a touch spike; (7) Featured, Best While Watching and the pure Home builder; (8) arrangement candidates picked by Gabe on device; (9) the verification matrix and cold-start comparison against `v1.6`.

## Architectural Responsibility Map

Tiers are this app's own layers (CLAUDE.md §3), not web tiers.

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Two tabs, tab selection, per-tab paths, cold launch on Home | Screens (`RootTabView`) | — | Already the single scene root that owns intro routing and the scenePhase and AuthStore side effects |
| Route to game view, tab bar hidden | Screens (new `GameDestinationView`) | Core (`GameRoute`, new `GameLaunch`) | One switch, registered by both stacks |
| What "resumable" means for a save | `Games/<game>` (`isResumable` on each `*SaveState`, built in 19.2) | Core (catalog reads it) | Already one rule per game |
| Slot to route and mode identity | `Games/<game>` (`*Face.slots`) | Core (`SaveSlotDescriptor`) | The builders already iterate each game's mode enums |
| One saved-games snapshot per rescan | Core (catalog method) | Screens (root owns the observable) | One header pass feeds Home and Library |
| Resume without asking | `Games/<game>` views (six) and view models (three) | Core (`SaveEntry`, `SaveResumable`) | The prompt lives in the game; the intent is consumed where the save is read |
| Pins: identity, order, cap | Core (new `PinID`, `PinStore`) | UserDefaults | Preference-shaped; `SettingsStore` pattern |
| Pins in backup | Core (`StatsExportEnvelope`, `StatsExporter`) | Screens (`SettingsView` call sites) | Codec stays Foundation-only |
| Home content selection | Core (pure builder) | Screens (`HomeView`) | Deterministic and unit-testable without SwiftUI |
| Face playback per tab | Core (`FacePlayback<ID>`, `facePlaybackLoop`) | Screens (one playback model per tab) | Built in 19.2; Home needs its own id type |
| Mode panel, in place and as a sheet, with pin toggles | Screens (`HomeDetailPanel` and parts) | — | Props-only today; presentation differs by host |
| Context menu, Edit state, VoiceOver actions | Screens (piece tile) | Core (reorder index math) | Interaction in views, arithmetic pure and tested |

## What 19.2 delivered, and what Home consumes

Read this session; this replaces the old Q7.

| Built in 19.2 | Where | What Phase 20 does with it |
|---|---|---|
| `SaveSlotCatalog` with `headers()`, `face(for:)`, `resumable(limit:)`, `newestFaceByGame()`; read-only, logs skips through `AppLog.storage` | `Core/SaveSlotCatalog.swift:67-146` | Continue reads `resumable(limit:)`; Library keeps `newestFaceByGame()`. Extend, do not fork (Q3) |
| `SavedSlot { kind, key, savedAt }` and `SavedFace { slot, face }` | `Core/SaveSlotCatalog.swift:20-24, 56-59` | **Gap:** no route and no mode. Q3 adds them |
| `SaveSlotDescriptor.make(kind:key:as:isResumable:face:)` | `Core/SaveSlotCatalog.swift:35-54` | Gains the slot's route (Q3) |
| 32 descriptors from the nine games' `*Face.slots` | `Core/GameFaceRegistry.swift:46-56` | Unchanged list; each builder adds a route |
| `isResumable` on all nine save states | e.g. `SudokuSaveState.swift:55-57`, `MathCrosswordSaveState.swift:33-35` | The rule Continue uses; four view models also call it, Sudoku and Merge keep an inline copy, three are `true` (Q2) |
| `FacePlayback<ID: Hashable & Sendable>` and `FacePlaybackKey(animationsEnabled:reduceMotion:sceneActive:visible:)` | `Core/FacePlayback.swift:19-111` | Home uses it with its own id type; `visible` must include "this tab is selected" |
| `.facePlaybackLoop(isVisible:onTick:onStop:)`, one `.task(id:)`, 900 ms tick | `Core/FacePlaybackLoop.swift:17-62`, `FacePlayback.swift:113-117` | One loop per tab |
| `GridFaces` (`@Observable @MainActor`): `saved: [GameKind: BoardFace]`, playback keyed by `GameKind`, `rescan`, `tileFace(for:)` | `Screens/GridFaces.swift:21-78` | Library keeps it; its rescan should read the shared snapshot (Q3) |
| `.gridFaces(_:isAtRoot:isVisible:)` rescans on `.task`, return to root, `.active`, and visible-again after a sheet | `Screens/GridFaces.swift:80-134` | The model for Home's rescan triggers |
| `HomeGameTile(descriptor:tileFace:tileSize:showLabel:theme:action:)`, piece `.filled(tint)`, value "In progress" | `Screens/HomeGameTile.swift:16-86` | Library tile as is; gains a context menu. Home's pieces need a caption and composed label (Q6) |
| DEBUG face gallery with fixture saves in their own suite `"gamekit.debug.faceGallery"` | `Core/FaceGalleryFixtures.swift:1-30` | The pattern for Home's fixture states on Gabe's phone (Q9) |
| `DESIGN.md` §3.9 mini-board face, including tile sizes 78, 96 and 44 pt | `DESIGN.md:444-567` | Home amends it for its own piece sizes |

Two items from 19.2's records that touch Phase 20:
- The expanded panel header still draws the 1.6 `GameIconView` (`Screens/HomeDetailPanel.swift:187-195`; 19.2 verification "Phase 20 rebuilds this surface"). It is the last caller of `GameIconView` (grep). When the panel is reworked for pin toggles, its header should wear the same face as the selected tile.
- `deferred-items.md`: at AX XXXL the panel truncates titles and hyphenates mode buttons ("Medi-um", "Ex-treme"). The pin-toggle rework must be designed at the largest text size first (Pitfall 9).

## Project Constraints (from CLAUDE.md)

| Directive | Where | Consequence for this phase |
|-----------|-------|----------------------------|
| No hard-coded colors, radii or spacing; DesignKit tokens only | §1, §2, §8.19 | The hook scans `Games/`, `Screens/`, `Core/` and `App/`. `HomeView` still carries 1.6 literals (`spacing: 26` at `:144`, `.font(.system(size: 13 …))` at `:217`, `cornerRadius: size * 0.26` at `:243`); code moved into Library files must pass the hook or keep an existing `// token-exempt:` reason |
| Missing token: add it to DesignKit, never a local constant | §2 | DesignKit changes are out of scope (20-CONTEXT domain). Work with existing tokens |
| File cap 400 soft, 500 hard, with a ratchet | §8.1, §8.5, §8.19 | Five view models sit exactly at their baseline (Pitfall 1). `HomeView.swift` is 420 and becomes Library, split under 400. `MathCrosswordGameView.swift` is 475 and `FreeCellGameView.swift` 467: an `entry` parameter fits, a block does not |
| Reusable views are props-only | §8.2 | Piece tile, panel, section views take props; Home and Library own the stores |
| Every data-driven view has an explicit empty state | §8.3 | See all list; Home sections collapse (D-21) |
| Engines and services pure, tests in the same commit | §4, §5 | Slot routes, snapshot, pin store and identity, Home builder, reorder math, backup |
| Never delete user data automatically | §1 | Home never writes or removes a slot; the resume entry never reaches a discard path (Pitfall 4) |
| Cold-start latency is a P0 | §1 | `App/GameKitApp.swift:26`: "Cold-start invariant: App.init performs no persistence or network work." The scan stays on first appearance |
| Delight respects haptics, SFX, animations and Reduce Motion | §1 | Playback and any reorder lift go through the existing gates |
| Design natively, look before done, Classic plus one Loud preset | §1, §8.12 | Arrangement candidates are SwiftUI on device (Q9), never HTML |
| Branching: code on the release line, risky work on `feat/<slug>`, docs on `main` | §8.18 | Root change on `feat/<slug>` off `2.0`; `.planning/` synced with `scripts/sync-planning-to-main.sh` at phase end |
| Release log per `MARKETING_VERSION`, never mutate a shipped file | §0.3, §8.14 | `MARKETING_VERSION` is still 1.6. Follow 19.1 and 19.2: release-note bullets go in the phase summary for the version-bump commit |
| `os.Logger` through `AppLog`, no `print()` | §8.17 | `AppLog.storage` exists (`Core/AppLog.swift:28`); a signpost for the scan needs a new category or an `OSSignposter` on an existing subsystem |
| UI tests by name with `-parallel-testing-enabled NO` | §0.5 | See Validation Architecture |
| §0.1 facts update in the same commit | §8.13 | §0.5 says 522 unit tests and 45 UI tests; the tree has 82 UI test functions and the unit suite reports over 1,600 test cases. Correct when the root change touches §0.5 |
| `impeccable`: native references only, never `live` | §11 | `reference/ios.md:14`: "Tab bar for 2–5 top-level sections (sections, never actions)"; `:20`: "44×44 pt minimum"; `:37` lists context menus among platform controls not to reinvent |

## Standard Stack

No external package is added.

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| SwiftUI | iOS 27.2 SDK, deployment target 17.0 | `TabView`, `NavigationStack`, `contextMenu`, accessibility actions | Project stack [VERIFIED: `xcodebuild -version` = Xcode 27.2 (27B52); `project.pbxproj:363,421,511` `IPHONEOS_DEPLOYMENT_TARGET = 17.0;`] |
| Foundation | same | `UserDefaults`, `JSONDecoder`, `JSONEncoder` | Saves and backup already use them |
| SwiftData | same | Stats rows, untouched by pins | Existing |
| DesignKit | local package, `relativePath = ../../DesignKit` (`project.pbxproj:635`), HEAD `2219550` (2026-11-30) | Tokens | CLAUDE.md §2 |
| Swift Testing, XCTest | toolchain of Xcode 27.2, `SWIFT_VERSION = 6.0` | Unit and UI tests | Existing |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| `.tabItem` | `Tab` | `Tab` is iOS 18.0+; the target is 17.0. `tabItem` is only soft-deprecated [VERIFIED 2026-11-29: SwiftUI.swiftinterface] |
| `.toolbar(.hidden, for: .tabBar)` | `.toolbarVisibility(.hidden, for: .tabBar)` | The rename is iOS 18.0+; the old name is iOS 16.0+ [VERIFIED 2026-11-29: SwiftUI.swiftinterface] |
| Custom drag reorder | `reorderable()` plus `reorderContainer(for:isEnabled:move:)` | Native, iOS 27.0+ only [VERIFIED 2026-11-29: SwiftUI.swiftinterface] [CITED: developer.apple.com/documentation/swiftui/reordering-items-in-lists-stacks-grids-and-custom-layouts] |

**Installation:** none.

## Package Legitimacy Audit

This phase installs no external packages. Nothing to audit.

**Packages removed due to [SLOP] verdict:** none
**Packages flagged as suspicious [SUS]:** none

## Research Answers

### Q1. Where Best While Watching gets its list

**Unchanged since 2026-11-29: there is no source of truth, and one must be added to `GameDescriptor`.**

- `GameDescriptor` has eight stored fields: `kind`, `titleKey`, `captionKey`, `symbol`, `accent`, `route`, `modes`, `shortMeta` [VERIFIED: Core/GameDescriptor.swift:65-95]. None describes Video Mode.
- A grep for `watchFriendly`, `bestWhileWatching`, `videoFriendly` under `gamekit/gamekit` returns nothing [VERIFIED].
- All eleven destination cases apply `.videoModeAware(minBoardHeight: 480)` [VERIFIED: Screens/HomeView.swift:343-396]. The comment at `:384-388` records Stack adopting 2026-07-02 and Snake and Klondike 2026-07-09.
- Still stale: `PRODUCT.md:29` "Arcade games (Stack, Snake) are deliberate exemptions." and `.planning/v2.0-VISION.md:47-48` [VERIFIED: grep].
- The only list that exists is the sketch's: `video:true` on Merge, Nonogram, Sudoku and FreeCell [VERIFIED: .planning/sketches/010-home-library-navigation/index.html:166-170].

**Prescription.** Add one Foundation-only field to `GameDescriptor`, for example `watchFriendly: Bool`, set per entry in `GameDescriptor.all` (`:130-295`), and derive the row as `GameDescriptor.all.filter(\.watchFriendly)` in catalog order. Put Featured beside it as a static on the same type. Correct `PRODUCT.md:29` in the same change. Which games carry the flag is Gabe's (Open Questions 1); the sketch's four are the starting list [ASSUMED].

Sketch D itself has no separate Featured or Best While Watching section: its `homeD()` shows the shelf, then up to three suggestions "the player has no save or pin for, video-friendly ones first", captioned "Fits beside a video", and it excludes Five Letter "already has the Today card" [VERIFIED: index.html:251-256]. Roadmap success criterion 5 still requires both sections to appear, and the Today card is Phase 22, so excluding Five Letter in Phase 20 has no basis.

### Q2. Resume without asking through nine games

**The finding that shapes the answer.** All nine resume dialogs run the identical Continue action [VERIFIED: read this session]:

| Game | Dialog | Continue action, verbatim |
|---|---|---|
| Sudoku | `SudokuGameView.swift:71-85` | `if let saved = viewModel.pendingSaveState { viewModel.restoreState(saved) }` (on three lines) |
| Minesweeper | `MinesweeperGameView.swift:212-223` | `if let saved = viewModel.pendingSaveState { viewModel.restoreState(saved) }` |
| Merge | `MergeGameView.swift:106-120` | `if let saved = viewModel.pendingSaveState { viewModel.restoreState(saved) }` |
| Klondike | `SolitaireGameView.swift:61-75` | `if let saved = vm.pendingSaveState { vm.restoreState(saved) }` |
| FreeCell | `FreeCellGameView.swift:123-137` | `if let saved = vm.pendingSaveState { vm.restoreState(saved) }` |
| Five Letter | `FiveLetterGameView.swift:40-49` | `if let saved = viewModel.pendingSaveState { viewModel.restoreState(saved) }` |
| Word Grid | `WordGridGameView.swift:63-72` | `if let saved = viewModel.pendingSaveState { viewModel.restoreState(saved) }` |
| Math Crossword | `MathCrosswordGameView.swift:53-62` | `if let save = viewModel.pendingSaveState { viewModel.restoreState(save) }` |
| Nonogram | `NonogramGameView.swift:183-196` | `if let saved = viewModel.pendingSaveState { viewModel.restoreState(saved) }` |

So "resume without asking" is exactly "run the dialog's Continue action before the dialog can be seen". No game needs a new restore path.

**Where each game reads its save** (line numbers re-checked on `2.0`):

| Game | Read site | Runs | `pendingSaveState` | Main VM file on the size baseline |
|------|-----------|------|--------------------|------|
| Minesweeper | `checkAndLoadOrRestoreState` `MinesweeperViewModel.swift:500-507`, called from `attachGameStats` `+Persistence.swift:33-37` | view `.task` | `private(set)` (`:81`) | yes, 568 |
| Merge | `MergeViewModel.swift:260-266`, from `attachGameStats` `:83-88` | view `.task` | `private(set)` (`:49`) | no, 314 |
| Nonogram | `NonogramViewModel+SaveState.swift:5-16`, from `attachGameStats` `NonogramViewModel.swift:373-382` | view `.task` | `var` (`:77`) | yes, 793 |
| Sudoku | `SudokuViewModel+SaveState.swift:59-70`, from `attachGameStats` `SudokuViewModel.swift:167-173` | view `.task` | `var` (`:91`) | yes, 636 |
| Klondike | `SolitaireViewModel.swift:454-460`, called by the view `SolitaireGameView.swift:85` | view `.task` | `private(set)` (`:32`) | yes, 503 |
| FreeCell | `FreeCellViewModel.swift:696-702`, called by the view `FreeCellGameView.swift:79` | view `.task` | `private(set)` (`:40`) | yes, 748 |
| Five Letter | private `loadPendingSave` `FiveLetterViewModel.swift:259-265`, from `init` (`:32-34`) and restart (`:150-152`) | **VM init** | `private(set)` (`:14`) | no, 360 |
| Word Grid | private `loadPendingSave` `WordGridViewModel.swift:286-292`, from `init` (`:32`) and `setMode` (`:213`) | **VM init** | `private(set)` (`:14`) | no, 305 |
| Math Crossword | private `loadPendingOrGenerate` `MathCrosswordViewModel.swift:323-341`, from `init` (`:47`) and later callers | **VM init** | `private(set)` (`:17`) | no, 443 |

[VERIFIED: `wc -l` and `.githooks/file-size-baseline.txt`: `568 …MinesweeperViewModel.swift`, `793 …NonogramViewModel.swift`, `748 …FreeCellViewModel.swift`, `503 …SolitaireViewModel.swift`, `636 …SudokuViewModel.swift`; each file's current length equals its baseline.]

**Prescription: one protocol, consumed where the save is read.**

1. Core, Foundation-only: `enum SaveEntry: Hashable, Sendable { case ask, resume }` and `struct GameLaunch: Hashable, Sendable { let route: GameRoute; var entry: SaveEntry = .ask }`. Navigation paths become `[GameLaunch]`. `GameRoute` (`Core/GameRoute.swift:26-39`) and the route literals in `GameDescriptor.all` do not change.
2. Core: `@MainActor protocol SaveResumable: AnyObject { associatedtype Save; var pendingSaveState: Save? { get }; func restoreState(_ saved: Save) }` with one extension method `consumePendingSave(_ entry: SaveEntry)` that does the dialog's Continue action when `entry == .resume`. Each game's conformance is a one-line `extension XViewModel: SaveResumable {}` in a new file, so no capped file grows. All nine already have both members with these names and shapes (table above; `restoreState(_:)` at Minesweeper `:509`, Merge `:268`, Nonogram `+SaveState:18`, Sudoku `+SaveState:19`, Klondike `:462`, FreeCell `:704`, Five Letter `:215`, Word Grid `:216`, Math Crossword `:254`).
3. The six `.task`-time games: each view gains `entry: SaveEntry = .ask` in its `init`, and its existing `.task` calls `vm.consumePendingSave(entry)` immediately after the read. The read and the restore run synchronously on the main actor in the same task turn, so the dialog is never rendered. View-model files are untouched. FreeCell: put the call after the read and before the `.enterDeal` sheet check at `FreeCellGameView.swift:80`, and never launch a Continue piece as `.enterDeal`.
4. The three init-time games: the view model `init` takes `entry: SaveEntry = .ask` and calls `consumePendingSave(entry)` after its load function; the view passes it through. Later callers (`setMode`, `setDifficulty`, restart) do not consume, so an in-game mode switch still asks (D-08). This cannot be done from `.task` in these three: the dialog would render for one frame first. These files are not capped.

Why not the alternatives. A `resume` payload on each `GameRoute` case rewrites eleven cases and every literal. An environment value cannot reach the three init-time view models. A parameter on each `checkAndLoadOrRestoreState` (the 2026-11-29 recommendation) works but edits three capped files (Minesweeper, Klondike, FreeCell) for no gain over the protocol.

**Per-game differences the planner must carry:**
- **Continue only offers what the game would restore.** Catalog readings pass `isResumable` and then require a face (`SaveSlotCatalog.swift:47-52`: `.undecodable`, `.notResumable`, `.noFace`). The restore discard branches (Sudoku `+SaveState:20-24`, Merge `:269`, Nonogram `+SaveState:19-25`, Five Letter `:216-219`, Word Grid `:217-225`) are each the negation of that game's `isResumable`, so they stay unreachable from Continue. Sudoku and Merge keep inline copies of the rule in their capped files (19.2 verification, info row), so a test per game should assert "catalog offers it" implies "restore keeps it".
- **A save Continue skips that the game would still offer.** Minesweeper, Klondike and FreeCell are `isResumable { true }`, but their mapper can return `nil` (`.noFace`) for a malformed board. Home then omits a save the game itself would prompt for. Conservative and acceptable; note it in the See all empty-state wording only if it matters.
- **Five Letter Daily.** `init` runs `loadCompletedDailyIfNeeded()` first and skips the save when today's Daily result exists (`FiveLetterViewModel.swift:32-34, 292-307`). `isResumable` (`FiveLetterSaveState.swift:38-40`: `!guesses.isEmpty && FiveLetterMode(rawValue: mode) != nil`) does not know that, so a Continue piece for an earlier day's Daily, tapped on a day whose Daily is already complete, would open on "Daily complete" instead of resuming. Reaching that state needs today's result written while an older Daily save survives, which the game's own prompt makes unlikely [ASSUMED: unreachable in practice]. Separately, yesterday's unfinished Daily is offered by the game today (`loadPendingSave` does not compare `puzzleId`), so mirroring the game puts it in Continue (Open Questions 3).
- **FreeCell's single slot** `"freeCell.saveState.current"` (`FreeCellSaveState.swift:17`). Its route comes from the save, not the slot (Q3). `FreeCellViewModel.init(mode:)` only deals a board and sets `difficulty` (`:49-54`), so launching any non-`.enterDeal` mode and then restoring has no side effect.
- **Math Crossword** routes carry `String?` (`GameRoute.swift:38`); `MathCrosswordDifficulty.init?(routeValue:)` lowercases it, and `nil` means Easy then the stored last difficulty (`MathCrosswordDifficulty.swift:9-15`, `MathCrosswordViewModel.swift:40-47`). A slot route is `.mathCrossword(difficulty.rawValue)`.
- **Sudoku and Nonogram** can restore into `"gameOver"` or `"practice"` (`SudokuViewModel+SaveState.swift:43-47`, `NonogramViewModel+SaveState.swift:35-39`). Those saves are resumable by the games' own rule, so a Continue piece may open onto an end card.

### Q3. Slots, routes, one snapshot, staleness, cost

**The 32 keys are unchanged** and are now registered in code, each from the game's own `key(...)`: Sudoku 8, Minesweeper 3, Merge 2, Nonogram 8, Klondike 3, FreeCell 1, Five Letter 2, Word Grid 2, Math Crossword 3 [VERIFIED: `Core/GameFaceRegistry.swift:46-56` and each `*Face.swift` `slots`; `SaveSlotCatalogTests.catalogHoldsTheThirtyTwoKeys` compares them with 32 literal strings]. Two prefixes differ from `GameKind`: `mines` and `solitaire`; never rebuild a key from `GameKind`.

**Gap 1: a slot has no route.** `SavedSlot` is `kind`, `key`, `savedAt` [VERIFIED: SaveSlotCatalog.swift:20-24]. Continue needs a `GameRoute` to launch, a mode label ("Sudoku · Free · Medium"), and pins need slot lookup by mode. Every `slots` builder already loops over the enum values that make the route, for example Sudoku's [VERIFIED: SudokuFace.swift:89-101]:

```swift
SudokuDifficulty.allCases.flatMap { difficulty in
    SudokuGameMode.allCases.map { mode in
        SaveSlotDescriptor.make(
            kind: .sudoku,
            key: SudokuSaveState.key(difficulty: difficulty, gameMode: mode),
            …
```

**Prescription.** Add `route: (S) -> GameRoute` to `SaveSlotDescriptor.make` and carry the result in the reading and in `SavedFace` (or a sibling type). For 31 slots the closure ignores the save (`{ _ in .sudoku(difficulty, mode) }`); for FreeCell it reads the save: `difficulty` is `String?` with "nil = custom deal" and `dealNumber` is present (`FreeCellSaveState.swift:4-6`), so `.freeCell(.random(d))` or `.freeCell(.deal(dealNumber))`, never `.enterDeal` (`FreeCellMode.swift:16-20`). Test it per game: each slot's route, opened with `.ask`, makes that game's view model read the same key. Mode labels then come from matching the route against `GameDescriptor.all`'s leaf chips (`labelKey`, and the parent chip's label for Sudoku and Nonogram).

**Gap 2: two header passes.** `newestFaceByGame()` and `resumable(limit:)` each call `headers()` [VERIFIED: SaveSlotCatalog.swift:107-128]. With Home and Library both on screen in one session, each rescan would decode 32 headers twice. Add one catalog method returning a snapshot from a single `headers()` call: newest face per game (Library), the first three resumable (Continue), and the readings for pinned slots, reading each slot in full at most once. Hold it in one `@Observable @MainActor` model owned at the root and rescanned on the triggers `GridFaces` already uses (`.task`, a path returning to empty, `.active`, a sheet closing: `GridFaces.swift:88-101`). `GridFaces` then takes `saved` from the snapshot and keeps only its playback.

**Staleness.** No expiry exists; a save is offered only if it is present, decodes, passes `isResumable`, and maps to a face. Anything else is skipped, logged by key and one reason word, and left in place [VERIFIED: SaveSlotCatalog.swift:130-145; tests `scansNeverWrite`, `garbageIsSkippedAndKept`, `notResumableIsSkippedAndKept`].

**Saves are current when Home reappears.** All nine games write on every move; Back therefore leaves the slot up to date [VERIFIED 2026-11-29 by grep of `saveCurrentState()` call sites]. Each game also clears its slot on completion and replacement; criterion 6's "replaced and completed boards" check covers the exact set.

**Cost.** The 2026-11-29 benchmark (release build, M1 Pro, shapes that mirror the Codable layouts) measured 3.9 ms to read `savedAt` from all 32 filled slots and 35 ms to fully decode all 32 [VERIFIED then: scratchpad benchmark, approximated shapes]. A phone is two to three times slower [ASSUMED]. The catalog tests already prove the bounds that matter: with all slots filled, `newestFaceByGame` reads nine saves in full and `resumable(limit: 3)` reads three (`SaveSlotCatalogTests.swift:324-343`). With pins, add at most six. That keeps first-appearance work to about 18 full decodes worst case, under the 35 ms full-decode ceiling.

**Where the scan runs.** Not in `App.init` (`GameKitApp.swift:26`). `RootTabView` is constructed only once the startup controller reports `.ready`, after the branded first frame (`AppEntryRootView.swift:25-43`). 19.2 already moved one scan onto the drawer's first appearance without measuring it, so the cold-start comparison must include the current `2.0` head, not only Phase 20's end state.

**How to compare cold start with 1.6.**
1. A unit test that fills all 32 slots plus six pins in an isolated suite (`SaveFixtures.isolatedDefaults()` exists, `Helpers/SaveFixtures.swift:17`) and asserts the snapshot's full-read count and a generous time budget.
2. An `OSSignposter` interval around the snapshot scan, read with `log stream` or Instruments on Gabe's phone for the real number. `AppLog` has categories `app, audio, auth, sync, storage, puzzles, haptics` (`Core/AppLog.swift:20-32`); add a signposter there rather than at the call site (CLAUDE.md §8.17).
3. An A/B on one simulator, **Release configuration**, same seeded defaults, at least five launches each: the `v1.6` tag, the current `2.0` head, and the phase build, timed to the first Home element. Two setup facts changed since the first research:
   - DesignKit has moved past the tag: HEAD is `2219550` (2026-11-30), and eight commits since `4ab0447` (2026-08-29) rework surface finishes [VERIFIED: `git log 4ab0447..HEAD` in `../DesignKit`]. The project resolves DesignKit by `relativePath = ../../DesignKit`, so build the tag in a scratch folder holding a `GameKit` worktree at `v1.6` beside a `DesignKit` worktree at `4ab0447`. Whether `v1.6` builds against current DesignKit was not tested [ASSUMED: it may not].
   - Debug launches block on a CloudKit schema deploy on every simulator launch with no iCloud account; one launch waited 544 s under load (`19.2-mini-board-faces/deferred-items.md`, last item). Any Debug timing is meaningless; use Release.
   - `testLaunchPerformance` (`gamekitUITests.swift:109-114`) stops at the branded first frame and has no `.xcbaseline` in the repo [VERIFIED: find], so it cannot see the scan.

### Q4. The new root

**What exists now.** `RootTabView` (82 lines) switches `IntroFlowView` and `HomeView` on `settingsStore.hasSeenIntro`, and carries `.tint`, `.animation`, `.onChange(of: scenePhase)` (calls `authStore.validateOnSceneActive()` on `.active`) and `.onChange(of: authStore.isSignedIn)` [VERIFIED: Screens/RootTabView.swift:48-81]. `HomeView` (420 lines after 19.2's split) owns `@State private var path: [GameRoute]` (`:29`), the `NavigationStack` (`:54`), `.gridFaces(faces, isAtRoot: path.isEmpty, isVisible: facesVisible)` (`:95`), the title `"The Drawer"` (`:97`), the toolbar with `HomeVideoModeButton` leading and `profileMenu` trailing (`:98-107`), the only `navigationDestination(for: GameRoute.self)` (`:108-110`), three sheets (`:111-119`), the coming-soon overlay (`:120-127`) and the destination switch (`:340-398`). No game pushes further [VERIFIED 2026-11-29: grep of `navigationDestination` and `NavigationLink` under `Games/`].

**Spike (2026-11-29, still valid; nothing in the root changed since).** One `NavigationStack` per tab (A) against one stack wrapping the `TabView` (B), on iOS 18.5, 26.2 and 27.2 simulators: both hide the tab bar and give the game the full height on iPhone; on iPad, A puts the floating tab bar in the navigation row between the leading and trailing toolbar items, B drops it to its own row under the large title [VERIFIED then: local spike; resting states only, not touch-driven transitions].

**Prescription: A.**
- **Two tabs, one switch.** Move the switch verbatim into `GameDestinationView(launch:)` in `Screens/`, passing `launch.entry` to the nine saving games. Each tab's stack registers it through one shared modifier. Destinations stay lazily built.
- **Tab bar hidden in a game.** `.toolbar(.hidden, for: .tabBar)` once, outside the switch, so no game file is edited for it (iOS 16.0+).
- **Return to the launching tab** falls out: each tab pushes and pops its own path; a Home sheet launch (D-13) appends to Home's path.
- **Always Home on cold launch** (D-15): selection is `@State` initialised to `.home` in `RootTabView`, never persisted. A DEBUG launch argument may override it for tests (Q8).
- **What must keep firing once.** Leave `.tint`, `.animation`, both `.onChange` modifiers and the intro branch on `RootTabView`'s outer `Group`. Do not put a `scenePhase` observer that has side effects in tab content. The face rescan's `.active` trigger is fine per tab, or once in the shared snapshot. `RootTabView` stays the one view under `.id(startupController.containerToken)` (`AppEntryRootView.swift:35-42`).
- **Shared chrome** (D-14). Each tab's root declares the same toolbar through one shared modifier. The three sheets (Settings, Video Mode, Stats) get one owner at the `TabView` level.
- **Face playback per tab.** `FacePlaybackKey.visible` must be false for the unselected tab, explicitly: pass `isSelectedTab && path.isEmpty && !panelOpen && !sheetUp`. Whether `TabView` cancels an unselected tab's `.task` on its own was not checked [ASSUMED], and the explicit key makes it irrelevant.
- **iPad.** With `tabItem` and the default style, iPadOS 18 and later draw the floating top bar; no sidebar unless `.sidebarAdaptable` is requested.

**Known reports against A** (unchanged): a white strip where the hidden bar was with Reduce Transparency on, iOS 26, reportedly fixed in a 27 beta [CITED: developer.apple.com/forums/thread/828566], not reproduced on the 26.2 simulator; a root `ScrollView` jumping during an interactive pop with the bar hidden [CITED: developer.apple.com/forums/thread/843894], whose trigger is absent because games disable the interactive pop (`Core/SwipeBackDisabler.swift`). Check scroll position after Back in the long Library grid. B is the fallback.

**Library is the drawer, moved.** `HomeView`'s grid, open strip, panel and Upcoming tile become `LibraryView`, split under 400 lines. D-17's Upcoming row: the "existing list" is `homeUpcomingGames` (`Screens/HomeSupportingTypes.swift:26-30`: Flow, Pattern Memory, Chess Puzzles), shown by the inline `upcomingDetailPanel` (`HomeView.swift:271-336`). `UpcomingGamesView.swift` has no caller anywhere and keeps a stale private list that still includes `"Solitaire"` (`UpcomingGamesView.swift:68-73`) [VERIFIED: grep for `UpcomingGamesView(`]. Use the inline panel's list, and delete or repoint the dead view; do not reuse it as is.

### Q5. Pins: identity, storage, backup

**Unchanged in substance; line references re-checked.**

**Identity.** A pin is a game plus an optional mode.
- Game: `GameKind.rawValue`, already "the canonical serialization key … to the JSON export envelope" [VERIFIED 2026-11-29: Core/GameKind.swift:5-13, 24-37].
- Mode: not `GameModeChip.id`. Those are view identifiers with uneven naming: Minesweeper's are `"easy"`, `"medium"`, `"hard"`, others are prefixed (`"sol-easy"`, `"fc-deal"`, `"math-easy"`, `"sudoku-free-easy"`, `"wordgrid-timed"`) [VERIFIED: Core/GameDescriptor.swift:139-270].
- Mode: the enum raw values that key the save slots, which renaming already cannot touch without orphaning saves.

**Prescription.** `PinID { gameKindRaw: String; modeRaw: String? }`, `modeRaw` `nil` for a whole-game pin and otherwise the save-slot suffix for that mode. Derive the table from the leaf chips' routes in `GameDescriptor.all`, never type it twice.

| Game | Leaf chips | `modeRaw` values |
|---|---|---|
| `mathCrossword` | `GameDescriptor.swift:139-141` | `easy`, `medium`, `hard` |
| `minesweeper` | `:153-155` | `easy`, `medium`, `hard` |
| `merge` | `:167-168` | `win`, `infinite` |
| `nonogram` | `:181-190` | `tiny.free` … `large.lives` (8) |
| `sudoku` | `:204-213` | `easy.free` … `extreme.lives` (8) |
| `klondike` | `:226-228` | `easy`, `medium`, `hard` |
| `freeCell` | `:240-244` | `easy`, `medium`, `hard`, `expert`, and one new literal for the Deal # chip (`route: .freeCell(.enterDeal)`) |
| `fiveLetter` | `:256-257` | `daily`, `unlimited` |
| `wordGrid` | `:269-270` | `timed`, `relaxed` |
| `stack`, `snake` | `modes: []` (`:282`, `:292`) | whole-game only |

36 mode pins and 11 whole-game pins. The dotted pair and the Deal # literal are proposals [ASSUMED: format]. A value not in the table is dropped on load and import, never defaulted (unlike `GameKind(rawValue: r.gameKindRaw) ?? .minesweeper` in today's importer, `StatsExporter.swift:162` [VERIFIED 2026-11-29]).

**Pin to slot.** A mode pin's slot is the descriptor whose route matches the pin's route (Q3). Every FreeCell pin maps to the one FreeCell slot, so each shows "In progress" while any FreeCell deal is saved, which mirrors the game: opening any FreeCell mode offers that save [ASSUMED: acceptable; A5]. **A whole-game pin's face** is not covered by D-11 (which speaks of pinned modes). The consistent answer is the Library tile's rule, the game's newest saved face, still, with "In progress" (`GridFaces.tileFace(for:)`, `:59-65`) [ASSUMED: Open Questions 6].

**Storage.** A new `PinStore` in `Core/`, in the `SettingsStore` shape: `@Observable @MainActor final class`, injected `UserDefaults`, a custom `EnvironmentKey`, constructed in `GameKitApp.init` beside the other stores [VERIFIED: Core/SettingsStore.swift:34-36, 138-170; App/GameKitApp.swift:35, 52-60, 106-111]. One key in the existing namespace (existing keys read `"gamekit.cloudSyncEnabled"`, `"gamekit.hapticsEnabled"`, `"gamekit.animationsEnabled"`, `SettingsStore.swift:117-139`), holding the ordered list as JSON `Data`. The store enforces six, rejects duplicates, filters unknown identities on load. The injected defaults also let Q9's fixture states run against a separate suite.

Pins are preferences and should survive "Reset stats": `GameStats.resetAll()` clears SwiftData rows and the save slots (`Core/GameStats.swift:211-225`), not preferences [ASSUMED: A13].

**Backup.**
- `StatsExporter.envelopeSchemaVersion` is `3`; `acceptedSchemaVersions` is `[1, 2, 3]` [VERIFIED: Core/StatsExporter.swift:49, 54]. Both exporter files are unchanged since `v1.6` [VERIFIED: `git diff --stat v1.6 2.0` on both files is empty].
- Import decodes first, validates the version, then replaces records in one transaction (`StatsExporter.swift:128` onward).
- The envelope decodes through a hand-written `init(from:)` over `case schemaVersion, exportedAt, gameRecords, bestTimes, bestScores` (`StatsExportEnvelope.swift:128-142`); a key it does not name is never read; `bestScores` uses `decodeIfPresent(...) ?? []`.

**The envelope version stays at 3. Recommendation unchanged.**

| File | Read by | Result |
|---|---|---|
| v3 with `pins` (from this phase) | 1.6 | Stats import as today; `pins` never read |
| v3 without `pins` (1.6 or earlier) | this phase | Stats import; `decodeIfPresent` gives `nil`; current pins untouched |
| v3 with `"pins": []` | this phase | Pins replaced by none |
| v4, if bumped | 1.6 | Rejected whole: the player cannot restore stats onto an un-updated device |

A bump buys nothing: dropping pins on an old build loses shortcuts only. The irreversible part is the identity format.

**Shape of the change.** `StatsExportEnvelope` gains an optional `pins`, a sixth coding key, `decodeIfPresent` on read, always encoded on write. `export(modelContext:)` gains a `pins` parameter with a default (callers: `SettingsView.swift:280`, `StatsExporterTests.swift:74, 98`, `MathCrosswordStatsTests.swift:16`). `importing(_:modelContext:)` returns the decoded, validated pins as a discardable result and stays free of `PinStore`; `SettingsView.handleImport` (`:289-302`, import at `:297`) applies them after it returns, so a failed import changes nothing. Validate known identity, no duplicates and at most six before the destructive transaction.

### Q6. Context menus, Edit with reorder, VoiceOver actions

No part of this exists in the app today [VERIFIED: grep for `contextMenu`, `EditButton`, `onMove`, `draggable`, `accessibilityAction(named` under `gamekit/gamekit` returns no match outside Solitaire's card drag gestures]. Touch behavior could not be spiked from a research session.

**Context menu.**
- `.contextMenu { … }` on the piece `Button` (outside `.buttonStyle(.piece(…))`). On the Library tile that is `HomeGameTile.swift:37-48`. The title `Text` below it has its own `.onTapGesture` (`:62`) and gets no menu.
- Give the lifted preview the piece's shape with `.contentShape(.contextMenuPreview, …)` and the same radius token (`radii.card` at 64 pt and up, `radii.chip` below, `HomeGameTile.swift:44`) [ASSUMED: appearance].
- Disable it in Edit state by emitting no items, which keeps view identity [ASSUMED].
- Seventh pin (discretion): the Pin item and the panel toggles disabled with the reason in their titles, one line in the panel header, no modal.

**How it meets `PieceButtonStyle`.** The style reads only `configuration.isPressed`. One forum report says `isPressed` does not change on a quick tap inside a `ScrollView`, only on tap-and-hold [CITED: developer.apple.com/forums/thread/774542, no Apple reply]. Since 19.2 the drawer's tiles are pieces inside a `ScrollView`, and Gabe passed 19.2's UAT on device, but no UAT item looked at the press on a quick tap (`19.2-UAT.md` items 1-5). Still the first thing to check in the touch spike; lower risk than before.

**Edit state.**
- A plain `@State` flag with Edit and Done on the Pinned section; SwiftUI's `EditMode` is for `List`.
- In Edit, a pin is not a launch button: a separate remove button at a corner with a 44×44 pt target; the piece only drags.
- Reorder options:

| Option | Works on | Notes |
|---|---|---|
| Custom `DragGesture` with pure index math | iOS 17+ | Lift and settle gated by us; index function unit-tested; must beat scrolling while editing |
| `onDrag` plus `onDrop(of:delegate:)` | iOS 17+ | Needs a long press to lift even in Edit, which collides with D-10; stuck states when dropped outside [CITED: danielsaidi.com/blog/2023/08/30/enabling-drag-reordering-in-swiftui-lazy-grids-and-stacks]; one unanswered iOS 18 beta report [CITED: developer.apple.com/forums/thread/758015] |
| `reorderable()` plus `reorderContainer(for:isEnabled:move:)` | iOS 27.0+ only | The long-term answer |

**Prescription:** the custom `DragGesture` for at most six items, target-index math in `Core/` under test, with the iOS 27 API named in the file header as the replacement. If the spike shows it fighting the scroll view, the fallback (native API on 27, Move earlier and Move later buttons below it) departs from D-10 on older systems and needs Gabe (Open Questions 4).

**VoiceOver.**
- `accessibilityAction(named:_:)` and `accessibilityActions { }` are available at this target [VERIFIED 2026-11-29: SwiftUI.swiftinterface]. Put the menu's actions on each piece explicitly.
- Pins get "Move earlier", "Move later" and "Remove pin" whenever they are pins, not only in Edit. Announce the new position after a move.
- One element per piece with a composed label of game, mode and action (vision §4.2: "Every pin has an accessibility label that includes game, mode, and action"). The face is already hidden (`MiniBoardView` is `accessibilityHidden(true)`, 19.2 verification). The Library tile today labels the title and sets the value "In progress" (`HomeGameTile.swift:47-48`); Home's pieces need the longer label.

**The mode panel.** A chip is a `Button` with `.buttonStyle(.plain)` today (`HomeDetailPanel.swift:115-137`); a button cannot contain another button, so a chip with a pin toggle becomes a container of two sibling buttons. The leaf grid is three columns (`:127-128`) and the difficulty grid two (`:115-116`); three columns on a 375 pt phone leave about 100 pt per chip, too little for a label and a 44 pt toggle, and the panel already truncates at AX XXXL (deferred-items). The panel is 196 lines and gains toggles, the in-progress mark, Pin game, a face in the header (replacing `GameIconView`) and a sheet presentation; split it. It also still carries 1.6 literals (`.font(.system(size: 9.5 …))` at `:147`, `.system(size: 10 …)` at `:167`, `cornerRadius: size * 0.26` at `:189`) that the hook will see when the file is touched.

### Q7. Faces on Home and Library

What D-04, D-05 and D-11 ask of faces on the two tabs, given what 19.2 built:

| Piece | Face | Plays? | Accessibility value |
|---|---|---|---|
| Library tile | Game's newest saved face, else opening (`GridFaces.tileFace`) | Only if unsaved, one at a time per tab | "In progress" when saved (as built) |
| Continue piece (lead and the rest) | That slot's saved face | Never | Label says "Resume" (20-CONTEXT specifics) |
| Mode pin with a save | That slot's saved face | Never | "In progress" |
| Mode pin without a save | The game's opening | Yes, in turn | — |
| Whole-game pin | Game's newest saved face if any, else opening | Only if unsaved | "In progress" when saved [ASSUMED: Open Questions 6] |
| Featured, suggestion, Best While Watching | Opening | Yes, in turn | — |

**Playback ids.** `GridFaces` uses `FacePlayback<GameKind>` and builds entries from `GameDescriptor.all.map(\.kind)` (`GridFaces.swift:25, 35-40`). On Home the same game can appear twice (a Sudoku pin and a Sudoku suggestion), so Home needs a piece id, for example an enum over pin, featured, suggestion and watching positions, and its own `FacePlayback<HomePieceID>`. Order = on-screen order. Saved pieces are excluded by `FacePlayback.entries(order:saved:stepCounts:)` (`FacePlayback.swift:81-86`).

**Stop conditions per tab** (roadmap SC 4): a game open, the other tab showing, Pinned in Edit, a panel sheet or any sheet up, background, motion off. All fold into `FacePlaybackKey.visible` and `motion` (Q4). Give Home's DEBUG playing probe its own identifier; Library's is `"gridFaces.playing"` (`GridFaces.swift:115-122`), which `MiniBoardFaceTests` and `MiniBoardFaceMatrixTests` read.

**Sizes.** §3.9 defines 78, 96 and 44 pt tiles only. Above 78 pt a face draws its whole board, not its compact window (`BoardFace.drawn(onTile:)`, `BoardFace.swift:137`; `FaceMetrics.compactTileSide = 78`, `:192`; Merge raises its own limit to 96). A large lead piece therefore shows Minesweeper's full 5x5 and Merge's full 4x4, both legible at that size by §3.9's glyph rule. Home's piece sizes are set on device with the arrangement and added to §3.9's tile table in the same change.

### Q8. Tests that pin the current root

No unit test references `HomeView`, `RootTabView`, `GameDescriptor`, `GameRoute` or `GameModeChip` [VERIFIED 2026-11-29: grep over `gamekitTests`]. The breakage is in UI tests, which now number **82** [VERIFIED: `grep -c "func test"`: gamekitUITests 6, AppStoreMarketingCapture 3, MiniBoardFaceTests 5, gamekitUITestsLaunchTests 1, MathCrosswordJourneyTests 5, MiniBoardFaceMatrixTests 9, PiecesSudokuMatrixTests 13, PiecesSudokuTests 10, Release16ClosureTests 22, VideoModeFitTests 8]. Nearly all launch with `"--returning-launch"` and expect a game's tile on the first screen.

| File | What pins the root |
|---|---|
| `gamekitUITests.swift` | `app.navigationBars["The Drawer"]` at `:40`, `:50`, `:86`; `app.buttons["Profile"]` at `:87` |
| `Release16ClosureTests.swift` | `open(_:choices:args:)` at `:19`; direct tap `app.buttons["Sudoku"]` at `:81`; `"Profile"` at `:203` |
| `AppStoreMarketingCapture.swift` | `launch` at `:15`, `open` at `:36`; `"Profile"` at `:98`, `:120` |
| `VideoModeFitTests.swift` | `open` at `:9` |
| `MathCrosswordJourneyTests.swift` | `openMath` at `:7` |
| `PiecesSudokuTests.swift` | `launchSudoku` at `:209-214`; "back on Home" expects `app.buttons["Sudoku"]` at `:168` |
| `PiecesSudokuMatrixTests.swift` | `tapSecondaryExpectingHome` at `:100-115` |
| `MiniBoardFaceTests.swift` (new in 19.2) | `launch` at `:20-25`; tiles by title; probe `"gridFaces.playing"` at `:103` |
| `MiniBoardFaceMatrixTests.swift` (new in 19.2) | `launch` at `:35`; probe at `:78`; `"Profile"` at `:92` |

Launch arguments in use: `--fresh-launch`, `--returning-launch` (`App/GameKitApp.swift:54-56`), `--launch-entry-delay`, `--launch-entry-failure` (`App/AppStartupController.swift:142-145`), `--screenshots`, `--screenshots-arcade` (`Core/ScreenshotSeeder.swift:30, 36`), `--sudoku-near-win` [VERIFIED: grep].

**Prescription.** A DEBUG launch argument that selects the starting tab, added to the helpers' argument lists, keeps the grid-entering tests on Library with a one-line change each. Rewrite the three "The Drawer" assertions and the two "back on Home" checks to the new truth (returning from a game lands on the launching tab, so Library-launched tests still find their tile). Add one UI class that taps the real tab bar. Also pinned outside tests: mode chips are found by `label == %@ OR label BEGINSWITH %@`, so a pin toggle whose label begins with the mode name changes what those match; and `"Back to The Drawer"` is the back label in eleven game files and `DESIGN.md:855` [VERIFIED: grep], which reads wrong once the back leads to Home or Library (Open Questions 5).

### Q9. How Gabe picks Home's arrangement on device

Precedent, twice: 19.1's strength switch and 19.2's look switch. Each was a DEBUG-only Settings section writing a `gamekit.debug.*` key, the pick was recorded in `DESIGN.md`, the switch was deleted, and a Release build was checked for leftovers with `strings` [VERIFIED: 19.2 VERIFICATION truth 7, "FaceLookTuning.swift, SettingsFaceLookSection.swift and the `gamekit.debug.faceLook` key are gone (grep 0)"; the Release check command in 19.2-09-PLAN greps the binary for the debug symbols]. 19.2's pick was made from simulator screenshots and confirmed on device afterwards, which roadmap SC 7 for this phase does not allow: the arrangement is picked on device.

**Prescription.**
1. Build two or three arrangements that actually differ, from the three sources the context names: (a) DESIGN §0 rule 1 literally: one large lead resume piece, then Pinned, then the rest of Continue with See all, then Featured or suggestions, then Best While Watching; (b) sketch D: a lead piece, then one "Jump back in" shelf mixing the next saves and the pins, then suggestions with the watch-friendly ones marked; (c) lead piece then Pinned first and Continue after, the vision's order under rule 1. Each is a SwiftUI view fed by the same pure `HomeContent` value.
2. A DEBUG-only Settings section chooses the arrangement and a fixture state: the player's real Home, or first visit, returning (5 saves, 3 pins) and heavy (9 saves, 6 pins), the sketch's three states (`index.html:182-190` [VERIFIED 2026-11-29]). Fixture states read saves and pins from a separate suite, as `FaceGalleryFixtures` does with `"gamekit.debug.faceGallery"`, so a Debug build on Gabe's phone never touches his own saves. Taps in a fixture state must not launch a game against his real slots; make them inert or say so.
3. Gabe looks on his phone on Classic and one Loud preset; the pick and the piece sizes go into `DESIGN.md` (§0 status, §3.9 tile table, §6 root navigation) in the same change; the switch and fixtures-only code are deleted; the Release binary check is repeated.

The arrangement checkpoint should come after Continue, pins and curation exist, so it is judged with real content, and before the verification matrix.

## Architecture Patterns

### System Architecture Diagram

```
 cold launch
     |
 AppEntryRootView  -- branded first frame; container prepared; then .ready
     |
 RootTabView  (one instance: intro branch, scenePhase, AuthStore, tint, the three sheets)
     |
     +-- IntroFlowView                (first run only)
     |
     +-- TabView(selection = .home on every cold launch)
           |
           +-- Home tab:    NavigationStack(homePath: [GameLaunch])    --+
           |      HomeView (one arrangement) <- HomeContent (pure)      |  both register
           |      HomeFaces playback, id = HomePieceID                  |  GameDestinationView
           |                                                            |
           +-- Library tab: NavigationStack(libraryPath: [GameLaunch]) -+
                  LibraryView (retained grid, strip, panel in place, Upcoming row)
                  GridFaces playback, id = GameKind

 UserDefaults (32 slots) --headers()--> newest first --full read of what is drawn-->
     isResumable --> face mapper --> route(save) --> SavedGames snapshot (one per rescan)
        |                                   |
        +--> Library: newest face per game  +--> Home: lead + Continue (3) + pinned slots
 PinStore (ordered, max 6) ------------------+
 GameDescriptor.all (watchFriendly, featured) -> HomeContent builder (pure)

 tap Continue piece   --> GameLaunch(route, .resume) --> path.append --> GameDestinationView
 tap mode pin / chip  --> GameLaunch(route, .ask)    --> path.append
 tap whole-game pin   --> panel as a sheet --> chip --> GameLaunch(route, .ask)
                                                           |
                           GameDestinationView: switch on route, pass entry,
                           .videoModeAware, .disableInteractivePop, tab bar hidden
                                                           |
                  game reads its slot as today, then consumePendingSave(entry):
                     .resume -> the dialog's own Continue action (no dialog shown)
                     .ask    -> nothing; the existing dialog appears

 Back --> pop on the same path --> same tab --> snapshot rescanned
```

### Recommended Project Structure
```
Core/
├── GameLaunch.swift            # SaveEntry, GameLaunch (Foundation only)
├── SaveResumable.swift         # protocol + consumePendingSave
├── SaveSlotCatalog.swift       # (19.2) + route in readings + one snapshot method
├── PinID.swift, PinStore.swift # identity table from GameDescriptor; ordered store, cap 6
├── PinReorder.swift            # pure target-index math
└── HomeContent.swift           # pure builder: lead, pinned, continue, featured, suggestions, watching
Games/<game>/
├── <Game>Face.swift            # (19.2) slots gain their route
└── <Game>ViewModel+Resume.swift # one-line SaveResumable conformance (nine files, or one Core file of conformances)
Screens/
├── RootTabView.swift           # becomes the real tab view
├── GameDestinationView.swift   # the switch, moved from HomeView
├── AppChrome.swift             # shared toolbar modifier
├── LibraryView.swift (+ parts) # the drawer grid, strip, panel, Upcoming row, split under the cap
├── HomeView.swift (+ sections) # the personal Home
├── SavedGamesView.swift        # See all, with its empty state
├── HomePiece.swift             # piece + face + caption + menu + accessibility actions
└── HomeDetailPanel.swift (+ chip view)
```
New files in existing folders register themselves (CLAUDE.md §8.8). Do not edit `project.pbxproj`.

### Pattern 1: Consume the pending save where it is read
**What:** Q2. **When:** all nine saving games. **Why:** it is the dialog's own Continue action, so resume behaves exactly as tapping Continue does today, and no capped file grows.

### Pattern 2: A pure builder between stores and views
**What:** `HomeContent.make(snapshot:pins:catalog:)` returns the sections; the arrangements only draw them. **When:** D-19 to D-21 and curation. **Why:** the vision's gate asks for "First-time, empty, partially populated, and heavily populated states" (`v2.0-VISION.md:434`), which become unit tests and Q9's fixtures.

### Pattern 3: Debug-only candidates, removed after the pick
**What:** the 19.1 and 19.2 switches (Q9). The Release binary check is part of the plan.

### Anti-Patterns to Avoid
- **A second destination switch.** Two tabs, one `GameDestinationView`.
- **Sheets or side-effecting `scenePhase` handlers in tab content.** Both tabs are alive.
- **Rebuilding a save key from `GameKind`.** Two of nine prefixes differ.
- **A resumable rule written in Core or in Home.** Use `isResumable` through the catalog.
- **Two header passes per rescan.** One snapshot.
- **Playback keyed by `GameKind` on Home.** One game can appear twice.
- **`GameModeChip.id` in the backup.** It is a view identifier.
- **Reusing `UpcomingGamesView`.** Dead code with a stale list.
- **Timing cold start in Debug.** The CloudKit schema deploy dominates.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Two-section navigation | A piece-styled switch | System `TabView` | D-14; iPad placement comes free |
| Hiding the bar in a game | Offsetting or covering the bar | `.toolbar(.hidden, for: .tabBar)` | Spiked on three OS generations |
| Resume without asking | A new restore path per game | The dialog's existing Continue action via `consumePendingSave` | Identical in all nine (Q2) |
| Reading saves | A Home-side decoder or predicate | `SaveSlotCatalog` (19.2) | One rule per game, read-only, tested |
| Faces and self-play | A Home-specific face or timer | `MiniBoardView`, `FacePlayback<ID>`, `facePlaybackLoop` | Built and gated in 19.2 |
| Long-press actions | A custom gesture and popover | `.contextMenu` | Platform control |
| VoiceOver reordering | A custom rotor | `accessibilityAction(named:_:)` | In the SDK at this target |
| The resume prompt | Any new dialog on Home | Each game's `gameDrawerDialog` | D-08 |
| A notice at the seventh pin | A modal | A disabled control that says why | Discretion: "without a modal" |
| Home fixture states on the phone | Writing fixtures into real defaults | A separate suite, `FaceGalleryFixtures` style | Never touch Gabe's saves (CLAUDE.md §1) |
| Timing the scan on device | Print statements | `OSSignposter` through `AppLog` | CLAUDE.md §8.17 |

**Key insight:** the one place hand-rolling is unavoidable is drag reorder below iOS 27. Keep it to six items, one gesture and one tested function, and name its replacement in the file.

## Runtime State Inventory

The phase replaces the root screen and adds one stored key.

| Category | Items Found | Action Required |
|----------|-------------|------------------|
| Stored data | 32 save keys in `UserDefaults.standard` (Q3); last-mode keys such as `"merge.lastMode"` (`MergeViewModel.swift:256`), `"mathCrossword.lastDifficulty"` (`MathCrosswordViewModel.swift:321`); `"fiveLetter.dailyResult"` (`FiveLetterSaveState.swift:51`); SwiftData stats rows; DEBUG suite `"gamekit.debug.faceGallery"` | None migrated; formats unchanged. New: one pins key. Code edit only |
| Live service config | CloudKit container `iCloud.com.lauterstar.gamekit` syncs SwiftData stats only; saves and pins are local | None. Pin sync is deferred |
| OS-registered state | None: no widgets, shortcuts, scheduled tasks or notifications [VERIFIED 2026-11-29: grep for `import AppIntents`, `import WidgetKit`, `UNUserNotificationCenter`, `BGTaskScheduler`] | None |
| Secrets and env vars | Keychain row for the Sign in with Apple user id, untouched | None |
| Build artifacts | Simulators holding older installs; this phase changes no SwiftData schema, so CLAUDE.md §8.9's migration crash should not arise | None expected. Export files at versions 1 to 3 keep importing (version stays 3) |

**The canonical question:** after the code changes, the only pre-existing runtime state Home depends on is the 32 save blobs, and it must accept every one exactly as 1.6 wrote it, including ones 1.6 wrote and would never have offered.

## Common Pitfalls

### Pitfall 1: The five capped view models cannot grow by one line
**What goes wrong:** the hook rejects the commit.
**Why:** `MinesweeperViewModel.swift` 568, `NonogramViewModel.swift` 793, `FreeCellViewModel.swift` 748, `SolitaireViewModel.swift` 503, `SudokuViewModel.swift` 636, each exactly at its baseline [VERIFIED].
**How to avoid:** Q2's protocol: conformances in new files, consumption in the six views. No capped file is edited.
**Warning signs:** a task that says "add a parameter to `checkAndLoadOrRestoreState`" or "add a property to the view model".

### Pitfall 2: A Continue piece launches the wrong slot
**What goes wrong:** Continue opens a different mode, so the game reads another slot and shows a fresh board or a prompt.
**Why:** slots carry no route today; a route typed separately from the key can drift.
**How to avoid:** the route comes from the same `slots` builder loop as the key (Q3); a test per slot that the route's view model reads that key.

### Pitfall 3: A malformed save crashes the app at launch
**Status:** mitigated in 19.2 (mappers are total, overflow-checked, tested). Keep it that way: any new per-slot closure (the route) must be total too.

### Pitfall 4: The resume entry reaches a discard path
**What goes wrong:** tapping Continue deletes the save.
**How to avoid:** Home offers only what passed `isResumable` and a mapper; the discard branches are the negation of `isResumable` (Q2). Assert it in the resume tests, including Sudoku's and Merge's inline copies.

### Pitfall 5: The dialog flashes on a resumed init-time game
**What goes wrong:** Five Letter, Word Grid or Math Crossword shows "Resume?" for a frame.
**Why:** their save is read in the view model's `init`, before the first render.
**How to avoid:** consume in the view model `init`, not in `.task` (Q2 step 4).

### Pitfall 6: Eighty-two UI tests fail the moment the root changes
**How to avoid:** land the starting-tab argument and the helper edits in the same plan as the root change. Run UI tests by name with `-parallel-testing-enabled NO`.

### Pitfall 7: The launch metric cannot see the regression, and Debug timings lie
**How to avoid:** Q3's three layers, Release configuration, DesignKit pinned for the `v1.6` build.

### Pitfall 8: A piece on Home does not sink on a quick tap
**How to avoid:** the touch spike checks it first; lower risk since the drawer's pieces in a `ScrollView` passed 19.2's UAT, but that UAT did not look at the quick-tap press.

### Pitfall 9: Pin toggles do not fit the chip grid
**Why:** about 100 pt per chip in three columns on a 375 pt phone; the panel already truncates at AX XXXL. **How to avoid:** design the panel at 375 pt and the largest text size first.

### Pitfall 10: Self-play keeps running where nobody sees it
**What goes wrong:** the loop ticks under a game, in the other tab, in Edit or behind a sheet (`DESIGN.md:54-56`, "no stimulation that competes with a video").
**How to avoid:** every stop condition in `FacePlaybackKey.visible` (Q4, Q7); one probe per tab with distinct identifiers.

### Pitfall 11: Stale documents copied into the plan
**What:** `PRODUCT.md:29` and the vision's Video Mode exemptions; CLAUDE.md §0.5's test counts; `REQUIREMENTS.md:9` and `20-CONTEXT.md` calling the mini-board unbuilt; `UpcomingGamesView`'s list. **How to avoid:** take Q1, Q4 and Q8 as the facts and correct documents where the phase touches them.

### Pitfall 12: Simulator destination by name
**What:** `iPhone 17` exists under iOS 26.2, 27.0 and 27.2; `iPhone 17 Pro` under 26.2 and 27.0 [VERIFIED: `xcrun simctl list devices available`]. **How to avoid:** address simulators by `id=`.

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

### The destination, moved once
```swift
// Screens/GameDestinationView.swift — the switch from HomeView.swift:340-398, plus `entry`.
struct GameDestinationView: View {
    let launch: GameLaunch
    var body: some View {
        destination.toolbar(.hidden, for: .tabBar)      // D-14, all eleven games at once
    }
    @ViewBuilder private var destination: some View {
        switch launch.route {
        case .sudoku(let difficulty, let mode):
            SudokuGameView(initialDifficulty: difficulty, initialMode: mode, entry: launch.entry)
                .videoModeAware(minBoardHeight: 480)
                .disableInteractivePop()
        // … the other ten cases as they are; Stack and Snake take no entry
        }
    }
}
```

### Resume: one protocol, the dialog's own action
```swift
// Core/SaveResumable.swift
enum SaveEntry: Hashable, Sendable { case ask, resume }

@MainActor
protocol SaveResumable: AnyObject {
    associatedtype Save
    var pendingSaveState: Save? { get }
    func restoreState(_ saved: Save)
}

extension SaveResumable {
    /// The resume dialog's Continue action, run before the dialog can show (D-07).
    func consumePendingSave(_ entry: SaveEntry) {
        guard entry == .resume, let saved = pendingSaveState else { return }
        restoreState(saved)
    }
}

// Games/Sudoku/SudokuGameView.swift — the existing .task (SudokuGameView.swift:138-143), one line added.
.task {
    guard !didInjectStats else { return }
    didInjectStats = true
    let stats = GameStats(modelContext: modelContext)
    viewModel.attachGameStats(stats)
    viewModel.consumePendingSave(entry)
}
```

### A slot that knows its route
```swift
// Games/Solitaire/FreeCellFace.swift — the one slot whose route comes from the save.
SaveSlotDescriptor.make(
    kind: .freeCell,
    key: FreeCellSaveState.currentKey,
    as: FreeCellSaveState.self,
    route: { save in
        if let raw = save.difficulty, let d = FreeCellDifficulty(rawValue: raw) {
            return .freeCell(.random(d))
        }
        return .freeCell(.deal(save.dealNumber))
    },
    isResumable: { $0.isResumable },
    face: { FreeCellFace.face(from: $0) }
)
```
`FreeCellDifficulty` is `enum FreeCellDifficulty: String, CaseIterable, Hashable, Sendable, Codable { case easy, medium, hard, expert` [VERIFIED: FreeCellMode.swift:3-4], so `FreeCellDifficulty(rawValue:)` reads the save's `difficulty` string directly, as `FreeCellViewModel.restoreState` already does (`:707`).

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

### A Home piece with a menu and the same actions for VoiceOver
```swift
Button(action: launch) { MiniBoardView(face: face, theme: theme, tint: tint, onTint: kind.inkOnAccent) }
    .buttonStyle(.piece(theme: theme, role: .filled(tint), shape: .rounded(theme.radii.card), size: .large))
    .contextMenu { if !isEditing { Button(String(localized: "Unpin"), systemImage: "pin.slash", action: unpin) } }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(label)                               // game, mode, action
    .accessibilityAction(named: Text("Unpin"), unpin)
    .accessibilityAction(named: Text("Move earlier"), moveEarlier)
    .accessibilityAction(named: Text("Move later"), moveLater)
```
`MiniBoardView(face:theme:tint:onTint:)` and the `.piece(theme:role:shape:size:)` call are as used in `HomeGameTile.swift:41-46, 78-83`.

### Home playback with its own ids
```swift
// FacePlayback is generic (Core/FacePlayback.swift:19); Home keys it by piece, not by game.
enum HomePieceID: Hashable, Sendable { case pin(PinID), featured(GameKind), suggestion(GameKind), watching(GameKind) }

.facePlaybackLoop(
    isVisible: isSelectedTab && homePath.isEmpty && !isEditingPins && !panelSheetUp && !anySheetUp,
    onTick: { homeFaces.tick() },
    onStop: { homeFaces.stop() }
)
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `tabItem` | `Tab` | iOS 18 | Not usable at a 17.0 target; `tabItem` compiles without a warning |
| `toolbar(_:for:)` for visibility | `toolbarVisibility(_:for:)` | iOS 18 | Keep the old name |
| Bottom tab bar on iPad | Floating top tab bar | iPadOS 18 | Sits in the navigation row with per-tab stacks |
| Opaque bottom bar on iPhone | Floating glass bar | iOS 26 | Applies; no `UIDesignRequiresCompatibility` key in the project |
| `onDrag` and `DropDelegate` for grids | `reorderable()` and `reorderContainer` | iOS 27 | Not usable below 27 |

**Deprecated or outdated in the project's own documents:** "eight games adopt Video Mode and two are deliberate exemptions"; "45 UI tests", "522 tests"; "the mini-board is not built" (`REQUIREMENTS.md:9`); `UpcomingGamesView`'s list.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Best While Watching starts as Merge, Nonogram, Sudoku, FreeCell, the sketch's list | Q1 | Wrong games promoted; a one-line data change |
| A2 | The lead resume piece is the newest save and counts as one of the newest three | Q9 | Continue shows two or three beside the lead; layout only |
| A3 | `modeRaw` is the save-slot suffix, dotted for two-axis games, with one new literal for FreeCell's Deal # | Q5 | One-way: it enters the backup format. Confirm with Gabe before any export is written |
| A4 | The envelope version stays 3 | Q5 | If Gabe prefers a bump, 1.6 rejects new files instead of ignoring pins |
| A5 | Every FreeCell pin shows "In progress" while the single slot is filled | Q5 | A Hard pin showing an Easy deal may confuse |
| A6 | A phone decodes two to three times slower than the benchmark Mac | Q3 | Only the margin moves |
| A7 | A custom drag reorder feels right inside a scroll view | Q6 | Fallback departs from D-10 below iOS 27 |
| A8 | A context menu on a piece previews acceptably, and an empty builder disables it | Q6 | A different attachment point or a preview shape fix |
| A9 | `isPressed` on a quick tap inside a scroll view may not fire | Q6 | If true, Home and Library pieces need another way to show the press |
| A11 | Whether `TabView` cancels an unselected tab's `.task` was not checked; the explicit visibility key makes it moot | Q4 | None if the key is used |
| A12 | The Five Letter "today's Daily complete plus an older Daily save" state is unreachable in practice | Q2 | A Continue piece opening on "Daily complete"; testable |
| A13 | Pins survive "Reset stats" | Q5 | One extra call in `resetAll()` |
| A14 | A whole-game pin wears the game's newest saved face, still, as the Library tile does | Q5, Q7 | A different face rule; one function |
| A15 | Featured is Minesweeper Easy, as the sketch has it (`index.html:227`) | Q1 | A one-line data change |
| A16 | `v1.6` may not build against current DesignKit, so the baseline pins DesignKit at `4ab0447` | Q3 | If it builds, the pin is harmless extra setup |

## Open Questions (RESOLVED)

Resolved for planning on 2026-12-01: every question names the plan or checkpoint that settles it (plan numbers as renumbered after the plan check). The six that need Gabe are decided under Claude's discretion or by a checkpoint; each stays his call at the checkpoint named, where he can overrule it.

**Needs exploring with Gabe (one at a time, with the evidence above; none is a gap the plan can close alone):**

1. **Which games are Best While Watching.** No rule derives it: all eleven adopt Video Mode. Recommendation: start from the sketch's four, decide on device with the arrangement.
   **Owner:** 20-10 sets Merge, Nonogram, Sudoku and FreeCell under discretion (one `watchFriendly` field); Gabe confirms or changes it at the 20-12 checkpoint.
2. **Envelope version and pin identity format (one-way).** Recommendation: version stays 3; identity is game raw value plus save-slot suffix, dotted for Sudoku and Nonogram, plus one literal for FreeCell's Deal #. Put a confirmation checkpoint before the first plan that writes an export.
   **Owner:** the 20-07 checkpoint (Task 1), where Gabe confirms the format and version before any pin is stored or exported.
3. **Yesterday's unfinished Five Letter Daily in Continue.** The game resumes it today, so mirroring the game shows it. Recommendation: mirror now; Phase 22 owns what Today means.
   **Owner:** implemented in 20-05 (mirror the game, with a test that a complete Daily leaves the save's bytes untouched); shown to Gabe at the 20-12 checkpoint.
4. **Drag below iOS 27.** Recommendation: custom drag everywhere, confirmed by the touch spike; the fallback changes D-10 on older systems.
   **Owner:** decided in 20-09 (one custom drag on every system), with a stop condition: if the drag fails on iOS 18.5 or 27.2, 20-09 stops and returns the fallback to Gabe.
5. **Home tab title and the back label.** The sketch titles Home "The Drawer" and the second tab "Library"; eleven back buttons say "Back to The Drawer". Recommendation: bring both titles with the arrangement candidates, and change the back label to the tab it returns to, or to plain "Back".
   **Owner:** titles "Home" and "Library" are set in 20-01; the plain "Back" label is set in 20-03; both are on the call list Gabe answers at the 20-12 checkpoint.
6. **A whole-game pin's face.** D-11 covers mode pins only. Recommendation: the game's newest saved face, still, with "In progress", as on the Library tile.
   **Owner:** 20-08 follows the recommendation under discretion; shown to Gabe at the 20-12 checkpoint.

**Needs building (closed inside the plan):**

7. **The touch spike** for Q6: quick-tap press on a piece in a scroll view, context menu preview, custom drag against scrolling, on iOS 18.5 and 27.2 simulators. Before the Edit plan.
   **Owner:** 20-09: the drag UI test on iOS 27.2 and 18.5 (Task 1, under the stop condition above, which also covers a press style that swallows the gesture) and the context-menu tests on pieces and tiles (Task 2) are the spike.
8. **The 1.6 and current-`2.0` cold-start numbers**, Release, DesignKit pinned for the tag. Before the root changes.
   **Owner:** 20-14 Task 2 builds v1.6 (DesignKit `4ab0447`) and the pre-phase head from worktrees at their own commits, so the baseline is the code before the root changed even though it is timed at the end.
9. **Slot routes and the snapshot method** in the catalog, with per-slot tests.
   **Owner:** slot routes in 20-01 (Sudoku), 20-04 and 20-05 (all 32, with the all-slot test); the snapshot in 20-06.
10. **iOS 17 verification.** No iOS 17 runtime is installed; verify on 18.4 as the floor and say so, or install one (Gabe's call).
   **Owner:** 20-14 verifies on iOS 18.5 (the iPhone SE simulator) as the floor and records that iOS 17 is not verified; installing a 17 runtime stays Gabe's call.
11. **Stale-document corrections:** `PRODUCT.md:29`, CLAUDE.md §0.5 counts, `DESIGN.md:855` back label and §6 root rules, and removal of `UpcomingGamesView`. `REQUIREMENTS.md:9` (LANG-20) is the orchestrator's, from 19.2's UAT.
   **Owner:** `PRODUCT.md` in 20-10; `DESIGN.md:855`, §6 and `UpcomingGamesView` in 20-03; CLAUDE.md §0.5 in 20-15; LANG-20 was closed by the orchestrator (commit 26de116).

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Xcode and iOS SDK | Everything | Yes | Xcode 27.2 (27B52), SDK 27.2 | — |
| iOS 27.2 simulators | Primary checks | Yes | iPhone 17 `id=E550B6B2-B04A-4204-B8DA-B64796E9899B`; iPad (A16) `id=EFDCE748-7510-4298-BD83-720A7363F37B` | — |
| iOS 26.2 simulators | Glass tab bar, Reduce Transparency | Yes | iPhone 17 `id=82FBCB79-5A7B-4627-8CFD-F72BBF7A3C81`; iPhone 16e `id=F4C427D6-5989-4A2E-B091-7E482958AE2B` | — |
| iOS 18.4 and 18.5 simulators | Lowest installed system; small phone | Yes | iPhone SE (2nd generation) 18.5 `id=56119D72-B9E6-48BD-88E9-1CF32AA0784B` (375 pt; was Booted when this refresh began, not by this session); iPad (A16) 18.5 `id=F53E7CBD-E7F0-4BBD-A05C-DA66AD6DC35E` | — |
| iOS 17 simulator runtime | Deployment target | **No** | — | 18.4 as the floor, or install a 17 runtime (Gabe's call) |
| Tag `v1.6` | Cold-start baseline, upgrade test | Yes | — | — |
| DesignKit at `../DesignKit` | Build | Yes | HEAD `2219550` (2026-11-30); `4ab0447` for the `v1.6` build | — |
| Gabe's iPhone | Arrangement pick, real cold-start number | Not checked from here | — | Simulator for everything but the decision |
| Knowledge graph | Research step | Not used | — | — |

**Missing with no fallback:** none.
**Missing with fallback:** the iOS 17 runtime.

No simulator was booted, and nothing was installed or changed on the machine, during this refresh.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Swift Testing and XCTest (unit, `gamekitTests`), XCUITest (UI, `gamekitUITests`) |
| Config file | None; scheme `gamekit` in `gamekit/gamekit.xcodeproj` |
| Quick run command | `xcodebuild -project gamekit/gamekit.xcodeproj -scheme gamekit -destination 'platform=iOS Simulator,id=E550B6B2-B04A-4204-B8DA-B64796E9899B' -quiet -only-testing:gamekitTests/<Suite> test` |
| Full suite command | the same with `-only-testing:gamekitTests` (about 300 s; 19.2 runs reported 1,596 to 1,628 test cases) |
| UI tests | `xcodebuild -project gamekit/gamekit.xcodeproj -scheme gamekit -destination 'platform=iOS Simulator,id=E550B6B2-B04A-4204-B8DA-B64796E9899B' -parallel-testing-enabled NO -only-testing:gamekitUITests/<Class>/<test> test 2>&1 \| grep -E "Executed [0-9]+ test\|\*\* TEST (SUCCEEDED\|FAILED) \*\*" \| tail -3` |
| Release leftovers check | the 19.2-09 pattern: Release build to a derived-data path, then `strings -a` on the binary for the debug switch's symbols, expecting 0 |

These are the commands 19.2's plans ran green on this machine. No command returns in under 30 seconds from cold; the quick command is one suite. Debug UI launches carry the CloudKit schema-deploy delay; allow for it in timeouts and never time launches in Debug.

### Phase Requirements → Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| HOME-20 | Every slot carries a route; opening it with `.ask` makes the game read that same key; FreeCell's route follows the save and is never `.enterDeal` | unit | `…/SaveSlotCatalogTests` (extend) | Yes, extend |
| HOME-20 | One snapshot: one header pass; Library's newest per game, Continue's newest three, pinned slots; each slot read in full at most once; never writes | unit | `…/SaveSlotCatalogTests` | Yes, extend |
| HOME-20 | Snapshot with all 32 slots and six pins filled stays within its read count and time budget | unit | `…/SaveSlotCatalogTests` | Yes, extend |
| HOME-20 | `consumePendingSave(.resume)` restores and leaves `pendingSaveState` nil; `.ask` leaves it set; a later mode switch still asks; a slot the catalog offers is never discarded by restore | unit, nine games | `…/SaveResumableTests` plus existing view-model suites | No, Wave 0 (Klondike and FreeCell read `UserDefaults.standard` directly, `SolitaireViewModel.swift:456`, `FreeCellViewModel.swift:698`; test with standard defaults and clean up, or inject first) |
| HOME-20 | Pin store: order kept, cap of six, no duplicates, survives a new instance, unknown identities dropped | unit | `…/PinStoreTests` | No, Wave 0 |
| HOME-20 | Pin identity: 36 unique mode pins and 11 game pins derived from the catalog; `modeRaw` equals the save-key suffix; each mode pin finds its slot | unit | `…/PinIdentityTests` | No, Wave 0 |
| HOME-20 | Backup: pins round-trip; a file without the key leaves pins; an unknown pin is dropped; more than six refused or cut; existing byte-determinism holds; version still 3 | unit | `…/StatsExporterTests` | Yes, extend |
| HOME-20 | Home builder: first-time, partial and heavy states; Stack and Snake never in Continue; Math Crossword included; lead is the newest; suggestions deterministic; empty sections absent | unit | `…/HomeContentTests` | No, Wave 0 |
| HOME-20 | Home playback: one face at a time across pieces; saved pieces never play; stops for other tab, Edit, sheets, game open, motion off | unit | `…/FacePlaybackTests` (extend) or `…/HomeFacesTests` | Partly |
| HOME-20 | Reorder target index | unit | `…/PinReorderTests` | No, Wave 0 |
| HOME-20 | Opens on Home; Library lists eleven plus the Upcoming row; tab bar gone in a game; Back returns to the launching tab | UI | `gamekitUITests/PersonalHomeTests/…` | No, Wave 0 |
| HOME-20 | A Continue piece opens the board with no dialog; a Library chip and a mode pin on a saved mode show it | UI | same class | No, Wave 0 |
| HOME-20 | Pins and their order survive relaunch | UI | same class | No, Wave 0 |
| HOME-20 | Existing classes still pass through Library with the starting-tab argument | UI | the classes in Q8, by name | Yes, helpers change |
| Criterion 6 | Upgrade from 1.6 with saves; cold start against 1.6 and current `2.0`; small phone; iPad; largest text; Classic and one Loud or Moody preset | scripted plus manual | Release A/B (Q3); screenshots per device | Manual |
| Criterion 7 | Gabe picks the arrangement on device | human | — | Manual, by design |

### Sampling Rate
- **Per task commit:** the suite for the file touched.
- **Per wave merge:** the full unit suite.
- **Phase gate:** full unit suite, the new UI class and every UI class whose helpers changed, by name; the Release leftovers check; then `/gsd-verify-work`.

### Wave 0 Gaps
- [ ] `SaveResumableTests`, `PinStoreTests`, `PinIdentityTests`, `HomeContentTests`, `PinReorderTests`, `PersonalHomeTests` (UI)
- [ ] Extend `SaveFixtures` (`gamekitTests/Helpers/SaveFixtures.swift`, which already builds valid and malformed saves) to fill all 32 slots plus pins for the budget test
- [ ] A DEBUG starting-tab launch argument and the helper edits in Q8
- [ ] A DEBUG Home fixture suite (first visit, returning, heavy) after `FaceGalleryFixtures`
- [ ] The cold-start baseline: `v1.6` (DesignKit `4ab0447`) and current `2.0`, Release
- [ ] A decision on Klondike and FreeCell defaults injection for their resume tests

## Security Domain

`security_enforcement` is absent from `.planning/config.json`, so this section applies. The app is local-only; the surfaces are a file the player picks and data the app wrote itself.

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | Unchanged (Sign in with Apple, optional) |
| V3 Session Management | no | — |
| V4 Access Control | no | — |
| V5 Input Validation | yes | Imported pins: known identity, no duplicates, at most six, checked before the destructive transaction. Saves read at launch: total readings (19.2), total route closures |
| V6 Cryptography | no | — |

### Known Threat Patterns

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| A crafted or damaged backup carrying pins | Tampering | Decode, validate, then write; drop unknown identities; keep `StatsExporter.importing`'s order |
| An oversized pins array | Denial of service | Cap at six on decode |
| A malformed save blob read at launch | Denial of service (crash loop) | 19.2's total mappers; route closures equally total; malformed fixtures in tests |
| Loss of a save through the new entry | Tampering with user data | Home never writes or removes a slot; `.resume` runs only the dialog's Continue action on a save that passed `isResumable` |
| Debug fixtures touching real saves on Gabe's phone | Tampering | Fixtures in their own suite, never the standard defaults (19.2 precedent) |

## Sources

### Primary (HIGH confidence)
- The repository on `2.0` at `a9edc06`, read this session: `Core/` (`SaveSlotCatalog`, `GameFaceRegistry`, `FacePlayback`, `FacePlaybackLoop`, `BoardFace`, `GameDescriptor`, `GameRoute`, `StatsExporter`, `StatsExportEnvelope`, `SettingsStore`, `AppLog`, `ScreenshotSeeder`, `FaceGalleryFixtures`), `Screens/` (`HomeView`, `RootTabView`, `HomeDetailPanel`, `HomeGameTile`, `GridFaces`, `HomeSupportingTypes`, `UpcomingGamesView`), `App/` (`GameKitApp`, `AppEntryRootView`), the nine save states, the nine games' read sites and resume dialogs, the per-game `*Face.swift` slot builders, the UI test helpers, `.githooks/file-size-baseline.txt`
- Phase 19.2 records: `19.2-CONTEXT.md`, `19.2-VERIFICATION.md`, `19.2-UAT.md`, `deferred-items.md`, `19.2-02-SUMMARY.md`, `19.2-09-SUMMARY.md`, the plans' verify commands
- `DESIGN.md` §0, §3.8, §3.9, §6, §9; `.planning/v2.0-VISION.md` §4, §7; `.planning/ROADMAP.md` Phase 20; `.planning/REQUIREMENTS.md`; `.planning/STATE.md`; sketch 010 source
- From the 2026-11-29 session, still valid: iOS 27.2 SDK `SwiftUI.swiftinterface` API availability; the local root spike; the decode benchmark; tag `v1.6` exporter files

### Secondary (MEDIUM confidence)
- developer.apple.com/documentation/swiftui/reordering-items-in-lists-stacks-grids-and-custom-layouts (matches the SDK interface)

### Tertiary (LOW confidence)
- developer.apple.com/forums/thread/828566 (tab bar and Reduce Transparency on iOS 26; not reproduced locally)
- developer.apple.com/forums/thread/843894 (scroll jump during interactive pop)
- developer.apple.com/forums/thread/774542 (`isPressed` in a scroll view; no Apple reply)
- developer.apple.com/forums/thread/758015 (`DropDelegate` on an iOS 18 beta; unresolved)
- developer.apple.com/forums/thread/841926 (buttons in a horizontal scroll view ignored on an iOS 27 beta; relevant if Home uses a horizontal shelf)
- danielsaidi.com/blog/2023/08/30/enabling-drag-reordering-in-swiftui-lazy-grids-and-stacks

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH. Nothing added; availability read from the installed SDK.
- In-repo answers (Q1, Q2, Q3, Q5, Q8, 19.2 inventory): HIGH. Read from source on `2.0` this session, with line citations.
- Root architecture (Q4): MEDIUM to HIGH. Spiked for resting states on three OS generations; transitions and a device unchecked.
- Cost (Q3): MEDIUM. Mac benchmark with approximated shapes, plus 19.2's read-count tests.
- Interaction (Q6): LOW to MEDIUM. APIs verified; touch behavior needs the spike.
- Arrangement method (Q9): HIGH for the mechanism (two precedents in this repo); the pick itself is Gabe's.

**Research date:** 2026-11-29, refreshed 2026-12-01
**Valid until:** 2026-12-31 for in-repo facts while `2.0` does not move under them; 7 days for anything about iOS 27 point-release behavior.
