#if DEBUG
//
//  FaceCropCaption.swift
//  gamekit
//
//  DEBUG-only words for the face gallery (Phase 19.2, plan 07): which part
//  of a saved board each mapper chose to show, so Gabe can judge the crop
//  before Home exists. It decodes the slot's bytes with the game's own save
//  type and asks the same crop helpers the mappers use. It only reads: the
//  one call on `UserDefaults` is `data(forKey:)` (D-09). Compiled out of
//  Release.
//

import Foundation
import MathCrosswordCore

enum FaceCropCaption {

    static let cardGames = "foundations and the four leftmost column tops"
    static let wholeBoard = "whole board"

    /// The crop the mapper chose for `slot`, read from `defaults` (the
    /// player's own by default, as `SaveSlotCatalog()` reads them); a short
    /// note when the slot no longer decodes. Reads only.
    static func text(for slot: SavedSlot, in defaults: UserDefaults = .standard) -> String {
        guard let data = defaults.data(forKey: slot.key) else { return "slot is empty" }
        return text(kind: slot.kind, data: data) ?? "could not read the save"
    }

    /// The words for one save's bytes, or nil when they do not decode.
    static func text(kind: GameKind, data: Data) -> String? {
        let decoder = JSONDecoder()
        switch kind {
        case .sudoku:
            guard let save = try? decoder.decode(SudokuSaveState.self, from: data) else { return nil }
            return "box \(SudokuFace.boxIndex(for: save.cells) + 1) of 9"
        case .minesweeper:
            guard let save = try? decoder.decode(MinesweeperSaveState.self, from: data) else { return nil }
            let board = save.board
            let origin = MinesweeperFace.windowOrigin(rows: board.rows, cols: board.cols, cells: board.cells)
            return window(height: 5, width: 5, origin: origin, rows: board.rows, cols: board.cols)
        case .nonogram:
            guard let save = try? decoder.decode(NonogramSaveState.self, from: data) else { return nil }
            guard save.size > 5 else { return wholeBoard }
            let origin = NonogramFace.windowOrigin(size: save.size, cells: save.cells)
            return window(height: 5, width: 5, origin: origin, rows: save.size, cols: save.size)
        case .mathCrossword:
            guard let save = try? decoder.decode(MathCrosswordSaveState.self, from: data) else { return nil }
            return mathCrossword(save.session)
        case .klondike, .freeCell:
            return cardGames
        case .merge, .fiveLetter, .wordGrid, .stack, .snake:
            return wholeBoard
        }
    }

    /// What an authored opening shows: the card games' shared crop, or the
    /// whole authored face.
    static func opening(_ kind: GameKind) -> String {
        switch kind {
        case .klondike, .freeCell: return cardGames
        default: return "\(wholeBoard) (authored opening)"
        }
    }

    /// "H by W window at row R, column C of ROWS by COLS", rows and columns
    /// counted from 1.
    static func window(height: Int, width: Int, origin: (row: Int, col: Int), rows: Int, cols: Int) -> String {
        "\(height) by \(width) window at row \(origin.row + 1), column \(origin.col + 1) of \(rows) by \(cols)"
    }

    /// The mapper's own layout, so the caption names the crop the face
    /// shows; nil when the mapper would give no face.
    private static func mathCrossword(_ session: MathCrosswordSession) -> String? {
        guard let layout = MathCrosswordFace.layout(puzzle: session.puzzle, placements: session.placements) else {
            return nil
        }
        guard layout.isCropped else { return wholeBoard }
        return window(
            height: layout.windowRows, width: layout.windowColumns, origin: layout.origin,
            rows: layout.rowCount, cols: layout.colCount
        )
    }
}

#endif
