//
//  WordGridFaceTests.swift
//  gamekitTests
//
//  Word Grid's mini-board mapper (Phase 19.2): the whole real 4x4 letter
//  board (D-01), built from the letters alone so no found or unfound word
//  shapes it (D-08), nil and no trap for a malformed save (D-07), one
//  resumable rule shared by the game and the catalog (D-09), and an
//  authored trace the real engine accepts (D-03).
//

import Testing
import Foundation
@testable import gamekit

@Suite("WordGridFace")
@MainActor
struct WordGridFaceTests {

    @Test("the face is 4 by 4, uncropped, and cell r*4+c is the uppercased letter at row r column c, plain")
    func faceShape() throws {
        let save = SaveFixtures.wordGrid(boardRows: ["cats", "ROPE", "Lint", "MUDS"], foundWords: ["CAT"])
        let face = try #require(WordGridFace.face(from: save))
        #expect(face.columns == 4 && face.rows == 4)
        #expect(!face.isCropped)
        for (row, letters) in save.boardRows.enumerated() {
            for (column, letter) in Array(letters).enumerated() {
                #expect(face.cells[row * 4 + column] == FaceCell(glyph: String(letter).uppercased(), tone: .plain))
            }
        }
    }

    @Test("the face depends on boardRows only: words, hints and score leave it identical")
    func faceReadsBoardOnly() throws {
        let save = SaveFixtures.wordGridValid()
        let face = try #require(WordGridFace.face(from: save))
        let other = SaveFixtures.wordGrid(
            boardRows: save.boardRows,
            foundWords: ["RAIN", "MID", "RAT"],
            score: 999,
            revealedWords: ["PELT"],
            hintPath: [WordGridPosition(row: 0, column: 0), WordGridPosition(row: 1, column: 1)],
            hintWord: "PA"
        )
        #expect(WordGridFace.face(from: other) == face)
        let bare = SaveFixtures.wordGrid(boardRows: save.boardRows, foundWords: [])
        #expect(WordGridFace.face(from: bare) == face)
    }

    @Test("three rows, a five-letter row and an empty row each give nil")
    func malformedSavesGiveNil() {
        let malformed = SaveFixtures.wordGridMalformed()
        #expect(malformed.boardRows.count == 3)
        #expect(WordGridFace.face(from: malformed) == nil)
        let wide = SaveFixtures.wordGrid(boardRows: ["PELOS", "RATN", "SMID", "HOGU"], foundWords: ["RAIN"])
        #expect(WordGridFace.face(from: wide) == nil)
        let empty = SaveFixtures.wordGrid(boardRows: ["PELO", "", "SMID", "HOGU"], foundWords: ["RAIN"])
        #expect(WordGridFace.face(from: empty) == nil)
    }

    @Test("isResumable: needs a found or revealed word, a known mode and a 4 by 4 board")
    func resumableRule() {
        let rows = SaveFixtures.wordGridValid().boardRows
        #expect(!SaveFixtures.wordGrid(boardRows: rows, foundWords: []).isResumable)
        #expect(SaveFixtures.wordGrid(boardRows: rows, foundWords: ["RAIN"]).isResumable)
        #expect(SaveFixtures.wordGrid(boardRows: rows, foundWords: [], revealedWords: ["RAIN"]).isResumable)
        #expect(!SaveFixtures.wordGrid(boardRows: rows, foundWords: ["RAIN"], mode: "bogus").isResumable)
        #expect(!SaveFixtures.wordGridMalformed().isResumable)
    }

    @Test("the view model offers a save exactly when isResumable says so")
    func viewModelAgrees() {
        let rows = SaveFixtures.wordGridValid().boardRows
        let none = SaveFixtures.wordGrid(boardRows: rows, foundWords: [])
        let noneDefaults = SaveFixtures.isolatedDefaults()
        SaveFixtures.store(none, key: WordGridSaveState.key(mode: .relaxed), in: noneDefaults)
        let noneModel = WordGridViewModel(mode: .relaxed, userDefaults: noneDefaults)
        #expect(noneModel.pendingSaveState == nil)
        #expect(!none.isResumable)

        let one = SaveFixtures.wordGrid(boardRows: rows, foundWords: ["RAIN"])
        let oneDefaults = SaveFixtures.isolatedDefaults()
        SaveFixtures.store(one, key: WordGridSaveState.key(mode: .relaxed), in: oneDefaults)
        let oneModel = WordGridViewModel(mode: .relaxed, userDefaults: oneDefaults)
        #expect(oneModel.pendingSaveState != nil)
        #expect(one.isResumable)
    }

    @Test("the script is well formed and traces a legal path spelling a word the engine finds on the opening")
    func scriptIsLegal() throws {
        let script = WordGridFace.script
        #expect(script.isWellFormed)
        #expect(GameKind.wordGrid.faceScript == script)

        let board = WordGridFace.openingRows.map { Array($0) }
        let opening = script.frame(after: 0)
        #expect(opening.columns == 4 && opening.rows == 4)
        #expect(opening.cells.map(\.glyph).joined() == WordGridFace.openingRows.joined())
        #expect(opening.cells.allSatisfy { $0.tone == .plain })

        let path = WordGridFace.tracedPath.map { WordGridPosition(row: $0.row, column: $0.column) }
        #expect(script.steps.count == path.count)
        for (step, position) in path.enumerated() {
            #expect(WordGridEngine.canAppend(position, to: Array(path.prefix(step))), "step \(step + 1)")
            let changes = script.steps[step]
            #expect(changes.map(\.index) == [position.row * 4 + position.column])
            #expect(changes.allSatisfy { $0.cell.tone == .strong })
        }
        let word = WordGridEngine.word(for: path, board: board)
        let last = script.frame(after: script.steps.count)
        let traced = path.map { last.cells[$0.row * 4 + $0.column].glyph }.joined()
        #expect(traced == word)
        #expect(word == "RAIN")
        #expect(WordGridEngine.playableWords(on: board).contains(word))
    }

    @Test("two slots, one per mode, keyed by WordGridSaveState.key")
    func slotsCoverEveryKey() {
        let keys = Set(WordGridFace.slots.map(\.key))
        #expect(keys == Set(WordGridMode.allCases.map { WordGridSaveState.key(mode: $0) }))
        #expect(WordGridFace.slots.count == 2)
        #expect(WordGridFace.slots.allSatisfy { $0.kind == .wordGrid })
    }
}

extension SaveFixtures {

    static func wordGrid(
        boardRows: [String],
        foundWords: [String],
        mode: String = WordGridMode.relaxed.rawValue,
        score: Int = 1,
        revealedWords: [String]? = nil,
        hintPath: [WordGridPosition]? = nil,
        hintWord: String? = nil
    ) -> WordGridSaveState {
        WordGridSaveState(
            boardRows: boardRows,
            foundWords: foundWords,
            mode: mode,
            score: score,
            remainingSeconds: 0,
            savedAt: .now,
            revealedWords: revealedWords,
            hintPath: hintPath,
            hintWord: hintWord
        )
    }

    /// The authored opening board with RAIN found.
    static func wordGridValid() -> WordGridSaveState {
        wordGrid(boardRows: WordGridFace.openingRows, foundWords: ["RAIN"])
    }

    /// The valid save with its last row removed from the encoded JSON.
    static func wordGridMalformed() -> WordGridSaveState {
        reencoded(wordGridValid()) { object in
            object["boardRows"] = Array((object["boardRows"] as! [Any]).dropLast())
        }
    }
}
