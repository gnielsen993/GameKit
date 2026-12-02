//
//  MathCrosswordFace.swift
//  gamekit
//
//  Math Crossword's mini-board face (Phase 19.2). A saved game shows a true
//  window of at most 5x5 of the real puzzle (D-01): its given numbers, its
//  operators and equals signs, and the numbers the player has placed. A
//  game with no save shows an authored block of six crossing equations
//  with three numbers still to place, and places them (D-03).
//
//  The puzzle keeps the numbers it shows for its givens in the same
//  dictionary as the answers it hides. The mapper reads that dictionary
//  only at given positions, once, before it builds a single cell; every
//  other number comes from the player's placements or stays empty. That is
//  the game's own rule (`MathCrosswordBoardView.numberCell`), so an unfilled
//  blank never shows its answer (D-08). A malformed puzzle yields no face
//  and never traps (D-07).
//

import Foundation
import MathCrosswordCore

enum MathCrosswordFace {

    /// The window's largest side.
    static let side = 5

    /// A puzzle as the face sees it: every equation cell as the game draws
    /// it, the puzzle's size, and the origin of the window the face shows.
    /// The face and the DEBUG crop caption both read this, so the caption
    /// always describes the crop the mapper chose.
    struct Layout {
        let cells: [GridPos: FaceCell]
        let rowCount: Int
        let colCount: Int
        let origin: (row: Int, col: Int)

        /// The window's rows and columns: at most `side`, fewer when the
        /// puzzle is smaller.
        var windowRows: Int { min(side, rowCount) }
        var windowColumns: Int { min(side, colCount) }
        var isCropped: Bool { rowCount > side || colCount > side }
    }

    /// The saved puzzle's window with the player's placements, or nil when
    /// the puzzle is malformed (see `layout(puzzle:placements:)`).
    static func face(from save: MathCrosswordSaveState) -> BoardFace? {
        face(puzzle: save.session.puzzle, placements: save.session.placements)
    }

    /// A true window of `puzzle`, at most 5 by 5, or nil when the puzzle is
    /// malformed (see `layout(puzzle:placements:)`).
    static func face(puzzle: TallyPuzzle, placements: [GridPos: Int]) -> BoardFace? {
        guard let layout = layout(puzzle: puzzle, placements: placements) else { return nil }
        let rows = layout.windowRows
        let columns = layout.windowColumns
        var faceCells: [FaceCell] = []
        faceCells.reserveCapacity(rows * columns)
        for row in layout.origin.row..<(layout.origin.row + rows) {
            for col in layout.origin.col..<(layout.origin.col + columns) {
                faceCells.append(layout.cells[GridPos(row: row, col: col)] ?? .blank)
            }
        }
        return BoardFace(columns: columns, rows: rows, cells: faceCells, isCropped: layout.isCropped)
    }

    /// The layout of `puzzle` with `placements`, or nil when the puzzle has
    /// no equations, any equation cell has a row or column outside
    /// `0..<TallyPuzzle.maximumGridDimension`, or a given has no value.
    /// A decoded save has already passed the session's validation; these
    /// checks stand on their own so the mapper is total for any puzzle.
    static func layout(puzzle: TallyPuzzle, placements: [GridPos: Int]) -> Layout? {
        guard !puzzle.equations.isEmpty else { return nil }
        let bound = 0..<TallyPuzzle.maximumGridDimension
        for equation in puzzle.equations {
            for position in [equation.a, equation.opCell, equation.b, equation.eqCell, equation.r]
            where !bound.contains(position.row) || !bound.contains(position.col) {
                return nil
            }
        }
        var givenValues: [GridPos: Int] = [:]
        for given in puzzle.givens {
            // The one read of the solution: only at a position the puzzle
            // names as a given, whose value the game itself shows.
            guard let value = puzzle.solution[given] else { return nil }
            givenValues[given] = value
        }
        let cells = cellMap(equations: puzzle.equations, givenValues: givenValues, placements: placements)
        let rowCount = (cells.keys.map(\.row).max() ?? 0) + 1
        let colCount = (cells.keys.map(\.col).max() ?? 0) + 1
        let placed = Set(cells.filter { $0.value.tone == .entered }.keys)
        let origin = windowOrigin(rowCount: rowCount, colCount: colCount, placed: placed, equationCells: Set(cells.keys))
        return Layout(cells: cells, rowCount: rowCount, colCount: colCount, origin: origin)
    }

    /// Every equation cell as the game draws it. An operator is muted with
    /// its symbol, an equals sign muted with "=". A number is `given` with
    /// its value when it is a given, `entered` with the placed value when
    /// the player placed one, and otherwise a plain empty cell. The solution
    /// is not a parameter: only the givens' values reach this function.
    static func cellMap(
        equations: [Equation],
        givenValues: [GridPos: Int],
        placements: [GridPos: Int]
    ) -> [GridPos: FaceCell] {
        var cells: [GridPos: FaceCell] = [:]
        for equation in equations {
            cells[equation.opCell] = FaceCell(glyph: equation.op.rawValue, tone: .muted)
            cells[equation.eqCell] = FaceCell(glyph: "=", tone: .muted)
        }
        for equation in equations {
            for position in equation.numberCells {
                if let value = givenValues[position] {
                    cells[position] = FaceCell(glyph: String(value), tone: .given)
                } else if let value = placements[position] {
                    cells[position] = FaceCell(glyph: String(value), tone: .entered)
                } else {
                    cells[position] = FaceCell(glyph: "", tone: .plain)
                }
            }
        }
        return cells
    }

