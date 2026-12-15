import SwiftUI
import DesignKit
import MathCrosswordCore

struct MathCrosswordBoardView: View {
    let theme: Theme
    let puzzle: TallyPuzzle
    let placements: [GridPos: Int]
    var landing: MathCrosswordEquationFeedback? = nil
    var solved = false
    @Environment(\.settingsStore) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var motion: Bool { settings.animationsEnabled && !reduceMotion }
    let selectedCell: GridPos?
    let hintPlacements: [GridPos: Int]
    let conflictingCells: Set<GridPos>
    let onSelect: (GridPos) -> Void
    let dropTarget: GridPos?
    let onFrameChange: (CGRect) -> Void
    let onDragChanged: (GridPos, Int, CGPoint) -> Void
    let onDragEnded: (GridPos, Int, CGPoint) -> Void

    var body: some View {
        GeometryReader { proxy in
            let columns = max(1, puzzle.colCount)
            let rows = max(1, puzzle.rowCount)
            let cellSide = max(0, min(
                proxy.size.width / CGFloat(columns),
                proxy.size.height / CGFloat(rows)
            ))
            ZStack(alignment: .topLeading) {
                ForEach(cells, id: \.self) { position in
                    cell(for: position)
                        .frame(width: cellSide, height: cellSide)
                        .position(
                            x: CGFloat(position.col) * cellSide + cellSide / 2,
                            y: CGFloat(position.row) * cellSide + cellSide / 2
                        )
                }
            }
            .frame(width: CGFloat(columns) * cellSide, height: CGFloat(rows) * cellSide)
            .onGeometryChange(for: CGRect.self) { geometry in
                geometry.frame(in: .named(MathCrosswordCoordinateSpace.name))
            } action: { onFrameChange($0) }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, theme.spacing.m)
        .layoutPriority(1)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text("Math crossword board"))
    }

    private var cells: [GridPos] {
        Set(puzzle.equations.flatMap { [$0.a, $0.opCell, $0.b, $0.eqCell, $0.r] }).sorted()
    }

    @ViewBuilder
    private func cell(for position: GridPos) -> some View {
        if let symbol = symbol(at: position) {
            let balanced = (solved && symbol == "=") || landing?.lines.contains { $0.eqCell == position } == true
            Text(symbol)
                .foregroundStyle(solved ? theme.colors.success : balanced
                    ? theme.colors.accentPrimary : theme.colors.textSecondary)
                .font(theme.typography.title.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.01)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .fontWeight(balanced ? .heavy : .semibold)
                .scaleEffect(balanced && motion ? 1.16 : 1)
                .animation(motion ? .spring(response: 0.25, dampingFraction: 0.8) : nil, value: balanced)
                .animation(motion && solved ? theme.motion.ease.delay(
                    MathCrosswordEquationFeedback.finishDelay(from: selectedCell, to: position)
                ) : nil, value: solved)
                .accessibilityLabel(Text(balanced ? "Balanced equation" : symbol == "=" ? "equals" : symbol))
        } else {
            numberCell(position)
        }
    }

    private func numberCell(_ position: GridPos) -> some View {
        let given = puzzle.givens.contains(position)
        let value = given ? puzzle.solution[position] : placements[position]
        let selected = !solved && (selectedCell == position || dropTarget == position)
        let hinted = hintPlacements[position] != nil
        let incorrect = conflictingCells.contains(position)
        return Button { onSelect(position) } label: {
            Text(value.map(String.init) ?? "")
                .font(theme.typography.title.weight(.semibold))
                .foregroundStyle(selected ? theme.colors.background : incorrect ? theme.colors.danger : theme.colors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.01)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .scaleEffect(value == nil && motion ? 0.72 : 1)
                .opacity(value == nil ? 0 : 1)
                .animation(motion ? .spring(response: 0.19, dampingFraction: 0.86) : nil, value: value)
                .background(selected ? theme.colors.accentPrimary : theme.colors.surface)
                .clipShape(RoundedRectangle(cornerRadius: theme.radii.button, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: theme.radii.button, style: .continuous)
                        .stroke(solved ? theme.colors.success : hinted ? theme.colors.accentPrimary : incorrect ? theme.colors.danger : theme.colors.border, lineWidth: solved || hinted ? 2 : 1)
                        .animation(motion ? theme.motion.ease.delay(MathCrosswordEquationFeedback.finishDelay(from: selectedCell, to: position)) : nil, value: solved)
                )
        }
        .modifier(NumberCellStyle(theme: theme, given: given, selected: selected))
        .disabled(given)
        .contentShape(Rectangle())
        .highPriorityGesture(
            DragGesture(minimumDistance: theme.spacing.s, coordinateSpace: .named(MathCrosswordCoordinateSpace.name))
                .onChanged { gesture in
                    guard !given, let value else { return }
                    onDragChanged(position, value, gesture.location)
                }
                .onEnded { gesture in
                    guard !given, let value else { return }
                    onDragEnded(position, value, gesture.location)
                }
        )
        .accessibilityIdentifier("math-cell-\(position.row)-\(position.col)")
        .accessibilityLabel(Text(accessibilityLabel(for: position, value: value, given: given, hinted: hinted, incorrect: incorrect)))
        .accessibilityValue(Text(value.map(String.init) ?? "empty"))
        .accessibilityHint(Text(given ? "Given number" : value == nil ? "Select this blank" : "Drag back to the number bank, or select and erase"))
    }

    private func symbol(at position: GridPos) -> String? {
        for equation in puzzle.equations {
            if equation.opCell == position { return equation.op.rawValue }
            if equation.eqCell == position { return "=" }
        }
        return nil
    }

    private func accessibilityLabel(
        for position: GridPos,
        value: Int?,
        given: Bool,
        hinted: Bool,
        incorrect: Bool
    ) -> String {
        var result = "\(given ? "Given" : "Blank") number at row \(position.row + 1), column \(position.col + 1)"
        if let value { result += ", \(value)" }
        if hinted { result += ", hint target" }
        if incorrect { result += ", part of a conflicting board" }
        return result
    }
}

enum MathCrosswordCoordinateSpace {
    nonisolated static let name = "math-crossword-board"
}

private struct NumberCellStyle: ViewModifier {
    let theme: Theme
    let given: Bool
    let selected: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if given {
            content.buttonStyle(.pressable)
        } else {
            content.buttonStyle(.piece(
                theme: theme, role: selected ? .filled(theme.colors.accentPrimary) : .neutral,
                shape: .rounded(theme.radii.button)
            ))
        }
    }
}
