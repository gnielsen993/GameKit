//
//  MinesweeperFace.swift
//  gamekit
//
//  Minesweeper's mini-board face (Phase 19.2). A saved game shows a true
//  5x5 window of the player's real board on the edge they are working
//  (D-01). A game with no save shows an authored opening of raised caps and
//  a five-move script that opens a centre area and places one flag (D-03).
//
//  The mapper reads each cell's state, and its count only once the cell is
//  revealed. It never reads the mine flag, so a mine the player has not
//  found cannot reach the drawer (D-08). A malformed save yields no face
//  and never traps (D-07).
//

import Foundation

enum MinesweeperFace {

    private static let side = 5

    /// The origin of the 5x5 window to draw. A cell is on the frontier when
    /// it is hidden or flagged and has at least one revealed neighbour among
    /// its eight; a window scores its frontier cells, a tie goes to the
    /// window with more revealed cells, and a further tie to the first in
    /// row-major order. The origin stays in `0...(rows - 5)` by
    /// `0...(cols - 5)`, so the window never leaves the board. A board that
    /// is too small or whose cell count does not match gives (0, 0).
    static func windowOrigin(rows: Int, cols: Int, cells: [MinesweeperCell]) -> (row: Int, col: Int) {
        guard rows >= side, cols >= side,
              case let (count, overflow) = rows.multipliedReportingOverflow(by: cols),
              !overflow, count == cells.count else {
            return (0, 0)
        }
        func isRevealed(_ row: Int, _ col: Int) -> Bool {
            guard row >= 0, row < rows, col >= 0, col < cols else { return false }
            return cells[row * cols + col].state == .revealed
        }
        var frontier = Array(repeating: 0, count: count)
        var revealed = Array(repeating: 0, count: count)
        for row in 0..<rows {
            for col in 0..<cols {
                let index = row * cols + col
                switch cells[index].state {
                case .revealed:
                    revealed[index] = 1
                case .hidden, .flagged:
                    var touches = false
                    for dRow in -1...1 {
                        for dCol in -1...1 where (dRow, dCol) != (0, 0) && isRevealed(row + dRow, col + dCol) {
                            touches = true
                        }
                    }
                    frontier[index] = touches ? 1 : 0
                case .mineHit:
                    break
                }
            }
        }
        var best = (row: 0, col: 0)
        var bestScore = (frontier: -1, revealed: -1)
        for top in 0...(rows - side) {
            for left in 0...(cols - side) {
                var score = (frontier: 0, revealed: 0)
                for row in top..<(top + side) {
                    for col in left..<(left + side) {
                        score.frontier += frontier[row * cols + col]
                        score.revealed += revealed[row * cols + col]
                    }
                }
                if score.frontier > bestScore.frontier
                    || (score.frontier == bestScore.frontier && score.revealed > bestScore.revealed) {
                    best = (top, left)
                    bestScore = score
                }
            }
        }
        return best
    }

    /// A true 5x5 window of the saved board, or nil when the board is
    /// smaller than 5 by 5, its cell count does not match its rows and
    /// columns, a revealed count is outside 0 to 8, or the save holds a
    /// tripped mine (a save is only written while playing).
    static func face(from save: MinesweeperSaveState) -> BoardFace? {
        let board = save.board
        let rows = board.rows
        let cols = board.cols
        let cells = board.cells
        guard rows >= side, cols >= side else { return nil }
        let (count, overflow) = rows.multipliedReportingOverflow(by: cols)
        guard !overflow, count == cells.count else { return nil }
        for cell in cells {
            switch cell.state {
            case .mineHit:
                return nil
            case .revealed:
                guard (0...8).contains(cell.adjacentMineCount) else { return nil }
            case .hidden, .flagged:
                break
            }
        }
        let origin = windowOrigin(rows: rows, cols: cols, cells: cells)
        var faceCells: [FaceCell] = []
        faceCells.reserveCapacity(side * side)
        for row in origin.row..<(origin.row + side) {
            for col in origin.col..<(origin.col + side) {
                faceCells.append(faceCell(for: cells[row * cols + col]))
            }
        }
        return BoardFace(columns: side, rows: side, cells: faceCells, isCropped: true)
    }

    /// Hidden is a raised cap, flagged a flagged cap, revealed an open cell
    /// that shows its count when it has one. The count is read only after
    /// the state says the player has seen it.
    private static func faceCell(for cell: MinesweeperCell) -> FaceCell {
        switch cell.state {
        case .hidden:
            return FaceCell(glyph: "", tone: .raised)
        case .flagged:
            return FaceCell(glyph: "", tone: .flagged)
        case .revealed:
            let count = cell.adjacentMineCount
            return count == 0
                ? FaceCell(glyph: "", tone: .open)
                : FaceCell(glyph: String(count), tone: .numbered)
        case .mineHit:
            return FaceCell(glyph: "", tone: .raised)
        }
    }

    /// The opening: twenty-five raised caps. The first move opens the
    /// centre, an empty cell whose eight neighbours open with it as the game
    /// would; then a number opens to the right, a flag goes down, and two
    /// pairs open along the top and the left. Only what a player would see
    /// is stored here; the mine layout that makes every count true lives in
    /// `MinesweeperFaceTests`.
    static let script: FaceScript = {
        func number(_ count: Int) -> FaceCell { FaceCell(glyph: String(count), tone: .numbered) }
        let raised = FaceCell(glyph: "", tone: .raised)
        let opening = BoardFace(columns: 5, rows: 5, cells: Array(repeating: raised, count: 25)) ?? .empty
        return FaceScript(opening: opening, steps: [
            [
                FaceChange(index: 12, cell: FaceCell(glyph: "", tone: .open)),
                FaceChange(index: 6, cell: number(2)),
                FaceChange(index: 7, cell: number(1)),
                FaceChange(index: 8, cell: number(1)),
                FaceChange(index: 11, cell: number(1)),
                FaceChange(index: 13, cell: number(1)),
                FaceChange(index: 16, cell: number(1)),
                FaceChange(index: 17, cell: number(1)),
                FaceChange(index: 18, cell: number(2)),
            ],
            [FaceChange(index: 14, cell: number(1))],
            [FaceChange(index: 9, cell: FaceCell(glyph: "", tone: .flagged))],
            [FaceChange(index: 3, cell: number(1)), FaceChange(index: 4, cell: number(1))],
            [FaceChange(index: 10, cell: number(1)), FaceChange(index: 5, cell: number(2))],
        ])
    }()

    /// Every Minesweeper save slot: one per difficulty, three in all, keyed
    /// by `MinesweeperSaveState.key` (never by hand).
    static var slots: [SaveSlotDescriptor] {
        MinesweeperDifficulty.allCases.map { difficulty in
            SaveSlotDescriptor.make(
                kind: .minesweeper,
                key: MinesweeperSaveState.key(difficulty: difficulty),
                as: MinesweeperSaveState.self,
                isResumable: { $0.isResumable },
                face: { MinesweeperFace.face(from: $0) }
            )
        }
    }
}
