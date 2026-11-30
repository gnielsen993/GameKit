//
//  SudokuFaceTests.swift
//  gamekitTests
//
//  Sudoku's mini-board mapper (Phase 19.2): one real 3x3 box (D-01), never
//  the solution (D-08), nil and no trap for a malformed save (D-07), and the
//  one resumable rule (D-09).
//

import Testing
import Foundation
@testable import gamekit

@Suite("SudokuFace")
@MainActor
struct SudokuFaceTests {

    @Test("the face is 3 by 3, cropped, and every cell is the source cell of the chosen box")
    func faceIsTheRealBox() throws {
        let save = SaveFixtures.sudokuValid()
        let face = try #require(SudokuFace.face(from: save))
        #expect(face.columns == 3 && face.rows == 3)
        #expect(face.isCropped)

        let chosen = SudokuFace.boxIndex(for: save.cells)
        #expect(chosen == 4)
        let top = (chosen / 3) * 3, left = (chosen % 3) * 3
        for row in 0..<3 {
            for column in 0..<3 {
                let source = save.cells[(top + row) * 9 + left + column]
                let drawn = face.cells[row * 3 + column]
                switch source {
                case .given(let value):
                    #expect(drawn == FaceCell(glyph: String(value), tone: .given))
                case .user(let value):
                    #expect(drawn == FaceCell(glyph: String(value), tone: .entered))
                case .empty:
                    #expect(drawn == FaceCell(glyph: "", tone: .plain))
                }
            }
        }
    }

    @Test("a save with no entries shows box 0")
    func noEntriesShowsBoxZero() {
        let cells = SaveFixtures.sudokuCells(entries: [:])
        #expect(SudokuFace.boxIndex(for: cells) == 0)
    }

    @Test("a tie between two boxes picks the lower number")
    func tiePicksLowerBox() {
        // One entry in box 7 (row 7, col 4) and one in box 2 (row 0, col 8).
        let cells = SaveFixtures.sudokuCells(entries: [7 * 9 + 4: 3, 0 * 9 + 8: 4])
        #expect(SudokuFace.boxIndex(for: cells) == 2)
    }

    @Test("the face is unchanged when the solution and givens strings change")
    func faceNeverReadsSolutionOrGivens() throws {
        let save = SaveFixtures.sudokuValid()
        let other = SaveFixtures.sudoku(
            cells: save.cells,
            givens: String(repeating: "0", count: 81),
            solution: String(repeating: "9", count: 81)
        )
        let face = try #require(SudokuFace.face(from: save))
        #expect(SudokuFace.face(from: other) == face)
    }

    @Test("80 cells, 82 cells and a value of 12 each give no face")
    func malformedSavesGiveNil() {
        #expect(SudokuFace.face(from: SaveFixtures.sudokuMalformed()) == nil)
        let cells = SaveFixtures.sudokuCells()
        #expect(SudokuFace.face(from: SaveFixtures.sudoku(cells: cells + [.empty(notes: [])])) == nil)
        var bad = cells
        bad[40] = .user(12)
        #expect(SudokuFace.face(from: SaveFixtures.sudoku(cells: bad)) == nil)
        var badGiven = cells
        badGiven[0] = .given(0)
        #expect(SudokuFace.face(from: SaveFixtures.sudoku(cells: badGiven)) == nil)
    }

    @Test("the script is well formed and its last frame holds nine distinct digits")
    func scriptIsWellFormed() {
        let script = SudokuFace.script
        #expect(script.isWellFormed)
        let digits = script.frame(after: script.steps.count).cells.map(\.glyph)
        #expect(Set(digits) == Set((1...9).map(String.init)))
        #expect(GameKind.sudoku.faceScript == script)
    }

    @Test("isResumable is true for a valid save and false when the solution is not a board")
    func resumableRule() {
        #expect(SaveFixtures.sudokuValid().isResumable)
        let broken = SaveFixtures.sudoku(cells: SaveFixtures.sudokuCells(), solution: "not a board")
        #expect(!broken.isResumable)
    }

    @Test("eight slots, one per difficulty and mode, keyed by SudokuSaveState.key")
    func slotsCoverEveryKey() {
        let keys = Set(SudokuFace.slots.map(\.key))
        let expected = Set(SudokuDifficulty.allCases.flatMap { difficulty in
            SudokuGameMode.allCases.map { SudokuSaveState.key(difficulty: difficulty, gameMode: $0) }
        })
        #expect(keys == expected)
        #expect(SudokuFace.slots.count == 8)
        #expect(SudokuFace.slots.allSatisfy { $0.kind == .sudoku })
    }
}
