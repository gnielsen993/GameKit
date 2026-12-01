//
//  SolitaireFaceTests.swift
//  gamekitTests
//
//  Klondike's mini-board mapper (Phase 19.2): the real foundations and four
//  column tops (D-01), never a face-down card's rank or suit and never the
//  stock or waste (D-08), nil and no trap for a malformed save (D-07), the
//  one resumable rule (D-09), and an authored script the rules allow (D-03).
//

import Testing
import Foundation
@testable import gamekit

@Suite("SolitaireFace")
@MainActor
struct SolitaireFaceTests {

    @Test("the face is 4 by 2 and cropped")
    func faceShape() throws {
        let face = try #require(SolitaireFace.face(from: SaveFixtures.solitaireValid()))
        #expect(face.columns == 4 && face.rows == 2)
        #expect(face.isCropped)
    }

    @Test("row 0 is each foundation's top as a card of its suit, or the empty slot when empty")
    func rowZeroIsTheFoundations() throws {
        let save = SaveFixtures.solitaireValid()
        let face = try #require(SolitaireFace.face(from: save))
        #expect(face.cells[0] == FaceCell(glyph: "2\u{2660}\u{FE0E}", tone: .cardBlack))
        #expect(face.cells[1] == FaceCell(glyph: "A\u{2665}\u{FE0E}", tone: .cardRed))
        #expect(face.cells[2] == CardFaceCell.emptyFoundation)
        #expect(face.cells[3] == CardFaceCell.emptyFoundation)
    }

