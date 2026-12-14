//
//  MinesweeperEndStateCard.swift
//  gamekit
//
//  Centered terminal piece surface shared by every Minesweeper layout.
//
//  Phase 3 invariants (per D-01..D-04, UI-SPEC §Copywriting):
//    - Win leads with the frozen time and only names a best time when the
//      persistence boundary reports one; loss leads with its cause.
//    - Primary and secondary actions are raised pieces; View board remains a
//      quiet text action so it does not compete with the next move.
//    - No tap-to-dismiss on the backdrop. The card owns content only.
//

import SwiftUI
import DesignKit

struct MinesweeperEndStateCard: View {
    let theme: Theme
    let outcome: GameOutcome                // .win or .loss (defined in MinesweeperViewModel.swift, Plan 02)
    let elapsed: TimeInterval
    let lossContext: LossContext?
    /// The persistence boundary, not the view, decides whether this was a new best.
    var record: RecordResult? = nil
    let onPrimary: () -> Void
    let onBack: () -> Void
    let onChangeDifficulty: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        DKCard(theme: theme) {
            ViewThatFits(in: .vertical) {
                cardContent
                ScrollView { cardContent }
                    .scrollBounceBehavior(.basedOnSize)
            }
        }
        .padding(.horizontal, theme.spacing.xl)
        .padding(.vertical, theme.spacing.m)
    }

    private var cardContent: some View {
        VStack(spacing: theme.spacing.l) {
            VStack(spacing: theme.spacing.xs) {
                Text(outcomeTitleKey)
                    .font(theme.typography.titleLarge)
                    .foregroundStyle(theme.colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text(subtitle)
                    .font(theme.typography.body)
                    .foregroundStyle(theme.colors.textSecondary)
                    .multilineTextAlignment(.center)
            }

            timeBlock

            VStack(spacing: theme.spacing.s) {
                PieceCTAButton(
                    primaryButtonLabel,
                    theme: theme,
                    identifier: "minesweeper.endCard.primary",
                    action: onPrimary
                )
                PieceCTAButton(
                    String(localized: "Back"),
                    theme: theme,
                    prominence: .secondary,
                    identifier: "minesweeper.endCard.secondary",
                    action: onBack
                )
                PieceCTAButton(
                    String(localized: "Change difficulty"),
                    theme: theme,
                    prominence: .secondary,
                    identifier: "minesweeper.endCard.difficulty",
                    action: onChangeDifficulty
                )
                viewBoardButton
            }
        }
        .padding(theme.spacing.l)
    }

    // MARK: - Localized title (D-03 part 1)

    private var outcomeTitleKey: LocalizedStringKey {
        switch outcome {
        case .win:  return "Cleared"
        case .loss: return "Mine hit"
        }
    }

    private var subtitle: String {
        guard outcome == .loss, let lossContext else {
            return String(localized: "Minesweeper")
        }
        let remaining = lossContext.safeCellsRemaining
        return remaining == 1
            ? String(localized: "1 safe cell left")
            : String(format: String(localized: "%d safe cells left"), remaining)
    }

    private var primaryButtonLabel: String {
        outcome == .win
            ? String(localized: "New board")
            : String(localized: "Try this board again")
    }

    // MARK: - Elapsed format (mirrors HeaderBar's format — duplicate intentional;
    //                        per CLAUDE.md §4 a 2-call-site duplicate within one
    //                        game is below the DesignKit-promotion bar)

    private func formatElapsed(_ t: TimeInterval) -> String {
        let total = max(0, Int(t))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, s) }
        return String(format: "%d:%02d", m, s)
    }

    @ViewBuilder
    private var timeBlock: some View {
        if outcome == .win {
            VStack(spacing: theme.spacing.s) {
                Text(formatElapsed(elapsed))
                    .font(theme.typography.monoNumber)
                    .foregroundStyle(theme.colors.textPrimary)
                    .monospacedDigit()
                    .accessibilityIdentifier("minesweeper.endCard.time")
                if record?.setBestTime == true {
                    Text(String(localized: "Your best time"))
                        .font(RoundedType.font(.caption, weight: .bold))
                        .foregroundStyle(theme.colors.accentPrimary)
                        .padding(.horizontal, theme.spacing.m)
                        .padding(.vertical, theme.spacing.xs)
                        .background(Capsule().fill(theme.colors.accentPrimary.opacity(0.14)))
                        .accessibilityIdentifier("minesweeper.endCard.bestBadge")
                }
            }
        }
    }

    private var viewBoardButton: some View {
        Button(action: onDismiss) {
            Text(String(localized: "View board"))
                .font(theme.typography.body)
                .foregroundStyle(theme.colors.textSecondary)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("minesweeper.endCard.viewBoard")
    }

    // MARK: - Overlay-level a11y (D-20 — baked at view creation)

}
