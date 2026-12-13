# Phase 20: Personal Home - Pattern Map

**Mapped:** 2026-12-01 (branch `2.0`)
**Files analyzed:** 34 (new and modified, counting the nine per-game conformances and nine `*Face.swift` edits as two groups)
**Analogs found:** 32 / 34

All paths are relative to `gamekit/` unless they start with `.planning/`, `DESIGN.md` or `.githooks/`. Every analog named here is git-tracked source (checked with `git ls-files`).

## File size watch (CLAUDE.md §8.1 soft 400, §8.5 hard 500, ratchet in `.githooks/file-size-baseline.txt`)

| File | Lines now | Limit | Consequence |
|---|---|---|---|
| `gamekit/Games/Minesweeper/MinesweeperViewModel.swift` | 568 | baseline 568 | Must not grow one line. Conformance goes in a new file |
| `gamekit/Games/Nonogram/NonogramViewModel.swift` | 793 | baseline 793 | Same |
| `gamekit/Games/Solitaire/FreeCellViewModel.swift` | 748 | baseline 748 | Same |
| `gamekit/Games/Solitaire/SolitaireViewModel.swift` | 503 | baseline 503 | Same |
| `gamekit/Games/Sudoku/SudokuViewModel.swift` | 636 | baseline 636 | Same |
| `gamekit/Games/MathCrossword/MathCrosswordGameView.swift` | 475 | 500 hard | An `entry` property plus pass-through fits; nothing else |
| `gamekit/Games/Solitaire/FreeCellGameView.swift` | 467 | 500 hard | An `entry` property plus one `.task` line fits |
| `gamekit/Screens/HomeView.swift` | 420 | over 400 soft | Becomes Library; split, do not grow |
| `gamekit/Screens/SettingsView.swift` | 381 | 400 soft | Pins applied in `handleImport` (two to four lines) fits |
| `gamekit/Core/FaceGalleryFixtures.swift` | 332 | 400 soft | Do not extend; Home fixtures go in a new file |
| `gamekit/Core/GameDescriptor.swift` | 296 | 400 soft | One `watchFriendly` field plus eleven entry edits fits |

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `gamekit/Core/GameLaunch.swift` (new: `SaveEntry`, `GameLaunch`) | model | request-response (route payload) | `gamekit/Core/GameRoute.swift` | exact |
| `gamekit/Core/SaveResumable.swift` (new protocol + `consumePendingSave`) | utility (protocol) | transform | each game's resume dialog action, e.g. `gamekit/Games/Sudoku/SudokuGameView.swift:71-85` | role-match |
| `gamekit/Games/<game>/<Game>ViewModel+Resume.swift` x9 (new, one-line conformance) | extension | n/a | existing `+SaveState.swift` split files, e.g. `gamekit/Games/Sudoku/SudokuViewModel+SaveState.swift` | exact |
| Six `.task`-time game views (Sudoku, Minesweeper, Merge, Nonogram, Klondike, FreeCell) (modify) | component | request-response | `gamekit/Games/Sudoku/SudokuGameView.swift:36-37, 138-143` | exact |
| Three init-time view models + views (Five Letter, Word Grid, Math Crossword) (modify) | model | request-response | `gamekit/Games/Words/FiveLetter/FiveLetterViewModel.swift:24-35` | exact |
| `gamekit/Core/SaveSlotCatalog.swift` (modify: route on descriptor, snapshot method) | service | file-I/O (UserDefaults read) | itself, lines 35-54, 107-128 | exact |
| Nine `gamekit/Games/<game>/<Game>Face.swift` (modify: `slots` gain `route:`) | config | transform | `gamekit/Games/Sudoku/SudokuFace.swift:89-101` | exact |
| `gamekit/Core/SavedGames.swift` or similar (new `@Observable` snapshot owned at root) | store | event-driven (rescan triggers) | `gamekit/Screens/GridFaces.swift:21-78, 80-134` | exact |
| `gamekit/Screens/GridFaces.swift` (modify: read `saved` from snapshot) | store | event-driven | itself | exact |
| `gamekit/Core/PinID.swift` (new) | model | transform | `gamekit/Core/GameDescriptor.swift` (leaf chips) + `gamekit/Core/GameKind.swift` raw values | role-match |
| `gamekit/Core/PinStore.swift` (new) | store | CRUD (UserDefaults) | `gamekit/Core/SettingsStore.swift` | exact |
| `gamekit/Core/PinReorder.swift` (new pure index math) | utility | transform | `gamekit/Core/FacePlayback.swift:81` (`entries(order:saved:stepCounts:)`, pure static over an ordered list) | partial |
| `gamekit/Core/HomeContent.swift` (new pure builder) | service | transform | `gamekit/Core/FacePlayback.swift` static builders + `SaveSlotCatalog.resumable(limit:)` | partial |
| `gamekit/Core/GameDescriptor.swift` (modify: `watchFriendly`, featured static) | config | n/a | itself, lines 64-95 | exact |
| `gamekit/Core/StatsExportEnvelope.swift` (modify: optional `pins`) | model | file-I/O (JSON) | itself, `bestScores` handling lines 127-152 | exact |
| `gamekit/Core/StatsExporter.swift` (modify: `export(pins:)`, `importing` returns pins) | service | file-I/O | itself, lines 50-55, 67, 128-150 | exact |
| `gamekit/Screens/SettingsView.swift` (modify: pass pins to export, apply after import) | component | request-response | itself, lines 277-302 | exact |
| `gamekit/Core/AppLog.swift` (modify: signposter for the scan) | utility | n/a | itself, lines 16-32 | exact |
| `gamekit/Screens/RootTabView.swift` (modify: real `TabView`) | component (root) | event-driven | itself, lines 48-81 | exact |
| `gamekit/Screens/GameDestinationView.swift` (new, switch moved) | component (router) | request-response | `gamekit/Screens/HomeView.swift:340-398` | exact (verbatim move) |
| `gamekit/Screens/AppChrome.swift` (new shared toolbar modifier) | component (modifier) | n/a | `gamekit/Screens/HomeView.swift:98-107, 400-419`; modifier shape from `GridFaces.swift:80-134` | exact |
| `gamekit/Screens/LibraryView.swift` (+ parts) (new, from HomeView) | component | event-driven | `gamekit/Screens/HomeView.swift` whole file | exact (move + split) |
| `gamekit/Screens/HomeView.swift` (rewrite as personal Home, + section files) | component | event-driven | `gamekit/Screens/HomeView.swift:53-129` skeleton | role-match |
| `gamekit/Screens/HomePiece.swift` (new piece + face + menu + a11y actions) | component | request-response | `gamekit/Screens/HomeGameTile.swift` | exact |
| `gamekit/Screens/HomeGameTile.swift` (modify: context menu "Pin game") | component | request-response | itself, lines 37-48 | exact |
| `gamekit/Screens/HomeDetailPanel.swift` (+ new chip view file) (modify: pin toggles, Pin game, face header, sheet) | component | request-response | itself, lines 113-160 | exact |
| `gamekit/Screens/SavedGamesView.swift` (new "See all" with empty state) | component | request-response | `gamekit/Screens/HomeView.swift:271-336` (inline list panel) | role-match |
| `gamekit/Screens/HomeFaces.swift` (new playback per Home piece, `FacePlayback<HomePieceID>`) | store | event-driven | `gamekit/Screens/GridFaces.swift` | exact |
| `gamekit/Core/HomeFixtures.swift` (new DEBUG fixture suite) | config (DEBUG) | file-I/O | `gamekit/Core/FaceGalleryFixtures.swift:1-50` | exact |
| DEBUG Settings section for arrangement pick (new, removed after pick) | component (DEBUG) | n/a | 19.2's removed `SettingsFaceLookSection.swift` (gone; see git history) | partial |
| `gamekit/Screens/UpcomingGamesView.swift` (delete, dead code) | n/a | n/a | n/a | n/a |
| Unit tests: `SaveResumableTests`, `PinStoreTests`, `PinIdentityTests`, `HomeContentTests`, `PinReorderTests`; extend `SaveSlotCatalogTests`, `StatsExporterTests`, `FacePlaybackTests` | test | n/a | `gamekitTests/Core/SaveSlotCatalogTests.swift`, `gamekitTests/Core/SettingsStoreFlagsTests.swift` | exact |
| `gamekitTests/Helpers/SaveFixtures.swift` (extend: fill 32 slots + pins) | test helper | n/a | itself, lines 14-30 | exact |
| `gamekitUITests/PersonalHomeTests.swift` (new) + helper edits in 9 UI classes | test (UI) | n/a | `gamekitUITests/MiniBoardFaceTests.swift:8-40`, `gamekitUITests/Release16ClosureTests.swift:19-34` | exact |

