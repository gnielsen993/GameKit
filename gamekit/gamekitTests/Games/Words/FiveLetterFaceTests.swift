//
//  FiveLetterFaceTests.swift
//  gamekitTests
//
//  Five Letter's mini-board mapper (Phase 19.2): the real guess rows with
//  their real marks (D-01), never the answer (D-08), nil and no trap for a
//  malformed save (D-07), one resumable rule shared by the game and the
//  catalog (D-09), and an authored script the feedback rule would produce
//  (D-03).
//

import Testing
import Foundation
@testable import gamekit

@Suite("FiveLetterFace")
@MainActor
struct FiveLetterFaceTests {

    @Test("the face is 5 by 6, uncropped, guess rows first and plain empty rows after")
    func faceShape() throws {
        let save = SaveFixtures.fiveLetterValid()
        let face = try #require(FiveLetterFace.face(from: save))
        #expect(face.columns == 5 && face.rows == 6)
        #expect(!face.isCropped)
        for (row, guess) in save.guesses.enumerated() {
            let letters = Array(guess.word)
            for column in 0..<5 {
                #expect(face.cells[row * 5 + column].glyph == String(letters[column]).uppercased())
            }
        }
        for index in (save.guesses.count * 5)..<30 {
            #expect(face.cells[index] == FaceCell(glyph: "", tone: .plain))
        }
    }

