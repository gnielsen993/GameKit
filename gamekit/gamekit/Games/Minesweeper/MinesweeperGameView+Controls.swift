import SwiftUI
import DesignKit

extension MinesweeperGameView {
    var boardOutcome: PlayOutcome? {
        viewModel.terminalOutcome.map { $0 == .win ? .cleared : .mineHit }
    }

    var playHeader: some View {
        PlayHeader(theme: theme, timerAnchor: viewModel.timerAnchor,
                   pausedElapsed: viewModel.pausedElapsed, restart: {
            viewModel.requestDifficultyChange(viewModel.difficulty, restartCurrent: true)
        }) {
            MinesRemainingChip(theme: theme, minesRemaining: viewModel.minesRemaining)
        }
    }

    var playControls: some View {
        HStack(spacing: theme.spacing.s) {
            PlayButton(theme: theme, symbol: "lightbulb", label: "Show a Minesweeper hint") { viewModel.requestHint() }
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
            PlayButton(theme: theme, symbol: "slider.horizontal.3", label: "Difficulty") { showDifficultyPicker = true }
                .accessibilityValue(Text(difficultyDisplayName(viewModel.difficulty)))
        }
        .padding(.horizontal, theme.spacing.m)
        .padding(.bottom, theme.spacing.m)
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