    @Test("row 1 is the top of the four leftmost non-empty columns; with three the fourth is blank")
    func rowOneIsTheColumnTops() throws {
        let save = SaveFixtures.solitaireValid()
        let face = try #require(SolitaireFace.face(from: save))
        for column in 0..<4 {
            let top = try #require(save.board.tableau[column].last)
            #expect(face.cells[4 + column] == FaceCell(glyph: top.rank.display + suitGlyph(top.suit),
                                                       tone: top.suit.isRed ? .cardRed : .cardBlack))
        }

        var board = save.board
        board.tableau[1] = []
        for column in 4..<7 { board.tableau[column] = [] }
        let three = try #require(SolitaireFace.face(from: SaveFixtures.solitaire(board: board)))
        let expected = [0, 2, 3].map { CardFaceCell.cell(for: board.tableau[$0].last!) }
        #expect(Array(three.cells[4..<7]) == expected)
        #expect(three.cells[7] == FaceCell.blank)
    }

    @Test("a face-up card is red for hearts and diamonds, black for spades and clubs, rank then suit")
    func faceUpCardTones() {
        for suit in CardSuit.allCases {
            for rank in CardRank.allCases {
                let cell = CardFaceCell.cell(for: PlayingCard(rank: rank, suit: suit, faceUp: true))
                #expect(cell.tone == (suit.isRed ? .cardRed : .cardBlack))
                #expect(cell.glyph == rank.display + suitGlyph(suit))
            }
        }
    }

    @Test("a face-down top card is a back with no glyph")
    func faceDownTopIsABack() throws {
        var board = SaveFixtures.solitaireValid().board
        let last = board.tableau[2].count - 1
        board.tableau[2][last].isFaceUp = false
        let face = try #require(SolitaireFace.face(from: SaveFixtures.solitaire(board: board)))
        #expect(face.cells[6] == FaceCell(glyph: "", tone: .cardBack))
    }

    @Test("changing every face-down card, reversing the stock and emptying the waste leave the face identical")
    func noLeak() throws {
        var board = SaveFixtures.solitaireValid().board
        let last = board.tableau[2].count - 1
        board.tableau[2][last].isFaceUp = false
        #expect(!board.waste.isEmpty)
        let original = try #require(SolitaireFace.face(from: SaveFixtures.solitaire(board: board)))

        var altered = board
        altered.tableau = altered.tableau.map { $0.map(Self.disguised) }
        altered.stock = altered.stock.map(Self.disguised).reversed()
        altered.waste = []
        #expect(altered.tableau[2].last?.rank != board.tableau[2].last?.rank
                || altered.tableau[2].last?.suit != board.tableau[2].last?.suit)
        let other = try #require(SolitaireFace.face(from: SaveFixtures.solitaire(board: altered)))
        #expect(other == original)
    }

    @Test("three foundations give nil; six tableau columns give nil")
    func malformedSavesGiveNil() {
        #expect(SolitaireFace.face(from: SaveFixtures.solitaireMalformed()) == nil)
        let sixColumns = SaveFixtures.reencoded(SaveFixtures.solitaireValid()) { object in
            var board = object["board"] as! [String: Any]
            board["tableau"] = Array((board["tableau"] as! [Any]).dropLast())
            object["board"] = board
        }
        #expect(sixColumns.board.tableau.count == 6)
        #expect(SolitaireFace.face(from: sixColumns) == nil)
    }

    @Test("isResumable is true for the valid fixture")
    func resumableRule() {
        #expect(SaveFixtures.solitaireValid().isResumable)
    }

    @Test("the script is well formed and every card it plays up is legal and was a column top")
    func scriptIsLegal() throws {
        let script = SolitaireFace.script
        #expect(script.isWellFormed)
        #expect(GameKind.klondike.faceScript == script)
        let opening = script.frame(after: 0)
        #expect(opening.cells[0..<4].contains { $0.glyph.hasPrefix("A") })
        #expect(opening.cells[4..<8].allSatisfy { $0.tone == .cardRed || $0.tone == .cardBlack })

        for played in 1...script.steps.count {
            let before = script.frame(after: played - 1)
            let after = script.frame(after: played)
            let arrived = (0..<4).filter { before.cells[$0] != after.cells[$0] }
            #expect(arrived.count == 1, "step \(played)")
            for index in arrived {
                let card = try #require(Self.card(from: after.cells[index]), "step \(played)")
                #expect(card.suit.foundationIndex == index, "step \(played)")
                var previousTop: CardRank?
                if before.cells[index].tone != CardFaceCell.emptyFoundation.tone {
                    previousTop = try #require(Self.card(from: before.cells[index])).rank
                }
                #expect(SolitaireRules.canPlaceOnFoundation(card, topRank: previousTop), "step \(played)")
                #expect(before.cells[4..<8].contains(after.cells[index]), "step \(played)")
            }
        }
    }

    @Test("three slots, one per difficulty, keyed by SolitaireSaveState.key")
    func slotsCoverEveryKey() {
        let keys = Set(SolitaireFace.slots.map(\.key))
        #expect(keys == Set(SolitaireDifficulty.allCases.map { SolitaireSaveState.key(difficulty: $0) }))
        #expect(SolitaireFace.slots.count == 3)
        #expect(SolitaireFace.slots.allSatisfy { $0.kind == .klondike })
    }

    // MARK: - Helpers

    private func suitGlyph(_ suit: CardSuit) -> String {
        switch suit {
        case .spades: return "\u{2660}\u{FE0E}"
        case .hearts: return "\u{2665}\u{FE0E}"
        case .diamonds: return "\u{2666}\u{FE0E}"
        case .clubs: return "\u{2663}\u{FE0E}"
        }
    }

    /// A face-down card swapped for a different rank and suit; a face-up
    /// card unchanged.
    static func disguised(_ card: PlayingCard) -> PlayingCard {
        guard !card.isFaceUp else { return card }
        let rank = CardRank(rawValue: card.rank.rawValue % 13 + 1) ?? .ace
        let suits = CardSuit.allCases
        let suit = suits[(suits.firstIndex(of: card.suit)! + 1) % suits.count]
        return PlayingCard(rank: rank, suit: suit, faceUp: false)
    }

    /// The card a face-up cell draws, read from its glyph and checked
    /// against its tone; nil for anything else.
    static func card(from cell: FaceCell) -> PlayingCard? {
        let scalars = Array(cell.glyph.unicodeScalars)
        guard scalars.count >= 3, scalars.last == "\u{FE0E}" else { return nil }
        let suit: CardSuit
        switch scalars[scalars.count - 2] {
        case "\u{2660}": suit = .spades
        case "\u{2665}": suit = .hearts
        case "\u{2666}": suit = .diamonds
        case "\u{2663}": suit = .clubs
        default: return nil
        }
        let display = String(String.UnicodeScalarView(scalars.dropLast(2)))
        guard let rank = CardRank.allCases.first(where: { $0.display == display }) else { return nil }
        guard cell.tone == (suit.isRed ? .cardRed : .cardBlack) else { return nil }
        return PlayingCard(rank: rank, suit: suit, faceUp: true)
    }
}

extension SaveFixtures {

    static func solitaire(board: SolitaireBoard) -> SolitaireSaveState {
        SolitaireSaveState(
            board: board,
            dealNumber: 1,
            difficulty: .easy,
            moveCount: 4,
            elapsedSeconds: 30,
            savedAt: .now
        )
    }

    /// Deal 1 on Easy with three cards turned onto the waste and the 2 of
    /// spades and the ace of hearts up on their foundations.
    static func solitaireValid() -> SolitaireSaveState {
        var board = SolitaireBoard.deal(seed: 1, difficulty: .easy)
        for _ in 0..<3 {
            let card = board.stock.removeLast()
            board.waste.append(PlayingCard(rank: card.rank, suit: card.suit, faceUp: true))
        }
        board.foundations = [.two, .ace, nil, nil]
        return solitaire(board: board)
    }

    /// The valid save with one foundation removed from its JSON.
    static func solitaireMalformed() -> SolitaireSaveState {
        reencoded(solitaireValid()) { object in
            var board = object["board"] as! [String: Any]
            board["foundations"] = Array((board["foundations"] as! [Any]).dropLast())
            object["board"] = board
        }
    }
}
