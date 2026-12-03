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
//  The piece size and the arrangement are working values, settled with Gabe
//  in 20-12.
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
    /// Piece size and columns (20-11 arrangements).
    var style: HomeSectionStyle = .standard
    /// One fixed grid for both lists, Best While Watching under a sub-label,
    /// instead of two sideways shelves (the Shelf arrangement, sketch 010 D).
    var sharesGrid = false

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Working size of a discover piece, settled in 20-12 (Pinned's size).
    static let pieceSize: CGFloat = 88

    private var columnCount: Int { dynamicTypeSize.isAccessibilitySize ? 2 : (style.columns ?? 3) }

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
        if sharesGrid {
            sharedGrid
        } else {
            shelves
        }
    }

    private var shelves: some View {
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

    /// Suggestions, then Best While Watching under its sub-label, on one
    /// set of columns, so the two lists line up.
    private var sharedGrid: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: theme.spacing.m, alignment: .top), count: columnCount),
            alignment: .center,
            spacing: theme.spacing.l
        ) {
            ForEach(suggestions, id: \.self) { piece($0, watching: false) }
            if !watching.isEmpty {
                Section {
                    ForEach(watching, id: \.self) { piece($0, watching: true) }
                } header: {
                    Text(String(localized: "Best while watching"))
                        .font(theme.typography.caption.weight(.semibold))
                        .foregroundStyle(theme.colors.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, suggestions.isEmpty ? 0 : theme.spacing.s)
                        .accessibilityAddTraits(.isHeader)
                }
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
        let caption = watching
            ? String(localized: "Fits beside a video")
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
            size: style.pieceSize,
            theme: theme,
            actions: actions(kind),
            compactTitle: style.compactTitles
        ) {
            onTap(kind)
        }
    }
}
