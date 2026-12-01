#if DEBUG
//
//  SettingsFaceGallerySection.swift
//  gamekit
//
//  DEBUG-only link from Settings to the face gallery (Phase 19.2, plan 07).
//  Compiled out of Release, so Settings stays its four shipping sections.
//  Removed with the look switch once the device review is done.
//

import SwiftUI
import DesignKit

struct SettingsFaceGallerySection: View {
    let theme: Theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.l) {
            settingsSectionHeader(theme: theme, "DEBUG · FACE GALLERY")
            DKCard(theme: theme) {
                NavigationLink(destination: FaceGalleryView()) {
                    settingsNavRow(theme: theme, title: "Face gallery")
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#endif
