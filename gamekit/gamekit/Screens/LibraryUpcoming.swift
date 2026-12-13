//
//  LibraryUpcoming.swift
//  gamekit
//
//  The Upcoming row at the bottom of Library (Phase 20, D-17). Not a game
//  tile and not a piece: one quiet, flat row below the grid. Tapping it opens
//  the list of planned games in place, below the row, and tapping again
//  closes it. A planned game's row shows the shared "coming soon" overlay,
//  which the Library owns, through `onSelect`.
//
//  The list is `homeUpcomingGames` (HomeSupportingTypes.swift). The open
//  and close use the Library's expansion animation, which is nil with
//  animations off in Settings or Reduce Motion on (DESIGN.md §10.2).
//

import SwiftUI
import DesignKit

struct LibraryUpcoming: View {
    let theme: Theme
    /// The Library's expansion spring, or nil for an instant change.
    let animation: Animation?
    @Binding var isOpen: Bool
    /// A planned game was tapped.
    let onSelect: (GameCard) -> Void
    /// The list has finished opening and has its full height, so the Library
    /// can scroll its last row into view (20-14: scrolling any earlier is
    /// clamped short on a small screen while the list is still growing).
    var onOpened: () -> Void = {}

    /// HIG minimum touch target for the row.
    private static let minRowHeight: CGFloat = 44

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Divider()
            row
            if isOpen {
                list
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    // MARK: - Row

    private var row: some View {
        Button {
            withAnimation(animation, completionCriteria: .logicallyComplete) {
                isOpen.toggle()
            } completion: {
                if isOpen { onOpened() }
            }
        } label: {
            HStack(spacing: theme.spacing.m) {
                Image(systemName: "sparkles")
                    .frame(width: theme.spacing.xl)
                Text(String(localized: "Upcoming games"))
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(theme.typography.caption)
                    .rotationEffect(.degrees(isOpen ? 90 : 0))
            }
            .font(theme.typography.body)
            .foregroundStyle(theme.colors.textSecondary)
            .frame(maxWidth: .infinity, minHeight: Self.minRowHeight, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Upcoming games"))
        .accessibilityValue(Text(isOpen ? String(localized: "Expanded") : String(localized: "Collapsed")))
    }

    // MARK: - In-place list

    private var list: some View {
        VStack(spacing: 0) {
            ForEach(homeUpcomingGames) { card in
                Button {
                    onSelect(card)
                } label: {
                    HStack(spacing: theme.spacing.m) {
                        Image(systemName: card.symbol)
                            .foregroundStyle(theme.colors.textSecondary)
                            .frame(width: theme.spacing.xl)
                        Text(card.title)
                            .foregroundStyle(theme.colors.textPrimary)
                        Spacer(minLength: 0)
                        Image(systemName: "lock")
                            .font(theme.typography.caption)
                            .foregroundStyle(theme.colors.textTertiary)
                    }
                    .font(theme.typography.body)
                    .frame(maxWidth: .infinity, minHeight: Self.minRowHeight, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(card.title))
                .accessibilityHint(Text(String(localized: "Coming soon")))

                if card.id != homeUpcomingGames.last?.id {
                    Divider()
                        .padding(.leading, theme.spacing.xl + theme.spacing.m)
                }
            }
        }
    }
}
