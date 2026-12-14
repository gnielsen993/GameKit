import SwiftUI
import DesignKit

/// One local response for a move, even when several lines finish together.
/// Coordinates are in the board's own space. The host replaces the overlay
/// with each new event, cancelling the previous task.
struct BoardProgressTrace: View {
    let theme: Theme
    let origin: CGPoint
    let ends: [CGPoint]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.settingsStore) private var settings
    @State private var extended = false
    @State private var finished = false

    var body: some View {
        if settings.animationsEnabled && !reduceMotion && !finished {
            ZStack {
                ForEach(ends.indices, id: \.self) { index in
                    Path { path in
                        path.move(to: origin)
                        path.addLine(to: ends[index])
                    }
                    .trim(from: 0, to: extended ? 1 : 0)
                    .stroke(theme.colors.accentPrimary, lineWidth: theme.spacing.xs)
                }
                Circle().fill(theme.colors.accentPrimary)
                    .frame(width: theme.spacing.s, height: theme.spacing.s)
                    .position(origin)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .feedbackAnimation(.easeOut(duration: theme.motion.normal), value: extended)
            .task {
                extended = true
                try? await Task.sleep(for: .seconds(theme.motion.normal + theme.motion.fast))
                guard !Task.isCancelled else { return }
                finished = true
            }
        }
    }
}
