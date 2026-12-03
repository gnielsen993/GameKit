#if DEBUG
//
//  SettingsHomeArrangementSection.swift
//  gamekit
//
//  DEBUG-only choice of Home's arrangement and of the data it draws (Phase
//  20, plan 11). Writes `gamekit.debug.homeArrangement` and
//  `gamekit.debug.homeFixtureState`; Home and the root reread both when
//  Settings closes. A fixture state draws Home from its own suite and opens
//  nothing; Library keeps the real saves. Compiled out of Release; 20-13
//  deletes it with the arrangements once the pick is recorded.
//

import SwiftUI
import DesignKit

struct SettingsHomeArrangementSection: View {
    let theme: Theme

    @AppStorage(HomeArrangement.key) private var arrangementRaw: String = HomeArrangement.stacked.rawValue
    @AppStorage(HomeFixtures.stateKey) private var stateRaw: String = HomeFixtures.State.real.rawValue

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.l) {
            settingsSectionHeader(theme: theme, "DEBUG · HOME ARRANGEMENT")
            DKCard(theme: theme) {
                VStack(alignment: .leading, spacing: theme.spacing.m) {
                    Picker(selection: $arrangementRaw) {
                        ForEach(HomeArrangement.allCases) { arrangement in
                            Text(verbatim: arrangement.title).tag(arrangement.rawValue)
                        }
                    } label: {
                        Text(verbatim: "Arrangement")
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("settings.debug.homeArrangement")

                    Picker(selection: $stateRaw) {
                        ForEach(HomeFixtures.State.allCases, id: \.self) { state in
                            Text(verbatim: state.title).tag(state.rawValue)
                        }
                    } label: {
                        Text(verbatim: "Data")
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("settings.debug.homeFixtureState")

                    Text(verbatim: "Applies when Settings closes. Fixture data never touches your saves, and its taps do nothing.")
                        .font(theme.typography.caption)
                        .foregroundStyle(theme.colors.textSecondary)
                }
            }
        }
    }
}

#endif
