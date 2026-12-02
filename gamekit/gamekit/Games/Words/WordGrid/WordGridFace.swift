//
//  WordGridFace.swift
//  gamekit
//
//  Word Grid's mini-board face (Phase 19.2). A saved game shows the whole
//  real 4x4 letter board (D-01). A game with no save shows an authored
//  board and the word RAIN being traced across it, one letter a move
//  (D-03).
//
//  The mapper reads the board's letters and nothing else. Found words are
//  not highlighted: the save stores the words, not the paths they were
//  traced on, so a highlight would be invented (D-01). Words the player has
//  not found never reach the face (D-08). A malformed save yields no face
//  and never traps (D-07).
//

import Foundation

enum WordGridFace {

    private static let side = 4

    /// The whole saved board, or nil unless it is exactly four rows of four
    /// letters.
    static func face(from save: WordGridSaveState) -> BoardFace? {
        let rows = save.boardRows
        guard rows.count == side else { return nil }
        var cells: [FaceCell] = []
        cells.reserveCapacity(side * side)
        for row in rows {
            let letters = Array(row)
            guard letters.count == side else { return nil }
            cells += letters.map { FaceCell(glyph: String($0).uppercased(), tone: .plain) }
        }
        return BoardFace(columns: side, rows: side, cells: cells, isCropped: false)
    }

    /// The authored opening, row by row. RAIN zig-zags from the R at row 1
    /// column 0, right to the A, down and right to the I, and up and right
    /// to the N; `WordGridFaceTests` checks the path and the word against
    /// the real engine.
    static let openingRows = ["PELO", "RATN", "SMID", "HOGU"]

    /// The traced path as (row, column), in order.
    static let tracedPath: [(row: Int, column: Int)] = [(1, 0), (1, 1), (2, 2), (1, 3)]

    /// The opening as plain letters, then each letter of the path turned
    /// strong in turn.
    static let script: FaceScript = {
        let cells = openingRows.flatMap { row in
            row.map { FaceCell(glyph: String($0), tone: .plain) }
        }
        let opening = BoardFace(columns: side, rows: side, cells: cells) ?? .empty
        let steps: [[FaceChange]] = tracedPath.map { position in
            let index = position.row * side + position.column
            let letter = opening.cells.indices.contains(index) ? opening.cells[index].glyph : ""
            return [FaceChange(index: index, cell: FaceCell(glyph: letter, tone: .strong))]
        }
        return FaceScript(opening: opening, steps: steps)
    }()

    /// Every Word Grid save slot: one per mode, two in all, keyed by
    /// `WordGridSaveState.key` (never by hand).
    static var slots: [SaveSlotDescriptor] {
        WordGridMode.allCases.map { mode in
            SaveSlotDescriptor.make(
                kind: .wordGrid,
                key: WordGridSaveState.key(mode: mode),
                as: WordGridSaveState.self,
                opens: [.wordGrid(mode)],
                isResumable: { $0.isResumable },
                face: { WordGridFace.face(from: $0) }
            )
        }
    }
}
