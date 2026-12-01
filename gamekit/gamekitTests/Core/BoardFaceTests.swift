//
//  BoardFaceTests.swift
//  gamekitTests
//
//  The pure mini-board face model (Phase 19.2): the failable init, script
//  frames, and the glyph floor that keeps unreadable text off small tiles.
//

import Testing
import Foundation
import CoreGraphics
@testable import gamekit

@Suite("BoardFace")
nonisolated struct BoardFaceTests {

    private func cells(_ count: Int) -> [FaceCell] {
        Array(repeating: FaceCell(glyph: "1", tone: .given), count: count)
    }

    @Test("init accepts an exact count and rejects a short count or a zero dimension")
    func initValidatesShape() {
        #expect(BoardFace(columns: 3, rows: 2, cells: cells(6), isCropped: false) != nil)
        #expect(BoardFace(columns: 3, rows: 2, cells: cells(5), isCropped: false) == nil)
        #expect(BoardFace(columns: 0, rows: 2, cells: [], isCropped: false) == nil)
        #expect(BoardFace(columns: 2, rows: 0, cells: [], isCropped: false) == nil)
    }

    @Test("replacing ignores an out-of-range index")
    func replacingIgnoresOutOfRange() throws {
        let face = try #require(BoardFace(columns: 2, rows: 1, cells: cells(2), isCropped: false))
        let changed = face.replacing([
            FaceChange(index: 5, cell: .blank),
            FaceChange(index: -1, cell: .blank),
            FaceChange(index: 1, cell: .blank),
        ])
        #expect(changed.cells == [FaceCell(glyph: "1", tone: .given), .blank])
    }

    @Test("frame 0 is the opening; the last frame shows every step; played is clamped")
    func framesFoldSteps() throws {
        let opening = try #require(BoardFace(
            columns: 2, rows: 2,
            cells: Array(repeating: FaceCell(), count: 4),
            isCropped: false
        ))
        let script = FaceScript(opening: opening, steps: [
            [FaceChange(index: 0, cell: FaceCell(glyph: "a", tone: .entered))],
            [FaceChange(index: 1, cell: FaceCell(glyph: "b", tone: .entered))],
            [FaceChange(index: 2, cell: FaceCell(glyph: "c", tone: .entered))],
        ])
        #expect(script.frame(after: 0) == opening)
        #expect(script.frame(after: -3) == opening)
        let last = script.frame(after: script.steps.count)
        #expect(last.cells.map(\.glyph) == ["a", "b", "c", ""])
        #expect(script.frame(after: 99) == last)
        #expect(script.isWellFormed)
    }

    @Test("a script is ill-formed with too few steps, an empty step, or an index outside the opening")
    func wellFormedRejectsBadScripts() throws {
        let opening = try #require(BoardFace(columns: 2, rows: 1, cells: cells(2), isCropped: false))
        let step = [FaceChange(index: 0, cell: .blank)]
        #expect(!FaceScript(opening: opening, steps: [step, step]).isWellFormed)
        #expect(!FaceScript(opening: opening, steps: [step, [], step]).isWellFormed)
        #expect(!FaceScript(opening: opening, steps: [step, step, [FaceChange(index: 2, cell: .blank)]]).isWellFormed)
        #expect(!FaceScript(opening: .empty, steps: [step, step, step]).isWellFormed)
    }

    @Test("replacing ignores an index of -1 and an index equal to the cell count")
    func replacingIgnoresBoundaryIndexes() throws {
        let face = try #require(BoardFace(columns: 3, rows: 2, cells: cells(6), isCropped: true))
        let changed = face.replacing([
            FaceChange(index: -1, cell: .blank),
            FaceChange(index: face.cells.count, cell: .blank),
        ])
        #expect(changed == face)
        #expect(changed.isCropped)
    }

    @Test("frame(after: -3) is the opening; frame(after: count + 7) is the last frame")
    func framesClampBothEnds() throws {
        let opening = try #require(BoardFace(columns: 2, rows: 2, cells: Array(repeating: FaceCell(), count: 4)))
        let script = FaceScript(opening: opening, steps: (0..<4).map { index in
            [FaceChange(index: index, cell: FaceCell(glyph: "\(index)", tone: .entered))]
        })
        #expect(script.frame(after: -3) == script.opening)
        #expect(script.frame(after: script.steps.count + 7) == script.frame(after: script.steps.count))
        #expect(script.frame(after: script.steps.count) != script.frame(after: script.steps.count - 1))
    }

    @Test("ill-formed: two steps, six steps, an empty step, an out-of-range index")
    func wellFormedBounds() throws {
        let opening = try #require(BoardFace(columns: 2, rows: 2, cells: cells(4)))
        let step = [FaceChange(index: 0, cell: .blank)]
        #expect(!FaceScript(opening: opening, steps: Array(repeating: step, count: 2)).isWellFormed)
        #expect(!FaceScript(opening: opening, steps: Array(repeating: step, count: 6)).isWellFormed)
        #expect(!FaceScript(opening: opening, steps: [step, step, [], step]).isWellFormed)
        #expect(!FaceScript(opening: opening, steps: [step, step, [FaceChange(index: 4, cell: .blank)]]).isWellFormed)
        #expect(!FaceScript(opening: opening, steps: [step, step, [FaceChange(index: -1, cell: .blank)]]).isWellFormed)
        #expect(FaceScript(opening: opening, steps: Array(repeating: step, count: 3)).isWellFormed)
        #expect(FaceScript(opening: opening, steps: Array(repeating: step, count: 5)).isWellFormed)
    }

    @Test("a 5 by 6 face in a 62 pt square: every cell lies inside the square")
    func fiveBySixFitsSquare() {
        let square = CGRect(x: 0, y: 0, width: 62, height: 62)
        let columns = 5, rows = 6
        for index in 0..<(columns * rows) {
            let rect = FaceMetrics.cellRect(index: index, columns: columns, rows: rows, in: square.size)
            #expect(rect.width > 0)
            #expect(square.insetBy(dx: -0.0001, dy: -0.0001).contains(rect), "cell \(index): \(rect)")
        }
    }

    @Test("glyph floor: nil for three characters in an 11 pt cell, at least 6 for one in a 19 pt cell")
    func glyphFloor() throws {
        #expect(FaceMetrics.minimumGlyphPointSize == 8)
        #expect(FaceMetrics.glyphPointSize(cellSide: 11, glyphLength: 3) == nil)
        let size = try #require(FaceMetrics.glyphPointSize(cellSide: 19, glyphLength: 1))
        #expect(size >= 6)
        #expect(FaceMetrics.glyphPointSize(cellSide: 40, glyphLength: 0) == nil)
    }

    @Test("a 3x3 face keeps digits on 78 and 96 pt tiles and drops them on a 44 pt tile")
    func smallTileDropsGlyphs() throws {
        // HomeGameTile insets the face by `faceInsetFraction` on each side.
        func digitSize(onTile tile: CGFloat) -> CGFloat? {
            let face = tile * (1 - 2 * HomeGameTile.faceInsetFraction)
            let side = FaceMetrics.cellSide(columns: 3, rows: 3, in: CGSize(width: face, height: face))
            return FaceMetrics.glyphPointSize(cellSide: side, glyphLength: 1)
        }
        #expect(digitSize(onTile: 44) == nil)
        let grid = try #require(digitSize(onTile: 78))
        let selected = try #require(digitSize(onTile: 96))
        #expect(grid >= FaceMetrics.minimumGlyphPointSize)
        #expect(selected > grid)
    }

    @Test("glyph factors by length: 0.56, 0.44, 0.34, then 0.27")
    func glyphFactors() {
        #expect(abs((FaceMetrics.glyphPointSize(cellSide: 100, glyphLength: 1) ?? 0) - 56) < 0.001)
        #expect(abs((FaceMetrics.glyphPointSize(cellSide: 100, glyphLength: 2) ?? 0) - 44) < 0.001)
        #expect(abs((FaceMetrics.glyphPointSize(cellSide: 100, glyphLength: 3) ?? 0) - 34) < 0.001)
        #expect(abs((FaceMetrics.glyphPointSize(cellSide: 100, glyphLength: 6) ?? 0) - 27) < 0.001)
    }

    @Test("cells fit the frame, are square, and the grid is centered")
    func cellGeometry() {
        let size = CGSize(width: 100, height: 60)
        let side = FaceMetrics.cellSide(columns: 3, rows: 3, in: size)
        #expect(side > 0)
        let first = FaceMetrics.cellRect(index: 0, columns: 3, rows: 3, in: size)
        let last = FaceMetrics.cellRect(index: 8, columns: 3, rows: 3, in: size)
        #expect(first.width == first.height)
        #expect(abs(first.minY) < 0.001)
        #expect(abs(last.maxY - size.height) < 0.001)
        #expect(abs(first.minX - (size.width - last.maxX)) < 0.001)
        #expect(FaceMetrics.cellRect(index: 9, columns: 3, rows: 3, in: size) == .zero)
    }
}
