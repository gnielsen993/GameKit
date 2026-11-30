import Foundation

struct MergeSaveState: Codable {
    let board: MergeBoard
    let score: Int
    let mode: String   // MergeMode.rawValue
    let hasContinuedPastWin: Bool
    let savedAt: Date

    static func key(mode: MergeMode) -> String {
        "merge.saveState.\(mode.rawValue)"
    }

    static func clearAll(userDefaults: UserDefaults = .standard) {
        for m in MergeMode.allCases {
            userDefaults.removeObject(forKey: key(mode: m))
        }
    }
}

extension MergeSaveState {
    /// Merge's one resumable rule (D-09), read by the save-slot catalog: the
    /// saved mode is one the game knows. It is the condition under which
    /// `MergeViewModel.restoreState` restores the save rather than
    /// discarding it.
    var isResumable: Bool { MergeMode(rawValue: mode) != nil }
}
