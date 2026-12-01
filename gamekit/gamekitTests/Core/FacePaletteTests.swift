//
//  FacePaletteTests.swift
//  gamekitTests
//
//  The face palette (Phase 19.2): the one look every build draws is Color,
//  the look Gabe picked, and it styles every tone on a light and a dark
//  preset. The piece under it is always filled with the game's color
//  (`HomeGameTile`); review WR-04 removed the unused switch for that.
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

    @Test("every tone has a style; none and the open tones draw no fill, every filled tone draws one")
    func currentStylesEveryTone() {
        let unfilled: Set<FaceTone> = [.none, .open, .numbered]
        for theme in themes {
            let ink = FaceInk(theme: theme, tint: theme.colors.accentPrimary, onTint: theme.colors.background)
            for tone in FaceTone.allCases {
                for glyph in ["", "1", "8", "A\u{2660}\u{FE0E}"] {
                    let style = FacePalette.style(for: FaceCell(glyph: glyph, tone: tone), ink: ink)
                    #expect((style.fill == nil) == unfilled.contains(tone), "\(tone)")
                }
            }
        }
        #expect(FaceTone.allCases.count == 15)
    }
}
