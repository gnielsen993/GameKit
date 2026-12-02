//
//  HomeContinueSection.swift
//  gamekit
//
//  Continue on Home (Phase 20, D-20): the saves after the lead, as pieces
//  captioned "Resume", and a quiet "See all" row when more saves exist than
//  Home shows. Props only (CLAUDE.md §8.2): Home decides which saves and
//  what a tap does. A tap resumes with no prompt (D-07).
//
//  Each piece wears its saved board, still (D-04). No timestamp, badge,
//  count or dot: the caption and the board are the only signals (DESIGN.md
//  §3.9). Nothing here hides or removes an entry; a save leaves Continue
//  only when its game completes, replaces or resets it (D-20).
//
//  The piece size is a working value, settled with Gabe in 20-12.
//

import SwiftUI
import DesignKit

struct HomeContinueSection: View {
    let rest: [SavedFace]
    let showsSeeAll: Bool
    let theme: Theme
    let onResume: (SavedFace) -> Void
    let onSeeAll: () -> Void
    /// Each piece's long-press menu and VoiceOver actions (20-09, D-09).
    var actions: (SavedFace) -> [PieceAction] = { _ in [] }

    /// Working size of a Continue piece, settled in 20-12.
    static let pieceSize: CGFloat = 88
    /// HIG minimum touch target for the See all row.
    private static let minRowHeight: CGFloat = 44

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.m) {
            Text(String(localized: "Continue"))
                .font(theme.typography.headline)
                .foregroundStyle(theme.colors.textPrimary)
                .accessibilityAddTraits(.isHeader)

            HStack(alignment: .top, spacing: theme.spacing.l) {
                ForEach(rest, id: \.slot.key) { saved in
                    if let route = saved.route {
                        let label = HomeContent.title(for: route)
                        HomePiece(
                            face: TileFace(face: saved.face, isSaved: true),
                            kind: saved.slot.kind,
                            title: label,
                            caption: String(localized: "Resume"),
                            accessibilityText: String(localized: "Resume \(label)"),
                            size: Self.pieceSize,
                            theme: theme,
                            actions: actions(saved)
                        ) {
                            onResume(saved)
                        }
                        .frame(maxWidth: .infinity, alignment: .top)
                    }
                }
            }

            if showsSeeAll {
                seeAllRow
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var seeAllRow: some View {
        VStack(spacing: 0) {
            Divider()
            Button(action: onSeeAll) {
                HStack(spacing: theme.spacing.m) {
                    Text(String(localized: "See all"))
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(theme.typography.caption)
                }
                .font(theme.typography.body)
                .foregroundStyle(theme.colors.textSecondary)
                .frame(maxWidth: .infinity, minHeight: Self.minRowHeight, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("See all unfinished games"))
        }
    }
}
