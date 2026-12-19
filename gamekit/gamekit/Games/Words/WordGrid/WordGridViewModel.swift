import Foundation
import Observation

@Observable
@MainActor
final class WordGridViewModel {
    private(set) var mode: WordGridMode
    private(set) var board: [[Character]]
    private(set) var selectedPath: [WordGridPosition] = []
    /// Presentation-only paths. They never participate in validation, score,
    /// persistence, or gesture sampling; they make the outcome of the last
    /// stroke legible until the player starts another one.
    private(set) var settledPath: [WordGridPosition] = []
    private(set) var rejectedPath: [WordGridPosition] = []
    private(set) var foundWords: [String] = []
    private(set) var score = 0
    private(set) var state: WordGridState = .playing
    private(set) var message: String?
    private(set) var pendingSaveState: WordGridSaveState?
    private(set) var remainingSeconds: Double
    private var gameStats: GameStats?
    private let userDefaults: UserDefaults
    private var timer: Timer?
    private var sceneIsActive = true
    private var feedbackClearTask: Task<Void, Never>?

    var submitCount = 0
    var selectionCount = 0
    var invalidCount = 0
    var finishCount = 0

    init(mode: WordGridMode? = nil, userDefaults: UserDefaults = .standard, entry: SaveEntry = .ask) {
        let selectedMode = mode ?? Self.lastMode(userDefaults: userDefaults)
        self.mode = selectedMode
        self.userDefaults = userDefaults
        self.board = WordGridEngine.makeBoard()
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--word-game-fixture") {
            board = ["CATS", "ROPE", "LINT", "MUDS"].map { Array($0) }
        }
        #endif
        self.remainingSeconds = selectedMode == .timed ? WordGridEngine.timedDuration : 0
        loadPendingSave()
        consumePendingSave(entry)
        startTimerIfNeeded()
    }

    deinit {
        MainActor.assumeIsolated {
            timer?.invalidate()
            feedbackClearTask?.cancel()
        }
    }

    var currentWord: String {
        WordGridEngine.word(for: selectedPath, board: board)
    }

    var sortedFoundWords: [String] {
        foundWords.sorted { lhs, rhs in
            if lhs.count == rhs.count { return lhs < rhs }
            return lhs.count > rhs.count
        }
    }

    func attachGameStats(_ stats: GameStats) {
        self.gameStats = stats
    }

    func select(_ position: WordGridPosition) {
        guard state == .playing else { return }
        if selectedPath.last == position {
            return
        }
        if WordGridEngine.canAppend(position, to: selectedPath) {
            if selectedPath.isEmpty {
                clearPathFeedback()
            }
            selectedPath.append(position)
            selectionCount += 1
        }
    }

    func clearSelection() {
        selectedPath.removeAll()
        clearPathFeedback()
    }

    // MARK: - Hint

    /// Words revealed by a hint. Kept separate from `foundWords` so they can
    /// be scored at zero and disclosed honestly.
    private(set) var revealedWords: Set<String> = []

    /// The path currently being shown, for the board to outline.
    private(set) var hintPath: [WordGridPosition] = []

    /// The word being shown, for the banner.
    private(set) var hintWord: String?

    /// True when the board has no findable word left to reveal.
    private(set) var hintExhausted = false

    /// The words can be dismissed while the path remains on the grid.
    private(set) var isHintCardVisible = false

    var assistsUsed: Int { revealedWords.count }

    /// Reveal one word still on the board.
    ///
    /// It scores zero, which is what makes this assist self-pricing: the
    /// player gets unstuck and sees a legal path, but the score stays a
    /// record of what they found themselves. No separate stat, no asterisk —
    /// the number simply does not move.
    func requestHint() {
        guard state == .playing else { return }
        if hintWord != nil {
            isHintCardVisible = true
            pauseForAssist()
            return
        }
        hintExhausted = false
        guard let hit = WordGridHint.nextWord(
            board: board,
            foundWords: foundWords + Array(revealedWords)
        ) else {
            hintPath = []
            hintWord = nil
            hintExhausted = true
            isHintCardVisible = true
            pauseForAssist()
            return
        }
        revealedWords.insert(hit.word)
        hintPath = hit.path
        hintWord = hit.word
        isHintCardVisible = true
        pauseForAssist()
        saveCurrentState()
    }

    func dismissHint() {
        isHintCardVisible = false
        if hintWord == nil { hintExhausted = false }
        startTimerIfNeeded()
    }

    func setSceneActive(_ active: Bool) {
        sceneIsActive = active
        if active { startTimerIfNeeded() } else { pauseForAssist() }
    }

    func pauseForAssist() {
        timer?.invalidate()
        timer = nil
    }

    func submitSelection() {
        let word = WordLexicon.normalize(currentWord)
        guard state == .playing, !word.isEmpty else { return }
        let submittedPath = selectedPath
        defer { selectedPath.removeAll() }

        guard word.count >= 3 else {
            reject(String(localized: "Too short"), path: submittedPath)
            return
        }
        guard !foundWords.contains(word) else {
            reject(String(localized: "Already found"), path: submittedPath)
            return
        }
        guard WordLexicon.isValidGridWord(word) else {
            reject(String(localized: "Not in word list"), path: submittedPath)
            return
        }

        let scoreDelta = revealedWords.contains(word) ? 0 : WordGridEngine.score(word)
        foundWords.append(word)
        score += scoreDelta
        if word == hintWord {
            hintPath = []
            hintWord = nil
            isHintCardVisible = false
        }
        submitCount += 1
        settledPath = submittedPath
        rejectedPath = []
        message = String(localized: "+\(scoreDelta)")
        schedulePathFeedbackClear()
        saveCurrentState()
    }

    func finish() {
        guard state == .playing else { return }
        state = .finished
        timer?.invalidate()
        timer = nil
        hintPath = []
        hintWord = nil
        isHintCardVisible = false
        selectedPath = []
        clearPathFeedback()
        finishCount += 1
        try? gameStats?.record(
            gameKind: .wordGrid,
            mode: mode.rawValue,
            outcome: .win,
            score: score,
            assistCount: assistsUsed
        )
        clearSave()
    }

    func restart() {
        resetBoard()
        clearSave()
        startTimerIfNeeded()
    }

    /// Switching mode never removes a save: the destination mode's unfinished
    /// board stays stored and is offered again (CLAUDE.md §1, never delete user
    /// data automatically). Mirrors `FiveLetterViewModel.setMode`.
    func setMode(_ newMode: WordGridMode) {
        mode = newMode
        userDefaults.set(newMode.rawValue, forKey: Self.lastModeKey)
        resetBoard()
        pendingSaveState = nil
        startTimerIfNeeded()
        loadPendingSave()
    }

    private func resetBoard() {
        board = WordGridEngine.makeBoard()
        selectedPath = []
        clearPathFeedback()
        foundWords = []
        score = 0
        revealedWords = []
        hintPath = []
        hintWord = nil
        hintExhausted = false
        isHintCardVisible = false
        state = .playing
        message = nil
        remainingSeconds = mode == .timed ? WordGridEngine.timedDuration : 0
    }

    func restoreState(_ saved: WordGridSaveState) {
        guard let restoredMode = WordGridMode(rawValue: saved.mode) else {
            discardSaveAndLoadNew()
            return
        }
        let rows = saved.boardRows.map { Array($0) }
        guard rows.count == WordGridEngine.size, rows.allSatisfy({ $0.count == WordGridEngine.size }) else {
            discardSaveAndLoadNew()
            return
        }
        mode = restoredMode
        board = rows
        foundWords = saved.foundWords
        revealedWords = Set(saved.revealedWords ?? [])
        hintPath = saved.hintPath ?? []
        hintWord = saved.hintWord
        hintExhausted = false
        isHintCardVisible = false
        score = saved.score
        remainingSeconds = saved.remainingSeconds
        selectedPath = []
        clearPathFeedback()
        state = .playing
        pendingSaveState = nil
        startTimerIfNeeded()
    }

    func discardSaveAndLoadNew() {
        clearSave()
        pendingSaveState = nil
        restart()
    }

    func saveCurrentState() {
        guard state == .playing,
              (!foundWords.isEmpty || !revealedWords.isEmpty || !selectedPath.isEmpty) else { return }
        let snapshot = WordGridSaveState(
            boardRows: board.map { String($0) },
            foundWords: foundWords,
            mode: mode.rawValue,
            score: score,
            remainingSeconds: remainingSeconds,
            savedAt: .now,
            revealedWords: Array(revealedWords).sorted(),
            hintPath: hintPath.isEmpty ? nil : hintPath,
            hintWord: hintWord
        )
        if let data = try? JSONEncoder().encode(snapshot) {
            userDefaults.set(data, forKey: WordGridSaveState.key(mode: mode))
        }
    }

    private func reject(_ text: String, path: [WordGridPosition]) {
        message = text
        rejectedPath = path
        settledPath = []
        invalidCount += 1
        schedulePathFeedbackClear()
    }

    private func schedulePathFeedbackClear() {
        feedbackClearTask?.cancel()
        feedbackClearTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(750))
            guard !Task.isCancelled else { return }
            // Keep the reason readable until the next stroke, even after the path settles.
            self?.clearPathFeedback(keepReason: true)
        }
    }

    private func clearPathFeedback(keepReason: Bool = false) {
        if !keepReason || rejectedPath.isEmpty { message = nil }
        feedbackClearTask?.cancel()
        feedbackClearTask = nil
        settledPath = []
        rejectedPath = []
    }

    private func startTimerIfNeeded() {
        timer?.invalidate()
        guard mode == .timed, state == .playing, sceneIsActive, !isHintCardVisible else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.state == .playing else { return }
                self.remainingSeconds = max(0, self.remainingSeconds - 1)
                if self.remainingSeconds <= 0 {
                    self.finish()
                }
            }
        }
    }

    private func loadPendingSave() {
        let key = WordGridSaveState.key(mode: mode)
        guard let data = userDefaults.data(forKey: key),
              let saved = try? JSONDecoder().decode(WordGridSaveState.self, from: data),
              saved.isResumable else { return }
        pendingSaveState = saved
    }

    private func clearSave() {
        userDefaults.removeObject(forKey: WordGridSaveState.key(mode: mode))
    }

    private static let lastModeKey = "wordGrid.lastMode"

    private static func lastMode(userDefaults: UserDefaults) -> WordGridMode {
        guard let raw = userDefaults.string(forKey: lastModeKey),
              let mode = WordGridMode(rawValue: raw) else { return .timed }
        return mode
    }
}
