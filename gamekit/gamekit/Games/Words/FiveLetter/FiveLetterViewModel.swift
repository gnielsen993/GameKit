import Foundation
import Observation

@Observable
@MainActor
final class FiveLetterViewModel {
    private(set) var mode: FiveLetterMode
    private(set) var answer: String
    private(set) var puzzleId: String
    private(set) var guesses: [FiveLetterGuess] = []
    private(set) var currentGuess = ""
    private(set) var state: FiveLetterState = .playing
    private(set) var message: String?
    private(set) var pendingSaveState: FiveLetterSaveState?
    private(set) var strictModeEnabled: Bool
    private(set) var pausedElapsed: Double = 0
    private(set) var timerAnchor: Date? = .now
    private var gameStats: GameStats?
    private let userDefaults: UserDefaults

    var submitCount = 0
    var invalidCount = 0
    var winCount = 0
    private(set) var evaluatingRow: Int?
    private(set) var rejectedRow: Int?

    init(mode: FiveLetterMode? = nil, userDefaults: UserDefaults = .standard, entry: SaveEntry = .ask) {
        let selectedMode = mode ?? Self.lastMode(userDefaults: userDefaults)
        self.mode = selectedMode
        self.userDefaults = userDefaults
        self.strictModeEnabled = userDefaults.bool(forKey: Self.strictModeKey)
        let selection = Self.selectAnswer(mode: selectedMode)
        self.answer = selection.answer
        self.puzzleId = selection.puzzleId
        #if DEBUG
        if selectedMode == .unlimited && ProcessInfo.processInfo.arguments.contains("--word-game-fixture") {
            answer = "CRANE"
            puzzleId = "five-letter-test"
        }
        #endif
        if !loadCompletedDailyIfNeeded() {
            loadPendingSave()
        }
        consumePendingSave(entry)
    }

    var guessesRemaining: Int { 6 - guesses.count }
    var isTerminal: Bool { state == .won || state == .lost }
    var canRestart: Bool { mode == .unlimited }
    var statusText: String {
        strictModeEnabled ? String(localized: "\(mode.displayName) - Strict") : mode.displayName
    }

    func attachGameStats(_ stats: GameStats) {
        self.gameStats = stats
    }

    func input(_ letter: Character) {
        guard state == .playing, currentGuess.count < 5 else { return }
        let upper = String(letter).uppercased()
        guard upper.count == 1, let scalar = upper.unicodeScalars.first,
              CharacterSet.uppercaseLetters.contains(scalar) else { return }
        currentGuess.append(upper)
        evaluatingRow = nil
        rejectedRow = nil
        message = nil
    }

    func deleteLast() {
        guard state == .playing, !currentGuess.isEmpty else { return }
        currentGuess.removeLast()
        evaluatingRow = nil
        rejectedRow = nil
        message = nil
    }

    func submit() {
        guard state == .playing else { return }
        let normalized = WordLexicon.normalize(currentGuess)
        guard normalized.count == 5, WordLexicon.isAllowedFiveLetterGuess(normalized) else {
            message = String(localized: "Not in word list")
            invalidCount += 1
            evaluatingRow = nil
            rejectedRow = guesses.count
            return
        }
        if let violation = strictModeViolation(for: normalized) {
            message = violation
            invalidCount += 1
            evaluatingRow = nil
            rejectedRow = guesses.count
            return
        }

        let guess = FiveLetterGuess(
            word: normalized,
            marks: FiveLetterFeedback.evaluate(guess: normalized, answer: answer)
        )
        guesses.append(guess)
        currentGuess = ""
        submitCount += 1
        evaluatingRow = guesses.count - 1
        rejectedRow = nil
        // The count described the board before this guess; drop it rather
        // than leave a number that is now wrong.
        candidateCount = nil
        suggestedGuess = nil
        assistFallback = nil

        if normalized == answer {
            state = .won
            winCount += 1
            pause()
            record(outcome: .win)
            saveDailyResultIfNeeded()
            clearSave()
        } else if guesses.count == 6 {
            state = .lost
            pause()
            record(outcome: .loss)
            saveDailyResultIfNeeded()
            clearSave()
        } else {
            message = nil
            saveCurrentState()
        }
    }

