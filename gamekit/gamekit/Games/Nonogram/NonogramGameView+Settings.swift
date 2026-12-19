import SwiftUI
import DesignKit

extension NonogramGameView {
    var settingsButton: some View {
        Button {
            showGameSettings = true
        } label: {
            Image(systemName: "slider.horizontal.3")
                .font(theme.typography.headline)
                .foregroundStyle(theme.colors.textPrimary)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(Text("Game settings"))
    }

    var settingsActions: [GameDrawerDialogAction] {
        let modes = NonogramGameMode.allCases.map { mode in
            setting(
                mode == .free ? String(localized: "Free") : String(localized: "Lives  -  3 strikes"),
                section: mode == NonogramGameMode.allCases.first ? String(localized: "Mode") : nil,
                selected: mode == viewModel.gameMode, change: .mode(mode)
            )
        }
        let sizes = NonogramDifficulty.allCases.map { size in
            setting(
                difficultyDisplayName(size),
                section: size == NonogramDifficulty.allCases.first ? String(localized: "Size") : nil,
                selected: size == viewModel.difficulty, change: .size(size)
            )
        }
        return modes + sizes + [
            GameDrawerDialogAction(title: String(localized: "Cancel"), style: .quiet) {
                showGameSettings = false
            }
        ]
    }

    private func setting(_ title: String, section: String?, selected: Bool, change: PuzzleChange) -> GameDrawerDialogAction {
        GameDrawerDialogAction(title: title, style: selected ? .primary : .secondary,
                               sectionTitle: section, isSelected: selected) {
            showGameSettings = false
            requestChange(change)
        }
    }
}
