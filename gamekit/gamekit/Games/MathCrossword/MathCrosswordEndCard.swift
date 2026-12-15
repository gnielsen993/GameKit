import SwiftUI
import DesignKit

struct MathCrosswordEndCard: View {
    let theme: Theme
    let difficulty: MathCrosswordDifficulty
    let elapsed: TimeInterval
    let assistsUsed: Int
    let onNewPuzzle: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        PieceResultCard(
            theme: theme, identifier: "mathCrossword.endCard",
            title: String(localized: "Crossword complete"), elapsed: elapsed, detail: subtitle,
            primary: String(localized: "New puzzle"), onPrimary: onNewPuzzle,
            secondary: String(localized: "View board"), onSecondary: onDismiss
        )
    }

    private var subtitle: String {
        let base = difficulty.displayName
        guard assistsUsed > 0 else { return base }
        return "\(base) · solved with \(assistsUsed) \(assistsUsed == 1 ? "hint" : "hints")"
    }
}
