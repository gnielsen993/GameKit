//
//  FiveLetterFace.swift
//  gamekit
//
//  Five Letter's mini-board face (Phase 19.2). A saved game shows the whole
//  real board (D-01): its guess rows with the marks they earned, and the
//  rows still to play as empty cells. A game with no save shows sketch
//  011's opening, CRANE against SHORE, and the second row being typed and
//  then solved (D-03).
//
//  The mapper reads the save's guesses and nothing else; the answer is never
//  read, so the face is the same whatever word the player is chasing
//  (D-08). A malformed save yields no face and never traps (D-07).
//

import Foundation

enum FiveLetterFace {

    private static let width = 5
    private static let height = 6

    /// The whole saved board, or nil when it holds more than six guesses or
    /// a guess that is not five letters with five marks.
    static func face(from save: FiveLetterSaveState) -> BoardFace? {
        let guesses = save.guesses
        guard guesses.count <= height else { return nil }
        var cells: [FaceCell] = []
        cells.reserveCapacity(width * height)
        for guess in guesses {
            let letters = Array(guess.word)
            guard letters.count == width, guess.marks.count == width else { return nil }
            for (letter, mark) in zip(letters, guess.marks) {
                cells.append(FaceCell(glyph: String(letter).uppercased(), tone: tone(for: mark)))
            }
        }
        let empty = FaceCell(glyph: "", tone: .plain)
        cells += Array(repeating: empty, count: (height - guesses.count) * width)
        return BoardFace(columns: width, rows: height, cells: cells, isCropped: false)
    }

    /// Correct is full emphasis, present half, absent de-emphasised.
    static func tone(for mark: FiveLetterMark) -> FaceTone {
        switch mark {
        case .correct: return .strong
        case .present: return .soft
        case .absent: return .muted
        }
    }

    /// CRANE marked against SHORE (only R present, E correct), then SHORE
    /// typed two letters, two letters and one letter at a time, then scored
    /// all correct.
    static let script: FaceScript = {
        let opener: [(String, FiveLetterMark)] = [
            ("C", .absent), ("R", .present), ("A", .absent), ("N", .absent), ("E", .correct),
        ]
        let solved = ["S", "H", "O", "R", "E"]
        let empty = FaceCell(glyph: "", tone: .plain)
        let cells = opener.map { FaceCell(glyph: $0.0, tone: tone(for: $0.1)) }
            + Array(repeating: empty, count: (height - 1) * width)
        let opening = BoardFace(columns: width, rows: height, cells: cells) ?? .empty
        let rowStart = width
        func typed(_ column: Int) -> FaceChange {
            FaceChange(index: rowStart + column, cell: FaceCell(glyph: solved[column], tone: .plain))
        }
        return FaceScript(opening: opening, steps: [
            [typed(0), typed(1)],
            [typed(2), typed(3)],
            [typed(4)],
            (0..<width).map { column in
                FaceChange(index: width + column, cell: FaceCell(glyph: solved[column], tone: .strong))
            },
        ])
    }()

    /// Every Five Letter save slot: one per mode, two in all, keyed by
    /// `FiveLetterSaveState.key` (never by hand). The finished-day record
    /// (`FiveLetterDailyResult.key`) is not a slot and is not registered.
    /// The Daily slot names its puzzle's day, so Home offers it only on that
    /// day (20-13); the save itself is never touched.
    static var slots: [SaveSlotDescriptor] {
        FiveLetterMode.allCases.map { mode in
            SaveSlotDescriptor.make(
                kind: .fiveLetter,
                key: FiveLetterSaveState.key(mode: mode),
                as: FiveLetterSaveState.self,
                opens: [.fiveLetter(mode)],
                day: mode == .daily ? { $0.puzzleId } : nil,
                isResumable: { $0.isResumable },
                face: { FiveLetterFace.face(from: $0) }
            )
        }
    }
}
