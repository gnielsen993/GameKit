import SwiftUI
import DesignKit

extension MinesweeperGameView {
    var boardOutcome: PlayOutcome? {
        viewModel.terminalOutcome.map { $0 == .win ? .cleared : .mineHit }
    }

    var playHeader: some View {
        HStack(spacing: theme.spacing.s) {
            control("chevron.backward", label: "Back") { dismiss() }
            Spacer(minLength: 0)
            MinesRemainingChip(theme: theme, minesRemaining: viewModel.minesRemaining)
            Spacer(minLength: 0)
            VideoModeTimerChip(theme: theme, timerAnchor: viewModel.timerAnchor,
                               pausedElapsed: viewModel.pausedElapsed)
            Spacer(minLength: 0)
            control("arrow.counterclockwise", label: "Restart game") {
                viewModel.requestDifficultyChange(viewModel.difficulty, restartCurrent: true)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, theme.spacing.m)
        .padding(.top, theme.spacing.s)
    }

    var playControls: some View {
        HStack(spacing: theme.spacing.s) {
            control("lightbulb", label: "Show a Minesweeper hint") { viewModel.requestHint() }
                .accessibilityHint(Text("Assisted wins count, but do not set records"))
                .opacity(assistIsAvailable ? 1 : 0)
                .disabled(!assistIsAvailable)
                .accessibilityHidden(!assistIsAvailable)
            Spacer(minLength: 0)
            ViewThatFits(in: .horizontal) {
                modeSelector(compact: false).fixedSize()
                modeSelector(compact: true)
            }
            Spacer(minLength: 0)
            control("slider.horizontal.3", label: "Difficulty") { showDifficultyPicker = true }
                .accessibilityValue(Text(difficultyDisplayName(viewModel.difficulty)))
        }
        .padding(.horizontal, theme.spacing.m)
        .padding(.bottom, theme.spacing.m)
    }

    private func control(_ symbol: String, label: LocalizedStringKey,
                         action: @escaping () -> Void) -> some View {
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

    func modeSelector(compact: Bool) -> some View {
        MinesweeperModePill(
            theme: theme,
            mode: viewModel.interactionMode,
            onSelect: { viewModel.setInteractionMode($0) },
            compact: compact
        )
        .opacity(viewModel.terminalOutcome == nil ? 1 : 0)
        .allowsHitTesting(viewModel.terminalOutcome == nil)
        .sensoryFeedback(
            .impact(weight: .light),
            trigger: settingsStore.hapticsEnabled ? viewModel.modeToggleCount : 0
        )
    }
}
