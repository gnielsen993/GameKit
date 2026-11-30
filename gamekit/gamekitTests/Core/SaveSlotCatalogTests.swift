//
//  SaveSlotCatalogTests.swift
//  gamekitTests
//
//  The read-only save-slot catalog (Phase 19.2, D-09): it finds a game's
//  saved face, skips what it cannot read, and never changes a stored byte.
//

import Testing
import Foundation
@testable import gamekit

@Suite("SaveSlotCatalog")
@MainActor
struct SaveSlotCatalogTests {

    private let easyFree = SudokuSaveState.key(difficulty: .easy, gameMode: .free)

    @Test("one valid Sudoku save gives one header and its own face")
    func validSaveGivesItsFace() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.sudokuValid()
        SaveFixtures.store(save, key: easyFree, in: defaults)
        let catalog = SaveSlotCatalog(userDefaults: defaults)

        let headers = catalog.headers()
        #expect(headers.count == 1)
        let header = try #require(headers.first)
        #expect(header.kind == .sudoku)
        #expect(header.key == easyFree)

        let expected = try #require(SudokuFace.face(from: save))
        #expect(catalog.face(for: header) == expected)
        #expect(catalog.newestFaceByGame()[.sudoku]?.face == expected)
    }

    @Test("no keys gives no headers and an empty map")
    func emptyStore() {
        let catalog = SaveSlotCatalog(userDefaults: SaveFixtures.isolatedDefaults())
        #expect(catalog.headers().isEmpty)
        #expect(catalog.newestFaceByGame().isEmpty)
    }

    @Test("garbage under a real key is skipped and its bytes are untouched")
    func garbageIsSkippedAndKept() {
        let defaults = SaveFixtures.isolatedDefaults()
        let garbage = Data("not json at all".utf8)
        defaults.set(garbage, forKey: easyFree)
        let catalog = SaveSlotCatalog(userDefaults: defaults)

        #expect(catalog.headers().isEmpty)
        #expect(catalog.newestFaceByGame().isEmpty)
        #expect(defaults.data(forKey: easyFree) == garbage)
    }

    @Test("a save that is not resumable is skipped and its bytes are untouched")
    func notResumableIsSkippedAndKept() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let broken = SaveFixtures.sudoku(cells: SaveFixtures.sudokuCells(), solution: "not a board")
        SaveFixtures.store(broken, key: easyFree, in: defaults)
        let before = try #require(defaults.data(forKey: easyFree))
        let catalog = SaveSlotCatalog(userDefaults: defaults)

        #expect(catalog.headers().count == 1)
        #expect(catalog.newestFaceByGame().isEmpty)
        #expect(defaults.data(forKey: easyFree) == before)
    }

    @Test("the newest resumable save wins; an older one is not used")
    func newestSaveWins() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let older = SaveFixtures.sudokuValid(savedAt: Date(timeIntervalSince1970: 1_000))
        let newer = SaveFixtures.sudoku(
            cells: SaveFixtures.sudokuCells(entries: [2: 9]),
            savedAt: Date(timeIntervalSince1970: 2_000)
        )
        let hardFree = SudokuSaveState.key(difficulty: .hard, gameMode: .free)
        SaveFixtures.store(older, key: easyFree, in: defaults)
        SaveFixtures.store(newer, key: hardFree, in: defaults)
        let catalog = SaveSlotCatalog(userDefaults: defaults)

        #expect(catalog.headers().map(\.key) == [hardFree, easyFree])
        let saved = try #require(catalog.newestFaceByGame()[.sudoku])
        #expect(saved.slot.key == hardFree)
        #expect(saved.face == SudokuFace.face(from: newer))
    }
}
