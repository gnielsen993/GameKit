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
