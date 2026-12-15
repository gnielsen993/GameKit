import Foundation
import Testing
@testable import gamekit

@MainActor
struct MinesweeperBoardChoiceTests {
    @Test func changingDifficultyClearsOnlyTheAbandonedBoard() throws {
        let (vm, defaults) = MinesweeperViewModelTests.makeVM(difficulty: .easy)
        let other = MinesweeperViewModel(difficulty: .medium, userDefaults: defaults,
                                         rng: SeededGenerator(seed: 9))
        other.reveal(at: .init(row: 0, col: 0))
        vm.reveal(at: .init(row: 0, col: 0))
        let easy = MinesweeperSaveState.key(difficulty: .easy)
        let medium = MinesweeperSaveState.key(difficulty: .medium)
        let saved = try #require(defaults.data(forKey: medium))
        vm.requestDifficultyChange(.medium)
        vm.cancelDifficultyChange()
        #expect(defaults.data(forKey: easy) != nil)
        vm.requestDifficultyChange(.medium)
        vm.confirmDifficultyChange()
        #expect(defaults.data(forKey: easy) == nil)
        #expect(defaults.data(forKey: medium) == saved)
        #expect(vm.pendingSaveState?.board.cells == other.board.cells)
    }

    @Test func restartOnlyAsksWhilePlaying() {
        let (vm, defaults) = MinesweeperViewModelTests.makeVM(difficulty: .easy)
        vm.requestDifficultyChange(.easy, restartCurrent: true)
        #expect(!vm.showingAbandonAlert)
        vm.reveal(at: .init(row: 0, col: 0))
        let cells = vm.board.cells
        vm.requestDifficultyChange(.easy, restartCurrent: true)
        #expect(vm.showingAbandonAlert)
        vm.cancelDifficultyChange()
        #expect(vm.board.cells == cells)
        vm.requestDifficultyChange(.easy, restartCurrent: true)
        vm.confirmDifficultyChange()
        #expect(vm.gameState == .idle)
        #expect(defaults.data(forKey: MinesweeperSaveState.key(difficulty: .easy)) == nil)
    }
}
