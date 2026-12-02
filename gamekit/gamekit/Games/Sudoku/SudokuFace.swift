//
//  SudokuFace.swift
//  gamekit
//
//  Sudoku's mini-board face (Phase 19.2). A saved game shows one real 3x3
//  box of the player's board (D-01): the box holding the most of their own
//  entries. A game with no save shows the authored opening from sketch 011
//  and its four-move script (D-03).
//
//  The mapper reads the save's cells and nothing else. The solution and the
//  givens strings are never read, so no solution digit can reach the drawer
//  (D-08). A malformed save yields no face and never traps (D-07).
//

import Foundation

enum SudokuFace {

    private static let side = 9
    private static let box = 3

    /// The box, numbered 0 to 8 in row-major order, holding the most
    /// player-entered cells. A tie goes to the lowest box number, so a save
    /// with no entries shows box 0.
    static func boxIndex(for cells: [SudokuCell]) -> Int {
        var counts = Array(repeating: 0, count: side)
        for (index, cell) in cells.enumerated() where index < side * side {
            guard case .user = cell else { continue }
            let row = index / side
            let column = index % side
            counts[(row / box) * box + column / box] += 1
        }
        var best = 0
        for candidate in counts.indices where counts[candidate] > counts[best] {
            best = candidate
        }
        return best
    }

    /// One real 3x3 box of the saved board, or nil when the save has other
    /// than 81 cells or a value outside 1 to 9.
    static func face(from save: SudokuSaveState) -> BoardFace? {
        let cells = save.cells
        guard cells.count == side * side else { return nil }
        for cell in cells {
            if let value = cell.value, !(1...9).contains(value) { return nil }
        }
        let chosen = boxIndex(for: cells)
        let top = (chosen / box) * box
        let left = (chosen % box) * box
        var faceCells: [FaceCell] = []
        faceCells.reserveCapacity(box * box)
        for row in top..<(top + box) {
            for column in left..<(left + box) {
                faceCells.append(faceCell(for: cells[row * side + column]))
            }
        }
        return BoardFace(columns: box, rows: box, cells: faceCells, isCropped: true)
    }

    private static func faceCell(for cell: SudokuCell) -> FaceCell {
        switch cell {
        case .given(let value): return FaceCell(glyph: String(value), tone: .given)
        case .user(let value): return FaceCell(glyph: String(value), tone: .entered)
        case .empty: return FaceCell(glyph: "", tone: .plain)
        }
    }

    /// The opening from sketch 011: givens 5, 3, 7, 6, 1 on the corners and
    /// center, and four moves that enter 2, 4, 9 and 8.
    static let script: FaceScript = {
        func given(_ digit: String) -> FaceCell { FaceCell(glyph: digit, tone: .given) }
        func entered(_ digit: String) -> FaceCell { FaceCell(glyph: digit, tone: .entered) }
        let plain = FaceCell(glyph: "", tone: .plain)
        let cells = [given("5"), plain, given("3"),
                     plain, given("7"), plain,
                     given("6"), plain, given("1")]
        let opening = BoardFace(columns: box, rows: box, cells: cells) ?? .empty
        return FaceScript(opening: opening, steps: [
            [FaceChange(index: 1, cell: entered("2"))],
            [FaceChange(index: 3, cell: entered("4"))],
            [FaceChange(index: 5, cell: entered("9"))],
            [FaceChange(index: 7, cell: entered("8"))],
        ])
    }()

    /// Every Sudoku save slot: one per difficulty and game mode, eight in
    /// all, keyed by `SudokuSaveState.key` (never by hand).
    static var slots: [SaveSlotDescriptor] {
        SudokuDifficulty.allCases.flatMap { difficulty in
            SudokuGameMode.allCases.map { mode in
                SaveSlotDescriptor.make(
                    kind: .sudoku,
                    key: SudokuSaveState.key(difficulty: difficulty, gameMode: mode),
                    as: SudokuSaveState.self,
                    opens: [.sudoku(difficulty, mode)],
                    isResumable: { $0.isResumable },
                    face: { SudokuFace.face(from: $0) }
                )
            }
        }
    }
}
