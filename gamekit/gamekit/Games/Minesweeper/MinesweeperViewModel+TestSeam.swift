//
//  MinesweeperViewModel+TestSeam.swift
//  gamekit
//
//  DEBUG-only terminal presentation seam for UI tests. It never changes the
//  board or game engine, and is compiled out of Release builds.
//

#if DEBUG
import Foundation

extension MinesweeperViewModel {
    var testTerminalOutcome: GameOutcome? {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("--minesweeper-test-win") {
            return .win
        }
        if arguments.contains("--minesweeper-test-loss") {
            return .loss
        }
        return nil
    }
}
#endif
