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
