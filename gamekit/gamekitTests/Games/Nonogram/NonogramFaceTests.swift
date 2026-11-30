//
//  NonogramFaceTests.swift
//  gamekitTests
//
//  Nonogram's mini-board mapper (Phase 19.2): the whole 5x5 grid or a true
//  5x5 window of a larger one (D-01) that never leaves the board, never the
//  saved solution (D-08), nil and no trap for a malformed save (D-07), the
//  one resumable rule now on the save state (D-09), and a script that only
//  fills squares of a real picture (D-03).
//

import Testing
import Foundation
@testable import gamekit

@Suite("NonogramFace")
@MainActor
struct NonogramFaceTests {

    // MARK: - Truth and mapping

    @Test("a 5x5 save is drawn whole and uncropped, cell for cell")
    func tinyFaceIsTheWholeGrid() throws {
        let save = SaveFixtures.nonogramValid(size: 5)
        let face = try #require(NonogramFace.face(from: save))
        #expect(face.columns == 5 && face.rows == 5)
        #expect(!face.isCropped)
        for (index, cell) in save.cells.enumerated() {
            #expect(face.cells[index] == Self.expected(cell))
        }
    }

    @Test("a larger save is a cropped 5x5 window, every cell its source cell")
    func largerFaceIsATrueWindow() throws {
        for size in [10, 15, 20] {
            let save = SaveFixtures.nonogramValid(size: size)
            let face = try #require(NonogramFace.face(from: save))
            #expect(face.columns == 5 && face.rows == 5)
            #expect(face.isCropped)
            let origin = NonogramFace.windowOrigin(size: size, cells: save.cells)
            for row in 0..<5 {
                for col in 0..<5 {
                    let source = save.cells[(origin.row + row) * size + origin.col + col]
                    #expect(face.cells[row * 5 + col] == Self.expected(source), "size \(size)")
                }
            }
        }
    }

    @Test("empty is plain, filled is strong, marked is crossed with a cross")
    func mappingFollowsState() throws {
        var cells = Array(repeating: NonogramCellState.empty, count: 25)
        cells[1] = .filled
        cells[2] = .marked
        let face = try #require(NonogramFace.face(from: SaveFixtures.nonogram(size: 5, cells: cells)))
        #expect(face.cells[0] == FaceCell(glyph: "", tone: .plain))
        #expect(face.cells[1] == FaceCell(glyph: "", tone: .strong))
        #expect(face.cells[2] == FaceCell(glyph: "×", tone: .crossed))
    }

    // MARK: - Window rule

    @Test("a 5x5 board's window is at (0, 0) wherever its marks are")
    func tinyWindowIsOrigin() {
        let cells = Self.cells(size: 5, filled: [24], marked: [23, 19])
        #expect(NonogramFace.windowOrigin(size: 5, cells: cells) == (0, 0))
    }

    @Test("all the marks in the bottom-right of a 15x15 board put the window at (10, 10)")
    func windowFollowsTheWork() {
        let corner = Set((12...14).flatMap { row in (12...14).map { row * 15 + $0 } })
        let cells = Self.cells(size: 15, filled: corner.filter { $0 % 2 == 0 }, marked: corner.filter { $0 % 2 == 1 })
        #expect(NonogramFace.windowOrigin(size: 15, cells: cells) == (10, 10))
    }

    @Test("equal scores resolve to the first window in row-major order")
    func tieGoesToRowMajorFirst() {
        // One filled square at (7, 6) and one at (7, 13) on a 15x15 board:
        // windows from (3...7, 2...6) and (3...7, 9...10) each hold one.
        let cells = Self.cells(size: 15, filled: [7 * 15 + 6, 7 * 15 + 13], marked: [])
        #expect(NonogramFace.windowOrigin(size: 15, cells: cells) == (3, 2))
    }

