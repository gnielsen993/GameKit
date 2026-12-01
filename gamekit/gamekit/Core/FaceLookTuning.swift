#if DEBUG
//
//  FaceLookTuning.swift
//  gamekit
//
//  DEBUG-only Color / Paper / Ink looks for the mini-board faces (Phase
//  19.2, roadmap success criterion 7). The three answer one question three
//  ways: how is the game's color used?
//
//  - Color: the piece is filled with the game's color and the board is drawn
//    in the ink that sits on it (sketch 012, `FacePalette.current`).
//  - Paper: the piece is neutral and the game's color tints the board.
//  - Ink: the piece is neutral and the board uses theme tokens only, so the
//    whole drawer follows the player's preset.
//
//  The whole file is compiled out of Release. The key lives in UserDefaults
//  (through @AppStorage), deliberately not in SettingsStore, where it would
//  ship. Colors only: playback and the motion gate never read it (D-11).
//  Deleted with its Settings section once Gabe picks a look on device.
//

import SwiftUI
import DesignKit

enum FaceLook: String, CaseIterable, Identifiable, Sendable {
    case color, paper, ink

    static let defaultsKey = "gamekit.debug.faceLook"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .color: return "Color"
        case .paper: return "Paper"
        case .ink: return "Ink"
        }
    }

    var palette: FacePalette {
        switch self {
        case .color: return .current
        case .paper: return .paper
        case .ink: return .ink
        }
    }
}

extension FacePalette {
    /// A neutral piece; the game's color tints the board.
    static let paper = FacePalette(filledPiece: false) { cell, ink in
        let colors = ink.theme.colors
        let tint = ink.tint
        switch cell.tone {
        case .none:
            return FaceCellStyle(fill: nil, stroke: nil, glyph: colors.textPrimary)
        case .plain:
            return FaceCellStyle(fill: tint.opacity(0.14), stroke: colors.border, glyph: colors.textPrimary)
        case .given:
            // A step above plain, so a given still reads as fixed when its
            // glyph is too small to draw (Math Crossword at 78 pt).
            return FaceCellStyle(fill: tint.opacity(0.24), stroke: colors.border, glyph: colors.textPrimary)
        case .crossed:
            return FaceCellStyle(fill: tint.opacity(0.14), stroke: colors.border, glyph: colors.textSecondary)
        case .entered:
            return FaceCellStyle(fill: tint.opacity(0.14), stroke: colors.border, glyph: tint)
        case .raised:
            return FaceCellStyle(fill: tint.opacity(0.30), stroke: nil, glyph: colors.textPrimary)
        case .flagged:
            return FaceCellStyle(fill: tint.opacity(0.30), stroke: nil, glyph: tint)
        case .open:
            return FaceCellStyle(fill: nil, stroke: tint.opacity(0.22), glyph: tint)
        case .numbered:
            return FaceCellStyle(fill: nil, stroke: tint.opacity(0.22), glyph: ink.theme.gameNumber(cell.count))
        case .strong:
            return FaceCellStyle(fill: tint, stroke: nil, glyph: ink.onTint)
        case .soft:
            return FaceCellStyle(fill: tint.opacity(0.38), stroke: nil, glyph: colors.textPrimary)
        case .muted:
            return FaceCellStyle(fill: colors.textPrimary.opacity(0.08), stroke: nil, glyph: colors.textTertiary)
        case .cardRed:
            return FaceCellStyle(fill: colors.textPrimary.opacity(0.10), stroke: colors.border, glyph: colors.danger)
        case .cardBlack:
            return FaceCellStyle(fill: colors.textPrimary.opacity(0.10), stroke: colors.border, glyph: colors.textPrimary)
        case .cardBack:
            return FaceCellStyle(fill: tint.opacity(0.38), stroke: nil, glyph: colors.textPrimary)
        }
    }

    /// A neutral piece; the board is drawn in the preset's own ink, with no
    /// game color at all.
    static let ink = FacePalette(filledPiece: false) { cell, ink in
        let colors = ink.theme.colors
        let text = colors.textPrimary
        switch cell.tone {
        case .none:
            return FaceCellStyle(fill: nil, stroke: nil, glyph: text)
        case .plain:
            return FaceCellStyle(fill: text.opacity(0.09), stroke: colors.border, glyph: text)
        case .given:
            return FaceCellStyle(fill: text.opacity(0.16), stroke: colors.border, glyph: text)
        case .crossed:
            return FaceCellStyle(fill: text.opacity(0.09), stroke: colors.border, glyph: colors.textTertiary)
        case .entered:
            return FaceCellStyle(fill: text.opacity(0.09), stroke: colors.border, glyph: colors.accentPrimary)
        case .raised:
            return FaceCellStyle(fill: text.opacity(0.22), stroke: nil, glyph: text)
        case .flagged:
            return FaceCellStyle(fill: text.opacity(0.22), stroke: nil, glyph: colors.accentPrimary)
        case .open:
            return FaceCellStyle(fill: nil, stroke: colors.border, glyph: colors.textSecondary)
        case .numbered:
            return FaceCellStyle(fill: nil, stroke: colors.border, glyph: ink.theme.gameNumber(cell.count))
        case .strong:
            return FaceCellStyle(fill: text, stroke: nil, glyph: colors.background)
        case .soft:
            return FaceCellStyle(fill: text.opacity(0.35), stroke: nil, glyph: text)
        case .muted:
            return FaceCellStyle(fill: text.opacity(0.07), stroke: nil, glyph: colors.textTertiary)
        case .cardRed:
            return FaceCellStyle(fill: text.opacity(0.10), stroke: colors.border, glyph: colors.danger)
        case .cardBlack:
            return FaceCellStyle(fill: text.opacity(0.10), stroke: colors.border, glyph: text)
        case .cardBack:
            return FaceCellStyle(fill: text.opacity(0.35), stroke: nil, glyph: text)
        }
    }

    /// The look stored under `FaceLook.defaultsKey`; nil or an unknown raw
    /// value resolves to Color, the approved look.
    static func resolved(lookRaw: String?) -> FacePalette {
        guard let raw = lookRaw, let look = FaceLook(rawValue: raw) else { return .current }
        return look.palette
    }
}

private extension FaceCell {
    /// The number a `numbered` cell shows, for `Theme.gameNumber(_:)`; 1 when
    /// the glyph is not a number.
    var count: Int { Int(glyph) ?? 1 }
}

#endif
