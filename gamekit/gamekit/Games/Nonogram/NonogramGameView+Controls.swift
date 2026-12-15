import SwiftUI
import DesignKit

extension NonogramGameView {
    enum PuzzleChange: Equatable {
        case restart
        case size(NonogramDifficulty)
        case mode(NonogramGameMode)
    }

    func requestChange(_ change: PuzzleChange) {
        guard change != .size(viewModel.difficulty), change != .mode(viewModel.gameMode) else { return }
        if viewModel.state == .playing || isPractice {
            pendingChange = change
        } else {
            apply(change)
        }
    }

    private func apply(_ change: PuzzleChange) {
        switch change {
        case .restart: viewModel.restart()
        case .size(let size): viewModel.setDifficulty(size)
        case .mode(let mode): viewModel.setGameMode(mode)
        }
    }

    var changeActions: [GameDrawerDialogAction] {
        [
            GameDrawerDialogAction(title: String(localized: "Keep playing"), style: .primary) {
                pendingChange = nil
            },
            GameDrawerDialogAction(
                title: pendingChange == .restart ? String(localized: "Restart") : String(localized: "New puzzle"),
                style: .destructive
            ) {
                guard let change = pendingChange else { return }
                pendingChange = nil
                apply(change)
            }
        ]
    }

    var playHeader: some View {
        PlayHeader(theme: theme, timerAnchor: viewModel.timerAnchor,
                   pausedElapsed: viewModel.pausedElapsed, restart: { requestChange(.restart) }) {
            if viewModel.gameMode == .lives {
                NonogramLivesChip(theme: theme, remaining: viewModel.livesRemaining, isPractice: isPractice)
            } else {
                NonogramSizeChip(theme: theme, sizeLabel: "\(viewModel.difficulty.size) × \(viewModel.difficulty.size)")
            }
        }
    }

    var playControls: some View {
        let hintAvailable = settingsStore.assistsEnabled && isInteractive
        return HStack(spacing: theme.spacing.s) {
            PlayButton(theme: theme, symbol: "lightbulb", label: "Show a Nonogram hint") {
                viewModel.requestTalkthrough()
            }
            .accessibilityHint(Text("Assisted wins count, but do not set records"))
            .opacity(hintAvailable ? 1 : 0)
            .disabled(!hintAvailable)
            .accessibilityHidden(!hintAvailable)
            Spacer(minLength: 0)
            ViewThatFits(in: .horizontal) {
                picker(compact: false).fixedSize()
                picker(compact: true)
            }
            .playOutcome(PlayOutcome.nonogram(viewModel.state), theme: theme, covered: endCardVisible && !bannerDismissed)
            Spacer(minLength: 0)
            NonogramToolbarMenu(
                theme: theme,
                currentDifficulty: viewModel.difficulty,
                currentGameMode: viewModel.gameMode,
                onSelectDifficulty: { requestChange(.size($0)) },
                onSelectGameMode: { requestChange(.mode($0)) }
            )
            .buttonStyle(.piece(theme: theme, shape: .circle))
        }
        .padding(.horizontal, theme.spacing.m)
    }

    private func picker(compact: Bool) -> some View {
        NonogramModePill(theme: theme, mode: viewModel.interactionMode, isInteractive: isInteractive,
                         onSelect: { viewModel.setInteractionMode($0) }, compact: compact)
    }
}
