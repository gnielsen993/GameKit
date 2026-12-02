//
//  FreeCellFace.swift
//  gamekit
//
//  FreeCell's mini-board face (Phase 19.2). A saved game shows the same
//  crop as Klondike's (D-01): the four foundations in suit order over the
//  top card of the four leftmost non-empty columns, drawn with the shared
//  `CardFaceCell`. The free cells are not drawn. A game with no save shows
//  an authored opening and a few moves that play cards up to the
//  foundations (D-03).
//
//  FreeCell deals every card face up, so it hides nothing; the mapper still
//  reads only the foundations and the column tops. A malformed save yields
//  no face and never traps (D-07).
//

import Foundation

enum FreeCellFace {

    /// The saved table's foundations and four leftmost column tops, or nil
    /// unless the board has exactly four foundations, eight columns and
    /// four free cells.
    static func face(from save: FreeCellSaveState) -> BoardFace? {
        let board = save.board
        guard board.foundations.count == 4,
              board.columns.count == FreeCellBoard.columnCount,
              board.freeCells.count == FreeCellBoard.freeCellCount else { return nil }
        return CardFaceCell.face(foundations: board.foundations, columns: board.columns)
    }

    /// The aces of hearts and clubs already up, four column tops, and four
    /// moves: the ace of diamonds, the 2 of clubs, then the 2 and 3 of
    /// hearts go up, and each column shows the card that was under it.
    static let script: FaceScript = {
        typealias Card = CardFaceCell
        let open = Card.emptyFoundation
        let cells = [open, Card.faceUp(.ace, .hearts), open, Card.faceUp(.ace, .clubs),
                     Card.faceUp(.ace, .diamonds), Card.faceUp(.two, .clubs),
                     Card.faceUp(.two, .hearts), Card.faceUp(.six, .spades)]
        let opening = BoardFace(columns: 4, rows: 2, cells: cells, isCropped: true) ?? .empty
        return FaceScript(opening: opening, steps: [
            [FaceChange(index: 2, cell: Card.faceUp(.ace, .diamonds)),
             FaceChange(index: 4, cell: Card.faceUp(.three, .hearts))],
            [FaceChange(index: 3, cell: Card.faceUp(.two, .clubs)),
             FaceChange(index: 5, cell: Card.faceUp(.two, .diamonds))],
            [FaceChange(index: 1, cell: Card.faceUp(.two, .hearts)),
             FaceChange(index: 6, cell: Card.faceUp(.eight, .spades))],
            [FaceChange(index: 1, cell: Card.faceUp(.three, .hearts)),
             FaceChange(index: 4, cell: Card.faceUp(.queen, .diamonds))],
        ])
    }()

    /// FreeCell's single save slot, keyed by `FreeCellSaveState.currentKey`.
    static var slots: [SaveSlotDescriptor] {
        [
            SaveSlotDescriptor.make(
                kind: .freeCell,
                key: FreeCellSaveState.currentKey,
                as: FreeCellSaveState.self,
                // Every FreeCell mode opens the one slot, as the game does.
                opens: FreeCellDifficulty.allCases.map { .freeCell(.random($0)) } + [.freeCell(.enterDeal)],
                // The save names its own mode; a custom deal (or an unknown
                // difficulty) resumes as that deal, never the deal-entry route.
                launch: { save in
                    if let raw = save.difficulty, let difficulty = FreeCellDifficulty(rawValue: raw) {
                        return .freeCell(.random(difficulty))
                    }
                    return .freeCell(.deal(save.dealNumber))
                },
                isResumable: { $0.isResumable },
                face: { FreeCellFace.face(from: $0) }
            ),
        ]
    }
}
