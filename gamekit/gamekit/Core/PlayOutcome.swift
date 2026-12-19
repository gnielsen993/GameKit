import SwiftUI
import DesignKit

/// The same symbol and wording stay with the result as the board gives
/// way to the card. The cue occupies the space vacated by play controls.
enum PlayOutcome: Equatable {
    case cleared, mineHit, solved, missed, gridComplete, timeUp, outOfLives, practice, crossword

    var title: String {
        switch self {
        case .cleared: String(localized: "Cleared")
        case .mineHit: String(localized: "Mine hit")
        case .solved: String(localized: "Solved")
        case .gridComplete: String(localized: "Grid complete")
        case .timeUp: String(localized: "Time’s up")
        case .missed: String(localized: "Not solved")
        case .outOfLives: String(localized: "Out of lives")
        case .practice: String(localized: "Finished in practice")
        case .crossword: String(localized: "Crossword complete")
        }
    }

    private var symbol: String {
        switch self {
        case .mineHit: "burst.fill"
        case .missed: "xmark.circle.fill"
        case .outOfLives: "heart.slash.fill"
        case .practice: "checkmark.circle"
        default: "checkmark.circle.fill"
        }
    }

    func heading(theme: Theme, compact: Bool = false) -> some View {
        HStack(spacing: theme.spacing.s) {
            Image(systemName: symbol)
                .foregroundStyle(self == .practice ? theme.colors.accentPrimary :
                    (self == .mineHit || self == .missed || self == .outOfLives ? theme.colors.danger : theme.colors.success))
                .accessibilityHidden(true)
            Text(title)
                .foregroundStyle(theme.colors.textPrimary)
                .multilineTextAlignment(.center)
        }
        .font(compact ? theme.typography.headline : theme.typography.titleLarge)
        .minimumScaleFactor(0.75)
    }
}

extension View {
    /// Preserve board geometry while the last move settles.
    func playOutcome(_ outcome: PlayOutcome?, theme: Theme, covered: Bool) -> some View {
        opacity(outcome == nil ? 1 : 0)
            .accessibilityHidden(outcome != nil)
            .allowsHitTesting(outcome == nil)
            .overlay {
                if let outcome, !covered {
                    outcome.heading(theme: theme, compact: true)
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        .transition(.opacity.combined(with: .scale(scale: 0.94)))
                }
            }
            .feedbackAnimation(.easeOut(duration: theme.motion.fast), value: outcome)
    }
}
