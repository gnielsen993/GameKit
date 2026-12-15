import SwiftUI
import DesignKit

struct NonogramEndStateCard: View {
    let theme: Theme
    let state: NonogramGameState
    let elapsed: TimeInterval
    let puzzleTitle: String
    let assists: Int
    let onPrimary: () -> Void
    let onSecondary: () -> Void
    let onInspect: () -> Void

    var body: some View {
        PieceResultCard(
            theme: theme, identifier: "nonogram.endCard",
            outcome: PlayOutcome.nonogram(state) ?? .practice,
            elapsed: state == .practiceComplete ? nil : elapsed,
            detail: detail,
            primary: state == .won ? String(localized: "New puzzle")
                : state == .gameOver ? String(localized: "Keep solving") : String(localized: "Retry this puzzle"),
            onPrimary: onPrimary,
            secondary: state == .gameOver ? String(localized: "Retry this puzzle") : String(localized: "Change size"),
            onSecondary: onSecondary,
            onInspect: onInspect
        )
    }

    private var detail: String {
        if state == .practiceComplete { return String(localized: "Your ranked run ended when the hearts ran out.") }
        if state == .gameOver { return String(localized: "Keep solving in practice.") }
        guard assists > 0 else { return puzzleTitle }
        let note = assists == 1 ? String(localized: "Solved with 1 hint")
            : String(format: String(localized: "Solved with %d hints"), assists)
        return [puzzleTitle, note].filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

extension PlayOutcome {
    static func nonogram(_ state: NonogramGameState) -> Self? {
        switch state {
        case .won: .solved
        case .practiceComplete: .practice
        case .gameOver: .outOfLives
        default: nil
        }
    }
}
