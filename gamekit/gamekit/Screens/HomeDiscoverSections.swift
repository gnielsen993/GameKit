//
//  HomeDiscoverSections.swift
//  gamekit
//
//  Below the player's own pieces on Home (Phase 20, D-21): "Try something
//  new", a few games with no save and no pin, then "Best while watching",
//  the games marked to fit beside a video. `HomeContent` decides which games
//  and in what order, from the catalog alone; this view only draws them.
//  Props only (CLAUDE.md §8.2): Home decides each piece's face and what a
//  tap does. Either section is absent when it has no games, so Home never
//  shows an empty section.
//
//  Each section is one shelf of pieces, three across (two at accessibility
//  text sizes). A shelf with more pieces than fit scrolls sideways, with its
//  columns a little narrower so the next piece peeks in and the scroll is
//  discoverable.
//
//  Every piece here is unsaved, so Home's `HomeFaces` plays each in its turn
//  through `face` (D-05); this view holds no playback state.
//
//  A game with modes opens its mode panel; Stack and Snake launch directly
//  (D-13). Every piece's long press offers Pin game or Unpin game (D-09).
//

import SwiftUI
import DesignKit

struct HomeDiscoverSections: View {
    let suggestions: [GameKind]
    let watching: [GameKind]
    let theme: Theme
    /// The face a piece wears, by its playback id.
    let face: (HomePieceID, GameKind) -> TileFace
    /// Each piece's long-press menu and VoiceOver actions.
    let actions: (GameKind) -> [PieceAction]
    let onTap: (GameKind) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// A discover piece's size (Stacked, 20-12; Pinned's size).
    static let pieceSize: CGFloat = 88

    private var columnCount: Int { dynamicTypeSize.isAccessibilitySize ? 2 : 3 }

    /// Share of a column the next piece shows when a shelf overflows.
    private static let peekFraction: CGFloat = 0.35

    /// A column's width in a shelf `length` wide: `columnCount` across, or,
    /// when the shelf holds more, a little narrower so the next piece peeks
    /// in and the scroll is discoverable.
    private func columnWidth(_ length: CGFloat, overflows: Bool) -> CGFloat {
        let columns = CGFloat(columnCount)
        let gaps = overflows ? columns : columns - 1
        let shown = overflows ? columns + Self.peekFraction : columns
        return max(0, (length - gaps * theme.spacing.m) / shown)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xl) {
            if !suggestions.isEmpty {
                section(String(localized: "Try something new"), kinds: suggestions, watching: false)
            }
            if !watching.isEmpty {
                section(String(localized: "Best while watching"), kinds: watching, watching: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func section(_ label: String, kinds: [GameKind], watching: Bool) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing.m) {
            Text(label)
                .font(theme.typography.headline)
                .foregroundStyle(theme.colors.textPrimary)
                .accessibilityAddTraits(.isHeader)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: theme.spacing.m) {
                    ForEach(kinds, id: \.self) { kind in
                        piece(kind, watching: watching)
                            .containerRelativeFrame(.horizontal, alignment: .top) { length, _ in
                                columnWidth(length, overflows: kinds.count > columnCount)
                            }
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollClipDisabled()
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        }
    }

    private func piece(_ kind: GameKind, watching: Bool) -> some View {
        let descriptor = GameDescriptor.all.first { $0.kind == kind }
        let title = HomeContent.gameTitle(kind)
        let hasModes = !(descriptor?.modes.isEmpty ?? true)
        let base = hasModes
            ? String(localized: "Choose a mode for \(title)")
            : String(localized: "Play \(title)")
        // "Self-paced", not "Fits beside a video": short enough for one
        // line on every shelf (20-13, Gabe's fix 5); the section's header
        // already says watching, and VoiceOver keeps the full phrase.
        let caption = watching
            ? String(localized: "Self-paced")
            : String(localized: String.LocalizationValue(descriptor?.shortMeta ?? ""))
        let id: HomePieceID = watching ? .watching(kind) : .suggestion(kind)
        return HomePiece(
            face: face(id, kind),
            kind: kind,
            title: title,
            caption: caption,
            accessibilityText: watching
                ? String(localized: "\(base), fits beside a video")
                : base,
            size: Self.pieceSize,
            theme: theme,
            actions: actions(kind),
            oneLineTitle: true
        ) {
            onTap(kind)
        }
    }
}
