//
//  MergeFace.swift
//  gamekit
//
//  Merge's mini-board face (Phase 19.2). A saved game shows the whole real
//  4x4 board (D-01): every tile with its true value. A game with no save
//  shows an authored opening of five low tiles and three swipes, each the
//  board the game would leave plus one new tile, building to a 16 (D-03).
//  Every drawer tile up to the 96 pt selected one (`compactTileSide`) draws
//  a 3x3 window of either, so two-digit values clear the glyph floor (Gabe,
//  2026-12-01; 96 pt added after review WR-02). At 78 pt three- and
//  four-digit values (128 and up) are still dropped; at 96 pt only four.
//
//  A malformed save (other than sixteen cells, or a value that is not a
//  power of two from 2 to `maximumValue`) yields no face and never traps
//  (D-07). Merge hides nothing from the player, so there is nothing to
//  withhold.
//

import Foundation

enum MergeFace {

    /// The small tile's window.
    static let compactSide = 3

    /// Merge draws its 3x3 window on the 96 pt selected tile too. The whole
    /// 4x4 there has 18.1 pt cells, so 16, 32 and 64 would draw at 7.97 pt,
    /// under the floor, and vanish as the tile grows from 78 to 96 pt. The
    /// window draws them at 10.7 pt and three-digit values at 8.3 pt.
    static let compactTileSide: CGFloat = 96

    /// The largest tile a 4x4 board can make, 2^17. A save holding anything
    /// larger is corrupt; rejecting it also bounds the window sums in
    /// `compactOrigin`, which a pair of 2^62 tiles would overflow.
    static let maximumValue = 1 << 17

    /// The whole saved board, or nil when it does not hold exactly sixteen
    /// cells or a tile's value is not a power of two from 2 to
    /// `maximumValue`.
    static func face(from save: MergeSaveState) -> BoardFace? {
        let cells = save.board.cells
        guard cells.count == 16 else { return nil }
        for tile in cells {
            guard let value = tile?.value else { continue }
            guard value >= 2, value <= maximumValue, value & (value - 1) == 0 else { return nil }
        }
        let values = cells.map { $0?.value ?? 0 }
        return board(values)
    }

    /// The face of a 4x4 board of values (0 for empty), with its 3x3
    /// compact window.
    private static func board(_ values: [Int]) -> BoardFace? {
        let origin = compactOrigin(values: values)
        return BoardFace(
            columns: 4, rows: 4, cells: values.map(faceCell(value:)), isCropped: false,
            compactWindow: FaceWindow(
                row: origin.row, column: origin.col, side: compactSide, maxTileSide: compactTileSide
            )
        )
    }

    /// The origin of the 3x3 window a small tile draws: the window with the
    /// most tiles, a tie to the one whose tiles add up to more, a further
    /// tie to the first in row-major order. The origin stays in `0...1` both
    /// ways, so the window never leaves the board. Anything but sixteen
    /// values gives (0, 0). The totals add with wrapping, so even values no
    /// save can hold never trap here.
    static func compactOrigin(values: [Int]) -> (row: Int, col: Int) {
        guard values.count == 16 else { return (0, 0) }
        var best = (row: 0, col: 0)
        var bestScore = (tiles: -1, total: -1)
        for top in 0...(4 - compactSide) {
            for left in 0...(4 - compactSide) {
                var score = (tiles: 0, total: 0)
                for row in top..<(top + compactSide) {
                    for col in left..<(left + compactSide) where values[row * 4 + col] > 0 {
                        score.tiles += 1
                        score.total &+= values[row * 4 + col]
                    }
                }
                if score.tiles > bestScore.tiles
                    || (score.tiles == bestScore.tiles && score.total > bestScore.total) {
                    best = (top, left)
                    bestScore = score
                }
            }
        }
        return best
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
    /// changes exactly the cells that differ from the board before it. The
    /// compact window is the opening's, by the same rule as a save: rows 2
    /// to 4, columns 1 to 3, where the 16 is made.
    static let script: FaceScript = {
        let frames = boards
        let opening = board(frames[0]) ?? .empty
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
                opens: [.merge(mode)],
                isResumable: { $0.isResumable },
                face: { MergeFace.face(from: $0) }
            )
        }
    }
}
