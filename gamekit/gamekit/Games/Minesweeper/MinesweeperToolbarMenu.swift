import SwiftUI
import DesignKit

extension MinesweeperGameView {
    // Share the result card's picker. Hints remain in the lightbulb and
    // the safe-square action remains in the hint card.
    var difficultyButton: some View {
        Button {
            showDifficultyPicker = true
        } label: {
            Image(systemName: "slider.horizontal.3")
                .foregroundStyle(theme.colors.textPrimary)
        }
        .accessibilityLabel(Text("Difficulty"))
        .accessibilityValue(Text(difficultyDisplayName(viewModel.difficulty)))
    }
}
