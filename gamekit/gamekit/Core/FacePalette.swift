//
//  FacePalette.swift
//  gamekit
//
//  The single place a mini-board face's colors are decided (Phase 19.2).
//  A mapper says what a cell means (`FaceTone`); the palette says how that
//  looks on a given game's piece. There is one palette, `current`.
//

import SwiftUI
import DesignKit

/// The inks a face is drawn with: the theme, the game's brand color (the
/// piece's fill) and the ink that sits on it.
struct FaceInk {
    let theme: Theme
    let tint: Color
    let onTint: Color
}

struct FaceCellStyle {
    var fill: Color?
    var stroke: Color?
    var glyph: Color
}

struct FacePalette {
    /// True when the piece under the face is filled with the game's color.
    let filledPiece: Bool
    let styling: (FaceCell, FaceInk) -> FaceCellStyle

    func style(for cell: FaceCell, ink: FaceInk) -> FaceCellStyle {
        styling(cell, ink)
    }

    /// Color: white cells and digits on the game's color (sketch 012). Gabe
    /// picked it on 2026-12-01 in Phase 19.2, plan 08, from simulator
    /// drawers on Classic, Dracula and Voltage, over Paper and Ink. His
    /// 78 pt changes live in the small-size rule (`FaceMetrics`) and the
    /// mappers; here they are only the black suit ink on a card. Recorded in
    /// DESIGN.md §3.9. This is the only face palette; every build reads it.
    static let current = FacePalette(filledPiece: true) { cell, ink in
        let on = ink.onTint
        switch cell.tone {
        case .none:
            return FaceCellStyle(fill: nil, stroke: nil, glyph: on)
        case .plain, .given, .crossed:
            return FaceCellStyle(fill: on.opacity(0.22), stroke: nil, glyph: on)
        case .entered:
            return FaceCellStyle(fill: on.opacity(0.40), stroke: nil, glyph: on)
        case .raised, .flagged, .strong:
            return FaceCellStyle(fill: on, stroke: nil, glyph: ink.tint)
        case .soft:
            return FaceCellStyle(fill: on.opacity(0.50), stroke: nil, glyph: on)
        case .muted:
            return FaceCellStyle(fill: on.opacity(0.12), stroke: nil, glyph: on.opacity(0.70))
        case .open, .numbered:
            return FaceCellStyle(fill: nil, stroke: nil, glyph: on)
        case .cardRed:
            return FaceCellStyle(fill: on, stroke: nil, glyph: ink.theme.colors.danger)
        case .cardBlack:
            return FaceCellStyle(fill: on, stroke: nil, glyph: GameKind.faceCardBlack)
        case .cardBack:
            return FaceCellStyle(fill: on.opacity(0.50), stroke: nil, glyph: on)
        }
    }
}