## Pattern Assignments

### `gamekit/Core/GameLaunch.swift` (model, route payload)

**Analog:** `gamekit/Core/GameRoute.swift` (39 lines). Foundation-only, `Hashable, Sendable`, header comment states the rule.

```swift
//  Foundation-only — no SwiftUI imports. Routing destinations are resolved
//  in HomeView (the screen that owns the NavigationStack), not here.
import Foundation

enum GameRoute: Hashable, Sendable {
    case minesweeper(MinesweeperDifficulty?)
    ...
    case mathCrossword(String?)
}
```
New: `enum SaveEntry: Hashable, Sendable { case ask, resume }` and `struct GameLaunch: Hashable, Sendable { let route: GameRoute; var entry: SaveEntry = .ask }`. Do not change `GameRoute` cases or the route literals in `GameDescriptor.all`. Update the `GameRoute.swift:20-21` header comment (destinations now resolve in `GameDestinationView`).

---

### `gamekit/Core/SaveResumable.swift` + nine `<Game>ViewModel+Resume.swift`

**Analog:** the identical Continue action in all nine dialogs (RESEARCH Q2 table), e.g. `gamekit/Games/Sudoku/SudokuGameView.swift:71-85`:
```swift
if let saved = viewModel.pendingSaveState { viewModel.restoreState(saved) }
```
Protocol shape is RESEARCH "Resume: one protocol" (lines 649-667). Conformances are one-line extensions in new files beside the existing split extension files (e.g. `SudokuViewModel+SaveState.swift`, `NonogramViewModel+SaveState.swift`), so none of the five capped view models is touched. Game folders: `Games/Sudoku`, `Games/Minesweeper`, `Games/Merge`, `Games/Nonogram`, `Games/Solitaire` (Klondike = `SolitaireViewModel`, and `FreeCellViewModel`), `Games/Words/FiveLetter`, `Games/Words/WordGrid` (verify path), `Games/MathCrossword`. Note Five Letter lives under `Games/Words/`, not `Games/FiveLetter/`.

