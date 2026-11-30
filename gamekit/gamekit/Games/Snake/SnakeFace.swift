//
//  SnakeFace.swift
//  gamekit
//
//  Snake's mini-board face (Phase 19.2). Authored data after sketch 011: a
//  6 by 6 face (the real board is 20 by 32; this is a small authored grid),
//  a three-cell snake and one food cell. Five moves: the head steps one
//  orthogonal cell at a time toward the food and the tail follows; on the
//  move that reaches the food the tail stays, so the snake is one longer,
//  and new food appears. No engine runs on the drawer (D-03). Snake keeps
//  no save state, so this is its only face.
//

import Foundation

enum SnakeFace {

    private static let side = 6

    /// Cell index of `row`, `column` on the face.
    private static func at(_ row: Int, _ column: Int) -> Int { row * side + column }

    static let script: FaceScript = {
        let plain = FaceCell(glyph: "", tone: .plain)
        let body = FaceCell(glyph: "", tone: .strong)
        let food = FaceCell(glyph: "", tone: .soft)

        // Tail to head along row 2, columns 1 to 3; food at row 4, column 4.
        var cells = Array(repeating: plain, count: side * side)
        for index in [at(2, 1), at(2, 2), at(2, 3)] { cells[index] = body }
        cells[at(4, 4)] = food
        let opening = BoardFace(columns: side, rows: side, cells: cells) ?? .empty

        func move(head: Int, clearing tail: Int) -> [FaceChange] {
            [FaceChange(index: head, cell: body), FaceChange(index: tail, cell: plain)]
        }
        return FaceScript(opening: opening, steps: [
            move(head: at(2, 4), clearing: at(2, 1)),
            move(head: at(3, 4), clearing: at(2, 2)),
            // Eats: the tail stays and food appears at row 1, column 5.
            [FaceChange(index: at(4, 4), cell: body), FaceChange(index: at(1, 5), cell: food)],
            move(head: at(4, 5), clearing: at(2, 3)),
            move(head: at(3, 5), clearing: at(2, 4)),
        ])
    }()
}
