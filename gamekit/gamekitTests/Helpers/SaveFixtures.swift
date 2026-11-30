//
//  SaveFixtures.swift
//  gamekitTests
//
//  Save-state fixtures and an isolated UserDefaults for the mini-board face
//  and save-slot catalog tests (Phase 19.2). Later games add their fixtures
//  as `extension SaveFixtures` inside their own test file.
//

import Foundation
@testable import gamekit

@MainActor
enum SaveFixtures {

    /// A fresh, empty UserDefaults suite no other test shares.
    static func isolatedDefaults() -> UserDefaults {
        let suite = "SaveFixtures.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    static func store<T: Encodable>(_ value: T, key: String, in defaults: UserDefaults) {
        defaults.set(try! JSONEncoder().encode(value), forKey: key)
    }

    /// A slot body holding only `savedAt`, encoded the way every save state
    /// encodes it. Enough for the catalog's header pass; a stub descriptor
    /// decides what the full read returns.
    static func headerOnly(savedAt: Date) -> Data {
        struct Header: Encodable { let savedAt: Date }
        return try! JSONEncoder().encode(Header(savedAt: savedAt))
    }

    /// `value` encoded, its JSON object edited by `edit`, and decoded again.
    /// How a malformed save is built: decoding skips the designated
    /// initializers' preconditions, so this reaches shapes no initializer
    /// would allow without trapping.
    static func reencoded<T: Codable>(_ value: T, _ edit: (inout [String: Any]) -> Void) -> T {
        let data = try! JSONEncoder().encode(value)
        var object = try! JSONSerialization.jsonObject(with: data) as! [String: Any]
        edit(&object)
        let edited = try! JSONSerialization.data(withJSONObject: object)
        return try! JSONDecoder().decode(T.self, from: edited)
    }

    // MARK: - Sudoku

    /// The Wikipedia example puzzle the screenshot seeder uses
    /// (`ScreenshotSeeder.swift:234-235`).
    static let sudokuGivens = "530070000600195000098000060800060003400803001700020006060000280000419005000080079"
    static let sudokuSolution = "534678912672195348198342567859761423426853791713924856961537284287419635345286179"

    /// Three player entries, all in box 4, each deliberately not the
    /// solution's digit for its cell (solution there: 7, 1, 5).
    static let sudokuEntries: [Int: Int] = [
        3 * 9 + 3: 1,
        3 * 9 + 5: 7,
        4 * 9 + 4: 9,
    ]

    static func sudokuCells(givens: String = sudokuGivens, entries: [Int: Int] = sudokuEntries) -> [SudokuCell] {
        givens.enumerated().map { index, character in
            if let digit = Int(String(character)), digit != 0 { return .given(digit) }
            if let entry = entries[index] { return .user(entry) }
            return .empty(notes: [])
        }
    }

    static func sudoku(
        cells: [SudokuCell],
        givens: String = sudokuGivens,
        solution: String = sudokuSolution,
        savedAt: Date = .now
    ) -> SudokuSaveState {
        SudokuSaveState(
            puzzleId: "fixture-001",
            givens: givens,
            solution: solution,
            givenCount: givens.filter { $0 != "0" }.count,
            cells: cells,
            elapsedSeconds: 42,
            mistakes: 0,
            lockedCellIndices: [],
            gameMode: SudokuGameMode.free.rawValue,
            savedAt: savedAt
        )
    }

    static func sudokuValid(savedAt: Date = .now) -> SudokuSaveState {
        sudoku(cells: sudokuCells(), savedAt: savedAt)
    }

    /// The valid save with 80 cells.
    static func sudokuMalformed() -> SudokuSaveState {
        sudoku(cells: Array(sudokuCells().dropLast()))
    }
}
