//
//  HomePinnedSection.swift
//  gamekit
//
//  Pinned on Home (Phase 20, D-06, D-12): the player's pins as pieces, in
//  the order they set, three to a row (two at accessibility text sizes).
//  Home draws this section only when a pin exists (D-21). Props only
//  (CLAUDE.md §8.2): Home decides each piece's face and what a tap does.
//
//  A mode pin is titled with its mode ("Sudoku · Free · Medium") and a
//  whole-game pin with its game; a whole-game pin of a game with modes is
//  captioned "All modes" unless it shows a save, so the two kinds read
//  apart (D-06). A pin showing a save is captioned "In progress" (D-11).
//  The app never reorders, adds or removes a pin here (vision §4.2).
//
//  The piece size is a working value, settled with Gabe in 20-12.
//

import SwiftUI
import DesignKit

struct HomePinnedSection: View {
    let pieces: [PinnedPiece]
    let theme: Theme
    let face: (PinnedPiece) -> TileFace
    let onTap: (PinnedPiece) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Working size of a pinned piece, settled in 20-12. Three fit across
    /// a 375 pt screen with Home's margins.
    static let pieceSize: CGFloat = 88

    /// Three to a row; two at accessibility text sizes, where a third
    /// column would break a game's name across lines.
    private var columnCount: Int { dynamicTypeSize.isAccessibilitySize ? 2 : 3 }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.m) {
            Text(String(localized: "Pinned"))
                .font(theme.typography.headline)
                .foregroundStyle(theme.colors.textPrimary)
                .accessibilityAddTraits(.isHeader)

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: theme.spacing.m, alignment: .top), count: columnCount),
                alignment: .center,
                spacing: theme.spacing.l
            ) {
                ForEach(pieces) { piece in
                    HomePiece(
                        face: face(piece),
                        kind: piece.kind,
                        title: Self.wrappable(piece.title),
                        caption: piece.caption,
                        accessibilityText: piece.accessibilityText,
                        size: Self.pieceSize,
                        theme: theme
                    ) {
                        onTap(piece)
                    }
                    .frame(maxWidth: .infinity, alignment: .top)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Binds each " · " to the word before it, so a title that wraps ends a
    /// line with the dot ("Sudoku · Free ·" / "Easy") instead of starting
    /// one with it. Display only; VoiceOver reads `accessibilityText`.
    static func wrappable(_ title: String) -> String {
        title.replacingOccurrences(of: " · ", with: "\u{00A0}· ")
    }
}
