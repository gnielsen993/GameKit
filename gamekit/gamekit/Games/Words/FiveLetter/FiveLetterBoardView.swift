import SwiftUI
import DesignKit

struct FiveLetterBoardView: View {
    let theme: Theme
    let guesses: [FiveLetterGuess]
    let currentGuess: String
    /// Local presentation state owned by the validator. An accepted row gets
    /// an ordered reveal; a rejected row remains editable and visibly marked.
    var evaluatingRow: Int?
    var rejectedRow: Int?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.settingsStore) private var settingsStore

    /// DESIGN.md §10.2 gate — reveal stagger and typing pop hard-cut to
    /// instant when off. Rejections retain their reason in the message line;
    /// a row never shakes because it remains editable.
    private var animated: Bool { settingsStore.animationsEnabled && !reduceMotion }

    var body: some View {
        VStack(spacing: theme.spacing.xs) {
            ForEach(0..<6, id: \.self) { row in
                HStack(spacing: theme.spacing.xs) {
                    ForEach(0..<5, id: \.self) { column in
                        FiveLetterTileView(
                            theme: theme,
                            content: tileContent(row: row, column: column),
                            column: column,
                            evaluationTrigger: guesses.count,
                            isEvaluatingRow: row == evaluatingRow,
                            animated: animated
                        )
                    }
                }
                .overlay(alignment: .topTrailing) {
                    if row == rejectedRow {
                        Image(systemName: "exclamationmark.circle.fill")
                            .font(theme.typography.caption.weight(.bold))
                            .foregroundStyle(theme.colors.danger)
                            .padding(theme.spacing.xs)
                            .accessibilityHidden(true)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, theme.spacing.m)
        .layoutPriority(1)
    }

    private func tileContent(row: Int, column: Int) -> FiveLetterTileContent {
        if row < guesses.count {
            let guess = guesses[row]
            let letters = Array(guess.word)
            let mark = guess.marks.indices.contains(column) ? guess.marks[column] : .absent
            return FiveLetterTileContent(
                letter: letters.indices.contains(column) ? String(letters[column]) : "",
                fill: fill(for: mark),
                stroke: fill(for: mark),
                textColor: theme.colors.background,
                mark: mark,
                accessibility: "\(letters.indices.contains(column) ? String(letters[column]) : "blank"), \(mark.rawValue)"
            )
        }

        let currentLetters = Array(currentGuess)
        let letter = row == guesses.count && currentLetters.indices.contains(column)
            ? String(currentLetters[column])
            : ""
        let rejected = row == rejectedRow
        return FiveLetterTileContent(
            letter: letter,
            fill: theme.colors.surface,
            stroke: rejected ? theme.colors.danger : (letter.isEmpty ? theme.colors.border : theme.colors.accentPrimary),
            textColor: theme.colors.textPrimary,
            accessibility: rejected
                ? "Rejected, \(letter.isEmpty ? "empty letter" : "letter \(letter)")"
                : (letter.isEmpty ? "Empty letter" : "Letter \(letter)")
        )
    }

    private func fill(for mark: FiveLetterMark) -> Color {
        switch mark {
        case .correct: return theme.colors.success
        case .present: return theme.colors.warning
        case .absent: return theme.colors.textTertiary
        }
    }
}

struct FiveLetterTileContent {
    let letter: String
    let fill: Color
    let stroke: Color
    let textColor: Color
    var mark: FiveLetterMark? = nil
    let accessibility: String
}

/// Single board tile. Owns two motion behaviors (DESIGN.md §10.2):
///  - typing pop: a letter landing in the current row jolts to 1.12× and
///    springs back (keyframe, trigger-driven so rapid typing never coalesces)
///  - reveal stagger: when a guess is submitted, mark colors sweep across
///    the row left-to-right (60ms per column)
struct FiveLetterTileView: View {
    let theme: Theme
    let content: FiveLetterTileContent
    let column: Int
    let evaluationTrigger: Int
    let isEvaluatingRow: Bool
    let animated: Bool

    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiate
    @State private var typePopCount = 0

    var body: some View {
        Text(content.letter)
            .font(theme.typography.title.weight(.bold))
            .foregroundStyle(content.textColor)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .frame(maxWidth: 54, maxHeight: 54)
            .aspectRatio(1, contentMode: .fit)
            .background(content.fill)
            .clipShape(RoundedRectangle(cornerRadius: theme.radii.button, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: theme.radii.button, style: .continuous)
                    .stroke(content.stroke, lineWidth: 1)
            )
            .overlay(alignment: .bottomTrailing) {
                if differentiate, let mark = content.mark {
                    Image(systemName: mark == .correct ? "checkmark" : mark == .present ? "arrow.left.arrow.right" : "xmark")
                        .font(theme.typography.caption.weight(.bold))
                        .dynamicTypeSize(...DynamicTypeSize.medium)
                        .foregroundStyle(content.textColor)
                        .accessibilityHidden(true)
                }
            }
            .chipShadow()
            .animation(
                animated && isEvaluatingRow
                    ? .easeInOut(duration: theme.motion.normal).delay(Double(column) * 0.06)
                    : nil,
                value: evaluationTrigger
            )
            .keyframeAnimator(initialValue: 1.0, trigger: typePopCount) { view, scale in
                view.scaleEffect(scale)
            } keyframes: { _ in
                KeyframeTrack {
                    CubicKeyframe(1.12, duration: 0.07)
                    SpringKeyframe(1.0, duration: 0.22, spring: Spring(response: 0.2, dampingRatio: 0.65))
                }
            }
            .onChange(of: content.letter) { oldValue, newValue in
                guard animated, oldValue.isEmpty, !newValue.isEmpty else { return }
                typePopCount += 1
            }
            .accessibilityLabel(Text(content.accessibility))
    }
}
