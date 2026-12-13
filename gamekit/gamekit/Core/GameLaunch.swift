//
//  GameLaunch.swift
//  gamekit
//
//  The route payload both tabs push (Phase 20). A launch is a `GameRoute`
//  plus how the game should treat a save in that mode:
//
//  - `.ask` (the default): the game shows its own Resume or New prompt when
//    the mode has a save. Library chips and mode pins launch this way (D-08).
//  - `.resume`: the player already chose to resume, on Home. The game runs
//    the prompt's Continue action before the prompt can show (D-07).
//
//  The intent rides beside the route, so `GameRoute`'s cases and the route
//  literals in `GameDescriptor.all` stay as they are.
//
//  `GameRoute.modeKey` is the save-slot key suffix a mode route opens, and
//  `GameDescriptor.modeLabel(for:)` is the "Title · Mode" text Home shows for
//  it. Both are total: a route with no mode gives nil, never a trap.
//
//  Foundation-only — no SwiftUI imports.
//

import Foundation

enum SaveEntry: Hashable, Sendable {
    case ask
    case resume
}

struct GameLaunch: Hashable, Sendable {
    let route: GameRoute
    var entry: SaveEntry = .ask
}

extension GameRoute {
    /// The game this route opens.
    var kind: GameKind {
        switch self {
        case .minesweeper: return .minesweeper
        case .merge: return .merge
        case .nonogram: return .nonogram
        case .sudoku: return .sudoku
        case .freeCell: return .freeCell
        case .klondike: return .klondike
        case .fiveLetter: return .fiveLetter
        case .wordGrid: return .wordGrid
        case .stack: return .stack
        case .snake: return .snake
        case .mathCrossword: return .mathCrossword
        }
    }

    /// The save-slot key suffix for a mode route ("easy.free" for Sudoku Easy
    /// Free), or nil for a route with no mode or a game with no save slots.
    var modeKey: String? {
        switch self {
        case .sudoku(let difficulty, let mode):
            guard let difficulty, let mode else { return nil }
            return "\(difficulty.rawValue).\(mode.rawValue)"
        case .nonogram(let difficulty, let mode):
            guard let difficulty, let mode else { return nil }
            return "\(difficulty.rawValue).\(mode.rawValue)"
        case .minesweeper(let difficulty):
            return difficulty?.rawValue
        case .klondike(let difficulty):
            return difficulty?.rawValue
        case .merge(let mode):
            return mode?.rawValue
        case .fiveLetter(let mode):
            return mode?.rawValue
        case .wordGrid(let mode):
            return mode?.rawValue
        case .freeCell(let mode):
            switch mode {
            case .random(let difficulty): return difficulty.rawValue
            case .enterDeal, .deal: return "deal"
            case nil: return nil
            }
        case .mathCrossword(let value):
            // Never `routeValue`: its nil-means-easy fallback would give a
            // mode to a route that names none.
            guard let value else { return nil }
            return MathCrosswordDifficulty(rawValue: value.lowercased())?.rawValue
        case .stack, .snake:
            return nil
        }
    }
}

extension GameDescriptor {
    /// "Title · Mode", or "Title · Parent · Leaf" for two-step games (Sudoku
    /// Free Easy), found by matching the catalog's chips on `modeKey`. Nil
    /// when the route names no mode or no chip matches.
    static func modeLabel(for route: GameRoute) -> String? {
        guard let key = route.modeKey,
              let descriptor = all.first(where: { $0.kind == route.kind }) else { return nil }
        let title = localized(descriptor.titleKey)
        for chip in descriptor.modes {
            if let chipRoute = chip.route, chipRoute.modeKey == key {
                return "\(title) · \(localized(chip.labelKey))"
            }
            for sub in chip.subModes where sub.route?.modeKey == key {
                return "\(title) · \(localized(chip.labelKey)) · \(localized(sub.labelKey))"
            }
        }
        return nil
    }

    private static func localized(_ key: String) -> String {
        String(localized: String.LocalizationValue(key))
    }
}
