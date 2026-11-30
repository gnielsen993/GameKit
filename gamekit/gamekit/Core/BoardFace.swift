//
//  BoardFace.swift
//  gamekit
//
//  The mini-board face model (Phase 19.2): what a game tile wears. A face is
//  a small grid of cells, each a glyph and a tone. A saved game maps its own
//  position onto a face (D-01, D-02); a game with no save shows an authored
//  opening that a short script plays forward (D-03). Kept pure (Foundation
//  and CoreGraphics only) so every rule here is unit-testable without
//  SwiftUI. Colors are decided in one place, `FacePalette`; the view that
//  draws a face is `MiniBoardView`.
//

import Foundation
import CoreGraphics

/// What a cell means. The palette turns a tone into colors; a mapper never
/// picks a color itself.
nonisolated enum FaceTone: String, CaseIterable, Sendable {
    /// No cell is drawn.
    case none
    /// An ordinary empty cell.
    case plain
    /// Content fixed by the puzzle.
    case given
    /// The player's own entry.
    case entered
    /// A hidden cap.
    case raised
    /// A hidden cap carrying the player's flag.
    case flagged
    /// A revealed empty cell or an empty slot.
    case open
    /// A revealed cell showing a count (the glyph is the count).
    case numbered
    /// A cell the player ruled out.
    case crossed
    /// Full emphasis.
    case strong
    /// Half emphasis.
    case soft
    /// De-emphasised.
    case muted
    case cardRed
    case cardBlack
    case cardBack
}

nonisolated struct FaceCell: Equatable, Sendable {
    var glyph: String = ""
    var tone: FaceTone = .plain

    /// No glyph and nothing drawn.
    static let blank = FaceCell(glyph: "", tone: .none)
}

nonisolated struct FaceChange: Equatable, Sendable {
    let index: Int
    let cell: FaceCell
}

nonisolated struct BoardFace: Equatable, Sendable {
    let columns: Int
    let rows: Int
    /// Row-major, `columns * rows` long.
    let cells: [FaceCell]
    /// True when the face is a window onto a larger board (D-01).
    let isCropped: Bool

    /// Nil unless both dimensions are at least one and the cell count is
    /// exactly `columns * rows`. A mapper fed a malformed save gets nil here
    /// rather than a trap (D-07).
    init?(columns: Int, rows: Int, cells: [FaceCell], isCropped: Bool = false) {
        guard columns >= 1, rows >= 1, cells.count == columns * rows else { return nil }
        self.columns = columns
        self.rows = rows
        self.cells = cells
        self.isCropped = isCropped
    }

    private init(unchecked columns: Int, rows: Int, cells: [FaceCell], isCropped: Bool) {
        self.columns = columns
        self.rows = rows
        self.cells = cells
        self.isCropped = isCropped
    }

    /// One blank cell: the fallback when an authored opening fails to build.
    static let empty = BoardFace(unchecked: 1, rows: 1, cells: [.blank], isCropped: false)

    /// A copy with each change applied in order. A change whose index is out
    /// of range is ignored.
    func replacing(_ changes: [FaceChange]) -> BoardFace {
        var next = cells
        for change in changes where next.indices.contains(change.index) {
            next[change.index] = change.cell
        }
        return BoardFace(unchecked: columns, rows: rows, cells: next, isCropped: isCropped)
    }
}

/// An authored opening and the few moves that play it forward (sketch 011's
/// `{n, init, steps}` shape). Stored as data; no engine runs on the drawer.
nonisolated struct FaceScript: Equatable, Sendable {
    let opening: BoardFace
    let steps: [[FaceChange]]

    /// The opening with the first `played` steps applied, `played` clamped
    /// to `0...steps.count`.
    func frame(after played: Int) -> BoardFace {
        let count = min(max(played, 0), steps.count)
        return steps[..<count].reduce(opening) { $0.replacing($1) }
    }

    /// Three to five steps, none empty, every index inside the opening, and
    /// an opening that is not the fallback.
    var isWellFormed: Bool {
        guard opening != .empty, (3...5).contains(steps.count) else { return false }
        return steps.allSatisfy { step in
            !step.isEmpty && step.allSatisfy { opening.cells.indices.contains($0.index) }
        }
    }
}

/// What a tile shows: a face, and whether it is the player's saved position
/// (VoiceOver reads "In progress") or the authored opening.
nonisolated struct TileFace: Equatable, Sendable {
    let face: BoardFace
    let isSaved: Bool
}

/// Layout of a face inside whatever square the tile gives it. Geometry is
/// proportional to the cell, as `GameIconView` scales to its canvas.
nonisolated enum FaceMetrics {
    /// The small-size rule: a face keeps its tones at every tile size and
    /// drops any glyph that would be drawn below this floor, so a small tile
    /// (the 44 pt drawer strip) shows the board's shape with no smeared text;
    /// there is no separate small-size face and no icon fallback once a game
    /// has a face. Raised from 6 to 8 on 2026-11-30 after the iPhone 17
    /// screenshots: a 3x3 face on a 44 pt tile has 11 pt cells and drew
    /// 6.2 pt digits that could not be read. 78 and 96 pt tiles draw 11 pt
    /// and 13.6 pt digits and keep them.
    static let minimumGlyphPointSize: CGFloat = 8

    /// Gap between cells as a fraction of the cell side.
    static let gapFraction: CGFloat = 0.08

    /// The largest square cell side that fits `columns` by `rows` cells in
    /// `size`, with a gap of `gapFraction` of the side between cells.
    static func cellSide(columns: Int, rows: Int, in size: CGSize) -> CGFloat {
        guard columns >= 1, rows >= 1, size.width > 0, size.height > 0 else { return 0 }
        let across = CGFloat(columns) + gapFraction * CGFloat(columns - 1)
        let down = CGFloat(rows) + gapFraction * CGFloat(rows - 1)
        return min(size.width / across, size.height / down)
    }

    /// The rect of cell `index` (row-major), with the grid centered in `size`.
    /// `.zero` for an index outside the grid.
    static func cellRect(index: Int, columns: Int, rows: Int, in size: CGSize) -> CGRect {
        guard index >= 0, index < columns * rows else { return .zero }
        let side = cellSide(columns: columns, rows: rows, in: size)
        guard side > 0 else { return .zero }
        let gap = side * gapFraction
        let gridWidth = CGFloat(columns) * side + CGFloat(columns - 1) * gap
        let gridHeight = CGFloat(rows) * side + CGFloat(rows - 1) * gap
        let originX = (size.width - gridWidth) / 2
        let originY = (size.height - gridHeight) / 2
        let column = index % columns
        let row = index / columns
        return CGRect(
            x: originX + CGFloat(column) * (side + gap),
            y: originY + CGFloat(row) * (side + gap),
            width: side,
            height: side
        )
    }

    /// Point size for a glyph of `glyphLength` characters in a cell of
    /// `cellSide`, or nil when it would be under `minimumGlyphPointSize`
    /// (or there is no glyph).
    static func glyphPointSize(cellSide: CGFloat, glyphLength: Int) -> CGFloat? {
        guard glyphLength > 0, cellSide > 0 else { return nil }
        let factor: CGFloat
        switch glyphLength {
        case 1: factor = 0.56
        case 2: factor = 0.44
        case 3: factor = 0.34
        default: factor = 0.27
        }
        let size = cellSide * factor
        return size < minimumGlyphPointSize ? nil : size
    }
}
