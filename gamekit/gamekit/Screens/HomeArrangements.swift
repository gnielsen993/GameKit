#if DEBUG
//
//  HomeArrangements.swift
//  gamekit
//
//  DEBUG-only: the three arrangements of Home Gabe picks from on device
//  (Phase 20, plan 11; roadmap success criterion 7, research Q9). Each is
//  drawn from the same `HomeContent` and composes the same section views;
//  they differ in order, grouping and the lead's size, never in data. All
//  three keep the locked rules: the newest save or the first game leads
//  (D-19), Pinned and Continue stay distinct with their own captions (D-11),
//  an empty section is left out (D-21), and Best While Watching shows when it
//  has games.
//
//  - Stacked (default, built through 20-10, drawn by `HomeView`): DESIGN.md
//    §0 rule 1 literally. Lead 120 pt; Pinned 88 pt, three across; Continue
//    88 pt in a row; two sideways shelves of 88 pt pieces.
//  - Shelf (sketch 010 variant D): lead 140 pt; one flat "Jump back in"
//    block with Continue's next saves, then Pinned, as 72 pt pieces under
//    small labels; one flat "Discover" block where the suggestions and Best
//    While Watching share a fixed three-column grid of 76 pt pieces.
//  - Pins first (vision §4.1 under rule 1): a 104 pt lead beside Continue's
//    72 pt pieces in one row; Pinned at 120 pt, two across; then the two
//    shelves at 104 pt, two across with the next piece peeking in.
//
//  The arrangement is stored under `gamekit.debug.homeArrangement` in the
//  standard defaults (a UI test passes it as a launch argument). Home
//  rereads it when a sheet closes. 20-13 records the pick in DESIGN.md and
//  deletes this file with the Settings switch. Compiled out of Release.
//

import SwiftUI
import DesignKit

enum HomeArrangement: String, CaseIterable, Identifiable {
    case stacked, shelf, pinsFirst

    static let key = "gamekit.debug.homeArrangement"

    /// The chosen arrangement; Stacked when none is set.
    static var current: HomeArrangement {
        UserDefaults.standard.string(forKey: key).flatMap(HomeArrangement.init(rawValue:)) ?? .stacked
    }

    var id: Self { self }

    var title: String {
        switch self {
        case .stacked: return "Stacked"
        case .shelf: return "Shelf"
        case .pinsFirst: return "Pins first"
        }
    }
}

/// What an arrangement composes: Home's content and its sections, built by
/// Home with its own taps, faces and menus, at the size each arrangement asks.
struct HomeParts {
    let content: HomeContent
    let theme: Theme
    let lead: (CGFloat) -> HomePiece?
    let pinned: (HomeSectionStyle) -> HomePinnedSection
    /// Continue's pieces for the given saves; the flag shows See all.
    let continueRest: ([SavedFace], Bool, HomeSectionStyle) -> HomeContinueSection
    /// The suggestions and Best While Watching; the flag puts them in one grid.
    let discover: (HomeSectionStyle, Bool) -> HomeDiscoverSections
}

// MARK: - Shelf (sketch 010 variant D)

struct HomeShelfArrangement: View {
    let parts: HomeParts

    static let leadSize: CGFloat = 140
    static let jumpBackIn = HomeSectionStyle(pieceSize: 72, columns: 3, header: .sublabel, compactTitles: true)
    static let discover = HomeSectionStyle(pieceSize: 76, columns: 3, header: .hidden, compactTitles: true)

    private var theme: Theme { parts.theme }

    var body: some View {
        let content = parts.content
        VStack(spacing: theme.spacing.xl) {
            parts.lead(Self.leadSize)
            if !content.continueRest.isEmpty || !content.pinned.isEmpty {
                HomeBlock(title: String(localized: "Jump back in"), theme: theme) {
                    if !content.continueRest.isEmpty {
                        parts.continueRest(content.continueRest, content.showsSeeAll, Self.jumpBackIn)
                    }
                    if !content.continueRest.isEmpty && !content.pinned.isEmpty {
                        Rectangle().fill(theme.colors.border).frame(height: 1)
                    }
                    if !content.pinned.isEmpty {
                        parts.pinned(Self.jumpBackIn)
                    }
                }
            }
            if !content.suggestions.isEmpty || !content.watching.isEmpty {
                HomeBlock(title: String(localized: "Discover"), theme: theme) {
                    parts.discover(Self.discover, true)
                }
            }
        }
    }
}

/// A flat, labelled block on the page's surface color. Not a piece: nothing
/// about it is pressable (DESIGN.md §0 rule 2).
private struct HomeBlock<Content: View>: View {
    let title: String
    let theme: Theme
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.m) {
            Text(title)
                .font(theme.typography.headline)
                .foregroundStyle(theme.colors.textPrimary)
                .accessibilityAddTraits(.isHeader)
            content
        }
        .padding(theme.spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: theme.radii.card, style: .continuous)
                .fill(theme.colors.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: theme.radii.card, style: .continuous)
                .strokeBorder(theme.colors.border, lineWidth: 1)
        )
    }
}

// MARK: - Pins first (vision §4.1 under rule 1)

struct HomePinsFirstArrangement: View {
    let parts: HomeParts

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    static let leadSize: CGFloat = 104
    static let continueBeside = HomeSectionStyle(pieceSize: 72, columns: nil, header: .hidden, compactTitles: true)
    static let seeAllOnly = HomeSectionStyle(pieceSize: 72, columns: nil, header: .hidden)
    static let pinned = HomeSectionStyle(pieceSize: 120, columns: 2)
    static let discover = HomeSectionStyle(pieceSize: 104, columns: 2)

    private var theme: Theme { parts.theme }

    var body: some View {
        let content = parts.content
        VStack(spacing: theme.spacing.xl) {
            VStack(spacing: theme.spacing.s) {
                leadRow(content)
                if content.showsSeeAll {
                    parts.continueRest([], true, Self.seeAllOnly)
                }
            }
            if !content.pinned.isEmpty {
                parts.pinned(Self.pinned)
            }
            parts.discover(Self.discover, false)
        }
    }

    /// The lead beside Continue's next saves; stacked at accessibility text
    /// sizes, where three columns would break every title.
    @ViewBuilder
    private func leadRow(_ content: HomeContent) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: theme.spacing.l))
            : AnyLayout(HStackLayout(alignment: .top, spacing: theme.spacing.m))
        if content.continueRest.isEmpty {
            parts.lead(Self.leadSize)
                .frame(maxWidth: .infinity)
        } else {
            layout {
                parts.lead(Self.leadSize)
                    .frame(width: dynamicTypeSize.isAccessibilitySize ? nil : Self.leadSize + theme.spacing.xl)
                parts.continueRest(content.continueRest, false, Self.continueBeside)
                    // Bottoms in line with the lead's, so the captions share a line.
                    .padding(.top, dynamicTypeSize.isAccessibilitySize
                             ? 0 : Self.leadSize - Self.continueBeside.pieceSize)
            }
        }
    }
}

#endif