---

### Six `.task`-time game views

**Analog:** `gamekit/Games/Sudoku/SudokuGameView.swift`
Init (line 36-37):
```swift
init(initialDifficulty: SudokuDifficulty? = nil, initialMode: SudokuGameMode? = nil) {
    _viewModel = State(initialValue: SudokuViewModel(difficulty: initialDifficulty, mode: initialMode))
}
```
Existing `.task` (lines 138-143), gains one line after `attachGameStats`:
```swift
.task {
    guard !didInjectStats else { return }
    didInjectStats = true
    let stats = GameStats(modelContext: modelContext)
    viewModel.attachGameStats(stats)
    // + viewModel.consumePendingSave(entry)
}
```
Add `private let entry: SaveEntry` and `entry: SaveEntry = .ask` to `init`. Klondike and FreeCell call the VM read from the view (`SolitaireGameView.swift:85`, `FreeCellGameView.swift:79`); put the consume line directly after it and, for FreeCell, before the `.enterDeal` sheet check at `:80`.

---

### Three init-time view models (Five Letter, Word Grid, Math Crossword)

**Analog:** `gamekit/Games/Words/FiveLetter/FiveLetterViewModel.swift:24-35`
```swift
init(mode: FiveLetterMode? = nil, userDefaults: UserDefaults = .standard) {
    let selectedMode = mode ?? Self.lastMode(userDefaults: userDefaults)
    ...
    if !loadCompletedDailyIfNeeded() {
        loadPendingSave()
    }
    // + consumePendingSave(entry)   (new `entry: SaveEntry = .ask` param)
}
```
Consume in `init` only; `setMode`, `setDifficulty`, restart must keep asking (D-08). Word Grid `init` load at `WordGridViewModel.swift:32`; Math Crossword at `MathCrosswordViewModel.swift:47`.

