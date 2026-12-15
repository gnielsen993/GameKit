import SwiftUI
import DesignKit

/// A centered result with one next move. Each game owns eligibility and copy.
struct PieceResultCard: View {
    let theme: Theme
    let identifier: String
    let outcome: PlayOutcome
    let elapsed: TimeInterval?
    let detail: String
    let primary: String
    let onPrimary: () -> Void
    let secondary: String
    let onSecondary: () -> Void
    var onInspect: (() -> Void)? = nil

    var body: some View {
        ZStack {
            Rectangle()
                .fill(theme.colors.background.opacity(0.85))
                .ignoresSafeArea()
                .accessibilityHidden(true)
            DKCard(theme: theme) {
                ViewThatFits(in: .vertical) {
                    content.fixedSize(horizontal: false, vertical: true)
                    ScrollView { content }
                }
            }
            .padding(.horizontal, theme.spacing.xl)
            .padding(.vertical, theme.spacing.m)
        }
        .accessibilityAddTraits(.isModal)
    }

    private var content: some View {
        VStack(spacing: theme.spacing.m) {
            if outcome == .outOfLives { outcome.heading(theme: theme) }
            if let elapsed {
                let seconds = max(0, Int(elapsed))
                Text(String(format: "%d:%02d", seconds / 60, seconds % 60))
                    .font(theme.typography.monoNumber)
                    .monospacedDigit()
            }
            if outcome != .outOfLives { outcome.heading(theme: theme) }
            if !detail.isEmpty {
                Text(detail).font(theme.typography.body).foregroundStyle(theme.colors.textSecondary)
            }
            PieceCTAButton(primary, theme: theme, identifier: identifier + ".primary", action: onPrimary)
            PieceCTAButton(secondary, theme: theme, prominence: .secondary,
                           identifier: identifier + ".secondary", action: onSecondary)
            if let onInspect {
                Button("View board", action: onInspect)
                    .foregroundStyle(theme.colors.textPrimary)
                    .padding(.vertical, theme.spacing.s)
            }
        }
        .foregroundStyle(theme.colors.textPrimary)
        .multilineTextAlignment(.center)
    }
}
