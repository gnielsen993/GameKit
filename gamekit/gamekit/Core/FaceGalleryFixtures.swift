#if DEBUG
//
//  FaceGalleryFixtures.swift
//  gamekit
//
//  DEBUG-only fixture saves for the face gallery (Phase 19.2, plan 07). One
//  save or more for each of the nine games that save, built with the games'
//  own types, keys and engines, including the worst cases a mapper has to
//  crop: a Minesweeper Hard board, a 20 by 20 Nonogram worked away from its
//  corner, a Merge board up to 1024, and a Solitaire table with cards still
//  face down under the column tops.
//
//  The fixtures live in their own suite, `gamekit.debug.faceGallery`, which
//  `seed(into:)` takes as a parameter. This file never names the player's
//  own defaults: a Debug build on Gabe's phone runs over his real saves, and
//  nothing here may touch them (D-09). Compiled out of Release.
//
//  Seeding is idempotent: once a suite holds this version's fixtures, a
//  second call writes nothing. Card and Merge tiles carry random ids, so
//  re-encoding the same position would not give the same bytes.
//

import Foundation
import MathCrosswordCore
import os

@MainActor
enum FaceGalleryFixtures {

    static let suiteName = "gamekit.debug.faceGallery"

    /// Raised whenever a fixture below changes, so a suite seeded by an
    /// older build is written again.
    static let version = 1
    static let versionKey = "faceGallery.fixturesVersion"

    /// The gallery's own suite. Never falls back to another domain: a nil
    /// suite here is a programming error, not a reason to write elsewhere.
    static func defaults() -> UserDefaults {
        guard let suite = UserDefaults(suiteName: suiteName) else {
            preconditionFailure("face gallery suite unavailable")
        }
        return suite
    }

    /// One fixture's slot key and its encoded bytes; nil bytes when the
    /// fixture could not be built or encoded.
    struct Fixture {
        let key: String
        let data: Data?
    }

    /// Writes every fixture into `defaults` under the games' own keys, with
    /// `savedAt` a minute apart counting back from `now`, so the gallery's
    /// order is fixed. Does nothing when `defaults` already holds this
    /// version's fixtures.
    static func seed(into defaults: UserDefaults, now: Date = .now) {
        guard defaults.integer(forKey: versionKey) != version else { return }
        store(fixtures(now: now), into: defaults)
    }

    /// Writes each fixture that built, and records `version` only when every
    /// one did, so a fixture that failed is tried again on the next seed
    /// instead of staying missing until `version` is bumped by hand.
    static func store(_ fixtures: [Fixture], into defaults: UserDefaults) {
        var complete = true
        for fixture in fixtures {
            if let data = fixture.data {
                defaults.set(data, forKey: fixture.key)
            } else {
                complete = false
            }
        }
        if complete { defaults.set(version, forKey: versionKey) }
    }

    /// Every fixture, `savedAt` a minute apart counting back from `now`.
    static func fixtures(now: Date) -> [Fixture] {
        var minute = 0
        func next() -> Date {
            defer { minute += 1 }
            return now.addingTimeInterval(-60 * Double(minute))
        }
        func fixture<T: Encodable>(_ value: T?, _ key: String) -> Fixture {
            guard let value else { return Fixture(key: key, data: nil) }
            do {
                return Fixture(key: key, data: try JSONEncoder().encode(value))
            } catch {
                AppLog.storage.error("face gallery fixture not encoded: \(key, privacy: .public)")
                return Fixture(key: key, data: nil)
            }
        }

        return [
            fixture(sudokuEasyFree(savedAt: next()), SudokuSaveState.key(difficulty: .easy, gameMode: .free)),
            fixture(sudokuHardLives(savedAt: next()), SudokuSaveState.key(difficulty: .hard, gameMode: .lives)),
            fixture(minesweeper(.easy, firstTap: MinesweeperIndex(row: 4, col: 4), savedAt: next()),
                    MinesweeperSaveState.key(difficulty: .easy)),
            fixture(minesweeper(.hard, firstTap: MinesweeperIndex(row: 15, col: 10), savedAt: next()),
                    MinesweeperSaveState.key(difficulty: .hard)),
            fixture(merge(savedAt: next()), MergeSaveState.key(mode: .winMode)),
            fixture(nonogramTiny(savedAt: next()), NonogramSaveState.key(difficulty: .tiny, gameMode: .free)),
            fixture(nonogramLarge(savedAt: next()), NonogramSaveState.key(difficulty: .large, gameMode: .free)),
            fixture(solitaire(savedAt: next()), SolitaireSaveState.key(difficulty: .easy)),
            fixture(freeCell(savedAt: next()), FreeCellSaveState.currentKey),
            fixture(fiveLetter(savedAt: next()), FiveLetterSaveState.key(mode: .unlimited)),
            fixture(wordGrid(savedAt: next()), WordGridSaveState.key(mode: .relaxed)),
            fixture(mathCrossword(savedAt: next()), MathCrosswordSaveState.key(difficulty: .easy)),
        ]
    }

