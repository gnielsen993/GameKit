#if DEBUG
import MathCrosswordCore

extension MathCrosswordViewModel {
    static func crossingPuzzle() throws -> TallyPuzzle {
        func cell(_ row: Int, _ col: Int) -> GridPos { GridPos(row: row, col: col) }
        let across = Equation(a: cell(0, 0), opCell: cell(0, 1), b: cell(0, 2),
                              eqCell: cell(0, 3), r: cell(0, 4), op: .add)
        let down = Equation(a: across.a, opCell: cell(1, 0), b: cell(2, 0),
                            eqCell: cell(3, 0), r: cell(4, 0), op: .add)
        let last = Equation(a: cell(2, 2), opCell: cell(2, 3), b: cell(2, 4),
                            eqCell: cell(2, 5), r: cell(2, 6), op: .add)
        return try TallyPuzzle(seed: 1, difficulty: .easy, equations: [across, down, last],
            solution: [across.a: 1, across.b: 3, across.r: 4, down.b: 2, down.r: 3,
                       last.a: 1, last.b: 3, last.r: 4],
            givens: [across.b, across.r, down.b, down.r, last.r], bank: [1, 1, 3])
    }
}
#endif
