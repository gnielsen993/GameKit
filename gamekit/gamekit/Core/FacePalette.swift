//
//  FacePalette.swift
//  gamekit
//
//  The single place a mini-board face's colors are decided (Phase 19.2).
//  A mapper says what a cell means (`FaceTone`); the palette says how that
//  looks on a given game's piece. The mapping is a stored closure so the
//  look candidates reviewed on device can live in another file without
//  editing this one.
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

    /// The look approved in sketch 012: white cells and digits on the
    /// game's color. Starting values, tuned on device later in the phase.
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
            return FaceCellStyle(fill: on, stroke: nil, glyph: ink.tint)
        case .cardBack:
            return FaceCellStyle(fill: on.opacity(0.50), stroke: nil, glyph: on)
        }
    }
}
