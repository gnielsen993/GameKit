#if DEBUG
//
//  FaceGalleryRow.swift
//  gamekit
//
//  One row of the DEBUG face gallery (Phase 19.2, plan 07): a face drawn as
//  real drawer tiles at the four sizes a tile is ever drawn at (44 pt strip,
//  78 pt grid, 96 pt, 160 pt), once per look, with the crop the mapper chose
//  stated in words. Props only (CLAUDE.md §8.2); the tiles do nothing when
//  pressed. Compiled out of Release.
//

import SwiftUI
import DesignKit

/// What one gallery row shows.
struct FaceGalleryEntry: Identifiable {
    /// The row's accessibility identifier, also its identity.
    let id: String
    let kind: GameKind
    let detail: String
    let caption: String
    let tileFace: TileFace
}

struct FaceGalleryRow: View {
    let entry: FaceGalleryEntry
    let theme: Theme

    /// The 44 pt open strip, the 78 pt closed grid, and two larger sizes.
    static let sizes: [CGFloat] = [44, 78, 96, 160]

    private var descriptor: GameDescriptor? {
        GameDescriptor.all.first { $0.kind == entry.kind }
    }

    var body: some View {
        DKCard(theme: theme) {
            VStack(alignment: .leading, spacing: theme.spacing.s) {
                if let descriptor {
                    Text(descriptor.titleKey)
                        .font(theme.typography.headline)
                        .foregroundStyle(theme.colors.textPrimary)
                }
                Text(verbatim: entry.detail)
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.colors.textTertiary)
                Text(verbatim: entry.caption)
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.colors.textSecondary)
                ForEach(FaceLook.allCases) { look in
                    lookRow(look)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(entry.id)
    }

    private func lookRow(_ look: FaceLook) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            Text(verbatim: look.title)
                .font(theme.typography.caption)
                .fontWeight(.semibold)
                .foregroundStyle(theme.colors.textTertiary)
            // Every size whole, at its true size: one line when the four fit,
            // otherwise the three drawer sizes over the 160 pt tile.
            ViewThatFits(in: .horizontal) {
                tiles(Self.sizes, look: look)
                VStack(alignment: .leading, spacing: theme.spacing.s) {
                    tiles(Array(Self.sizes.dropLast()), look: look)
                    tiles(Array(Self.sizes.suffix(1)), look: look)
                }
            }
        }
    }

    private func tiles(_ sizes: [CGFloat], look: FaceLook) -> some View {
        HStack(alignment: .bottom, spacing: theme.spacing.m) {
            ForEach(sizes, id: \.self) { size in
                sizedTile(size, look: look)
            }
        }
        .fixedSize()
    }

    @ViewBuilder
    private func sizedTile(_ size: CGFloat, look: FaceLook) -> some View {
        if let descriptor {
            VStack(spacing: theme.spacing.xs) {
                HomeGameTile(
                    descriptor: descriptor,
                    tileFace: entry.tileFace,
                    tileSize: size,
                    showLabel: false,
                    theme: theme,
                    palette: look.palette,
                    action: {}
                )
                .fixedSize()
                Text(verbatim: "\(Int(size))")
                    .font(theme.typography.caption)
                    .monospacedDigit()
                    .foregroundStyle(theme.colors.textTertiary)
            }
        }
    }
}

#endif
