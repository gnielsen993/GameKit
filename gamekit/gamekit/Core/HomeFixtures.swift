#if DEBUG
//
//  HomeFixtures.swift
//  gamekit
//
//  DEBUG-only Home states (Phase 20, plan 11), so Home can be judged with
//  no saves, a few, and as many as Home can hold:
//
//  - First visit: no saves, no pins.
//  - Returning: five saves and three pins (a mode pin with a save, which
//    Home hides while it is in progress, a mode pin without one, a
//    whole-game pin).
//  - Heavy: nine saves, one per saving game, and six pins Home shows: mode
//    pins on unsaved modes with the longest titles, Stack and Snake (pins
//    hide while in progress since 20-13, so a pin on a saved game would not
//    show).
//  - Real: the player's own data; no fixture is involved.
//
//  Each state lives in its own suite, `gamekit.debug.homeFixtures.<state>`.
//  Saves come from `FaceGalleryFixtures.fixtures(now:)`, so they are the
//  games' own types and keys; pins go through `PinStore` so they are stored
//  exactly as real pins are. Nothing here writes the player's own defaults:
//  a Debug build on Gabe's phone runs over his real saves and pins
//  (CLAUDE.md §1). The one read of the standard defaults is `current`,
//  which reads the state key (a UI test passes it as a launch argument).
//
//  Seeding is idempotent: once a suite holds this version's fixtures, a
//  second call writes nothing. Compiled out of Release.
//

import Foundation
import SwiftUI

@MainActor
enum HomeFixtures {

    enum State: String, CaseIterable {
        case real, firstVisit, returning, heavy

        /// The name the Settings picker and Home's banner show.
        var title: String {
            switch self {
            case .real: return "Real"
            case .firstVisit: return "First visit"
            case .returning: return "Returning"
            case .heavy: return "Heavy"
            }
        }
    }

    /// Standard-defaults key holding the chosen state's raw value.
    static let stateKey = "gamekit.debug.homeFixtureState"

    /// Raised whenever a state's contents change, so a suite seeded by an
    /// older build is written again.
    static let version = 2
    static let versionKey = "homeFixtures.fixturesVersion"

    /// The chosen state; `.real` when none is set or the value is unknown.
    static var current: State {
        UserDefaults.standard.string(forKey: stateKey).flatMap(State.init(rawValue:)) ?? .real
    }

    static func suiteName(for state: State) -> String {
        "gamekit.debug.homeFixtures.\(state.rawValue)"
    }

    /// The state's own suite. Never falls back to another domain: a nil
    /// suite here is a programming error, not a reason to write elsewhere.
    static func defaults(for state: State) -> UserDefaults {
        guard let suite = UserDefaults(suiteName: suiteName(for: state)) else {
            preconditionFailure("home fixture suite unavailable")
        }
        return suite
    }

    /// Writes the state's saves and pins into its own suite, once per
    /// `version`. Real is the player's data and is never seeded.
    static func seed(_ state: State, now: Date = .now) {
        guard state != .real else { return }
        let defaults = defaults(for: state)
        guard defaults.integer(forKey: versionKey) != version else { return }

        let wanted = Set(saveKeys(state))
        let fixtures = FaceGalleryFixtures.fixtures(now: now).filter { wanted.contains($0.key) }
        var complete = fixtures.count == wanted.count
        for fixture in fixtures {
            if let data = fixture.data {
                defaults.set(data, forKey: fixture.key)
            } else {
                complete = false
            }
        }
        let pins = pins(state)
        if !pins.isEmpty {
            PinStore(userDefaults: defaults).replace(with: pins)
        }
        if complete { defaults.set(version, forKey: versionKey) }
    }

    /// What Home reads in a fixture state: saves and pins over the state's
    /// own suite. The root hands these to Home in place of the real ones.
    struct Source {
        let state: State
        let savedGames: SavedGames
        let pinStore: PinStore

        func rescan() {
            savedGames.rescan(pinned: pinStore.pins.filter { !$0.isWholeGame }.compactMap(\.route))
        }
    }

    /// The seeded source for `state`, or nil for Real.
    static func source(for state: State) -> Source? {
        guard state != .real else { return nil }
        seed(state)
        let defaults = defaults(for: state)
        return Source(
            state: state,
            savedGames: SavedGames(catalog: SaveSlotCatalog(userDefaults: defaults)),
            pinStore: PinStore(userDefaults: defaults)
        )
    }

    // MARK: - What each state holds

    private static let sudokuEasyFree = SudokuSaveState.key(difficulty: .easy, gameMode: .free)
    private static let sudokuHardLives = SudokuSaveState.key(difficulty: .hard, gameMode: .lives)
    private static let minesweeperEasy = MinesweeperSaveState.key(difficulty: .easy)
    private static let minesweeperHard = MinesweeperSaveState.key(difficulty: .hard)
    private static let nonogramSmallLives = NonogramSaveState.key(difficulty: .small, gameMode: .lives)
    private static let mathCrosswordMedium = MathCrosswordSaveState.key(difficulty: .medium)
    private static let merge = MergeSaveState.key(mode: .winMode)
    private static let nonogramLarge = NonogramSaveState.key(difficulty: .large, gameMode: .free)
    private static let solitaire = SolitaireSaveState.key(difficulty: .easy)
    private static let freeCell = FreeCellSaveState.currentKey
    private static let fiveLetter = FiveLetterSaveState.key(mode: .unlimited)
    private static let wordGrid = WordGridSaveState.key(mode: .relaxed)
    private static let mathCrossword = MathCrosswordSaveState.key(difficulty: .easy)

    /// The save slots a state fills, from the face gallery's fixtures.
    static func saveKeys(_ state: State) -> [String] {
        switch state {
        case .real, .firstVisit:
            return []
        case .returning:
            return [sudokuEasyFree, minesweeperEasy, merge, fiveLetter, mathCrossword]
        case .heavy:
            // One per saving game; the worst-case Minesweeper and Nonogram boards.
            return [sudokuEasyFree, minesweeperHard, merge, nonogramLarge, solitaire,
                    freeCell, fiveLetter, wordGrid, mathCrossword]
        }
    }

    /// The pins a state holds, in order.
    static func pins(_ state: State) -> [PinID] {
        switch state {
        case .real, .firstVisit:
            return []
        case .returning:
            // A mode with a save, a mode without one, a whole game.
            return [modePin(minesweeperEasy), modePin(sudokuHardLives), PinID(kind: .stack)].compactMap { $0 }
        case .heavy:
            // Six pins that show: modes with no save, the longest titles.
            return [modePin(sudokuHardLives), modePin(nonogramSmallLives), modePin(mathCrosswordMedium),
                    modePin(minesweeperEasy), PinID(kind: .stack), PinID(kind: .snake)].compactMap { $0 }
        }
    }

    /// The mode pin that opens the slot under `key`.
    private static func modePin(_ key: String) -> PinID? {
        SaveSlotCatalog.allDescriptors.first { $0.key == key }?.opens.first.flatMap(PinID.init(route:))
    }
}

// MARK: - Environment (Home's banner)

private struct HomeFixtureStateKey: EnvironmentKey {
    static let defaultValue: HomeFixtures.State = .real
}

extension EnvironmentValues {
    /// The fixture state Home is drawing; `.real` outside a fixture.
    var homeFixtureState: HomeFixtures.State {
        get { self[HomeFixtureStateKey.self] }
        set { self[HomeFixtureStateKey.self] = newValue }
    }
}

#endif