    func restart() {
        guard canRestart else {
            if loadCompletedDailyIfNeeded(showMessage: true) {
                return
            }
            message = String(localized: "Daily challenge is one shot")
            invalidCount += 1
            return
        }
        let selection = Self.selectAnswer(mode: mode)
        answer = selection.answer
        puzzleId = selection.puzzleId
        guesses = []
        currentGuess = ""
        state = .playing
        message = nil
        evaluatingRow = nil
        rejectedRow = nil
        assistsUsed = 0
        candidateCount = nil
        suggestedGuess = nil
        assistFallback = nil
        pausedElapsed = 0
        timerAnchor = .now
        clearSave()
    }

    func setMode(_ newMode: FiveLetterMode) {
        mode = newMode
        userDefaults.set(newMode.rawValue, forKey: Self.lastModeKey)
        let selection = Self.selectAnswer(mode: mode)
        answer = selection.answer
        puzzleId = selection.puzzleId
        guesses = []
        currentGuess = ""
        state = .playing
        message = nil
        evaluatingRow = nil
        rejectedRow = nil
        assistsUsed = 0
        candidateCount = nil
        suggestedGuess = nil
        assistFallback = nil
        pausedElapsed = 0
        timerAnchor = .now
        pendingSaveState = nil
        if !loadCompletedDailyIfNeeded() {
            loadPendingSave()
        }
    }

    func toggleStrictMode() {
        strictModeEnabled.toggle()
        userDefaults.set(strictModeEnabled, forKey: Self.strictModeKey)
        message = strictModeEnabled ? String(localized: "Strict mode on") : String(localized: "Strict mode off")
    }

    func pause() {
        guard let anchor = timerAnchor else { return }
        pausedElapsed += Date().timeIntervalSince(anchor)
        timerAnchor = nil
    }

    func resume() {
        guard state == .playing, timerAnchor == nil, candidateCount == nil else { return }
        timerAnchor = .now
    }

    // MARK: - Candidate count (assist)

    /// Shown only when the player asks. Counting is cheap (about a thousand
    /// candidates against at most six guesses) but it is still a nudge, so it
    /// is opt-in rather than always on the screen.
    private(set) var candidateCount: Int?
    private(set) var suggestedGuess: String?
    private(set) var assistFallback: String?

    /// Number of assists used. A count is the only assist here and it can be
    /// asked for repeatedly on the same board, so it is charged once per
    /// puzzle rather than once per look — the information does not compound.
    private(set) var assistsUsed: Int = 0

    func requestCandidateCount() {
        guard state == .playing else { return }
        guard candidateCount == nil else { return }
        let result = FiveLetterAssist.suggestion(
            after: guesses,
            answers: WordLexicon.fiveLetterAnswers,
            acceptedGuesses: WordLexicon.fiveLetterGuesses
        )
        candidateCount = result.remainingCount
        suggestedGuess = result.suggestedGuess
        assistFallback = result.fallback
        pause()
        if assistsUsed == 0 { assistsUsed = 1 }
        saveCurrentState()
    }

    func dismissCandidateCount() {
        candidateCount = nil
        suggestedGuess = nil
        assistFallback = nil
        resume()
    }

    func useSuggestedGuess() {
        guard state == .playing, let suggestedGuess else { return }
        currentGuess = suggestedGuess
        dismissCandidateCount()
    }

    func restoreState(_ saved: FiveLetterSaveState) {
        guard let restoredMode = FiveLetterMode(rawValue: saved.mode) else {
            discardSaveAndLoadNew()
            return
        }
        mode = restoredMode
        answer = WordLexicon.normalize(saved.answer)
        puzzleId = saved.puzzleId
        guesses = saved.guesses
        currentGuess = ""
        state = .playing
        evaluatingRow = nil
        rejectedRow = nil
        assistsUsed = saved.assistsUsed ?? 0
        pausedElapsed = saved.elapsedSeconds
        timerAnchor = .now
        pendingSaveState = nil
    }

    func discardSaveAndLoadNew() {
        clearSave()
        pendingSaveState = nil
        restart()
    }

