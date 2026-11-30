import Foundation

struct NonogramSaveState: Codable {
    let puzzleId: String
    let puzzleGrid: String
    let puzzleTitle: String
    let cells: [NonogramCellState]
    let size: Int
    let difficulty: String
    let gameMode: String
    let livesRemaining: Int
    let lockedCellIndices: [Int]
    let elapsedSeconds: TimeInterval
    let savedAt: Date
    /// Assists used so far. Optional with a nil default so saves written
    /// before assists existed still decode; nil reads as zero.
    var assistsUsed: Int? = nil
    /// nil/"playing" for legacy ranked saves; "gameOver" retains the choice
    /// to keep solving and "practice" restores an unranked continuation.
    var continuationState: String? = nil

    static func key(difficulty: NonogramDifficulty, gameMode: NonogramGameMode) -> String {
        "nonogram.saveState.\(difficulty.rawValue).\(gameMode.rawValue)"
    }

    static func clearAll(userDefaults: UserDefaults = .standard) {
        for d in NonogramDifficulty.allCases {
            for m in NonogramGameMode.allCases {
                userDefaults.removeObject(forKey: key(difficulty: d, gameMode: m))
            }
        }
    }
}

extension NonogramSaveState {
    /// Nonogram's one resumable rule (D-09), read by the view model (which
    /// removes a slot it declines) and by the save-slot catalog (which never
    /// does). The difficulty and game mode are known, the size is the
    /// difficulty's size, there is a cell for every square, the player has
    /// lives left or chose to keep solving or practise after running out,
    /// every locked index is on the board, and the saved puzzle is a valid
    /// grid for the size. The size is checked against the difficulty before
    /// it is squared, so the product cannot overflow.
    var isResumable: Bool {
        guard let d = NonogramDifficulty(rawValue: difficulty),
              NonogramGameMode(rawValue: gameMode) != nil,
              size == d.size,
              cells.count == size * size,
              (livesRemaining > 0 || continuationState == "gameOver" || continuationState == "practice"),
              lockedCellIndices.allSatisfy({ $0 >= 0 && $0 < cells.count }) else {
            return false
        }

        let puzzle = NonogramPuzzle(id: puzzleId, title: puzzleTitle, grid: puzzleGrid)
        return puzzle.isValid(for: size)
    }
}