    // MARK: - Sudoku

    /// The screenshot seeder's puzzle (Wikipedia's example).
    private static let sudokuGivens = "530070000600195000098000060800060003400803001700020006060000280000419005000080079"
    private static let sudokuSolution = "534678912672195348198342567859761423426853791713924856961537284287419635345286179"

    /// Correct entries filling boxes in `boxes` order until `count` are placed.
    private static func sudokuCells(boxes: [Int], count: Int) -> [SudokuCell] {
        let givens = sudokuGivens.compactMap { Int(String($0)) }
        let solution = sudokuSolution.compactMap { Int(String($0)) }
        var cells: [SudokuCell] = givens.map { $0 == 0 ? .empty(notes: []) : .given($0) }
        var placed = 0
        for box in boxes {
            for offset in 0..<9 where placed < count {
                let index = ((box / 3) * 3 + offset / 3) * 9 + (box % 3) * 3 + offset % 3
                guard case .empty = cells[index] else { continue }
                cells[index] = .user(solution[index])
                placed += 1
            }
        }
        return cells
    }

    private static func sudoku(cells: [SudokuCell], mode: SudokuGameMode, mistakes: Int, savedAt: Date) -> SudokuSaveState {
        SudokuSaveState(
            puzzleId: "gallery-\(mode.rawValue)",
            givens: sudokuGivens,
            solution: sudokuSolution,
            givenCount: sudokuGivens.filter { $0 != "0" }.count,
            cells: cells,
            elapsedSeconds: 240,
            mistakes: mistakes,
            lockedCellIndices: [],
            gameMode: mode.rawValue,
            savedAt: savedAt
        )
    }

    /// Twenty entries filling boxes 9, 5, 1, 7 and 3 in that order. Box 7
    /// (bottom-left) has the most empty cells, so it ends up holding the
    /// most entries and is the box the mapper shows.
    private static func sudokuEasyFree(savedAt: Date) -> SudokuSaveState {
        sudoku(cells: sudokuCells(boxes: [8, 4, 0, 6, 2], count: 20), mode: .free, mistakes: 0, savedAt: savedAt)
    }

    /// Lives mode, one mistake, a few entries in the top-right box.
    private static func sudokuHardLives(savedAt: Date) -> SudokuSaveState {
        sudoku(cells: sudokuCells(boxes: [2], count: 4), mode: .lives, mistakes: 1, savedAt: savedAt)
    }

    // MARK: - Minesweeper

    /// The real generator and reveal engine from a fixed seed, with two flags
    /// on mines along the revealed edge.
    private static func minesweeper(_ difficulty: MinesweeperDifficulty, firstTap: MinesweeperIndex, savedAt: Date) -> MinesweeperSaveState {
        var rng = SeededRNG(seed: 42)
        var board = BoardGenerator.generate(difficulty: difficulty, firstTap: firstTap, rng: &rng)
        (board, _) = RevealEngine.reveal(at: firstTap, on: board)
        var flags = 0
        for index in board.allIndices() where flags < 2 {
            let cell = board.cell(at: index)
            guard cell.isMine, cell.state == .hidden else { continue }
            let onEdge = index.neighbors8(rows: board.rows, cols: board.cols)
                .contains { board.cell(at: $0).state == .revealed }
            guard onEdge else { continue }
            board = board.replacingCell(
                at: index,
                with: MinesweeperCell(isMine: true, adjacentMineCount: cell.adjacentMineCount, state: .flagged)
            )
            flags += 1
        }
        return MinesweeperSaveState(board: board, difficulty: difficulty, flaggedCount: flags,
                                    elapsedSeconds: 95, savedAt: savedAt)
    }

    // MARK: - Merge

    /// Every value from 2 to 1024 on one board.
    private static func merge(savedAt: Date) -> MergeSaveState {
        let values = [1024, 512, 256, 128,
                      0, 64, 32, 16,
                      0, 0, 8, 4,
                      0, 0, 0, 2]
        let cells = values.map { $0 == 0 ? nil : MergeTile(value: $0) }
        return MergeSaveState(board: MergeBoard(cells: cells), score: 9800,
                              mode: MergeMode.winMode.rawValue, hasContinuedPastWin: false, savedAt: savedAt)
    }

    // MARK: - Nonogram

    private static func nonogram(
        _ difficulty: NonogramDifficulty,
        filled: [(Int, Int)],
        marked: [(Int, Int)],
        savedAt: Date
    ) -> NonogramSaveState {
        let size = difficulty.size
        var cells = Array(repeating: NonogramCellState.empty, count: size * size)
        for (row, col) in filled { cells[row * size + col] = .filled }
        for (row, col) in marked { cells[row * size + col] = .marked }
        // A valid puzzle string of the right length; the face never reads it.
        let grid = String((0..<(size * size)).map { $0 % 3 == 0 ? Character("1") : Character("0") })
        return NonogramSaveState(
            puzzleId: "gallery-\(difficulty.rawValue)",
            puzzleGrid: grid,
            puzzleTitle: "Gallery",
            cells: cells,
            size: size,
            difficulty: difficulty.rawValue,
            gameMode: NonogramGameMode.free.rawValue,
            livesRemaining: NonogramGameMode.livesPerPuzzle,
            lockedCellIndices: [],
            elapsedSeconds: 120,
            savedAt: savedAt
        )
    }