    @Test("correct is strong, present soft, absent muted, and the glyph is the uppercased letter")
    func markMapping() throws {
        let save = SaveFixtures.fiveLetter(
            guesses: [FiveLetterGuess(word: "crane", marks: [.absent, .present, .absent, .absent, .correct])],
            answer: "SHORE"
        )
        let face = try #require(FiveLetterFace.face(from: save))
        #expect(Array(face.cells[0..<5]) == [
            FaceCell(glyph: "C", tone: .muted),
            FaceCell(glyph: "R", tone: .soft),
            FaceCell(glyph: "A", tone: .muted),
            FaceCell(glyph: "N", tone: .muted),
            FaceCell(glyph: "E", tone: .strong),
        ])
        let valid = SaveFixtures.fiveLetterValid()
        let validFace = try #require(FiveLetterFace.face(from: valid))
        for (row, guess) in valid.guesses.enumerated() {
            for (column, mark) in guess.marks.enumerated() {
                let expected: FaceTone = mark == .correct ? .strong : mark == .present ? .soft : .muted
                #expect(validFace.cells[row * 5 + column].tone == expected)
            }
        }
    }

    @Test("two saves differing only in their answer give identical faces; no row spells an unguessed answer")
    func noLeak() throws {
        let save = SaveFixtures.fiveLetterValid(answer: "SHORE")
        let other = SaveFixtures.fiveLetter(guesses: save.guesses, answer: "QUEEN")
        let face = try #require(FiveLetterFace.face(from: save))
        #expect(FiveLetterFace.face(from: other) == face)

        let rows = (0..<6).map { row in face.cells[(row * 5)..<(row * 5 + 5)].map(\.glyph).joined() }
        #expect(!rows.contains("SHORE"))

        let solved = SaveFixtures.fiveLetter(
            guesses: save.guesses + [FiveLetterGuess(word: "SHORE", marks: FiveLetterFeedback.evaluate(guess: "SHORE", answer: "SHORE"))],
            answer: "SHORE"
        )
        let solvedFace = try #require(FiveLetterFace.face(from: solved))
        let solvedRows = (0..<6).map { row in solvedFace.cells[(row * 5)..<(row * 5 + 5)].map(\.glyph).joined() }
        #expect(solvedRows.contains("SHORE"))
    }

    @Test("seven guesses, a four-letter guess and a guess with four marks each give nil")
    func malformedSavesGiveNil() {
        let valid = SaveFixtures.fiveLetterValid()
        let guess = valid.guesses[0]
        let seven = SaveFixtures.fiveLetter(guesses: Array(repeating: guess, count: 7), answer: "SHORE")
        #expect(FiveLetterFace.face(from: seven) == nil)
        let short = SaveFixtures.fiveLetter(
            guesses: [FiveLetterGuess(word: "CRAN", marks: guess.marks)], answer: "SHORE"
        )
        #expect(FiveLetterFace.face(from: short) == nil)
        let malformed = SaveFixtures.fiveLetterMalformed()
        #expect(malformed.guesses[0].marks.count == 4)
        #expect(FiveLetterFace.face(from: malformed) == nil)
    }

    @Test("isResumable: false with no guesses, true with one and a known mode, false with mode bogus")
    func resumableRule() {
        let guess = SaveFixtures.fiveLetterValid().guesses[0]
        #expect(!SaveFixtures.fiveLetter(guesses: [], answer: "SHORE").isResumable)
        #expect(SaveFixtures.fiveLetter(guesses: [guess], answer: "SHORE").isResumable)
        #expect(!SaveFixtures.fiveLetter(guesses: [guess], answer: "SHORE", mode: "bogus").isResumable)
    }

    @Test("the view model offers a save exactly when isResumable says so")
    func viewModelAgrees() {
        let empty = SaveFixtures.fiveLetter(guesses: [], answer: "SHORE", assistsUsed: 1)
        let emptyDefaults = SaveFixtures.isolatedDefaults()
        SaveFixtures.store(empty, key: FiveLetterSaveState.key(mode: .unlimited), in: emptyDefaults)
        let emptyModel = FiveLetterViewModel(mode: .unlimited, userDefaults: emptyDefaults)
        #expect(emptyModel.pendingSaveState == nil)
        #expect(!empty.isResumable)

        let one = SaveFixtures.fiveLetter(guesses: [SaveFixtures.fiveLetterValid().guesses[0]], answer: "SHORE")
        let oneDefaults = SaveFixtures.isolatedDefaults()
        SaveFixtures.store(one, key: FiveLetterSaveState.key(mode: .unlimited), in: oneDefaults)
        let oneModel = FiveLetterViewModel(mode: .unlimited, userDefaults: oneDefaults)
        #expect(oneModel.pendingSaveState != nil)
        #expect(one.isResumable)
    }

    @Test("the script is well formed, its first row is CRANE's real marks, and it ends on SHORE all correct")
    func scriptIsLegal() {
        let script = FiveLetterFace.script
        #expect(script.isWellFormed)
        #expect(GameKind.fiveLetter.faceScript == script)

        let opening = script.frame(after: 0)
        let opener = opening.cells[0..<5].map(\.glyph).joined()
        #expect(opener == "CRANE")
        let marks = FiveLetterFeedback.evaluate(guess: "CRANE", answer: "SHORE")
        #expect(opening.cells[0..<5].map(\.tone) == marks.map(FiveLetterFace.tone(for:)))

        let last = script.frame(after: script.steps.count)
        let second = Array(last.cells[5..<10])
        #expect(second.map(\.glyph).joined() == "SHORE")
        #expect(second.allSatisfy { $0.tone == .strong })
        #expect(FiveLetterFeedback.evaluate(guess: "SHORE", answer: "SHORE").allSatisfy { $0 == .correct })
        #expect(WordLexicon.isAllowedFiveLetterGuess("CRANE"))
        #expect(WordLexicon.isAllowedFiveLetterGuess("SHORE"))
    }

    @Test("two slots, one per mode, keyed by FiveLetterSaveState.key")
    func slotsCoverEveryKey() {
        let keys = Set(FiveLetterFace.slots.map(\.key))
        #expect(keys == Set(FiveLetterMode.allCases.map { FiveLetterSaveState.key(mode: $0) }))
        #expect(FiveLetterFace.slots.count == 2)
        #expect(!keys.contains(FiveLetterDailyResult.key))
        #expect(FiveLetterFace.slots.allSatisfy { $0.kind == .fiveLetter })
    }
}

extension SaveFixtures {

    static func fiveLetter(
        guesses: [FiveLetterGuess],
        answer: String,
        mode: String = FiveLetterMode.unlimited.rawValue,
        assistsUsed: Int? = nil
    ) -> FiveLetterSaveState {
        FiveLetterSaveState(
            answer: answer,
            guesses: guesses,
            mode: mode,
            puzzleId: "fixture-five",
            elapsedSeconds: 30,
            savedAt: .now,
            assistsUsed: assistsUsed
        )
    }

    /// CRANE and SLOTH played against `answer`, marked by the real feedback
    /// function.
    static func fiveLetterValid(answer: String = "SHORE") -> FiveLetterSaveState {
        let guesses = ["CRANE", "SLOTH"].map { word in
            FiveLetterGuess(word: word, marks: FiveLetterFeedback.evaluate(guess: word, answer: answer))
        }
        return fiveLetter(guesses: guesses, answer: answer)
    }

    /// The valid save with one mark removed from its first guess's JSON.
    static func fiveLetterMalformed() -> FiveLetterSaveState {
        reencoded(fiveLetterValid()) { object in
            var guesses = object["guesses"] as! [[String: Any]]
            guesses[0]["marks"] = Array((guesses[0]["marks"] as! [Any]).dropLast())
            object["guesses"] = guesses
        }
    }
}
