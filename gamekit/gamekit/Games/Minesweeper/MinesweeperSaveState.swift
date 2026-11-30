import Foundation

struct MinesweeperSaveState: Codable {
    let board: MinesweeperBoard
    let difficulty: MinesweeperDifficulty
    let flaggedCount: Int
    let elapsedSeconds: TimeInterval
    let savedAt: Date
    var assistsUsed: Int? = nil

    static func key(difficulty: MinesweeperDifficulty) -> String {
        "mines.saveState.\(difficulty.rawValue)"
    }

    static func clearAll(userDefaults: UserDefaults = .standard) {
        for d in MinesweeperDifficulty.allCases {
            userDefaults.removeObject(forKey: key(difficulty: d))
        }
    }
}

extension MinesweeperSaveState {
    /// Minesweeper's one resumable rule (D-09), read by the save-slot
    /// catalog. The game offers and restores any save that decodes
    /// (`MinesweeperViewModel.checkAndLoadOrRestoreState` and
    /// `restoreState`) and writes one only while playing
    /// (`MinesweeperViewModel+Persistence.saveCurrentState`), so there is
    /// no further condition. Whether the board can be drawn is the
    /// mapper's question, not this one.
    var isResumable: Bool { true }
}
