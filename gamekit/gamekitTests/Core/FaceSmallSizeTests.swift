//
//  FaceSmallSizeTests.swift
//  gamekitTests
//
//  The small-size rule at the drawer's 78 pt tile (Phase 19.2, plan 09,
//  Gabe 2026-12-01): a face's compact window on tiles of 78 pt and smaller
//  (Minesweeper 4x4, Merge 3x3, and Merge's also at 96 pt after review
//  WR-02), one large suit per card when rank and suit
//  do not fit, and empty foundations drawn as a faint slot. Sizes are the
//  ones the drawer uses: HomeGameTile insets the face by
//  `HomeGameTile.faceInsetFraction` of the tile on each side.
//

import Testing
import SwiftUI
import DesignKit
@testable import gamekit

@Suite("Face small-size rule")
@MainActor
struct FaceSmallSizeTests {

    /// The cell side `face` is drawn at on a tile `tile` points wide.
    private func cellSide(_ face: BoardFace, onTile tile: CGFloat) -> CGFloat {
        let drawn = face.drawn(onTile: tile)
        let inner = tile * (1 - 2 * HomeGameTile.faceInsetFraction)
        return FaceMetrics.cellSide(columns: drawn.columns, rows: drawn.rows, in: CGSize(width: inner, height: inner))
    }

    private func glyph(_ text: String, tone: FaceTone, in face: BoardFace, onTile tile: CGFloat) -> FaceGlyph? {
        FaceMetrics.drawnGlyph(for: FaceCell(glyph: text, tone: tone), cellSide: cellSide(face, onTile: tile))
    }

    // MARK: - The compact window

    @Test("a compact window must lie inside the face")
    func windowMustFit() {
        let cells = Array(repeating: FaceCell(), count: 25)
        #expect(BoardFace(columns: 5, rows: 5, cells: cells, compactWindow: FaceWindow(row: 1, column: 1, side: 4)) != nil)
        #expect(BoardFace(columns: 5, rows: 5, cells: cells, compactWindow: FaceWindow(row: 2, column: 0, side: 4)) == nil)
        #expect(BoardFace(columns: 5, rows: 5, cells: cells, compactWindow: FaceWindow(row: -1, column: 0, side: 3)) == nil)
        #expect(BoardFace(columns: 5, rows: 5, cells: cells, compactWindow: FaceWindow(row: 0, column: 0, side: 0)) == nil)
    }

