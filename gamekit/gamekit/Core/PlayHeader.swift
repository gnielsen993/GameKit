import SwiftUI
import DesignKit

/// Ordinary play keeps navigation, progress and time on the board's surface.
struct PlayHeader<Progress: View>: View {
    let theme: Theme
    let timerAnchor: Date?
    let pausedElapsed: TimeInterval
    var restartLabel: LocalizedStringKey = "Restart game"
    let restart: () -> Void
    @ViewBuilder let progress: () -> Progress
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack(spacing: theme.spacing.s) {
            PlayButton(theme: theme, symbol: "chevron.backward", label: "Back") { dismiss() }
            Spacer(minLength: 0)
            progress()
            Spacer(minLength: 0)
            VideoModeTimerChip(theme: theme, timerAnchor: timerAnchor, pausedElapsed: pausedElapsed)
            Spacer(minLength: 0)
            PlayButton(theme: theme, symbol: "arrow.counterclockwise", label: restartLabel, action: restart)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, theme.spacing.m)
        .padding(.top, theme.spacing.s)
    }
}

struct PlayButton: View {
    let theme: Theme
    let symbol: String
    let label: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(theme.typography.headline)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .foregroundStyle(theme.colors.textPrimary)
                .frame(width: 44, height: 44)
        }
        .buttonStyle(.piece(theme: theme, shape: .circle))
        .accessibilityLabel(Text(label))
    }
}
