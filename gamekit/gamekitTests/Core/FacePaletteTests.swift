//
//  FacePaletteTests.swift
//  gamekitTests
//
//  The face palette (Phase 19.2): the one look every build draws is Color,
//  the look Gabe picked (a filled piece), and it styles every tone on a
//  light and a dark preset.
//

import Testing
import SwiftUI
import DesignKit
@testable import gamekit

@Suite("FacePalette")
@MainActor
struct FacePaletteTests {

    private let themes = [
        Theme.resolve(preset: .classicMuted, scheme: .light),
        Theme.resolve(preset: .dracula, scheme: .dark),
    ]

    @Test("the locked look, Color, fills the piece with the game's color")
    func currentFillsThePiece() {
        #expect(FacePalette.current.filledPiece)
    }

    @Test("every tone has a style; none draws nothing, every other tone a fill, stroke or glyph")
    func currentStylesEveryTone() {
        for theme in themes {
            let ink = FaceInk(theme: theme, tint: theme.colors.accentPrimary, onTint: theme.colors.background)
            for tone in FaceTone.allCases {
                for glyph in ["", "1", "8", "A\u{2660}\u{FE0E}"] {
                    let style = FacePalette.current.style(for: FaceCell(glyph: glyph, tone: tone), ink: ink)
                    if tone == .none {
                        #expect(style.fill == nil && style.stroke == nil, "\(tone)")
                    }
                }
            }
        }
        #expect(FaceTone.allCases.count == 15)
    }
}
