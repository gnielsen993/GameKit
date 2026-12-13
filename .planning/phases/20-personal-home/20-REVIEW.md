---
phase: 20-personal-home
reviewed: 2026-12-09T06:02:27Z
depth: standard
files_reviewed: 73
files_reviewed_list:
  - gamekit/gamekit/App/GameKitApp.swift
  - gamekit/gamekit/Core/AppLog.swift
  - gamekit/gamekit/Core/BoardFace.swift
  - gamekit/gamekit/Core/GameDescriptor.swift
  - gamekit/gamekit/Core/GameLaunch.swift
  - gamekit/gamekit/Core/GameRoute.swift
  - gamekit/gamekit/Core/GameStats.swift
  - gamekit/gamekit/Core/HomeContent.swift
  - gamekit/gamekit/Core/HomeFixtures.swift
  - gamekit/gamekit/Core/MiniBoardView.swift
  - gamekit/gamekit/Core/PinID.swift
  - gamekit/gamekit/Core/PinReorder.swift
  - gamekit/gamekit/Core/PinStore.swift
  - gamekit/gamekit/Core/SaveResumable.swift
  - gamekit/gamekit/Core/SaveSlotCatalog.swift
  - gamekit/gamekit/Core/SavedGames.swift
  - gamekit/gamekit/Core/StatsExportEnvelope.swift
  - gamekit/gamekit/Core/StatsExporter.swift
  - gamekit/gamekit/Games/MathCrossword/MathCrosswordFace.swift
  - gamekit/gamekit/Games/MathCrossword/MathCrosswordGameView.swift
  - gamekit/gamekit/Games/MathCrossword/MathCrosswordViewModel+Resume.swift
  - gamekit/gamekit/Games/MathCrossword/MathCrosswordViewModel.swift
  - gamekit/gamekit/Games/Merge/MergeFace.swift
  - gamekit/gamekit/Games/Merge/MergeGameView+VideoMode.swift
  - gamekit/gamekit/Games/Merge/MergeGameView.swift
  - gamekit/gamekit/Games/Merge/MergeViewModel+Resume.swift
  - gamekit/gamekit/Games/Minesweeper/MinesweeperFace.swift
  - gamekit/gamekit/Games/Minesweeper/MinesweeperGameView+VideoMode.swift
  - gamekit/gamekit/Games/Minesweeper/MinesweeperGameView.swift
  - gamekit/gamekit/Games/Minesweeper/MinesweeperViewModel+Resume.swift
  - gamekit/gamekit/Games/Nonogram/NonogramFace.swift
  - gamekit/gamekit/Games/Nonogram/NonogramGameView+VideoMode.swift
  - gamekit/gamekit/Games/Nonogram/NonogramGameView.swift
  - gamekit/gamekit/Games/Nonogram/NonogramViewModel+Resume.swift
  - gamekit/gamekit/Games/Snake/SnakeGameView+Chrome.swift
  - gamekit/gamekit/Games/Solitaire/FreeCellFace.swift
  - gamekit/gamekit/Games/Solitaire/FreeCellGameView.swift
  - gamekit/gamekit/Games/Solitaire/FreeCellViewModel+Resume.swift
  - gamekit/gamekit/Games/Solitaire/SolitaireFace.swift
  - gamekit/gamekit/Games/Solitaire/SolitaireGameView.swift
  - gamekit/gamekit/Games/Solitaire/SolitaireViewModel+Resume.swift
  - gamekit/gamekit/Games/Stack/StackGameView+Chrome.swift
  - gamekit/gamekit/Games/Sudoku/SudokuEndStateCard.swift
  - gamekit/gamekit/Games/Sudoku/SudokuFace.swift
  - gamekit/gamekit/Games/Sudoku/SudokuGameView.swift
  - gamekit/gamekit/Games/Sudoku/SudokuViewModel+Resume.swift
  - gamekit/gamekit/Games/Words/FiveLetter/FiveLetterFace.swift
  - gamekit/gamekit/Games/Words/FiveLetter/FiveLetterGameView.swift
  - gamekit/gamekit/Games/Words/FiveLetter/FiveLetterViewModel+Resume.swift
  - gamekit/gamekit/Games/Words/FiveLetter/FiveLetterViewModel.swift
  - gamekit/gamekit/Games/Words/WordGrid/WordGridFace.swift
  - gamekit/gamekit/Games/Words/WordGrid/WordGridGameView.swift
  - gamekit/gamekit/Games/Words/WordGrid/WordGridViewModel+Resume.swift
  - gamekit/gamekit/Games/Words/WordGrid/WordGridViewModel.swift
  - gamekit/gamekit/Screens/AppChrome.swift
  - gamekit/gamekit/Screens/GameDestinationView.swift
  - gamekit/gamekit/Screens/GridFaces.swift
  - gamekit/gamekit/Screens/HomeContinueSection.swift
  - gamekit/gamekit/Screens/HomeDetailPanel.swift
  - gamekit/gamekit/Screens/HomeDiscoverSections.swift
  - gamekit/gamekit/Screens/HomeFaces.swift
  - gamekit/gamekit/Screens/HomeGameTile.swift
  - gamekit/gamekit/Screens/HomeModeChip.swift
  - gamekit/gamekit/Screens/HomePiece.swift
  - gamekit/gamekit/Screens/HomePieceTitle.swift
  - gamekit/gamekit/Screens/HomePinnedSection.swift
  - gamekit/gamekit/Screens/HomeSupportingTypes.swift
  - gamekit/gamekit/Screens/HomeView.swift
  - gamekit/gamekit/Screens/LibraryUpcoming.swift
  - gamekit/gamekit/Screens/LibraryView.swift
  - gamekit/gamekit/Screens/RootTabView.swift
  - gamekit/gamekit/Screens/SavedGamesView.swift
  - gamekit/gamekit/Screens/SettingsView.swift
