import Foundation

/// Derived exclusively from the visible clue masks on either side of a move.
nonisolated struct NonogramLineFeedback: Equatable {
    enum Axis: Hashable { case row, column }
    let row: Int
    let col: Int
    let rowPath: [Int]
    let columnPath: [Int]

    func completes(_ axis: Axis, at index: Int) -> Bool {
        switch axis {
        case .row: index == row && !rowPath.isEmpty
        case .column: index == col && !columnPath.isEmpty
        }
    }

    static func completed(_ mask: [Bool]) -> Bool {
        !mask.isEmpty && mask.allSatisfy { $0 }
    }

    init?(row: Int, col: Int, before: Set<Axis>, after: Set<Axis>) {
        let new = after.subtracting(before)
        guard !new.isEmpty else { return nil }
        self.row = row
        self.col = col
        rowPath = new.contains(.row) ? Array(stride(from: col, through: 0, by: -1)) : []
        columnPath = new.contains(.column) ? Array(stride(from: row, through: 0, by: -1)) : []
    }
}

extension NonogramViewModel {
    func completedAxes(row: Int, col: Int) -> Set<NonogramLineFeedback.Axis> {
        var axes: Set<NonogramLineFeedback.Axis> = []
        if rowsCrossOff.indices.contains(row), NonogramLineFeedback.completed(rowsCrossOff[row]) {
            axes.insert(.row)
        }
        if columnsCrossOff.indices.contains(col), NonogramLineFeedback.completed(columnsCrossOff[col]) {
            axes.insert(.column)
        }
        return axes
    }
}
