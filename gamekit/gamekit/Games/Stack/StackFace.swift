//
//  StackFace.swift
//  gamekit
//
//  Stack's mini-board face (Phase 19.2). Authored data after sketch 011: a
//  5 by 5 face with a three-block base, and four drops that each add the row
//  above. A block that overhangs is cut, so no row is wider than the one
//  beneath it. No engine runs on the drawer (D-03). Stack keeps no save
//  state, so this is its only face.
//

import Foundation

enum StackFace {

    nonisolated private static let side = 5

    /// Base: columns 1 to 3 of the bottom row. Drops: columns 1 to 3, then
    /// 1 to 2, then 1 to 2, then column 2, each one row higher.
    static let script: FaceScript = {
        let plain = FaceCell(glyph: "", tone: .plain)
        let block = FaceCell(glyph: "", tone: .strong)
        func row(_ row: Int, _ columns: ClosedRange<Int>) -> [FaceChange] {
            columns.map { FaceChange(index: row * side + $0, cell: block) }
        }
        let base = row(side - 1, 1...3)
        var cells = Array(repeating: plain, count: side * side)
        for change in base { cells[change.index] = change.cell }
        let opening = BoardFace(columns: side, rows: side, cells: cells) ?? .empty
        return FaceScript(opening: opening, steps: [
            row(3, 1...3),
            row(2, 1...2),
            row(1, 1...2),
            row(0, 2...2),
        ])
    }()
}