    @Test("more filled squares break a tie in worked squares")
    func filledBreaksTie() {
        // A marked square at (0, 0) and a filled one at (10, 10), far apart.
        let cells = Self.cells(size: 15, filled: [10 * 15 + 10], marked: [0])
        #expect(NonogramFace.windowOrigin(size: 15, cells: cells) == (6, 6))
    }

    @Test("on a 20x20 board the window never passes 15 in either direction")
    func windowStaysOnTheLargeBoard() {
        for index in [0, 19, 380, 399, 210, 17 * 20 + 3] {
            let cells = Self.cells(size: 20, filled: [index], marked: [])
            let origin = NonogramFace.windowOrigin(size: 20, cells: cells)
            #expect((0...15).contains(origin.row) && (0...15).contains(origin.col), "index \(index)")
        }
        #expect(NonogramFace.windowOrigin(size: 20, cells: Self.cells(size: 20, filled: [399], marked: [])) == (15, 15))
    }

    // MARK: - No leak (D-08)

    @Test("a different saved solution leaves the face identical, and an empty board shows no filled square")
    func faceNeverReadsTheSolution() throws {
        let save = SaveFixtures.nonogramValid(size: 15)
        let other = SaveFixtures.nonogram(size: 15, cells: save.cells, grid: String(repeating: "1", count: 225))
        #expect(other.isResumable)
        let face = try #require(NonogramFace.face(from: save))
        #expect(NonogramFace.face(from: other) == face)

        for size in [5, 15] {
            let empty = SaveFixtures.nonogram(
                size: size,
                cells: Array(repeating: .empty, count: size * size),
                grid: String(repeating: "1", count: size * size)
            )
            let emptyFace = try #require(NonogramFace.face(from: empty))
            #expect(!emptyFace.cells.contains { $0.tone == .strong }, "size \(size)")
        }
    }

    // MARK: - Malformed (D-07)

    @Test("224 cells at size 15, size 3, and an overflowing size each give no face")
    func malformedSavesGiveNil() {
        #expect(NonogramFace.face(from: SaveFixtures.nonogramMalformed()) == nil)
        let three = SaveFixtures.nonogram(size: 3, cells: Array(repeating: .filled, count: 9),
                                          grid: String(repeating: "1", count: 9))
        #expect(NonogramFace.face(from: three) == nil)
        let huge = SaveFixtures.reencoded(SaveFixtures.nonogramValid(size: 5)) { $0["size"] = Int.max }
        #expect(NonogramFace.face(from: huge) == nil)
        #expect(!huge.isResumable)
    }

    // MARK: - Resumable rule (D-09)

    @Test("isResumable: lives left, or none left while continuing; not a wrong size, a bad lock or a bad grid")
    func resumableRule() {
        let base = SaveFixtures.nonogramValid(size: 10, mode: .lives)
        #expect(base.livesRemaining > 0)
        #expect(base.isResumable)

        for continuation in ["gameOver", "practice"] {
            let continuing = SaveFixtures.reencoded(base) {
                $0["livesRemaining"] = 0
                $0["continuationState"] = continuation
            }
            #expect(continuing.isResumable, "\(continuation)")
        }
        let spent = SaveFixtures.reencoded(base) {
            $0["livesRemaining"] = 0
            $0.removeValue(forKey: "continuationState")
        }
        #expect(!spent.isResumable)

        let wrongSize = SaveFixtures.reencoded(base) { $0["difficulty"] = NonogramDifficulty.medium.rawValue }
        #expect(!wrongSize.isResumable)

        let badLock = SaveFixtures.reencoded(base) { $0["lockedCellIndices"] = [100] }
        #expect(!badLock.isResumable)

        let badGrid = SaveFixtures.reencoded(base) { $0["puzzleGrid"] = String(repeating: "2", count: 100) }
        #expect(!badGrid.isResumable)
    }

    // MARK: - Script (D-03)

    /// The picture the script fills: a heart, row-major on 5 by 5.
    private static let heart = "01010" + "11111" + "11111" + "01110" + "00100"