    @Test("78 and 44 pt tiles draw the compact window, 96 and 160 pt the whole face; no window draws whole")
    func drawnBySize() throws {
        let cells = (0..<16).map { FaceCell(glyph: String($0), tone: .given) }
        let face = try #require(BoardFace(
            columns: 4, rows: 4, cells: cells, compactWindow: FaceWindow(row: 1, column: 0, side: 3)
        ))
        let compact = face.drawn(onTile: 78)
        #expect(compact.columns == 3 && compact.rows == 3 && compact.isCropped)
        #expect(compact.compactWindow == nil)
        #expect(compact.cells.map(\.glyph) == ["4", "5", "6", "8", "9", "10", "12", "13", "14"])
        #expect(face.drawn(onTile: 44) == compact)
        #expect(face.drawn(onTile: 96) == face)
        #expect(face.drawn(onTile: 160) == face)
        let plain = try #require(BoardFace(columns: 4, rows: 4, cells: cells))
        #expect(plain.drawn(onTile: 78) == plain)
        // A window that raises its own limit is drawn up to that size.
        let raised = try #require(BoardFace(
            columns: 4, rows: 4, cells: cells,
            compactWindow: FaceWindow(row: 1, column: 0, side: 3, maxTileSide: 96)
        ))
        #expect(raised.drawn(onTile: 96).columns == 3)
        #expect(raised.drawn(onTile: 97) == raised)
    }

    @Test("replacing keeps the compact window, so a script's frames all have it")
    func replacingKeepsWindow() throws {
        let window = FaceWindow(row: 0, column: 1, side: 2)
        let face = try #require(BoardFace(columns: 3, rows: 2, cells: Array(repeating: FaceCell(), count: 6), compactWindow: window))
        #expect(face.replacing([FaceChange(index: 0, cell: .blank)]).compactWindow == window)
    }

    // MARK: - Minesweeper

    @Test("Minesweeper: a saved face draws 4 by 4 inside its 5 by 5 at 78 pt, and its counts clear the floor")
    func minesweeperSaveAt78() throws {
        let save = SaveFixtures.minesweeperValid()
        let face = try #require(MinesweeperFace.face(from: save))
        let window = try #require(face.compactWindow)
        #expect(window.side == 4 && (0...1).contains(window.row) && (0...1).contains(window.column))
        let board = save.board
        let outer = MinesweeperFace.windowOrigin(rows: board.rows, cols: board.cols, cells: board.cells)
        let inner = MinesweeperFace.compactOrigin(rows: board.rows, cols: board.cols, cells: board.cells, outer: outer)
        #expect(inner.row == outer.row + window.row && inner.col == outer.col + window.column)
        #expect(face.drawn(onTile: 78).columns == 4)
        #expect(face.drawn(onTile: 78).cells.contains { $0.tone == .numbered })
        let count = try #require(glyph("3", tone: .numbered, in: face, onTile: 78))
        #expect(count.pointSize >= FaceMetrics.minimumGlyphPointSize)
        // 96 pt keeps the whole 5 by 5, which already draws counts.
        #expect(face.drawn(onTile: 96).columns == 5)
        #expect(glyph("3", tone: .numbered, in: face, onTile: 96) != nil)
    }

    @Test("Minesweeper: the 4 by 4 follows the worked edge inside the 5 by 5; nothing revealed keeps the first")
    func minesweeperCompactRule() {
        // 9 by 9, rows and columns 6 to 8 revealed: the 5 by 5 sits at (4, 4)
        // and the best 4 by 4 inside it at (5, 5), against the revealed block.
        let revealed = Set((6...8).flatMap { row in (6...8).map { row * 9 + $0 } })
        let cells = (0..<81).map { index in
            MinesweeperCell(isMine: false, adjacentMineCount: 0, state: revealed.contains(index) ? .revealed : .hidden)
        }
        let outer = MinesweeperFace.windowOrigin(rows: 9, cols: 9, cells: cells)
        #expect(outer == (4, 4))
        #expect(MinesweeperFace.compactOrigin(rows: 9, cols: 9, cells: cells, outer: outer) == (5, 5))
        let hidden = Array(repeating: MinesweeperCell(isMine: false, adjacentMineCount: 0), count: 81)
        #expect(MinesweeperFace.compactOrigin(rows: 9, cols: 9, cells: hidden, outer: (2, 3)) == (2, 3))
    }

    @Test("Minesweeper: the opening's 4 by 4 shows four of the five moves, with counts at 78 pt")
    func minesweeperOpeningAt78() throws {
        let script = MinesweeperFace.script
        #expect(script.opening.compactWindow == FaceWindow(row: 0, column: 1, side: 4))
        let first = script.frame(after: 1)
        #expect(first.drawn(onTile: 78).cells.filter { $0.tone == .numbered }.count == 8)
        #expect(glyph("2", tone: .numbered, in: first, onTile: 78) != nil)
        let visibleMoves = (1...script.steps.count).filter { step in
            script.frame(after: step).drawn(onTile: 78) != script.frame(after: step - 1).drawn(onTile: 78)
        }
        #expect(visibleMoves == [1, 2, 3, 4])
    }

    // MARK: - Merge

    @Test("Merge: the 3 by 3 with the most tiles, then the larger total, then the first in row-major order")
    func mergeCompactRule() {
        // Most tiles: the bottom-right window holds four.
        let most = [2, 0, 0, 0,
                    0, 0, 0, 0,
                    0, 0, 2, 2,
                    0, 0, 2, 2]
        #expect(MergeFace.compactOrigin(values: most) == (1, 1))
        // One tile in the top-left and the bottom-right windows: the larger
        // total wins.
        let total = [2, 0, 0, 0,
                     0, 0, 0, 0,
                     0, 0, 0, 0,
                     0, 0, 0, 64]
        #expect(MergeFace.compactOrigin(values: total) == (1, 1))
        // A tile every window holds, and an empty board: the first window.
        var shared = Array(repeating: 0, count: 16)
        shared[5] = 8
        #expect(MergeFace.compactOrigin(values: shared) == (0, 0))
        let empty = Array(repeating: 0, count: 16)
        #expect(MergeFace.compactOrigin(values: empty) == (0, 0))
        #expect(MergeFace.compactOrigin(values: [2, 4]) == (0, 0))
    }

    @Test("Merge: at 78 pt two-digit values clear the floor and 128 and 2048 are dropped; 160 pt draws the whole board")
    func mergeAt78() throws {
        let face = try #require(MergeFace.face(from: SaveFixtures.mergeValid()))
        #expect(face.compactWindow?.side == 3)
        #expect(face.drawn(onTile: 78).columns == 3)
        #expect(face.drawn(onTile: 160).columns == 4)
        let sixtyFour = try #require(glyph("64", tone: .strong, in: face, onTile: 78))
        #expect(sixtyFour.pointSize >= FaceMetrics.minimumGlyphPointSize)
        #expect(glyph("128", tone: .strong, in: face, onTile: 78) == nil)
        #expect(glyph("2048", tone: .strong, in: face, onTile: 78) == nil)
    }

    @Test("Merge: the 96 pt selected tile keeps the 3 by 3, so 16, 32 and 64 clear the floor at every drawer size that draws digits")
    func mergeAt96() throws {
        let face = try #require(MergeFace.face(from: SaveFixtures.mergeValid()))
        #expect(face.drawn(onTile: 96).columns == 3)
        for value in ["16", "32", "64"] {
            for tile in [CGFloat(78), 96] {
                let drawn = try #require(glyph(value, tone: .strong, in: face, onTile: tile), "\(value) at \(tile)")
                #expect(drawn.pointSize >= FaceMetrics.minimumGlyphPointSize)
            }
        }
        // Three digits fit the 96 pt window; four still do not.
        #expect(glyph("128", tone: .strong, in: face, onTile: 96) != nil)
        #expect(glyph("2048", tone: .strong, in: face, onTile: 96) == nil)
        // The whole 4 by 4 at 96 pt is what dropped them.
        let whole = try #require(BoardFace(columns: 4, rows: 4, cells: face.cells))
        #expect(glyph("64", tone: .strong, in: whole, onTile: 96) == nil)
    }

    @Test("Merge: the opening's 3 by 3 is where the 16 is made")
    func mergeOpeningAt78() {
        let script = MergeFace.script
        #expect(script.opening.compactWindow == FaceWindow(row: 1, column: 0, side: 3, maxTileSide: 96))
        for tile in [CGFloat(78), 96] {
            let last = script.frame(after: script.steps.count).drawn(onTile: tile)
            #expect(last.cells.contains(FaceCell(glyph: "16", tone: .strong)))
        }
    }

    // MARK: - Cards

    @Test("cards: at 78 and 96 pt one suit per card, red or black, clearing the floor; 160 pt draws rank and suit")
    func cardsDrawTheSuit() throws {
        let face = try #require(SolitaireFace.face(from: SaveFixtures.solitaireValid()))
        for tile in [CGFloat(78), 96] {
            let ace = try #require(glyph("A\u{2660}\u{FE0E}", tone: .cardBlack, in: face, onTile: tile))
            #expect(ace.text == "\u{2660}\u{FE0E}")
            #expect(ace.pointSize >= FaceMetrics.minimumGlyphPointSize)
            let ten = try #require(glyph("10\u{2665}\u{FE0E}", tone: .cardRed, in: face, onTile: tile))
            #expect(ten.text == "\u{2665}\u{FE0E}")
        }
        #expect(glyph("A\u{2660}\u{FE0E}", tone: .cardBlack, in: face, onTile: 160)?.text == "A\u{2660}\u{FE0E}")
        #expect(glyph("A\u{2660}\u{FE0E}", tone: .cardBlack, in: face, onTile: 44) == nil)
        // Only cards fall back to a last character.
        #expect(glyph("128", tone: .strong, in: face, onTile: 78) == nil)
    }

    @Test("cards: an empty foundation is a faint slot the locked palette fills, unlike open")
    func emptyFoundationIsVisible() throws {
        let face = try #require(FreeCellFace.face(from: SaveFixtures.freeCellValid()))
        #expect(face.cells[0] == CardFaceCell.emptyFoundation)
        let theme = Theme.resolve(preset: .classicMuted, scheme: .light)
        let ink = FaceInk(theme: theme, tint: GameKind.freeCell.accentColor(theme: theme), onTint: GameKind.freeCell.inkOnAccent)
        #expect(FacePalette.style(for: CardFaceCell.emptyFoundation, ink: ink).fill != nil)
        #expect(FacePalette.style(for: FaceCell(glyph: "", tone: .open), ink: ink).fill == nil)
        #expect(SolitaireFace.script.opening.cells[1] == CardFaceCell.emptyFoundation)
        #expect(FreeCellFace.script.opening.cells[0] == CardFaceCell.emptyFoundation)
    }
}
