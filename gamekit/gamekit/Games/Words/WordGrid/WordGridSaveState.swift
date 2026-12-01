import Foundation

struct WordGridSaveState: Codable {
    let boardRows: [String]
    let foundWords: [String]
    let mode: String
    let score: Int
    let remainingSeconds: Double
    let savedAt: Date
    var revealedWords: [String]? = nil
    var hintPath: [WordGridPosition]? = nil
    var hintWord: String? = nil

    static func key(mode: WordGridMode) -> String {
        "wordGrid.saveState.\(mode.rawValue)"
    }

    static func clearAll(userDefaults: UserDefaults = .standard) {
        for mode in WordGridMode.allCases {
            userDefaults.removeObject(forKey: key(mode: mode))
        }
    }
}

extension WordGridSaveState {
    /// Word Grid's one resumable rule (D-09), used by the game when it
    /// offers a save and by the save-slot catalog: at least one found or
    /// revealed word (the offer condition, `WordGridViewModel.loadPendingSave`),
    /// a known mode and a 4 by 4 board (what `WordGridViewModel.restoreState`
    /// accepts). It is narrower than the write rule on purpose: a save with
    /// only a selection in progress is written
    /// (`WordGridViewModel.saveCurrentState`) and never offered.
    var isResumable: Bool {
        let size = WordGridEngine.size
        return (!foundWords.isEmpty || !(revealedWords ?? []).isEmpty)
            && WordGridMode(rawValue: mode) != nil
            && boardRows.count == size
            && boardRows.allSatisfy { $0.count == size }
    }
}
