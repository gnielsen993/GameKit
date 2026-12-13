//
//  NonogramFace.swift
//  gamekit
//
//  Nonogram's mini-board face (Phase 19.2). A saved 5x5 game shows its
//  whole grid; a larger one shows a true 5x5 window on the part the player
//  has worked (D-01). A game with no save shows an empty 5x5 grid and a
//  five-move script that fills a heart row by row, after sketch 011 (D-03).
//
//  The mapper reads the save's cells and size and nothing else. The saved
//  puzzle is the solution and is never read, so no square the player has not
//  filled can reach the drawer (D-08). A malformed save yields no face and
//  never traps (D-07).
//

import Foundation

enum NonogramFace {

    private static let side = 5

    /// The origin of the 5x5 window to draw. A 5x5 board has one window,
    /// (0, 0). On a larger board a window scores its filled plus marked
    /// cells, a tie goes to the window with more filled cells, and a further
    /// tie to the first in row-major order. The origin stays in
    /// `0...(size - 5)` on both axes, so the window never leaves the board.
    /// A board that is too small or whose cell count does not match gives
    /// (0, 0).
    static func windowOrigin(size: Int, cells: [NonogramCellState]) -> (row: Int, col: Int) {
        guard size > side,
              case let (count, overflow) = size.multipliedReportingOverflow(by: size),
              !overflow, count == cells.count else {
            return (0, 0)
        }
        var best = (row: 0, col: 0)
        var bestScore = (worked: -1, filled: -1)
        for top in 0...(size - side) {
            for left in 0...(size - side) {
                var score = (worked: 0, filled: 0)
                for row in top..<(top + side) {
                    for col in left..<(left + side) {
                        switch cells[row * size + col] {
                        case .filled:
                            score.worked += 1
                            score.filled += 1
                        case .marked:
                            score.worked += 1
                        case .empty:
                            break
                        }
                    }
                }
                if score.worked > bestScore.worked
                    || (score.worked == bestScore.worked && score.filled > bestScore.filled) {
                    best = (top, left)
                    bestScore = score
                }
            }
        }
        return best
    }

    /// The whole 5x5 grid or a true 5x5 window of a larger one, or nil when
    /// the size is under 5 or the cell count is not the size squared.
    static func face(from save: NonogramSaveState) -> BoardFace? {
        let size = save.size
        let cells = save.cells
        guard size >= side else { return nil }
        let (count, overflow) = size.multipliedReportingOverflow(by: size)
        guard !overflow, count == cells.count else { return nil }
        let origin = windowOrigin(size: size, cells: cells)
        var faceCells: [FaceCell] = []
        faceCells.reserveCapacity(side * side)
        for row in origin.row..<(origin.row + side) {
            for col in origin.col..<(origin.col + side) {
                faceCells.append(faceCell(for: cells[row * size + col]))
            }
        }
        return BoardFace(columns: side, rows: side, cells: faceCells, isCropped: size > side)
    }

    private static func faceCell(for cell: NonogramCellState) -> FaceCell {
        switch cell {
        case .empty: return FaceCell(glyph: "", tone: .plain)
        case .filled: return FaceCell(glyph: "", tone: .strong)
        case .marked: return FaceCell(glyph: "×", tone: .crossed)
        }
    }

    /// An empty 5x5 grid and five moves that fill a heart row by row, after
    /// sketch 011. `NonogramFaceTests` holds the heart as a puzzle and
    /// checks every filled square against it.
    static let script: FaceScript = {
        let filled = FaceCell(glyph: "", tone: .strong)
        let rows: [[Int]] = [[1, 3], [5, 6, 7, 8, 9], [10, 11, 12, 13, 14], [16, 17, 18], [22]]
        var steps: [[FaceChange]] = []
        for row in rows {
            var changes: [FaceChange] = []
            for index in row {
                changes.append(FaceChange(index: index, cell: filled))
            }
            steps.append(changes)
        }
        let plain = FaceCell(glyph: "", tone: .plain)
        let opening = BoardFace(columns: 5, rows: 5, cells: Array(repeating: plain, count: 25)) ?? .empty
        return FaceScript(opening: opening, steps: steps)
    }()

    /// Every Nonogram save slot: one per difficulty and game mode, eight in
    /// all, keyed by `NonogramSaveState.key` (never by hand).
    static var slots: [SaveSlotDescriptor] {
        NonogramDifficulty.allCases.flatMap { difficulty in
            NonogramGameMode.allCases.map { mode in
                SaveSlotDescriptor.make(
                    kind: .nonogram,
                    key: NonogramSaveState.key(difficulty: difficulty, gameMode: mode),
                    as: NonogramSaveState.self,
                    opens: [.nonogram(difficulty, mode)],
                    isResumable: { $0.isResumable },
                    face: { NonogramFace.face(from: $0) }
                )
            }
        }
    }
}