---

### `gamekit/Core/SaveSlotCatalog.swift` (service, read-only)

**Analog:** itself. Descriptor factory to extend (lines 40-53):
```swift
static func make<S: Decodable>(
    kind: GameKind,
    key: String,
    as type: S.Type,
    isResumable: @escaping (S) -> Bool,
    face: @escaping (S) -> BoardFace?
) -> SaveSlotDescriptor {
    SaveSlotDescriptor(kind: kind, key: key) { data in
        guard let save = try? JSONDecoder().decode(S.self, from: data) else { return .undecodable }
        guard isResumable(save) else { return .notResumable }
        guard let board = face(save) else { return .noFace }
        return .face(board)
    }
}
```
Add `route: @escaping (S) -> GameRoute`; carry it through `SlotReading.face` (or a struct) into `SavedFace`. Snapshot method copies the single-pass walk of `resumable(limit:)` (lines 107-116) and `newestFaceByGame()` (lines 120-128) over one `headers()` call. Logging stays `log(_:_:)` (lines 143-145): key plus one reason word, `privacy: .public`. Header comment states "The catalog only reads"; keep that invariant (no `set`/`removeObject`).

---

### Nine `<Game>Face.swift` slot builders

**Analog:** `gamekit/Games/Sudoku/SudokuFace.swift:89-101`
```swift
static var slots: [SaveSlotDescriptor] {
    SudokuDifficulty.allCases.flatMap { difficulty in
        SudokuGameMode.allCases.map { mode in
            SaveSlotDescriptor.make(
                kind: .sudoku,
                key: SudokuSaveState.key(difficulty: difficulty, gameMode: mode),
                as: SudokuSaveState.self,
                // + route: { _ in .sudoku(difficulty, mode) },
                isResumable: { $0.isResumable },
                face: { SudokuFace.face(from: $0) }
            )
        }
    }
}
```
FreeCell's route reads the save (RESEARCH "A slot that knows its route", lines 679-696); never `.enterDeal`. Math Crossword: `.mathCrossword(difficulty.rawValue)`. Never rebuild a key from `GameKind` (prefixes `mines`, `solitaire` differ).

---

### Saved-games snapshot model + `HomeFaces` (stores, event-driven)

**Analog:** `gamekit/Screens/GridFaces.swift` — `@Observable @MainActor final class`, synchronous `rescan`/`tick`/`stop`, equality-guarded writes:
```swift
@Observable
@MainActor
final class GridFaces {
    private(set) var saved: [GameKind: BoardFace] = [:]
    private(set) var playback = FacePlayback<GameKind>()
    private(set) var isPlaying = false

    func rescan(catalog: SaveSlotCatalog = SaveSlotCatalog()) {
        let next = catalog.newestFaceByGame().mapValues(\.face)
        if next != saved { saved = next }
        let entries = FacePlayback<GameKind>.entries(
            order: GameDescriptor.all.map(\.kind),
            saved: Set(saved.keys),
            stepCounts: Self.stepCounts
        )
        if entries != playback.entries { playback.setEntries(entries) }
    }
```
Rescan triggers to copy (lines 88-106): `.task`, `onChange(of: isAtRoot)`, `onChange(of: scenePhase) == .active`, `onChange(of: isVisible)`, then `.facePlaybackLoop(isVisible:onTick:onStop:)`. DEBUG probe (lines 112-123) with identifier `"gridFaces.playing"`; Home's probe needs its own identifier (e.g. `"homeFaces.playing"`). Home's `isVisible` must include selected-tab, empty path, not editing, no panel sheet, no sheet. `HomeFaces` uses `FacePlayback<HomePieceID>` (`Core/FacePlayback.swift:19`, generic over `Hashable & Sendable`).

