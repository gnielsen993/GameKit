//
//  SolitaireFace.swift
//  gamekit
//
//  Klondike's mini-board face (Phase 19.2), and the card cells it shares
//  with FreeCell. A saved game shows a crop of its real table (D-01): the
//  four foundations in the game's own order (spades, hearts, diamonds,
//  clubs) over the top card of the four leftmost non-empty columns. A game
//  with no save shows an authored opening and a few moves that play cards
//  up to the foundations (D-03).
//
//  The mapper reads the foundations and the last card of each column, and
//  nothing else. It never reads the stock or the waste, never a card below
//  a column's top, and a face-down top card is drawn as a back with no rank
//  or suit (D-08). A malformed save yields no face and never traps (D-07).
//

import Foundation

/// Card cells for the two card games' faces. A face-up card is the rank's
/// display string followed by its suit glyph, red or black by suit; a
/// face-down card is a back with no glyph. Where rank and suit are too small
/// to draw (the drawer's 78 and 96 pt tiles) the shared view draws the suit
/// alone (`FaceMetrics.drawnGlyph`).
enum CardFaceCell {

    /// An empty foundation: a faint slot (`muted`), so the foundation row
    /// stays visible on a filled piece, where `open` draws nothing (Gabe,
    /// 2026-12-01).
    static let emptyFoundation = FaceCell(glyph: "", tone: .muted)

    /// The suit as type, not emoji: the Unicode suit character followed by
    /// the text-presentation selector U+FE0E.
    static func glyph(for suit: CardSuit) -> String {
        switch suit {
        case .spades: return "\u{2660}\u{FE0E}"
        case .hearts: return "\u{2665}\u{FE0E}"
        case .diamonds: return "\u{2666}\u{FE0E}"
        case .clubs: return "\u{2663}\u{FE0E}"
        }
    }

    /// A face-up card of `rank` and `suit`.
    static func faceUp(_ rank: CardRank, _ suit: CardSuit) -> FaceCell {
        FaceCell(glyph: rank.display + glyph(for: suit), tone: suit.isRed ? .cardRed : .cardBlack)
    }

    /// The card as the player sees it: its rank and suit when face up, a
    /// back with no glyph when face down.
    static func cell(for card: PlayingCard) -> FaceCell {
        guard card.isFaceUp else { return FaceCell(glyph: "", tone: .cardBack) }
        return faceUp(card.rank, card.suit)
    }

    /// A foundation: its top rank as a card of its suit, or the empty slot
    /// when it is empty.
    static func foundationCell(top: CardRank?, suit: CardSuit) -> FaceCell {
        guard let top else { return emptyFoundation }
        return faceUp(top, suit)
    }

    /// The top card of each non-empty column, left to right, cut or padded
    /// with `FaceCell.blank` to exactly `limit` cells.
    static func columnTops(_ columns: [[PlayingCard]], limit: Int) -> [FaceCell] {
        let count = max(0, limit)
        let tops = columns.compactMap(\.last).prefix(count).map(cell(for:))
        return tops + Array(repeating: FaceCell.blank, count: count - tops.count)
    }

    /// The shared 4 by 2 card face: foundations in suit order over the four
    /// leftmost column tops. Nil unless there are exactly four foundations.
    static func face(foundations: [CardRank?], columns: [[PlayingCard]]) -> BoardFace? {
        guard foundations.count == CardSuit.allCases.count else { return nil }
        let row0 = CardSuit.allCases.map { suit in
            foundationCell(top: foundations[suit.foundationIndex], suit: suit)
        }
        let row1 = columnTops(columns, limit: 4)
        return BoardFace(columns: 4, rows: 2, cells: row0 + row1, isCropped: true)
    }
}

enum SolitaireFace {

    /// The saved table's foundations and four leftmost column tops, or nil
    /// unless the board has exactly four foundations and seven columns.
    static func face(from save: SolitaireSaveState) -> BoardFace? {
        let board = save.board
        guard board.foundations.count == 4, board.tableau.count == 7 else { return nil }
        return CardFaceCell.face(foundations: board.foundations, columns: board.tableau)
    }

    /// An ace of spades already up, four column tops, and four moves: the
    /// 2 of spades, the ace and 2 of hearts, then the 3 of spades go up,
    /// and each column shows the card that was under it.
    static let script: FaceScript = {
        typealias Card = CardFaceCell
        let open = Card.emptyFoundation
        let cells = [Card.faceUp(.ace, .spades), open, open, open,
                     Card.faceUp(.two, .spades), Card.faceUp(.ace, .hearts),
                     Card.faceUp(.five, .clubs), Card.faceUp(.two, .hearts)]
        let opening = BoardFace(columns: 4, rows: 2, cells: cells, isCropped: true) ?? .empty
        return FaceScript(opening: opening, steps: [
            [FaceChange(index: 0, cell: Card.faceUp(.two, .spades)),
             FaceChange(index: 4, cell: Card.faceUp(.nine, .diamonds))],
            [FaceChange(index: 1, cell: Card.faceUp(.ace, .hearts)),
             FaceChange(index: 5, cell: Card.faceUp(.three, .spades))],
            [FaceChange(index: 1, cell: Card.faceUp(.two, .hearts)),
             FaceChange(index: 7, cell: Card.faceUp(.king, .clubs))],
            [FaceChange(index: 0, cell: Card.faceUp(.three, .spades)),
             FaceChange(index: 5, cell: Card.faceUp(.seven, .diamonds))],
        ])
    }()

    /// Every Klondike save slot: one per difficulty, three in all, keyed by
    /// `SolitaireSaveState.key` (never by hand).
    static var slots: [SaveSlotDescriptor] {
        SolitaireDifficulty.allCases.map { difficulty in
            SaveSlotDescriptor.make(
                kind: .klondike,
                key: SolitaireSaveState.key(difficulty: difficulty),
                as: SolitaireSaveState.self,
                opens: [.klondike(difficulty)],
                isResumable: { $0.isResumable },
                face: { SolitaireFace.face(from: $0) }
            )
        }
    }
}