    /// The origin of the window to draw: at most 5 rows by 5 columns, fewer
    /// when the puzzle is smaller. A window scores the placed cells inside
    /// it; a tie goes to the window with more equation cells, and a further
    /// tie to the first in row-major order. The origin stays in
    /// `0...(rowCount - 5)` by `0...(colCount - 5)` (or 0 on a side of 5 or
    /// fewer), so the window never leaves the puzzle. Positions outside the
    /// puzzle are ignored; a count outside `1...64` gives (0, 0).
    static func windowOrigin(
        rowCount: Int,
        colCount: Int,
        placed: Set<GridPos>,
        equationCells: Set<GridPos>
    ) -> (row: Int, col: Int) {
        let limit = 1...TallyPuzzle.maximumGridDimension
        guard limit.contains(rowCount), limit.contains(colCount) else { return (0, 0) }
        let height = min(side, rowCount)
        let width = min(side, colCount)
        func grid(_ positions: Set<GridPos>) -> [Int] {
            var counts = Array(repeating: 0, count: rowCount * colCount)
            for position in positions
            where (0..<rowCount).contains(position.row) && (0..<colCount).contains(position.col) {
                counts[position.row * colCount + position.col] = 1
            }
            return counts
        }
        let placedGrid = grid(placed)
        let equationGrid = grid(equationCells)
        var best = (row: 0, col: 0)
        var bestScore = (placed: -1, equation: -1)
        for top in 0...(rowCount - height) {
            for left in 0...(colCount - width) {
                var score = (placed: 0, equation: 0)
                for row in top..<(top + height) {
                    for col in left..<(left + width) {
                        score.placed += placedGrid[row * colCount + col]
                        score.equation += equationGrid[row * colCount + col]
                    }
                }
                if score.placed > bestScore.placed
                    || (score.placed == bestScore.placed && score.equation > bestScore.equation) {
                    best = (top, left)
                    bestScore = score
                }
            }
        }
        return best
    }

    // MARK: - Opening

    /// The authored block, the game's own 5x5 layout (three equations across
    /// rows 0, 2 and 4, three down columns 0, 2 and 4):
    ///
    ///     3 + 4 = 7
    ///     ×   −   −
    ///     2 + 2 = 4
    ///     =   =   =
    ///     6 ÷ 2 = 3
    static let openingEquations: [Equation] = [
        across(0, .add), across(2, .add), across(4, .div),
        down(0, .mul), down(2, .sub), down(4, .sub),
    ]

    static let openingValues: [GridPos: Int] = [
        GridPos(row: 0, col: 0): 3, GridPos(row: 0, col: 2): 4, GridPos(row: 0, col: 4): 7,
        GridPos(row: 2, col: 0): 2, GridPos(row: 2, col: 2): 2, GridPos(row: 2, col: 4): 4,
        GridPos(row: 4, col: 0): 6, GridPos(row: 4, col: 2): 2, GridPos(row: 4, col: 4): 3,
    ]

    /// The three numbers left blank in the opening, in the order the script
    /// places them.
    static let openingBlanks: [GridPos] = [
        GridPos(row: 0, col: 2), GridPos(row: 2, col: 2), GridPos(row: 4, col: 4),
    ]

    /// The block with its givens shown and three blanks, then each blank
    /// placed in turn as the player's own entry.
    static let script: FaceScript = {
        let blanks = Set(openingBlanks)
        let givenValues = openingValues.filter { !blanks.contains($0.key) }
        let cells = cellMap(equations: openingEquations, givenValues: givenValues, placements: [:])
        var faceCells: [FaceCell] = []
        for row in 0..<side {
            for col in 0..<side {
                faceCells.append(cells[GridPos(row: row, col: col)] ?? .blank)
            }
        }
        let opening = BoardFace(columns: side, rows: side, cells: faceCells) ?? .empty
        let steps: [[FaceChange]] = openingBlanks.map { position in
            let value = openingValues[position].map(String.init) ?? ""
            return [FaceChange(
                index: position.row * side + position.col,
                cell: FaceCell(glyph: value, tone: .entered)
            )]
        }
        return FaceScript(opening: opening, steps: steps)
    }()

    private static func across(_ row: Int, _ op: Op) -> Equation {
        Equation(
            a: GridPos(row: row, col: 0), opCell: GridPos(row: row, col: 1),
            b: GridPos(row: row, col: 2), eqCell: GridPos(row: row, col: 3),
            r: GridPos(row: row, col: 4), op: op
        )
    }

    private static func down(_ col: Int, _ op: Op) -> Equation {
        Equation(
            a: GridPos(row: 0, col: col), opCell: GridPos(row: 1, col: col),
            b: GridPos(row: 2, col: col), eqCell: GridPos(row: 3, col: col),
            r: GridPos(row: 4, col: col), op: op
        )
    }

    // MARK: - Slots

    /// Every Math Crossword save slot: one per difficulty, three in all,
    /// keyed by `MathCrosswordSaveState.key` (never by hand).
    static var slots: [SaveSlotDescriptor] {
        MathCrosswordDifficulty.allCases.map { difficulty in
            SaveSlotDescriptor.make(
                kind: .mathCrossword,
                key: MathCrosswordSaveState.key(difficulty: difficulty),
                as: MathCrosswordSaveState.self,
                opens: [.mathCrossword(difficulty.rawValue)],
                isResumable: { $0.isResumable },
                face: { MathCrosswordFace.face(from: $0) }
            )
        }
    }
}
