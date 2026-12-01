#if DEBUG
//
//  SettingsFaceLookSection.swift
//  gamekit
//
//  DEBUG-only face look picker (Phase 19.2). Compiled out of Release. The
//  preview row draws four real drawer tiles at the drawer's 78 pt size with
//  the selected look, so the change shows in place without leaving Settings;
//  the drawer picks the look up again when Settings closes. Removed with
//  FaceLookTuning.swift once the device pick is made.
//

import SwiftUI
import DesignKit

struct SettingsFaceLookSection: View {
    let theme: Theme

    @AppStorage(FaceLook.defaultsKey) private var lookRaw: String = FaceLook.color.rawValue

    /// The drawer's closed-grid tile size.
    private static let tileSize: CGFloat = 78
    private static let previewKinds: [GameKind] = [.sudoku, .minesweeper, .klondike, .fiveLetter]

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.l) {
            settingsSectionHeader(theme: theme, "DEBUG · FACE LOOK")
            DKCard(theme: theme) {
                VStack(alignment: .leading, spacing: theme.spacing.m) {
                    Picker(selection: $lookRaw) {
                        ForEach(FaceLook.allCases) { look in
                            Text(verbatim: look.title).tag(look.rawValue)
                        }
                    } label: {
                        Text(verbatim: "Face look")
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("settings.debug.faceLook")

                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .top, spacing: theme.spacing.s) { tiles }
                        Grid(horizontalSpacing: theme.spacing.s, verticalSpacing: theme.spacing.s) {
                            GridRow { tiles(Array(Self.previewKinds.prefix(2))) }
                            GridRow { tiles(Array(Self.previewKinds.suffix(2))) }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    // Decoration: the drawer's own tiles keep these names.
                    .accessibilityHidden(true)
                }
            }
        }
    }

    private var tiles: some View { tiles(Self.previewKinds) }

    private func tiles(_ kinds: [GameKind]) -> some View {
        let palette = FacePalette.resolved(lookRaw: lookRaw)
        return ForEach(kinds, id: \.self) { kind in
            if let descriptor = GameDescriptor.all.first(where: { $0.kind == kind }) {
                HomeGameTile(
                    descriptor: descriptor,
                    tileFace: TileFace(face: kind.faceScript.opening, isSaved: false),
                    tileSize: Self.tileSize,
                    showLabel: false,
                    theme: theme,
                    palette: palette,
                    action: {}
                )
            }
        }
    }
}

#endif