findings:
  critical: 1
  warning: 5
  info: 8
  total: 14
  necessity: 1
status: issues_found
---

# Phase 20: Code Review Report

**Reviewed:** 2026-12-09T06:02:27Z
**Depth:** standard
**Files Reviewed:** 73
**Status:** issues_found

## Summary

Reviewed the 73 Phase 20 app source files against `94df2daf..HEAD`, with the focus areas requested: save and pin data safety, resume routing, DEBUG leakage into Release, MainActor correctness and pin reorder.

What holds up: the save-slot catalog and `SavedGames` only read; nothing on Home, Library or See all writes or removes a slot. `consumePendingSave` runs in the same synchronous turn as each game's slot read (inside `.task` for the six `attachGameStats`/`checkAndLoadOrRestoreState` games, inside `init` for Five Letter, Word Grid and Math Crossword), so the prompt is never drawn and `.ask` is a no-op. Resume routes match their slots for all nine games. FreeCell's custom deal resumes as `.deal(n)`, and Math Crossword's "Easy"/"easy" case difference is handled through `modeKey`. Every DEBUG launch argument (`--start-tab`, `--reset-pins`, `--clear-saves`, the fixture state) and `HomeFixtures.swift` sit behind `#if DEBUG`. The Word Grid `setMode` change fixes a real 1.6 bug, where switching mode deleted the destination mode's save. `PinStore.move(from:to:)` and `PinReorder.targetIndex` are correct for the list they are given. Pins are applied only after a successful stats import.

What does not: VoiceOver's Move earlier/Move later outside Edit passes indices from the visible-pins list to `PinStore.move`, which indexes the full list. When any pin is hidden, it moves the wrong pin (CR-01). FreeCell's mode pins all share one slot, so one FreeCell save hides every FreeCell mode pin (WR-01). The "Daily stays on its day" rule is applied only when a rescan runs, so after midnight a stale Home piece resumes yesterday's Daily with no prompt (WR-02). In the backup format, "no pins key" and "no pins" become the same thing on write, a latent pin-wipe trap (WR-03). The file's whole pin list is dropped when one entry is damaged (WR-04).

Necessity rubric (`necessity-review.md`) was read and applied.

## Narrative Findings (AI reviewer)

## Critical Issues

### CR-01: VoiceOver "Move earlier / Move later" outside Edit moves the wrong pin when any pin is hidden

