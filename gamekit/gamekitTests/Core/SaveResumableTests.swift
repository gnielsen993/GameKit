//
//  SaveResumableTests.swift
//  gamekitTests
//
//  Resume without asking (Phase 20, D-07, D-08, T-20-01): `.resume` runs
//  the prompt's Continue action and clears the pending save; `.ask` leaves
//  the save pending so the game's prompt shows.
//

import Testing
import Foundation
import SwiftData
@testable import gamekit

@Suite("SaveResumable")
@MainActor
struct SaveResumableTests {

    private func makeViewModel() -> SudokuViewModel {
        let defaults = SaveFixtures.isolatedDefaults()
        return SudokuViewModel(difficulty: .easy, mode: .free, userDefaults: defaults)
    }

    @Test(".resume restores the saved cells and leaves nothing pending")
    func resumeRestores() throws {
        let viewModel = makeViewModel()
        let save = SaveFixtures.sudokuValid()
        viewModel.pendingSaveState = save

        viewModel.consumePendingSave(.resume)

        #expect(viewModel.pendingSaveState == nil)
        let board = try #require(viewModel.board)
        for (index, cell) in save.cells.enumerated() {
            #expect(board.cell(row: index / 9, col: index % 9) == cell, "cell \(index)")
        }
        #expect(viewModel.state == .playing)
    }

    @Test(".ask leaves the save pending, unchanged, so the prompt shows")
    func askKeepsPending() throws {
        let viewModel = makeViewModel()
        let save = SaveFixtures.sudokuValid()
        viewModel.pendingSaveState = save

        viewModel.consumePendingSave(.ask)

        let pending = try #require(viewModel.pendingSaveState)
        #expect(pending.puzzleId == save.puzzleId)
        #expect(pending.cells == save.cells)
        #expect(pending.savedAt == save.savedAt)
        #expect(viewModel.board == nil)
    }

    @Test(".resume with no pending save changes nothing")
    func resumeWithNothingPending() {
        let viewModel = makeViewModel()
        let stateBefore = viewModel.state

        viewModel.consumePendingSave(.resume)

        #expect(viewModel.pendingSaveState == nil)
        #expect(viewModel.board == nil)
        #expect(viewModel.state == stateBefore)
    }
}

// MARK: - Minesweeper, Merge, Nonogram (20-04)
//
// Each test runs the view's own read (`attachGameStats`, which every one of
// these views calls in its `.task`) against a fixture stored under the
// game's real key in isolated defaults, then the consume line the view runs
// right after it.

extension SaveResumableTests {

    @Test("Minesweeper: the read then .resume restores the saved board and leaves nothing pending")
    func minesweeperResume() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.minesweeperValid()
        SaveFixtures.store(save, key: MinesweeperSaveState.key(difficulty: .easy), in: defaults)
        let (stats, container) = try inMemoryStats()
        let viewModel = MinesweeperViewModel(difficulty: .easy, userDefaults: defaults)

        viewModel.attachGameStats(stats)
        viewModel.consumePendingSave(.resume)

