//
//  FacePaletteTests.swift
//  gamekitTests
//
//  The face palettes (Phase 19.2): every tone has a style in every look,
//  and the look a Release build draws is the approved one (Color, a filled
//  piece). The look switch itself exists only in Debug, so its suite does
//  too.
//

import Testing
import SwiftUI
import DesignKit
@testable import gamekit

@Suite("FacePalette")
@MainActor
struct FacePaletteTests {

    private let ink = FaceInk(
        theme: Theme.resolve(preset: .classicMuted, scheme: .light),
        tint: .accentColor,
        onTint: .primary
    )

    @Test("the fixed look fills the piece with the game's color")
    func currentFillsThePiece() {
        #expect(FacePalette.current.filledPiece)
    }

    @Test("every tone has a style in the fixed look; none draws nothing")
    func currentStylesEveryTone() {
        for tone in FaceTone.allCases {
            let style = FacePalette.current.style(for: FaceCell(glyph: "3", tone: tone), ink: ink)
            if tone == .none {
                #expect(style.fill == nil && style.stroke == nil)
            }
        }
        #expect(FaceTone.allCases.count == 15)
    }
}

#if DEBUG
extension FacePaletteTests {
    /// Nested so `-only-testing:gamekitTests/FacePaletteTests` runs it too.
    @Suite("FaceLook (DEBUG)")
    @MainActor
    struct LookTests {

        private let themes = [
            Theme.resolve(preset: .classicMuted, scheme: .light),
            Theme.resolve(preset: .dracula, scheme: .dark),
        ]

        @Test("three looks, Color, Paper and Ink, under the debug key")
        func threeLooks() {
            #expect(FaceLook.allCases == [.color, .paper, .ink])
            #expect(FaceLook.allCases.map(\.title) == ["Color", "Paper", "Ink"])
            #expect(FaceLook.defaultsKey == "gamekit.debug.faceLook")
        }

        @Test("every look styles every tone; only none draws nothing")
        func everyLookStylesEveryTone() {
            for theme in themes {
                let ink = FaceInk(theme: theme, tint: theme.colors.accentPrimary, onTint: theme.colors.background)
                for look in FaceLook.allCases {
                    for tone in FaceTone.allCases {
                        for glyph in ["", "1", "8", "A\u{2660}\u{FE0E}"] {
                            let style = look.palette.style(for: FaceCell(glyph: glyph, tone: tone), ink: ink)
                            if tone == .none {
                                #expect(style.fill == nil && style.stroke == nil, "\(look) \(tone)")
                            }
                        }
                    }
                }
            }
        }

        @Test("Paper and Ink give every drawn tone a fill or a stroke, so empty slots stay visible")
        func neutralLooksOutlineEveryCell() {
            let theme = themes[0]
            let ink = FaceInk(theme: theme, tint: theme.colors.accentPrimary, onTint: theme.colors.background)
            for look in [FaceLook.paper, .ink] {
                for tone in FaceTone.allCases where tone != .none {
                    let style = look.palette.style(for: FaceCell(glyph: "", tone: tone), ink: ink)
                    #expect(style.fill != nil || style.stroke != nil, "\(look) \(tone)")
                }
            }
        }

        @Test("Color fills the piece; Paper and Ink leave it neutral")
        func pieceRoles() {
            #expect(FaceLook.color.palette.filledPiece)
            #expect(!FaceLook.paper.palette.filledPiece)
            #expect(!FaceLook.ink.palette.filledPiece)
        }

        @Test("resolved: nil or unknown is Color; paper and ink resolve to neutral pieces")
        func resolvedLooks() {
            #expect(FacePalette.resolved(lookRaw: nil).filledPiece)
            #expect(FacePalette.resolved(lookRaw: "nonsense").filledPiece)
            #expect(FacePalette.resolved(lookRaw: "color").filledPiece)
            #expect(!FacePalette.resolved(lookRaw: "paper").filledPiece)
            #expect(!FacePalette.resolved(lookRaw: "ink").filledPiece)
        }
    }
}
#endif
