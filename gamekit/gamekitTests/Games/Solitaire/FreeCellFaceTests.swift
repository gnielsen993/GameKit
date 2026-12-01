//
//  FreeCellFaceTests.swift
//  gamekitTests
//
//  FreeCell's mini-board mapper (Phase 19.2): the real foundations and four
//  column tops from the single save slot (D-01), nil and no trap for a
//  malformed save (D-07), the one resumable rule (D-09), and an authored
//  script the rules allow (D-03).
//

import Testing
import Foundation
@testable import gamekit

@Suite("FreeCellFace")
@MainActor
struct FreeCellFaceTests {

    @Test("the face is 4 by 2, cropped, foundations over the first four column tops")
    func faceIsTheRealTable() throws {
        let save = SaveFixtures.freeCellValid()
        let face = try #require(FreeCellFace.face(from: save))
        #expect(face.columns == 4 && face.rows == 2)
        #expect(face.isCropped)
        #expect(face.cells[0] == CardFaceCell.emptyFoundation)
        #expect(face.cells[1] == CardFaceCell.faceUp(.ace, .hearts))
        #expect(face.cells[2] == CardFaceCell.emptyFoundation)
        #expect(face.cells[3] == CardFaceCell.emptyFoundation)
        for column in 0..<4 {
            let top = try #require(save.board.columns[column].last)
            #expect(face.cells[4 + column] == CardFaceCell.cell(for: top))
            #expect(SolitaireFaceTests.card(from: face.cells[4 + column])?.rank == top.rank)
        }
    }

    @Test("row 1 skips empty columns, every card is face up, and the free cells are not drawn")
    func rowOneIsTheColumnTops() throws {
        let save = SaveFixtures.freeCellValid()
        let face = try #require(FreeCellFace.face(from: save))
        #expect(face.cells.allSatisfy { $0.tone != .cardBack })

        var board = save.board
        board.columns[0] = []
        board.columns[2] = []
        board.freeCells = [nil, nil, nil, nil]
        let shifted = try #require(FreeCellFace.face(from: SaveFixtures.freeCell(board: board)))
        let expected = [1, 3, 4, 5].map { CardFaceCell.cell(for: board.columns[$0].last!) }
        #expect(Array(shifted.cells[4..<8]) == expected)

        var noFreeCells = save.board
        noFreeCells.freeCells = [nil, nil, nil, nil]
        #expect(save.board.freeCells.contains { $0 != nil })
        #expect(FreeCellFace.face(from: SaveFixtures.freeCell(board: noFreeCells)) == face)
    }

    @Test("three foundations, seven columns and three free cells each give nil")
    func malformedSavesGiveNil() {
        let malformed = SaveFixtures.freeCellMalformed()
        #expect(malformed.board.columns.count == 7)
        #expect(FreeCellFace.face(from: malformed) == nil)
        let threeFoundations = SaveFixtures.reencoded(SaveFixtures.freeCellValid()) { object in
            var board = object["board"] as! [String: Any]
            board["foundations"] = Array((board["foundations"] as! [Any]).dropLast())
            object["board"] = board
        }
        #expect(FreeCellFace.face(from: threeFoundations) == nil)
        let threeFreeCells = SaveFixtures.reencoded(SaveFixtures.freeCellValid()) { object in
            var board = object["board"] as! [String: Any]
            board["freeCells"] = Array((board["freeCells"] as! [Any]).dropLast())
            object["board"] = board
        }
        #expect(threeFreeCells.board.freeCells.count == 3)
        #expect(FreeCellFace.face(from: threeFreeCells) == nil)
    }

    @Test("isResumable is true for the valid fixture")
    func resumableRule() {
        #expect(SaveFixtures.freeCellValid().isResumable)
    }

    @Test("exactly one slot, keyed by FreeCellSaveState.currentKey")
    func singleSlot() {
        let slots = FreeCellFace.slots
        #expect(slots.count == 1)
        #expect(slots.first?.key == FreeCellSaveState.currentKey)
        #expect(slots.first?.kind == .freeCell)
    }

    @Test("the script is well formed and every card it plays up is legal and was a column top")
    func scriptIsLegal() throws {
        let script = FreeCellFace.script
        #expect(script.isWellFormed)
        #expect(GameKind.freeCell.faceScript == script)
        #expect(script != SolitaireFace.script)

        for played in 1...script.steps.count {
            let before = script.frame(after: played - 1)
            let after = script.frame(after: played)
            let foundations: [CardRank?] = try (0..<4).map { index in
                guard before.cells[index].tone != CardFaceCell.emptyFoundation.tone else { return nil }
                return try #require(SolitaireFaceTests.card(from: before.cells[index])).rank
            }
            let arrived = (0..<4).filter { before.cells[$0] != after.cells[$0] }
            #expect(arrived.count == 1, "step \(played)")
            for index in arrived {
                let card = try #require(SolitaireFaceTests.card(from: after.cells[index]), "step \(played)")
                #expect(FreeCellBoard(dealNumber: 1).foundationIndex(for: card.suit) == index, "step \(played)")
                #expect(FreeCellRules.canMoveToFoundation(card, foundations: foundations), "step \(played)")
                #expect(before.cells[4..<8].contains(after.cells[index]), "step \(played)")
            }
        }
    }
}

extension SaveFixtures {

    static func freeCell(board: FreeCellBoard) -> FreeCellSaveState {
        FreeCellSaveState(
            board: board,
            dealNumber: 1,
            difficulty: FreeCellDifficulty.easy.rawValue,
            elapsedSeconds: 30,
            savedAt: .now
        )
    }

    /// Deal 1 with the ace of hearts up on its foundation and the top of
    /// the last column parked in a free cell.
    static func freeCellValid() -> FreeCellSaveState {
        var board = FreeCellBoard(dealNumber: 1)
        board.foundations = [nil, .ace, nil, nil]
        board.freeCells[0] = board.columns[7].removeLast()
        return freeCell(board: board)
    }

    /// The valid save with one column removed from its JSON.
    static func freeCellMalformed() -> FreeCellSaveState {
        reencoded(freeCellValid()) { object in
            var board = object["board"] as! [String: Any]
            board["columns"] = Array((board["columns"] as! [Any]).dropLast())
            object["board"] = board
        }
    }
}