        #expect(viewModel.pendingSaveState == nil)
        #expect(viewModel.board == save.board)
        #expect(viewModel.flaggedCount == save.flaggedCount)
        #expect(viewModel.gameState == .playing)
        _ = container
    }

    @Test("Minesweeper: the read then .ask leaves the stored save pending")
    func minesweeperAsk() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.minesweeperValid()
        SaveFixtures.store(save, key: MinesweeperSaveState.key(difficulty: .easy), in: defaults)
        let (stats, container) = try inMemoryStats()
        let viewModel = MinesweeperViewModel(difficulty: .easy, userDefaults: defaults)

        viewModel.attachGameStats(stats)
        viewModel.consumePendingSave(.ask)

        let pending = try #require(viewModel.pendingSaveState)
        #expect(try saveBytes(pending) == saveBytes(save))
        #expect(viewModel.gameState == .idle)
        _ = container
    }

    @Test("Merge: the read then .resume restores the saved board and score")
    func mergeResume() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.mergeValid()
        SaveFixtures.store(save, key: MergeSaveState.key(mode: .winMode), in: defaults)
        let (stats, container) = try inMemoryStats()
        let viewModel = MergeViewModel(mode: .winMode, userDefaults: defaults)

        viewModel.attachGameStats(stats)
        viewModel.consumePendingSave(.resume)

        #expect(viewModel.pendingSaveState == nil)
        #expect(viewModel.board == save.board)
        #expect(viewModel.score == save.score)
        #expect(viewModel.state == .playing)
        _ = container
    }

    @Test("Merge: the read then .ask leaves the stored save pending")
    func mergeAsk() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.mergeValid()
        SaveFixtures.store(save, key: MergeSaveState.key(mode: .winMode), in: defaults)
        let (stats, container) = try inMemoryStats()
        let viewModel = MergeViewModel(mode: .winMode, userDefaults: defaults)

        viewModel.attachGameStats(stats)
        viewModel.consumePendingSave(.ask)

        let pending = try #require(viewModel.pendingSaveState)
        #expect(try saveBytes(pending) == saveBytes(save))
        _ = container
    }

    @Test("Merge: a save the catalog offers is restored, never discarded; its bytes stay")
    func mergeOfferedSaveIsKept() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.mergeValid()
        let key = MergeSaveState.key(mode: .winMode)
        SaveFixtures.store(save, key: key, in: defaults)
        let stored = try #require(defaults.data(forKey: key))
        #expect(save.isResumable)
        let (stats, container) = try inMemoryStats()
        let viewModel = MergeViewModel(mode: .winMode, userDefaults: defaults)

        viewModel.attachGameStats(stats)
        viewModel.consumePendingSave(.resume)

        #expect(defaults.data(forKey: key) == stored)
        #expect(viewModel.board == save.board)
        _ = container
    }

    @Test("Nonogram: the read then .resume restores the saved puzzle and cells")
    func nonogramResume() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.nonogramValid(size: NonogramDifficulty.tiny.size)
        SaveFixtures.store(save, key: NonogramSaveState.key(difficulty: .tiny, gameMode: .free), in: defaults)
        let (stats, container) = try inMemoryStats()
        let viewModel = NonogramViewModel(difficulty: .tiny, mode: .free, userDefaults: defaults)

        viewModel.attachGameStats(stats)
        viewModel.consumePendingSave(.resume)

        #expect(viewModel.pendingSaveState == nil)
        #expect(viewModel.currentPuzzle?.id == save.puzzleId)
        #expect(viewModel.board.cells == save.cells)
        #expect(viewModel.state == .playing)
        _ = container
    }

    @Test("Nonogram: the read then .ask leaves the stored save pending")
    func nonogramAsk() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.nonogramValid(size: NonogramDifficulty.tiny.size)
        SaveFixtures.store(save, key: NonogramSaveState.key(difficulty: .tiny, gameMode: .free), in: defaults)
        let (stats, container) = try inMemoryStats()
        let viewModel = NonogramViewModel(difficulty: .tiny, mode: .free, userDefaults: defaults)

        viewModel.attachGameStats(stats)
        viewModel.consumePendingSave(.ask)

        let pending = try #require(viewModel.pendingSaveState)
        #expect(try saveBytes(pending) == saveBytes(save))
        _ = container
    }

    @Test("Nonogram: a save the catalog offers is restored, never discarded; its bytes stay")
    func nonogramOfferedSaveIsKept() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.nonogramValid(size: NonogramDifficulty.tiny.size)
        let key = NonogramSaveState.key(difficulty: .tiny, gameMode: .free)
        SaveFixtures.store(save, key: key, in: defaults)
        let stored = try #require(defaults.data(forKey: key))
        #expect(save.isResumable)
        let (stats, container) = try inMemoryStats()
        let viewModel = NonogramViewModel(difficulty: .tiny, mode: .free, userDefaults: defaults)

        viewModel.attachGameStats(stats)
        viewModel.consumePendingSave(.resume)

        #expect(defaults.data(forKey: key) == stored)
        #expect(viewModel.currentPuzzle?.id == save.puzzleId)
        _ = container
    }
}

// MARK: - Klondike, FreeCell (20-04)
//
// Both view models read `UserDefaults.standard` directly and are size-capped,
// so no defaults are injected: each test writes under the game's real key
// and puts back whatever bytes were there before (or removes the key). The
// bodies are synchronous on the main actor, so no other test sees the
// fixture in between.

