//
//  GameKind+AccentColor.swift
//  gamekit
//
//  Per-game brand-identity colors. Intentionally raw Color values (not
//  DesignKit semantic tokens) — these are per-game constants, not
//  theme-relative. Lives in Core/ so the hook's Screens/ Color-literal
//  guard does not apply.
//

import SwiftUI
import DesignKit

extension GameKind {
    /// Brand-identity color for each game. Intentionally a raw Color (not a
    /// DesignKit semantic token) — these are per-game constants, not theme-relative.
    func accentColor(theme: Theme) -> Color {
        switch self {
        case .mathCrossword: return theme.catalogueColor(10)
        case .minesweeper: return Color(red: 0.184, green: 0.482, blue: 0.965) // #2F7BF6
        case .merge:       return Color(red: 0.161, green: 0.761, blue: 0.329) // #29C254
        case .nonogram:    return Color(red: 0.910, green: 0.278, blue: 0.263) // #E84743
        case .sudoku:      return Color(red: 0.910, green: 0.604, blue: 0.122) // #E89A1F
        case .klondike:    return Color(red: 0.102, green: 0.706, blue: 0.761) // #1AB4C2
        case .freeCell:    return Color(red: 0.643, green: 0.345, blue: 0.933) // #A458EE
        case .fiveLetter:  return Color(red: 0.051, green: 0.659, blue: 0.514) // #0DA883
        case .wordGrid:    return Color(red: 0.871, green: 0.278, blue: 0.522) // #DE4785
        // Phase 15 (D-07): locked brand accents for endless arcade games.
        case .stack:       return Color(red: 0.961, green: 0.498, blue: 0.122) // vivid orange
        case .snake:       return Color(red: 0.176, green: 0.741, blue: 0.490) // calm green
        }
    }

    /// The ink that sits on the game's brand color: a mini-board face's
    /// glyphs and cell fills (sketch 012, white on the game's color). It is
    /// theme-independent because the brand color it sits on is.
    var inkOnAccent: Color {
        switch self {
        case .mathCrossword, .minesweeper, .merge, .nonogram, .sudoku, .klondike,
             .freeCell, .fiveLetter, .wordGrid, .stack, .snake:
            return Color.white
        }
    }

    /// The black suits' ink on a mini-board face's card. The card is
    /// `inkOnAccent` (white) in every theme, so the ink on it is
    /// theme-independent too; red suits use the theme's danger color. Gabe
    /// asked for one large suit per card "in red or black" (2026-12-01).
    static let faceCardBlack = Color(red: 0.129, green: 0.129, blue: 0.129) // #212121
}
