//
//  SudokuNumberPad.swift
//  gamekit
//
//  9-digit number pad. Each digit shows a remaining-count badge
//  (9 minus how many times that digit is already placed). When a digit's
//  remaining count reaches 0, the button greys out and disables.
//
//  Erase lives in SudokuGameView alongside the mode pill so the 9 digits
//  span the full pad width without an off-center 10th button.
//

import SwiftUI
import DesignKit

struct SudokuNumberPad: View {
    let viewModel: SudokuViewModel
    let theme: Theme
    /// `.regular` off-path; Video Mode passes `.compact` (DESIGN.md §3.8).
    var size: PieceSize = .regular
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.settingsStore) private var settingsStore
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var pulsing: Set<Int> = []

    /// At accessibility text sizes a digit and its remaining count shrink to
    /// fit their key, never below this share of their size: 0.4 of the
    /// largest title2 is the default-size digit, which fits every key the pad
    /// has. At standard sizes the factor is exactly 1 (DESIGN.md §4).
    private static let accessibilityScaleFloor: CGFloat = 0.4

    private var motion: Bool { settingsStore.animationsEnabled && !reduceMotion }

    var body: some View {
        HStack(spacing: theme.spacing.xs) {
            ForEach(1...9, id: \.self) { digit in
                digitButton(digit)
            }
        }
        .padding(.horizontal, theme.spacing.m)
        .onChange(of: viewModel.justCompletedDigit) { _, newDigit in
            guard let d = newDigit else { return }
            pulsing.insert(d)
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(350))
                pulsing.remove(d)
            }
        }
    }

    private func digitButton(_ digit: Int) -> some View {
        let remaining = viewModel.remainingPerDigit[digit] ?? 0
        let isExhausted = remaining == 0
        let isSelected = viewModel.selectedCell?.value == digit
        return Button {
            viewModel.place(value: digit)
        } label: {
            VStack(spacing: 2) {
                Text("\(digit)")
                    .font(RoundedType.font(.title2, weight: .bold))
                    .foregroundStyle(isExhausted
                        ? theme.colors.textSecondary
                        : isSelected
                            ? theme.colors.background
                            : theme.colors.textPrimary)
                Text(isExhausted ? " " : "\(remaining)")
                    .font(theme.typography.caption)
                    .foregroundStyle(isSelected
                        ? theme.colors.background.opacity(0.8)
                        : theme.colors.textSecondary)
            }
            .lineLimit(1)
            .minimumScaleFactor(dynamicTypeSize.isAccessibilitySize ? Self.accessibilityScaleFloor : 1)
            .frame(maxWidth: .infinity)
            // Scale for width only. A label that can also shrink in height
            // reports a smaller minimum than it takes, the board claims the
            // difference and the pad is pushed off a small screen.
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, theme.spacing.s)
            .overlay {
                if isExhausted {
                    GeometryReader { g in
                        Path { p in
                            p.move(to: CGPoint(x: g.size.width * 0.18, y: g.size.height * 0.18))
                            p.addLine(to: CGPoint(x: g.size.width * 0.82, y: g.size.height * 0.82))
                        }
                        .stroke(
                            theme.colors.textSecondary.opacity(0.55),
                            style: StrokeStyle(lineWidth: 1.5, lineCap: .round)
                        )
                    }
                    .clipShape(RoundedRectangle(cornerRadius: theme.radii.chip))
                    .allowsHitTesting(false)
                }
            }
        }
        .scaleEffect(SudokuPadPulse.scale(pulsing: pulsing.contains(digit), motion: motion))
        .feedbackAnimation(
            .spring(response: 0.25, dampingFraction: 0.5),
            value: pulsing.contains(digit)
        )
        .feedbackAnimation(theme.motion.ease, value: isSelected)
        .buttonStyle(.piece(
            theme: theme,
            role: isSelected ? .filled(theme.colors.accentPrimary) : .neutral,
            shape: .rounded(theme.radii.chip),
            size: size
        ))
        .disabled(isExhausted)
        .accessibilityLabel("Place \(digit), \(remaining) remaining")
    }
}

/// Scale of a digit's pad key while it pulses: the 350ms after the ninth copy
/// of that digit is placed. With animations off or Reduce Motion on the key
/// does not pop: it already says it is used up by sitting flat with its
/// strike (DESIGN.md §0 and §3.8, D-10). Pure, so the rule is unit-testable.
nonisolated enum SudokuPadPulse {
    static let peakScale: CGFloat = 1.12

    static func scale(pulsing: Bool, motion: Bool) -> CGFloat {
        pulsing && motion ? peakScale : 1
    }
}
