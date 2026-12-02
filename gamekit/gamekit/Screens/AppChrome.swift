//
//  AppChrome.swift
//  gamekit
//
//  The chrome at the top of both tabs (Phase 20, D-14): the Video Mode
//  button at the leading edge and the profile menu (Stats, Settings) at the
//  trailing edge, identical on Home and Library. Neither is a tab.
//
//  The modifier only places the controls; it owns no sheet. Every sheet the
//  controls open is presented once, by RootTabView, so the two live tabs can
//  never present the same sheet twice.
//

import SwiftUI
import DesignKit

private struct AppChrome: ViewModifier {
    let theme: Theme
    let onVideoMode: () -> Void
    let onStats: () -> Void
    let onSettings: () -> Void

    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    HomeVideoModeButton(theme: theme, action: onVideoMode)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    profileMenu
                }
            }
    }

    private var profileMenu: some View {
        Menu {
            Button(action: onStats) {
                Label(String(localized: "Stats"), systemImage: "chart.bar")
            }
            Button(action: onSettings) {
                Label(String(localized: "Settings"), systemImage: "gearshape")
            }
        } label: {
            Image(systemName: "person.crop.circle")
                .font(.system(size: 22))
                .foregroundStyle(theme.colors.textPrimary)
        }
        .accessibilityLabel(Text("Profile"))
    }
}

extension View {
    /// The shared top chrome of a root tab: Video Mode leading, the profile
    /// menu (Stats, Settings) trailing. The closures hand each request to
    /// the root's one sheet owner.
    func appChrome(
        theme: Theme,
        onVideoMode: @escaping () -> Void,
        onStats: @escaping () -> Void,
        onSettings: @escaping () -> Void
    ) -> some View {
        modifier(AppChrome(
            theme: theme,
            onVideoMode: onVideoMode,
            onStats: onStats,
            onSettings: onSettings
        ))
    }
}
