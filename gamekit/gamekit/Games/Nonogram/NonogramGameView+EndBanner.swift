import SwiftUI

extension NonogramGameView {
    @ViewBuilder
    var endStateOverlay: some View {
        if !bannerDismissed {
            NonogramEndStateCard(
                theme: theme, state: viewModel.state, elapsed: viewModel.frozenElapsed,
                puzzleTitle: viewModel.currentPuzzle?.title ?? "", assists: viewModel.assistsUsed,
                onPrimary: {
                    switch viewModel.state {
                    case .won: viewModel.newPuzzle()
                    case .practiceComplete: viewModel.restart()
                    case .gameOver: viewModel.keepSolving()
                    default: break
                    }
                },
                onSecondary: {
                    if viewModel.state == .gameOver { viewModel.restart() }
                    else { showDifficultyPicker = true }
                },
                onInspect: { bannerDismissed = true }
            )
        }
    }
}