**File:** `gamekit/gamekit/Screens/HomePinnedSection.swift:147,162-170,237-241` (with `gamekit/gamekit/Screens/HomeView.swift:264-279`)
**Issue:** `HomePinnedSection` offers Move earlier/Move later "in Edit or not" (`.accessibilityActions { moveActions(piece, at: index) }` is unconditional). Outside Edit, Home passes `pieces: shownPins(content)`, which is `content.visiblePinned`, the pins with no save in progress. `index` is therefore a position in the visible list, but `onMove` is `pinStore.move(from:to:)`, which indexes the full stored `pins` array, hidden pins included. Example: stored pins `[Sudoku Free Easy (hidden, save in progress), Stack, Snake]`, visible `[Stack, Snake]`. "Move later" on Stack calls `move(0, 1)`, which moves the hidden Sudoku pin behind Stack. Stack does not move, VoiceOver announces "Moved to position 2 of 2", and the player's pin order changes without them seeing it. The drag path is safe only because it is limited to Edit, where `pieces == content.pinned`. Even there it relies on `content.pinned` lining up index for index with `pinStore.pins`, which nothing enforces.
**Fix:** Move by identity, not by index into a derived list. For example, pass PinIDs up and resolve them against the store:
```swift
// HomePinnedSection
let onMove: (PinID, PinID) -> Void   // move `pin` to the slot `target` occupies
...
Button("Move later") { onMove(piece.pin, pieces[index + 1].pin) }

// HomeView
onMove: { pin, target in
    guard let from = pinStore.pins.firstIndex(of: pin),
          let to = pinStore.pins.firstIndex(of: target) else { return }
    pinStore.move(from: from, to: to)
}
```
Also compute the announced position from the visible list after the move. If that is not wanted, offer the move actions only in Edit, where every pin is listed.

## Warnings

### WR-01: FreeCell mode pins share one slot, so any FreeCell save hides every FreeCell mode pin and gives them the wrong board