---

### `gamekit/Core/PinStore.swift` (store, UserDefaults CRUD)

**Analog:** `gamekit/Core/SettingsStore.swift`
Class shape and persistence (lines 34-49, 111):
```swift
@Observable
@MainActor
final class SettingsStore {
    var cloudSyncEnabled: Bool {
        didSet {
            userDefaults.set(cloudSyncEnabled, forKey: Self.cloudSyncEnabledKey)
        }
    }
    private let userDefaults: UserDefaults
    static let cloudSyncEnabledKey = "gamekit.cloudSyncEnabled"
    init(userDefaults: UserDefaults = .standard) { ... }
}
```
Environment injection (lines 161-170):
```swift
private struct SettingsStoreKey: EnvironmentKey {
    @MainActor static let defaultValue = SettingsStore()
}
extension EnvironmentValues {
    var settingsStore: SettingsStore {
        get { self[SettingsStoreKey.self] }
        set { self[SettingsStoreKey.self] = newValue }
    }
}
```
Store the ordered `[PinID]` as JSON `Data` under one `gamekit.`-prefixed key; enforce cap 6, reject duplicates, drop unknown identities on load (do not default like `StatsExporter.swift:162`). Construct in `App/GameKitApp.swift` beside the other stores (`:35, 52-60, 106-111`). Do not clear in `GameStats.resetAll()`.

---

### `gamekit/Core/PinID.swift` (model)

**Analog:** `gamekit/Core/GameDescriptor.swift:64-95` (struct) and leaf chips `:139-292`. Identity is `GameKind.rawValue` + save-slot suffix (RESEARCH Q5 table). Derive the table from leaf chips' `route` values; never retype. Do not use `GameModeChip.id`. One-way format: plan must put a Gabe confirmation before any export writes it.

---

### `gamekit/Core/GameDescriptor.swift` (config)

**Analog:** itself, struct fields lines 64-95, each documented with a `///` line. Add `let watchFriendly: Bool` with the same comment style, set in every `GameDescriptor.all` entry. Correct `PRODUCT.md:29` in the same commit.

---

### `gamekit/Core/StatsExportEnvelope.swift` + `StatsExporter.swift` (file-I/O)

**Analog:** the `bestScores` additive precedent, `StatsExportEnvelope.swift:127-152`:
```swift
private enum CodingKeys: String, CodingKey {
    case schemaVersion, exportedAt, gameRecords, bestTimes, bestScores
}
init(from decoder: Decoder) throws {
    ...
    self.bestScores = try c.decodeIfPresent(
        [BestScoreEntry].self, forKey: .bestScores
    ) ?? []
}
func encode(to encoder: Encoder) throws {
    ...
    try c.encode(bestScores, forKey: .bestScores)
}
```
For pins keep it optional (`nil` = file says nothing; do not `?? []` on decode), encode `pins ?? []`. `envelopeSchemaVersion` stays 3 (`StatsExporter.swift:50, 55`). `export(modelContext:)` at `:67` gains a defaulted `pins:` param; `importing(_:modelContext:)` at `:128` returns validated pins `@discardableResult`, validation before the destructive transaction (after the version guard at `:147`). Callers: `SettingsView.swift:280`, `StatsExporterTests.swift:74, 98`, `MathCrosswordStatsTests.swift:16`.

---

### `gamekit/Screens/SettingsView.swift` (import/export wiring)

**Analog:** itself, `handleImport` lines 288-302:
```swift
let data = try Data(contentsOf: url)
try StatsExporter.importing(data, modelContext: modelContext)
// + if let pins = <result> { pinStore.replace(with: pins) }   applied only after success
```
Errors keep the `StatsImportError` catch path; logging via `Self.logger` (already present).

---

### `gamekit/Screens/RootTabView.swift` (root)

