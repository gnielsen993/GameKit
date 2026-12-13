//
//  PinID.swift
//  gamekit
//
//  The identity of a pin (Phase 20, D-12): a game, plus optionally one of
//  its modes.
//
//  Backup contract, confirmed by Gabe on 2026-12-02 (20-07, option A). A pin
//  is written to the `gamekit.pins` key and into every stats backup as
//
//      {"gameKindRaw":"sudoku","modeRaw":"easy.free"}   a mode pin
//      {"gameKindRaw":"stack"}                          a whole-game pin
//
//  `gameKindRaw` is `GameKind`'s raw value, the key stats records already
//  use. `modeRaw` is the mode's save-slot suffix (`GameRoute.modeKey`):
//  dotted difficulty and mode for Sudoku and Nonogram, "deal" for FreeCell's
//  Deal #, the mode's raw value elsewhere. Both names already key saved
//  games, so neither can change without losing saves. The mode panel's chip
//  ids are view names and are never written. Once a backup with pins exists,
//  every later build must read this shape.
//
//  `catalog` is derived from `GameDescriptor.all`, never typed out. A value
//  not in it (a game or mode that no longer exists, a damaged file) is
//  dropped wherever pins are loaded or imported; it is never turned into
//  some other game or mode.
//
//  Foundation-only — no SwiftUI imports.
//

import Foundation

nonisolated struct PinID: Codable, Hashable, Sendable {
    /// `GameKind.rawValue` of the pinned game.
    let gameKindRaw: String
    /// The pinned mode's save-slot suffix, or nil for a whole-game pin.
    /// Synthesized coding omits the key when nil.
    let modeRaw: String?
}

extension PinID {
    /// A whole-game pin.
    init(kind: GameKind) {
        self.init(gameKindRaw: kind.rawValue, modeRaw: nil)
    }

    /// A mode pin for a route that names a mode; nil for a route with none.
    @MainActor
    init?(route: GameRoute) {
        guard let mode = route.modeKey else { return nil }
        self.init(gameKindRaw: route.kind.rawValue, modeRaw: mode)
    }

    /// The pinned game, or nil when the raw value names no game.
    var kind: GameKind? { GameKind(rawValue: gameKindRaw) }

    var isWholeGame: Bool { modeRaw == nil }

    /// Whether the pin is one the app can show and launch.
    @MainActor
    var isKnown: Bool { Self.known.contains(self) }

    /// What a tap on the pin launches directly: a mode pin's chip route, the
    /// game route for a game with no modes (Stack, Snake), and nil for a
    /// whole-game pin of a game with modes (it opens the game's panel) or an
    /// unknown pin.
    @MainActor
    var route: GameRoute? {
        guard let descriptor = GameDescriptor.all.first(where: { $0.kind.rawValue == gameKindRaw }) else {
            return nil
        }
        guard let modeRaw else {
            return descriptor.modes.isEmpty ? descriptor.route : nil
        }
        return Self.leafRoutes(of: descriptor).first { $0.modeKey == modeRaw }
    }

    /// Every pin the app offers, in catalog order: each game, then each of
    /// its modes (a parent chip's sub-modes in order).
    @MainActor
    static let catalog: [PinID] = GameDescriptor.all.flatMap { descriptor in
        [PinID(kind: descriptor.kind)] + leafRoutes(of: descriptor).compactMap { PinID(route: $0) }
    }

    @MainActor
    private static let known: Set<PinID> = Set(catalog)

    /// The routes of a game's leaf chips, parent chips' sub-modes included.
    @MainActor
    private static func leafRoutes(of descriptor: GameDescriptor) -> [GameRoute] {
        descriptor.modes.flatMap { chip in
            chip.route.map { [$0] } ?? chip.subModes.compactMap(\.route)
        }
    }
}
