import Foundation

struct FiveLetterGuess: Codable, Hashable, Sendable {
    let word: String
    let marks: [FiveLetterMark]
}

struct FiveLetterSaveState: Codable {
    let answer: String
    let guesses: [FiveLetterGuess]
    let mode: String
    let puzzleId: String
    let elapsedSeconds: Double
    let savedAt: Date
    /// Assists used. Optional with a nil default so saves written before
    /// assists existed still decode; nil reads as zero.
    var assistsUsed: Int? = nil

    static func key(mode: FiveLetterMode) -> String {
        "fiveLetter.saveState.\(mode.rawValue)"
    }

    static func clearAll(userDefaults: UserDefaults = .standard) {
        for mode in FiveLetterMode.allCases {
            userDefaults.removeObject(forKey: key(mode: mode))
        }
        userDefaults.removeObject(forKey: FiveLetterDailyResult.key)
    }
}

extension FiveLetterSaveState {
    /// Five Letter's one resumable rule (D-09), used by the game when it
    /// offers a save and by the save-slot catalog: at least one guess and a
    /// known mode. It is narrower than the write rule on purpose: a save
    /// with no guesses and an assist is written
    /// (`FiveLetterViewModel.saveCurrentState`) and never offered
    /// (`FiveLetterViewModel.loadPendingSave`).
    var isResumable: Bool {
        !guesses.isEmpty && FiveLetterMode(rawValue: mode) != nil
    }
}

struct FiveLetterDailyResult: Codable {
    let answer: String
    let guesses: [FiveLetterGuess]
    let puzzleId: String
    let state: FiveLetterState
    let elapsedSeconds: Double
    let completedAt: Date

    static let key = "fiveLetter.dailyResult"
}