**Analog:** itself. Keep the outer `Group` and everything on it (lines 49-81): `.tint`, `.animation(destinationAnimation, value: settingsStore.hasSeenIntro)`, `.onChange(of: scenePhase)` calling `authStore.validateOnSceneActive()`, `.onChange(of: authStore.isSignedIn)`. Replace only the `HomeView()` branch at line 51 with the `TabView` (RESEARCH code example lines 608-627: `.tabItem`, not `Tab`; `@State selection = .home`, never persisted). Three sheets (Settings, Video Mode, Stats) move here from `HomeView.swift:111-119` with one owner. Update the header comment (lines 5-9 say "Tab bar removed").

---

### `gamekit/Screens/GameDestinationView.swift` (router)

**Analog:** `gamekit/Screens/HomeView.swift:340-398`, moved verbatim, each case pattern:
```swift
case .sudoku(let difficulty, let mode):
    SudokuGameView(initialDifficulty: difficulty, initialMode: mode)   // + entry: launch.entry
        .videoModeAware(minBoardHeight: 480)
        .disableInteractivePop()
```
Keep the ADR comments at `:364-368` and `:384-388`. `.toolbar(.hidden, for: .tabBar)` once outside the switch (not `toolbarVisibility`, iOS 18+). Stack and Snake take no entry.

---

### `gamekit/Screens/AppChrome.swift` (shared toolbar modifier)

**Analog:** toolbar `HomeView.swift:98-107` and `profileMenu` `:400-419`:
```swift
.toolbar {
    ToolbarItem(placement: .topBarLeading) {
        HomeVideoModeButton(theme: theme) { showingVideoMode = true }
    }
    ToolbarItem(placement: .topBarTrailing) { profileMenu }
}
```
`profileMenu` uses `.font(.system(size: 22))` (line 415) and `accessibilityLabel(Text("Profile"))` (UI tests find `"Profile"`; keep the label). Express as a `ViewModifier` + `extension View` like `GridFaces.swift:80-134`, taking closures/bindings so sheets stay owned at the root.

---

### `gamekit/Screens/LibraryView.swift` (+ parts)

**Analog:** `gamekit/Screens/HomeView.swift` (all of it minus destination, toolbar, sheets). Split by MARK: closed grid (`:142-151`), open strip (`:155-170`), tile builder (`:174-195`), Upcoming (`:199-336`, becomes a flat row per D-17). Existing 1.6 literals the hook will see when moved: `spacing: 26` (`:144`), `.font(.system(size: 13 …))` (`:217, :258`), `cornerRadius: size * 0.26` (`:243, :276`), sizes `.shadow(… radius: 14 …)`. Either tokenise or carry the line-level `// token-exempt: <reason>`. Upcoming data: `homeUpcomingGames` in `Screens/HomeSupportingTypes.swift:26-30`, not `UpcomingGamesView`.

Expansion spring pattern to keep (`HomeView.swift:47-51`):
```swift
private var expansionSpring: Animation? {
    settingsStore.animationsEnabled && !reduceMotion
        ? .spring(response: 0.42, dampingFraction: 0.78)
        : nil
}
```

---

### `gamekit/Screens/HomeView.swift` (personal Home, rewrite) + section files

**Analog:** skeleton `HomeView.swift:53-97` (ScrollView on `theme.colors.background`, `VStack(spacing: theme.spacing.m)`, `.padding(.horizontal, theme.spacing.m)`, `.scrollBounceBehavior(.basedOnSize)`), with sections fed by the pure `HomeContent` value. Navigation via a `launch: (GameLaunch) -> Void` closure from the root. Every section collapses when empty (D-21); See all has the explicit empty state (§8.3).

---

### `gamekit/Screens/HomePiece.swift` and `HomeGameTile.swift` context menu

**Analog:** `gamekit/Screens/HomeGameTile.swift:35-48, 77-85`:
```swift
Button(action: action) {
    face
        .frame(width: tileSize, height: tileSize)
}
.buttonStyle(.piece(
    theme: theme,
    role: .filled(tint),
    shape: .rounded(isLarge ? theme.radii.card : theme.radii.chip),
    size: isLarge ? .large : .regular
))
.accessibilityLabel(Text(descriptor.titleKey))
.accessibilityValue(tileFace.isSaved ? Text("In progress") : Text(verbatim: ""))
...
MiniBoardView(
    face: tileFace.face.drawn(onTile: tileSize),
    theme: theme,
    tint: tint,
    onTint: descriptor.kind.inkOnAccent
)
.padding(tileSize * Self.faceInsetFraction)
```
Props only (§8.2). `.contextMenu` attaches after `.buttonStyle(.piece…)`; title `Text` (`:50-62`) gets none. Add `.accessibilityAction(named:)` for each menu item (RESEARCH lines 710-721). Caption type: `RoundedType.font(.caption, weight: .semibold)` with `.dynamicTypeSize(...DynamicTypeSize.accessibility1)` (`:52-60`). Continue pieces say "Resume"; pins with a save say "In progress".

