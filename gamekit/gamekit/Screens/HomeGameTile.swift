//
//  HomeGameTile.swift
//  gamekit
//
//  One game's tile in the drawer (Phase 19.2): a piece (DESIGN.md §3.8)
//  whose face is the game's own mini-board (D-06). Props only (CLAUDE.md
//  §8.2): the drawer decides which face to show and what a tap does.
//
//  A saved face carries no timestamp, badge or dot. The only added signal is
//  the VoiceOver value "In progress".
//

import SwiftUI
import DesignKit

struct HomeGameTile: View {
    let descriptor: GameDescriptor
    let tileFace: TileFace
    let tileSize: CGFloat
    let showLabel: Bool
    let theme: Theme
    let action: () -> Void

    /// Tiles this size and up are large pieces with card corners.
    private static let largeTileThreshold: CGFloat = 64

    /// The face's inset on each side, as a fraction of the tile (DESIGN.md
    /// §3.9: a tenth). The small-size tests size their cells from this, so
    /// a change here moves the glyph-floor checks with it.
    nonisolated static let faceInsetFraction: CGFloat = 0.1

    private var isLarge: Bool { tileSize >= Self.largeTileThreshold }
    private var tint: Color { descriptor.kind.accentColor(theme: theme) }

    var body: some View {
        VStack(spacing: theme.spacing.s) {
            Button(action: action) {
                face
                    .frame(width: tileSize, height: tileSize)
            }
            .buttonStyle(.piece(
                theme: theme,
                role: .filled(tint),
                shape: .rounded(isLarge ? theme.radii.card : theme.radii.chip),
                size: isLarge ? .large : .regular
            ))
            .accessibilityLabel(Text(descriptor.titleKey))
            .accessibilityValue(tileFace.isSaved ? Text("In progress") : Text(verbatim: ""))

            if showLabel {
                Text(title)
                    .font(RoundedType.font(.caption, weight: .semibold))
                    .foregroundStyle(theme.colors.textPrimary)
                    .lineLimit(titleLineLimit)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.5)
                    // The tile is a fixed size, so its title scales with
                    // Dynamic Type up to the first accessibility size and then
                    // shrinks to fit (DESIGN.md §9; SudokuModePill precedent).
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .accessibilityHidden(true)
                    .onTapGesture(perform: action)
            }
        }
        // Tiles in one grid row share a top edge when titles wrap differently.
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private var title: String { String(localized: "\(descriptor.titleKey)") }

    /// One line per word, at most two: a word is never broken across lines
    /// at large text sizes; it shrinks instead (seen at AX XXXL, 19.2-01).
    private var titleLineLimit: Int {
        min(2, max(1, title.split(separator: " ").count))
    }

    private var face: some View {
        MiniBoardView(
            face: tileFace.face.drawn(onTile: tileSize),
            theme: theme,
            tint: tint,
            onTint: descriptor.kind.inkOnAccent
        )
        .padding(tileSize * Self.faceInsetFraction)
    }
}