    private static func nonogramTiny(savedAt: Date) -> NonogramSaveState {
        nonogram(.tiny,
                 filled: [(0, 1), (0, 3), (1, 0), (1, 1), (1, 2), (1, 3), (1, 4), (2, 1), (2, 2)],
                 marked: [(0, 0), (0, 4), (4, 0)],
                 savedAt: savedAt)
    }

    /// Worked in rows 12 to 16, columns 11 to 16: far from the origin, so
    /// the window has to find it.
    private static func nonogramLarge(savedAt: Date) -> NonogramSaveState {
        var filled: [(Int, Int)] = []
        var marked: [(Int, Int)] = []
        for row in 12...16 {
            for col in 11...16 {
                if (row + col) % 3 == 0 { marked.append((row, col)) } else if (row * col) % 2 == 0 { filled.append((row, col)) }
            }
        }
        return nonogram(.large, filled: filled, marked: marked, savedAt: savedAt)
    }

    // MARK: - Cards

    /// Deal 1 on Easy, three cards turned onto the waste, and every column
    /// top that can go up played to its foundation. Columns two to four still
    /// hide face-down cards under their face-up tops.
    private static func solitaire(savedAt: Date) -> SolitaireSaveState {
        var board = SolitaireBoard.deal(seed: 1, difficulty: .easy)
        for _ in 0..<3 {
            guard let card = board.stock.popLast() else { break }
            board.waste.append(PlayingCard(rank: card.rank, suit: card.suit, faceUp: true))
        }
        var moved = true
        while moved {
            moved = false
            for column in board.tableau.indices {
                guard let top = board.tableau[column].last, top.isFaceUp else { continue }
                let slot = top.suit.foundationIndex
                guard SolitaireRules.canPlaceOnFoundation(top, topRank: board.foundations[slot]) else { continue }
                board.tableau[column].removeLast()
                board.foundations[slot] = top.rank
                if let last = board.tableau[column].indices.last {
                    board.tableau[column][last].isFaceUp = true
                }
                moved = true
            }
        }
        return SolitaireSaveState(board: board, dealNumber: 1, difficulty: .easy,
                                  moveCount: 4, elapsedSeconds: 60, savedAt: savedAt)
    }

    /// Deal 1 with the last column's top parked in a free cell.
    private static func freeCell(savedAt: Date) -> FreeCellSaveState {
        var board = FreeCellBoard(dealNumber: 1)
        board.freeCells[0] = board.columns[7].removeLast()
        return FreeCellSaveState(board: board, dealNumber: 1, difficulty: FreeCellDifficulty.easy.rawValue,
                                 elapsedSeconds: 60, savedAt: savedAt)
    }

    // MARK: - Words

    /// Three guesses marked by the game's own feedback function.
    private static func fiveLetter(savedAt: Date) -> FiveLetterSaveState {
        let answer = "SHORE"
        let guesses = ["CRANE", "SLOTH", "SHORT"].map { word in
            FiveLetterGuess(word: word, marks: FiveLetterFeedback.evaluate(guess: word, answer: answer))
        }
        return FiveLetterSaveState(answer: answer, guesses: guesses, mode: FiveLetterMode.unlimited.rawValue,
                                   puzzleId: "gallery-five", elapsedSeconds: 50, savedAt: savedAt)
    }

    /// The authored board with RAIN and MAT found.
    private static func wordGrid(savedAt: Date) -> WordGridSaveState {
        WordGridSaveState(boardRows: WordGridFace.openingRows, foundWords: ["RAIN", "MAT"],
                          mode: WordGridMode.relaxed.rawValue, score: 2, remainingSeconds: 0, savedAt: savedAt)
    }

    // MARK: - Math Crossword

    /// A generated Easy puzzle (seed 1) with its first two blanks placed.
    private static func mathCrossword(savedAt: Date) -> MathCrosswordSaveState? {
        do {
            let puzzle = try PuzzleFactory.generate(difficulty: .easy, seed: 1)
            var session = try MathCrosswordSession(puzzle: puzzle)
            for position in puzzle.blanks.prefix(2) {
                guard let value = puzzle.solution[position] else { continue }
                try session.place(value, at: position)
            }
            return MathCrosswordSaveState(
                schemaVersion: MathCrosswordSaveState.schemaVersion,
                session: session,
                elapsedSeconds: 70,
                assistsUsed: 0,
                activeHint: nil,
                countsTowardRecords: true,
                savedAt: savedAt
            )
        } catch {
            AppLog.storage.error("face gallery fixture not built: mathCrossword")
            return nil
        }
    }
}

#endif