---

### `gamekit/Screens/HomeDetailPanel.swift` (+ chip view file)

**Analog:** itself. Chips today are plain buttons in grids (lines 115-137):
```swift
private func leafGrid(_ chips: [GameModeChip]) -> some View {
    let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
    return LazyVGrid(columns: columns, spacing: theme.spacing.s) {
        ForEach(chips) { chip in
            if let route = chip.route {
                Button { onSelect(route) } label: { chipLabel(chip) }
                    .buttonStyle(.plain)
            }
        }
    }
}
```
A chip with a pin toggle becomes two sibling buttons (a button cannot nest a button). `onSelect` changes from `GameRoute` to `GameLaunch` (`.ask`). Literals to fix when touched: `.font(.system(size: 9.5 …))` (`:147`), `.system(size: 10 …)` (`:167`), `cornerRadius: size * 0.26` (`:189`). Header `GameIconView` (`:187-195`) is replaced by the selected tile's face, which makes `GameIconView` dead. Design at 375 pt and AX XXXL first. Pin toggle labels must not begin with the mode name, or the UI-test matcher `label == %@ OR label BEGINSWITH %@` (`Release16ClosureTests.swift:26`) will hit them.

---

### `gamekit/Screens/SavedGamesView.swift` (See all)

**Analog:** the inline list in `HomeView.swift:298-328` (VStack of rows, `Divider()` between, `.buttonStyle(.plain)`, `theme.typography.body`, `theme.colors.textPrimary`). Empty-state copy from the sketch: "No unfinished games. Anything you leave mid-play will wait here."

---

### `gamekit/Core/HomeFixtures.swift` (DEBUG)

**Analog:** `gamekit/Core/FaceGalleryFixtures.swift:1-50`:
```swift
#if DEBUG
@MainActor
enum FaceGalleryFixtures {
    static let suiteName = "gamekit.debug.faceGallery"
    static let version = 1
    static let versionKey = "faceGallery.fixturesVersion"
    static func defaults() -> UserDefaults {
        guard let suite = UserDefaults(suiteName: suiteName) else {
            preconditionFailure("face gallery suite unavailable")
        }
        return suite
    }
```
Own suite (e.g. `gamekit.debug.homeFixtures`), never `.standard`; idempotent seeding; taps in fixture state inert. Remove with the arrangement switch, then repeat the Release `strings -a` leftovers check (19.2-09 pattern).

---

### `gamekit/Core/AppLog.swift` (signposter)

**Analog:** itself lines 16-32 (`enum AppLog`, `private static let subsystem = "com.lauterstar.gamekit"`, one `static let` per category with a `///` line). Add an `OSSignposter` static there; never at the call site (§8.17).

## Shared Patterns

### Theme and tokens
**Source:** every Screens file, e.g. `HomeView.swift:24-38`
```swift
@EnvironmentObject private var themeManager: ThemeManager
@Environment(\.colorScheme) private var colorScheme
private var theme: Theme { themeManager.theme(using: colorScheme) }
```
**Apply to:** all new views. Reusable subviews take `theme: Theme` as a prop (`HomeGameTile`). Radii `card|button|chip|sheet`, spacing `xs…xxl`. Hook rejects color literals, numeric `cornerRadius:`, bare `.padding()` in `Core/`, `Screens/`, `Games/`, `App/`.