    func saveCurrentState() {
        guard state == .playing, !guesses.isEmpty || assistsUsed > 0 else { return }
        let elapsed = elapsedSeconds
        let snapshot = FiveLetterSaveState(
            answer: answer,
            guesses: guesses,
            mode: mode.rawValue,
            puzzleId: puzzleId,
            elapsedSeconds: elapsed,
            savedAt: .now,
            assistsUsed: assistsUsed
        )
        if let data = try? JSONEncoder().encode(snapshot) {
            userDefaults.set(data, forKey: FiveLetterSaveState.key(mode: mode))
        }
    }

    var elapsedSeconds: Double {
        pausedElapsed + (timerAnchor.map { Date().timeIntervalSince($0) } ?? 0)
    }

    private func loadPendingSave() {
        let key = FiveLetterSaveState.key(mode: mode)
        guard let data = userDefaults.data(forKey: key),
              let saved = try? JSONDecoder().decode(FiveLetterSaveState.self, from: data),
              saved.isResumable else { return }
        pendingSaveState = saved
    }

    private func clearSave() {
        userDefaults.removeObject(forKey: FiveLetterSaveState.key(mode: mode))
    }

    private func strictModeViolation(for guess: String) -> String? {
        guard strictModeEnabled else { return nil }
        return FiveLetterStrictValidator.violationMessage(for: guess, previousGuesses: guesses)
    }

    private func saveDailyResultIfNeeded() {
        guard mode == .daily, isTerminal, assistsUsed == 0 else { return }
        let snapshot = FiveLetterDailyResult(
            answer: answer,
            guesses: guesses,
            puzzleId: puzzleId,
            state: state,
            elapsedSeconds: elapsedSeconds,
            completedAt: .now
        )
        if let data = try? JSONEncoder().encode(snapshot) {
            userDefaults.set(data, forKey: FiveLetterDailyResult.key)
        }
    }

    @discardableResult
    private func loadCompletedDailyIfNeeded(showMessage: Bool = false) -> Bool {
        guard mode == .daily,
              let data = userDefaults.data(forKey: FiveLetterDailyResult.key),
              let saved = try? JSONDecoder().decode(FiveLetterDailyResult.self, from: data),
              saved.puzzleId == puzzleId else { return false }

        answer = WordLexicon.normalize(saved.answer)
        guesses = saved.guesses
        currentGuess = ""
        state = saved.state
        pausedElapsed = saved.elapsedSeconds
        timerAnchor = nil
        pendingSaveState = nil
        message = showMessage ? String(localized: "Daily already played") : String(localized: "Daily complete")
        return true
    }

    private func record(outcome: Outcome) {
        let seconds = elapsedSeconds
        try? gameStats?.record(
            gameKind: .fiveLetter,
            difficulty: mode.rawValue,
            outcome: outcome,
            durationSeconds: seconds,
            puzzleId: puzzleId,
            score: guesses.count,
            assistCount: assistsUsed
        )
    }

    private static let lastModeKey = "fiveLetter.lastMode"
    private static let strictModeKey = "fiveLetter.strictModeEnabled"

    private static func lastMode(userDefaults: UserDefaults) -> FiveLetterMode {
        guard let raw = userDefaults.string(forKey: lastModeKey),
              let mode = FiveLetterMode(rawValue: raw) else { return .daily }
        return mode
    }

    // Internal rather than private so the date -> answer mapping is directly
    // testable; the daily word is a cross-device contract, not an internal
    // detail. See FiveLetterDailyAnswerTests.
    nonisolated static func selectAnswer(mode: FiveLetterMode, now: Date = .now) -> (answer: String, puzzleId: String) {
        let answers = WordLexicon.fiveLetterAnswers
        guard !answers.isEmpty else { return ("APPLE", "fallback") }
        switch mode {
        case .daily:
            let id = dailyPuzzleId(now: now)
            // StableHash, not `id.hashValue`: Swift's hasher is seeded per
            // process, so hashValue gave every launch — and every player — a
            // different word for the same date.
            let index = StableHash.index(for: id, upperBound: answers.count)
            return (answers[index], id)
        case .unlimited:
            let seed = UInt64(Date().timeIntervalSinceReferenceDate.rounded()) ^ UInt64.random(in: 0...UInt64.max)
            var rng = SeededRandom(seed: seed)
            return (answers.randomElement(using: &rng) ?? answers[0], UUID().uuidString)
        }
    }

    nonisolated static func dailyPuzzleId(now: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: now)
    }
}
