//
//  MergeFace.swift
//  gamekit
//
//  Merge's mini-board face (Phase 19.2). A saved game shows the whole real
//  4x4 board (D-01): every tile with its true value. A game with no save
//  shows an authored opening of five low tiles and three swipes, each the
//  board the game would leave plus one new tile, building to a 16 (D-03).
//
//  A malformed save (other than sixteen cells, or a value that is not a
//  power of two of at least 2) yields no face and never traps (D-07).
//  Merge hides nothing from the player, so there is nothing to withhold.
//

import Foundation

enum MergeFace {

    /// The whole saved board, or nil when it does not hold exactly sixteen
    /// cells or a tile's value is not a power of two of at least 2.
    static func face(from save: MergeSaveState) -> BoardFace? {
        let cells = save.board.cells
        guard cells.count == 16 else { return nil }
        for tile in cells {
            guard let value = tile?.value else { continue }
            guard value >= 2, value & (value - 1) == 0 else { return nil }
        }
        let faceCells = cells.map { faceCell(value: $0?.value ?? 0) }
        return BoardFace(columns: 4, rows: 4, cells: faceCells, isCropped: false)
    }

    /// An empty cell is an open slot; 2 and 4 are soft, 8 and up strong.
    /// The glyph is always the true value; fitting a long one is the shared
    /// view's job.
    private static func faceCell(value: Int) -> FaceCell {
        switch value {
        case 0: return FaceCell(glyph: "", tone: .open)
        case 2, 4: return FaceCell(glyph: String(value), tone: .soft)
        default: return FaceCell(glyph: String(value), tone: .strong)
        }
    }

    /// The opening and the board after each swipe, row-major, 0 for empty.
    /// Swipes, in order: left, down, down. Each board is what the game's
    /// slide leaves plus one new 2 in a cell the slide left empty;
    /// `MergeFaceTests` checks every one against the real engine.
    static let boards: [[Int]] = [
        [0, 0, 0, 0,
         2, 0, 2, 0,
         0, 4, 0, 0,
         8, 0, 0, 4],
        // Left: 2+2 merge, every row slides; a 2 lands top right.
        [0, 0, 0, 2,
         4, 0, 0, 0,
         4, 0, 0, 0,
         8, 4, 0, 0],
        // Down: 4+4 merge onto the 8; a 2 lands at the top.
        [0, 2, 0, 0,
         0, 0, 0, 0,
         8, 0, 0, 0,
         8, 4, 0, 2],
        // Down: 8+8 merge into 16; a 2 lands top left.
        [2, 0, 0, 0,
         0, 0, 0, 0,
         0, 2, 0, 0,
         16, 4, 0, 2],
    ]

    /// `boards` as a script: the first board is the opening, and each step
    /// changes exactly the cells that differ from the board before it.
    static let script: FaceScript = {
        let frames = boards
        var openingCells: [FaceCell] = []
        for value in frames[0] {
            openingCells.append(faceCell(value: value))
        }
        let opening = BoardFace(columns: 4, rows: 4, cells: openingCells) ?? .empty
        var steps: [[FaceChange]] = []
        for frame in 1..<frames.count {
            var changes: [FaceChange] = []
            for index in 0..<16 where frames[frame][index] != frames[frame - 1][index] {
                changes.append(FaceChange(index: index, cell: faceCell(value: frames[frame][index])))
            }
            steps.append(changes)
        }
        return FaceScript(opening: opening, steps: steps)
    }()

    /// Every Merge save slot: one per mode, two in all, keyed by
    /// `MergeSaveState.key` (never by hand).
    static var slots: [SaveSlotDescriptor] {
        MergeMode.allCases.map { mode in
            SaveSlotDescriptor.make(
                kind: .merge,
                key: MergeSaveState.key(mode: mode),
                as: MergeSaveState.self,
                isResumable: { $0.isResumable },
                face: { MergeFace.face(from: $0) }
            )
        }
    }
}