### Motion gating
**Source:** `HomeView.swift:47-51`, `RootTabView.swift:42-46`
```swift
settingsStore.animationsEnabled && !reduceMotion ? <animation> : nil
```
**Apply to:** expansion, panel sheet, reorder lift/settle, any new transition. Face playback already gated through `FacePlaybackKey(animationsEnabled:reduceMotion:sceneActive:visible:)`.

### Props-only reusable views
**Source:** `HomeGameTile.swift:5-8` header ("Props only (CLAUDE.md §8.2): the drawer decides which face to show and what a tap does").
**Apply to:** `HomePiece`, panel, chip view, section views, `SavedGamesView`. Stores (`PinStore`, snapshot, `HomeFaces`) owned by tab roots / `RootTabView`.

### Logging
**Source:** `SaveSlotCatalog.swift:143-145`
```swift
AppLog.storage.info("save slot skipped: \(key, privacy: .public) \(reason, privacy: .public)")
```
**Apply to:** pin load drops, import pin validation, snapshot scan. No `print()`.

### Unit test shape
**Source:** `gamekitTests/Core/SaveSlotCatalogTests.swift:9-40`
```swift
import Testing
import Foundation
@testable import gamekit

@Suite("SaveSlotCatalog")
@MainActor
struct SaveSlotCatalogTests {
    @Test("one valid Sudoku save gives one header and its own face")
    func validSaveGivesItsFace() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        SaveFixtures.store(save, key: easyFree, in: defaults)
        let catalog = SaveSlotCatalog(userDefaults: defaults)
        ...
        #expect(headers.count == 1)
        let header = try #require(headers.first)
```
**Apply to:** all new unit suites; isolated defaults from `gamekitTests/Helpers/SaveFixtures.swift:17` (`isolatedDefaults()`) and `:24` (`store(_:key:in:)`). Store tests also follow `gamekitTests/Core/SettingsStoreFlagsTests.swift` (new-instance persistence). Klondike and FreeCell VMs read `UserDefaults.standard` directly (`SolitaireViewModel.swift:456`, `FreeCellViewModel.swift:698`); their resume tests use standard defaults with cleanup, since injecting would grow capped files.

### UI test shape and launch helper
**Source:** `gamekitUITests/MiniBoardFaceTests.swift:8-33` and `gamekitUITests/Release16ClosureTests.swift:19-34`
```swift
func launch(_ args: [String]) -> XCUIApplication {
    let app = XCUIApplication()
    app.launchArguments = ["--returning-launch", "-gamekit.cloudSyncEnabled", "NO"] + args
    app.launch()
    return app
}
```
**Apply to:** `PersonalHomeTests` and the helper edits (add the DEBUG starting-tab argument to each helper's list). Root-pinned assertions to rewrite: `gamekitUITests.swift:40, 50, 86` (`navigationBars["The Drawer"]`), `PiecesSudokuTests.swift:168`, `PiecesSudokuMatrixTests.swift:100-115`. Launch arguments parsed in `App/GameKitApp.swift:54-56`; add the new one there under `#if DEBUG`. Run by name with `-parallel-testing-enabled NO`.

## No Analog Found

| File | Role | Data Flow | Reason |
|---|---|---|---|
| Edit state + custom `DragGesture` reorder on Pinned (in Home section file) + `Core/PinReorder.swift` | component + utility | event-driven | No context menu, edit mode, drag reorder or `accessibilityAction(named:)` exists anywhere in the app (RESEARCH Q6, grep verified). Use RESEARCH Q6 and the code example at lines 710-721; touch spike first |
| `.contextMenu` / `.contentShape(.contextMenuPreview, …)` on pieces | component | request-response | First use in the app; RESEARCH Q6 |
| DEBUG arrangement switch in Settings | component (DEBUG) | n/a | The 19.1/19.2 precedents were deleted after their picks; recover the shape from git history (`git log --all -- '*SettingsFaceLookSection.swift'`) rather than a live file |

## Metadata

**Analog search scope:** `gamekit/gamekit/{App,Core,Screens,Games}`, `gamekit/gamekitTests/{Core,Helpers}`, `gamekit/gamekitUITests`, `.githooks/file-size-baseline.txt`
**Files scanned:** about 25 read or grepped
**Pattern extraction date:** 2026-12-01