    @Test("the script is well formed and only fills squares of a valid 5x5 picture")
    func scriptIsLegal() {
        let script = NonogramFace.script
        #expect(script.isWellFormed)
        #expect(GameKind.nonogram.faceScript == script)
        #expect(NonogramPuzzle(id: "face-heart", title: "Heart", grid: Self.heart).isValid(for: 5))
        #expect(script.opening.cells.allSatisfy { $0 == FaceCell(glyph: "", tone: .plain) })
        let picture = Array(Self.heart)
        for played in 0...script.steps.count {
            let frame = script.frame(after: played)
            for (index, cell) in frame.cells.enumerated() where cell.tone == .strong {
                #expect(picture[index] == "1", "frame \(played): \(index) is not in the picture")
            }
        }
        let last = script.frame(after: script.steps.count)
        #expect(last.cells.map { $0.tone == .strong ? "1" : "0" }.joined() == Self.heart)
    }

    // MARK: - Slots

    @Test("eight slots, one per difficulty and mode, keyed by NonogramSaveState.key")
    func slotsCoverEveryKey() {
        let keys = Set(NonogramFace.slots.map(\.key))
        let expected = Set(NonogramDifficulty.allCases.flatMap { difficulty in
            NonogramGameMode.allCases.map { NonogramSaveState.key(difficulty: difficulty, gameMode: $0) }
        })
        #expect(keys == expected)
        #expect(NonogramFace.slots.count == 8)
        #expect(NonogramFace.slots.allSatisfy { $0.kind == .nonogram })
    }

    // MARK: - Helpers

    private static func expected(_ cell: NonogramCellState) -> FaceCell {
        switch cell {
        case .empty: return FaceCell(glyph: "", tone: .plain)
        case .filled: return FaceCell(glyph: "", tone: .strong)
        case .marked: return FaceCell(glyph: "×", tone: .crossed)
        }
    }

    private static func cells(size: Int, filled: Set<Int>, marked: Set<Int>) -> [NonogramCellState] {
        (0..<(size * size)).map { index in
            filled.contains(index) ? .filled : (marked.contains(index) ? .marked : .empty)
        }
    }
}

// MARK: - Fixtures

extension SaveFixtures {

    static func nonogram(
        size: Int,
        cells: [NonogramCellState],
        grid: String? = nil,
        mode: NonogramGameMode = .free,
        savedAt: Date = .now
    ) -> NonogramSaveState {
        let difficulty = NonogramDifficulty.allCases.first { $0.size == size }?.rawValue ?? "unknown"
        let solution = grid ?? String((0..<(size * size)).map { $0 % 3 == 0 ? Character("1") : Character("0") })
        return NonogramSaveState(
            puzzleId: "fixture-\(size)",
            puzzleGrid: solution,
            puzzleTitle: "Fixture",
            cells: cells,
            size: size,
            difficulty: difficulty,
            gameMode: mode.rawValue,
            livesRemaining: NonogramGameMode.livesPerPuzzle,
            lockedCellIndices: [],
            elapsedSeconds: 30,
            savedAt: savedAt
        )
    }

    /// A mid-game save of any size: a few squares filled and two crossed
    /// out in the top-left, the rest empty; a valid grid for the size.
    static func nonogramValid(size: Int, mode: NonogramGameMode = .free, savedAt: Date = .now) -> NonogramSaveState {
        var cells = Array(repeating: NonogramCellState.empty, count: size * size)
        for row in 0..<3 {
            for col in 0..<4 where (row + col) % 2 == 0 {
                cells[row * size + col] = .filled
            }
        }
        cells[3 * size] = .marked
        cells[3 * size + 1] = .marked
        return nonogram(size: size, cells: cells, mode: mode, savedAt: savedAt)
    }

    /// A 15x15 save with one cell removed from its encoded cells.
    static func nonogramMalformed() -> NonogramSaveState {
        reencoded(nonogramValid(size: 15)) { object in
            var cells = object["cells"] as! [Any]
            cells.removeLast()
            object["cells"] = cells
        }
    }
}
