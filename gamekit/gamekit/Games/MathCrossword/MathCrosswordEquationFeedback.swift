import MathCrosswordCore

/// Inputs contain only displayed numbers. A local equality says nothing
/// about the rest of the puzzle or which valid arrangement will win.
nonisolated struct MathCrosswordEquationFeedback: Equatable {
    let target: GridPos
    let lines: [Equation]

    /// The final tile starts the wave. Large grids finish before the card.
    static func finishDelay(from origin: GridPos?, to cell: GridPos) -> Double {
        guard let origin else { return 0 }
        let steps = abs(origin.row - cell.row) + abs(origin.col - cell.col)
        return min(Double(steps) * 0.045, 0.48)
    }

    init(target: GridPos, equations: [Equation], before: [GridPos: Int], after: [GridPos: Int]) {
        self.target = target
        func balanced(_ equation: Equation, _ values: [GridPos: Int]) -> Bool {
            guard let a = values[equation.a], let b = values[equation.b],
                  let r = values[equation.r] else { return false }
            return equation.holds(a, b, r)
        }
        lines = equations.filter {
            $0.numberCells.contains(target) && !balanced($0, before) && balanced($0, after)
        }.sorted { lhs, rhs in
            lhs.a.row == lhs.r.row && rhs.a.row != rhs.r.row
        }
    }
}
