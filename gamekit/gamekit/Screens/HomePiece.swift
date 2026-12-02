//
//  HomePiece.swift
//  gamekit
//
//  One piece on Home (Phase 20): a game's mini-board on a filled piece
//  (DESIGN.md §3.8, §3.9), with its title and a caption below. Props only
//  (CLAUDE.md §8.2): Home decides the face, the words and what a tap does.
//
//  The piece is one accessibility element named by `accessibilityText`; a
//  saved face adds the value "In progress", as on a Library tile.
//

import SwiftUI
import DesignKit

struct HomePiece: View {
    let face: TileFace
    let kind: GameKind
    let title: String
    let caption: String
    let accessibilityText: String
    let size: CGFloat
    let theme: Theme
    let action: () -> Void

    private var tint: Color { kind.accentColor(theme: theme) }

    var body: some View {
        VStack(spacing: theme.spacing.s) {
            Button(action: action) {
                MiniBoardView(
                    face: face.face.drawn(onTile: size),
                    theme: theme,
                    tint: tint,
                    onTint: kind.inkOnAccent
                )
                .padding(size * HomeGameTile.faceInsetFraction)
                .frame(width: size, height: size)
            }
            .buttonStyle(.piece(
                theme: theme,
                role: .filled(tint),
                shape: .rounded(theme.radii.card),
                size: .large
            ))

            VStack(spacing: theme.spacing.xs) {
                Text(caption)
                    .font(RoundedType.font(.caption, weight: .semibold))
                    .foregroundStyle(theme.colors.textSecondary)
                Text(title)
                    .font(RoundedType.font(.headline, weight: .semibold))
                    .foregroundStyle(theme.colors.textPrimary)
            }
            .multilineTextAlignment(.center)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .onTapGesture(perform: action)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: accessibilityText))
        .accessibilityValue(face.isSaved ? Text("In progress") : Text(verbatim: ""))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { action() }
    }
}
