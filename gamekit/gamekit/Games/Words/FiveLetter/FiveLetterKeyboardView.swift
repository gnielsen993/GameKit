import SwiftUI
import DesignKit

struct FiveLetterKeyboardView: View {
    let theme: Theme
    let guesses: [FiveLetterGuess]
    let onLetter: (Character) -> Void
    let onDelete: () -> Void
    let onSubmit: () -> Void
    @Environment(\.settingsStore) private var settingsStore
    @State private var keyPressCount = 0

    private let rows = ["QWERTYUIOP", "ASDFGHJKL", "ZXCVBNM"]

    var body: some View {
        VStack(spacing: theme.spacing.xs) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: theme.spacing.xs) {
                    if row == "ZXCVBNM" {
                        actionButton(title: "Enter", action: onSubmit)
                    }
                    ForEach(Array(row), id: \.self) { letter in
                        letterButton(letter)
                    }
                    if row == "ZXCVBNM" {
                        iconButton(systemName: "delete.left", action: onDelete)
                    }
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, theme.spacing.m)
        .sensoryFeedback(
            .selection,
            trigger: settingsStore.hapticsEnabled ? keyPressCount : 0
        )
    }

    @ViewBuilder
    private func letterButton(_ letter: Character) -> some View {
        let mark = bestMark(letter)
        Button {
            onLetter(letter)
            keyPressCount += 1
        } label: {
            Text(String(letter))
                .font(theme.typography.body.weight(.semibold))
                .foregroundStyle(theme.colors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
        }
        .buttonStyle(.piece(
            theme: theme,
            role: .filled(keyFill(mark)),
            shape: .rounded(theme.radii.button)
        ))
        .accessibilityLabel(Text("Letter \(String(letter))"))
        .accessibilityValue(Text(mark?.rawValue ?? ""))
    }

    @ViewBuilder
    private func actionButton(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ViewThatFits(in: .horizontal) {
                Text(title).fixedSize()
                Image(systemName: "return")
            }
                .accessibilityLabel(Text(title))
                .font(theme.typography.caption.weight(.semibold))
                .foregroundStyle(theme.colors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
        }
        .buttonStyle(.piece(theme: theme, shape: .rounded(theme.radii.button)))
    }

    @ViewBuilder
    private func iconButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.body.weight(.semibold))
                .foregroundStyle(theme.colors.textPrimary)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
        }
        .buttonStyle(.piece(theme: theme, shape: .rounded(theme.radii.button)))
        .accessibilityLabel(Text("Delete"))
    }

    private func bestMark(_ letter: Character) -> FiveLetterMark? {
        var best: FiveLetterMark?
        for guess in guesses {
            let letters = Array(guess.word)
            for index in letters.indices where letters[index] == letter {
                let mark = guess.marks[index]
                if mark == .correct { return .correct }
                if mark == .present { best = .present }
                if best == nil { best = mark }
            }
        }
        return best
    }

    private func keyFill(_ best: FiveLetterMark?) -> Color {
        switch best {
        case .present: return theme.colors.warning.opacity(0.7)
        case .absent: return theme.colors.textTertiary.opacity(0.35)
        case .correct: return theme.colors.success.opacity(0.7)
        case nil: return theme.colors.surface
        }
    }
}