extension SaveResumableTests {

    /// Runs `body` with `value` stored under `key` in the standard defaults,
    /// then restores the key exactly as it was.
    private func withStandardSave<T: Encodable>(_ value: T, key: String, _ body: () throws -> Void) rethrows {
        let standard = UserDefaults.standard
        let previous = standard.data(forKey: key)
        defer {
            if let previous { standard.set(previous, forKey: key) } else { standard.removeObject(forKey: key) }
        }
        SaveFixtures.store(value, key: key, in: standard)
        try body()
    }

    @Test("Klondike: the read then .resume restores the saved deal and leaves nothing pending")
    func klondikeResume() throws {
        let save = SaveFixtures.solitaireValid()
        let (stats, container) = try inMemoryStats()
        try withStandardSave(save, key: SolitaireSaveState.key(difficulty: .easy)) { () throws in
            let viewModel = SolitaireViewModel(difficulty: .easy)
            viewModel.wire(stats: stats)
            viewModel.checkAndLoadOrRestoreState()
            viewModel.consumePendingSave(.resume)

            #expect(viewModel.pendingSaveState == nil)
            #expect(try saveBytes(viewModel.board) == saveBytes(save.board))
            #expect(viewModel.dealNumber == save.dealNumber)
            #expect(viewModel.moveCount == save.moveCount)
        }
        _ = container
    }

    @Test("Klondike: the read then .ask leaves the stored save pending")
    func klondikeAsk() throws {
        let save = SaveFixtures.solitaireValid()
        let (stats, container) = try inMemoryStats()
        try withStandardSave(save, key: SolitaireSaveState.key(difficulty: .easy)) { () throws in
            let viewModel = SolitaireViewModel(difficulty: .easy)
            viewModel.wire(stats: stats)
            viewModel.checkAndLoadOrRestoreState()
            viewModel.consumePendingSave(.ask)

            let pending = try #require(viewModel.pendingSaveState)
            #expect(try saveBytes(pending) == saveBytes(save))
        }
        _ = container
    }

    @Test("FreeCell: the read then .resume restores the saved deal and leaves nothing pending")
    func freeCellResume() throws {
        let save = SaveFixtures.freeCellValid()
        let (stats, container) = try inMemoryStats()
        try withStandardSave(save, key: FreeCellSaveState.currentKey) { () throws in
            let viewModel = FreeCellViewModel(mode: .random(.easy))
            viewModel.gameStats = stats
            viewModel.checkAndLoadOrRestoreState()
            viewModel.consumePendingSave(.resume)

            #expect(viewModel.pendingSaveState == nil)
            #expect(try saveBytes(viewModel.board) == saveBytes(save.board))
            #expect(viewModel.dealNumber == save.dealNumber)
            #expect(viewModel.difficulty?.rawValue == save.difficulty)
            #expect(viewModel.gameState == .playing)
        }
        _ = container
    }

    @Test("FreeCell: the read then .ask leaves the stored save pending")
    func freeCellAsk() throws {
        let save = SaveFixtures.freeCellValid()
        let (stats, container) = try inMemoryStats()
        try withStandardSave(save, key: FreeCellSaveState.currentKey) { () throws in
            let viewModel = FreeCellViewModel(mode: .random(.easy))
            viewModel.gameStats = stats
            viewModel.checkAndLoadOrRestoreState()
            viewModel.consumePendingSave(.ask)

            let pending = try #require(viewModel.pendingSaveState)
            #expect(try saveBytes(pending) == saveBytes(save))
            #expect(viewModel.gameState == .idle)
        }
        _ = container
    }
}

// MARK: - Shared helpers (20-04)

/// The same bytes a save encodes to, keys sorted, so two saves compare
/// without the save types being Equatable.
@MainActor
func saveBytes<T: Encodable>(_ value: T) throws -> Data {
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    return try encoder.encode(value)
}

/// A GameStats over an in-memory store. The container is returned too and
/// must outlive the stats.
@MainActor
func inMemoryStats() throws -> (GameStats, ModelContainer) {
    let container = try InMemoryStatsContainer.make()
    return (GameStats(modelContext: container.mainContext), container)
}