**File:** `gamekit/gamekit/Games/Solitaire/FreeCellFace.swift:61-70`, `gamekit/gamekit/Core/SavedGames.swift:82-87`, `gamekit/gamekit/Core/HomeContent.swift:156-168`
**Issue:** `FreeCellFace.slots` registers one slot (`FreeCellSaveState.currentKey`) that `opens` every FreeCell mode route (Easy…Expert and Deal #). `snapshot(pinned:)` maps each pinned route to a slot through `key(opening:)`, so every FreeCell mode pin resolves to the same slot whatever mode the save is in. With a Hard save in progress, a "FreeCell · Easy" pin gets `snapshot.pinned[route] != nil`, is marked `isHidden`, and disappears from Home, even though no Easy game is in progress. In Edit it wears the Hard save's board and VoiceOver reads it as "In progress". This contradicts the rule in `HomeContent.swift:25-30`: "a mode pin [is hidden] for its mode's save".
**Fix:** In the pinned pass, accept a save only when the save's own resume route names the pin's mode:
```swift
guard let key = key(opening: route), let slot = byKey[key], let saved = read(slot),
      offered(saved), saved.route?.modeKey == route.modeKey else { continue }
```
`saved.route` comes from the save's `launch` closure, so `.freeCell(.deal(n))` gives `"deal"` and matches the Deal # pin. For every other game the slot is per mode and the check always passes.

### WR-02: After midnight, a stale Home piece resumes yesterday's Daily with no prompt

**File:** `gamekit/gamekit/Screens/HomeView.swift:161-165`, `gamekit/gamekit/Screens/RootTabView.swift:140-150,199-213`, `gamekit/gamekit/Core/SavedGames.swift:122-136`
**Issue:** `HomeContent.isOffered` is evaluated only when `SavedGames.rescan` runs: on first appear, on a stack returning to root, on `scenePhase == .active`, on sheet close, and on a pin change. Nothing rescans when the day changes. If Home is on screen across midnight, or the app stays active, the lead, Continue and See all still hold yesterday's Five Letter Daily. A tap calls `resume`, which launches with `.resume`. `FiveLetterViewModel.loadPendingSave` (`FiveLetterViewModel.swift:260-266`) does not compare `puzzleId` with today, and `consumePendingSave` restores the save with no prompt. That breaks the 20-13 rule that an earlier day's Daily "is never resumed from Home", and it skips the prompt that would otherwise have warned the player.
**Fix:** Do both:
1. Recheck at the moment of the tap: `guard HomeContent.isOffered(saved, today: HomeContent.today(now: .now)) else { rescan; return }`. Expose a `SavedGames.isOffered(_:)` that uses its injected clock.
2. Rescan on day change: `.onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in rescan() }` on the root, or `UIApplication.significantTimeChangeNotification`.

### WR-03: Backup writes `"pins": []` for "says nothing about pins", so restoring it can wipe the player's pins

**File:** `gamekit/gamekit/Core/StatsExportEnvelope.swift:42-46,162`, `gamekit/gamekit/Core/StatsExporter.swift:71`
**Issue:** The envelope documents a three-way contract: absent key (nil) means "keep current pins", and `[]` means "no pins". But `encode(to:)` writes `pins ?? []`, so any envelope that holds nil (the init's default) is written as "no pins". `StatsExporter.export(modelContext:pins:)` also defaults `pins` to `[]`. A future caller that forgets to pass pins (a CloudKit export, an automatic pre-reset backup, a share action) would produce a file that, once imported, calls `pinStore.replace(with: [])` and silently deletes every pin. Today the one caller (`SettingsView.swift:281`) passes `pinStore.pins`, so this is latent. It is still a data-safety trap that §1 ("never delete user data automatically") argues against.
**Fix:**
```swift
// StatsExportEnvelope.encode(to:)
try c.encodeIfPresent(pins, forKey: .pins)

// StatsExporter
static func export(modelContext: ModelContext, pins: [PinID]?) throws -> Data   // no default
```
Then omitting pins is a decision the caller makes on purpose, and it round-trips as "absent".

### WR-04: One damaged pin entry drops the backup's whole pin list during import

**File:** `gamekit/gamekit/Core/StatsExportEnvelope.swift:149-152`
**Issue:** `self.pins = try? c.decodeIfPresent([PinID].self, forKey: .pins)` decodes the array all or nothing. One entry with a missing `gameKindRaw` or a non-string `modeRaw` makes the whole list nil, which the import treats as "file says nothing about pins". The player's current pins stay, and the backup's valid pins are silently not restored. That contradicts `PinID.swift:22-25` ("A value not in it ... is dropped wherever pins are loaded or imported") and `PinStore.load`, which already decodes each entry on its own through `LossyPin`.
**Fix:** Reuse the lossy element decoder: make `LossyPin` internal and decode `[LossyPin]`. Map `compactMap(\.pin)` when the key is present, and keep nil only when the key is absent:
```swift
if c.contains(.pins) {
    let entries = (try? c.decode([LossyPin].self, forKey: .pins)) ?? []
    self.pins = entries.compactMap(\.pin)
} else {
    self.pins = nil
}
```

### WR-05: Library's mode panel keeps the previous game's parent mode, so switching Sudoku and Nonogram shows no difficulty chips

**File:** `gamekit/gamekit/Screens/HomeDetailPanel.swift:45,67,75-77,190-192`, `gamekit/gamekit/Screens/LibraryView.swift:93-111,235-238`
**Issue:** `selectedModeId` is `@State`, seeded once in `init` from `descriptor.modes.first?.id`. In Library's open strip, tapping another tile changes `expandedKind` directly (`expandedKind = descriptor.kind`), and `HomeDetailPanel` stays at the same structural position with no `.id`. SwiftUI therefore keeps the old `@State`. Going from Sudoku (`"sudoku-free"`) to Nonogram leaves `selectedModeId == "sudoku-free"`, so `selectedParent` is nil and the DIFFICULTY section is empty until the player taps a mode pill. The same happens in reverse. This predates Phase 20, but this phase moved the panel into Library and rewrote it.
**Fix:** Give the panel the game's identity: `HomeDetailPanel(...).id(kind)` in `LibraryView`. Alternatively, reset `selectedModeId` in `.onChange(of: descriptor.kind)`.

## Info

### IN-01: DEBUG-probe state compiled into Release

**File:** `gamekit/gamekit/Screens/HomeFaces.swift:66-68,81-85,101-106`, `gamekit/gamekit/Screens/HomeFaces.swift:47-57`
**Issue:** `tickCount`, `playingLabel` and `HomePieceID.shortName` exist only for the DEBUG `playingProbe` (`HomeView.swift:190-194`), which is inside `#if DEBUG`. In Release, `tickCount` is still an observed property written on every face tick, which invalidates any view that reads `faces`, and the other two are dead code.
**Fix:** Wrap `tickCount`, its increment, `playingLabel` and `shortName` in `#if DEBUG`.

### IN-02: Fixture `@State` initializer re-runs `seed` on every RootTabView init (DEBUG)

**File:** `gamekit/gamekit/Screens/RootTabView.swift:105-107`, `gamekit/gamekit/Core/HomeFixtures.swift:79-99`
**Issue:** `@State private var fixture = HomeFixtures.source(for: HomeFixtures.current)` evaluates its initial expression each time the struct is initialized; only the first result is kept. In a fixture state, each re-init calls `seed`. If the suite never reached `complete` (for example, a fixture without data), `seed` rewrites the saves and calls `PinStore.replace`, which reverts any pin edits made in that fixture. It also builds throwaway `SavedGames`/`PinStore` instances. DEBUG only.
**Fix:** Build the source once, for example as a lazily initialized static, or in `.task` when `fixture` is nil.

### IN-03: Stale doc mentions a Settings picker that does not exist

**File:** `gamekit/gamekit/Core/HomeFixtures.swift:40`
**Issue:** "The name the Settings picker and Home's banner show". No Settings picker for fixture states exists. The only entry point is the `-gamekit.debug.homeFixtureState` launch argument (the `#if DEBUG` block in `SettingsView.swift:84-86` is the face gallery).
**Fix:** Drop "the Settings picker and".

### IN-04: Hard-coded sizes moved verbatim into new files

**File:** `gamekit/gamekit/Screens/AppChrome.swift:45`, `gamekit/gamekit/Screens/LibraryView.swift:72,175,177,200-202`
**Issue:** `.font(.system(size: 22))`, `spacing: 26`, `tileSize: 78`, `96 : 44`, `opacity 0.45`, `blur 0.5` and `spring(response: 0.42 ...)` came across from the 1.6 `HomeView` into new files. CLAUDE.md §1 says to use tokens only. This is not new drift, but the move was the cheap moment to fix it.
**Fix:** Use typography/spacing/motion tokens, or add the missing tokens to DesignKit.

### IN-05: The Featured lead ignores pins, so a first-visit player can see the same game twice

**File:** `gamekit/gamekit/Core/HomeContent.swift:123-136,223-228`
**Issue:** With no saves, the lead is always `.minesweeper(.easy)`. If the player has pinned Minesweeper (whole game or Easy), Home shows the Featured lead and the pin for the same launch. `discover` already removes pinned games from suggestions; `lead` does not.
**Fix:** Optional. Pick the first catalog game that is neither pinned nor saved for the Featured lead, or accept the duplicate on purpose.

### IN-06: With every pin hidden, Edit cannot be reached on Home

**File:** `gamekit/gamekit/Screens/HomeView.swift:255,262-266`
**Issue:** When every pin has a save in progress, `shownPins` is empty outside Edit, so the Pinned header with its Edit button is not drawn. Reordering is then impossible until a game is finished. Removing still works through long-press Unpin.
**Fix:** Optional. Keep the header (or a small "Edit pins" row) whenever `pinStore.pins` is non-empty.

### IN-07: The default `PinStore` in the environment key is a second, independent store over the same key

**File:** `gamekit/gamekit/Core/PinStore.swift:131-133`
**Issue:** `PinStoreKey.defaultValue` builds its own `PinStore()` on `gamekit.pins`. Any view that reads `\.pinStore` outside the tree `GameKitApp` injects into would hold a separate `pins` array. Each would save its whole list, overwriting the other's changes. No such view exists today; this matches the `SettingsStore` seam.
**Fix:** None required. Add an `assertionFailure` in DEBUG if the default is ever used outside previews.

### IN-08: Impossible-state guard: "routeless save" filtering in five places

**File:** `gamekit/gamekit/Core/HomeContent.swift:124,224`, `gamekit/gamekit/Screens/HomeView.swift:163,314`, `gamekit/gamekit/Screens/HomeContinueSection.swift:53`, `gamekit/gamekit/Screens/SavedGamesView.swift:48`
**Category:** necessity
**Issue:** Every registered slot now has a resume route. All nine `*Face.slots` pass non-empty `opens:` (diffs to `MathCrosswordFace`, `MergeFace`, `MinesweeperFace`, `NonogramFace`, `SolitaireFace`, `SudokuFace`, `FiveLetterFace`, `WordGridFace`), and FreeCell passes a non-optional `launch`. `SaveSlotCatalog.allDescriptors` (`GameFaceRegistry.swift:46-56`) lists only these, so `SavedFace.route` is never nil in the app. The filters still run, and they are not consistent: `offeredByGame` does not filter routes, so a routeless save would hide a whole-game pin while Home never shows the save. Kept at Info because the `opens: []` default suggests a future game might register without routes.
**Fix:** Either make the route required (`opens` non-empty, enforced by a test over `allDescriptors`) and drop the filters, or apply the same filter in `snapshot`'s `offeredByGame` and `pinned` passes so a routeless save is skipped everywhere.

---

_Reviewed: 2026-12-09T06:02:27Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_

## Gap recheck, 2026-12-13

Reviewed the two changed Swift files since the initial verification, HomeContent.swift and HomeContentTests.swift (667b6ff). IN-05 is addressed. Known pins exclude their entire game, the save branch runs first, and the existing discovery filter receives the replacement. The catalog resolves direct routes and skips mode parents. The fallback requires more distinct pinned games than the six permitted. No new findings.
