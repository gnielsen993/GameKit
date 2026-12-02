//
//  SavedGamesView.swift
//  gamekit
//
//  See all (Phase 20, D-20): every resumable save, newest first, pushed on
//  Home's stack so Back from a game launched here returns to the list. Each
//  row is one button: a small piece wearing the saved board, the mode label
//  and the caption "Resume". A tap resumes with no prompt (D-07).
//
//  Props only (CLAUDE.md §8.2): Home hands in the list the root's
//  `SavedGames` loaded for it. With no saves the list says so plainly
//  (DESIGN.md §11). No timestamp, badge or count on a row (DESIGN.md §3.9),
//  and no control removes an entry (D-20).
//

import SwiftUI
import DesignKit

/// The navigation value that pushes See all on Home's stack.
struct SavedGamesRoute: Hashable {}

struct SavedGamesView: View {
    let saves: [SavedFace]
    let theme: Theme
    let onResume: (SavedFace) -> Void

    /// A regular piece, the size of Library's open strip.
    private static let pieceSize: CGFloat = 44

    var body: some View {
        Group {
            if saves.isEmpty {
                emptyState
            } else {
                list
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.colors.background.ignoresSafeArea())
        .navigationTitle(String(localized: "Unfinished games"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private var list: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(saves, id: \.slot.key) { saved in
                    if let route = saved.route {
                        row(saved, label: HomeContent.title(for: route))
                        if saved.slot.key != saves.last?.slot.key {
                            Divider()
                                .padding(.leading, Self.pieceSize + theme.spacing.m)
                        }
                    }
                }
            }
            .padding(.horizontal, theme.spacing.m)
            .padding(.vertical, theme.spacing.s)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private func row(_ saved: SavedFace, label: String) -> some View {
        let kind = saved.slot.kind
        let tint = kind.accentColor(theme: theme)
        return HStack(spacing: theme.spacing.m) {
            Button { onResume(saved) } label: {
                MiniBoardView(
                    face: saved.face.drawn(onTile: Self.pieceSize),
                    theme: theme,
                    tint: tint,
                    onTint: kind.inkOnAccent
                )
                .padding(Self.pieceSize * HomeGameTile.faceInsetFraction)
                .frame(width: Self.pieceSize, height: Self.pieceSize)
            }
            .buttonStyle(.piece(
                theme: theme,
                role: .filled(tint),
                shape: .rounded(theme.radii.chip),
                size: .regular
            ))

            VStack(alignment: .leading, spacing: theme.spacing.xs) {
                Text(label)
                    .font(RoundedType.font(.headline, weight: .semibold))
                    .foregroundStyle(theme.colors.textPrimary)
                Text(String(localized: "Resume"))
                    .font(RoundedType.font(.caption, weight: .semibold))
                    .foregroundStyle(theme.colors.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .onTapGesture { onResume(saved) }
        }
        .padding(.vertical, theme.spacing.s)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: String(localized: "Resume \(label)")))
        .accessibilityValue(Text("In progress"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onResume(saved) }
    }

    private var emptyState: some View {
        VStack(spacing: theme.spacing.s) {
            Spacer()
            Text(String(localized: "No unfinished games."))
                .font(theme.typography.headline)
                .foregroundStyle(theme.colors.textPrimary)
            Text(String(localized: "Anything you leave mid-play will wait here."))
                .font(theme.typography.body)
                .foregroundStyle(theme.colors.textSecondary)
            Spacer()
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, theme.spacing.l)
    }
}
