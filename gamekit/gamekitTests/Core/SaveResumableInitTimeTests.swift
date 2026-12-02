//
//  SaveResumableInitTimeTests.swift
//  gamekitTests
//
//  Resume without asking for the games that read their save in the view
//  model's init (Phase 20-05, D-07, D-08): Five Letter, Word Grid and Math
//  Crossword. The consume line is the last statement of that init, so a
//  `.resume` view model comes back with nothing pending and the prompt is
//  never drawn. Kept beside SaveResumableTests.swift as an extension of the
//  same suite, so that file stays under the size cap.
//

import Testing
import Foundation
import MathCrosswordCore
@testable import gamekit

// MARK: - Five Letter

extension SaveResumableTests {

    private static let fiveLetterUnlimitedKey = FiveLetterSaveState.key(mode: .unlimited)
    private static let fiveLetterDailyKey = FiveLetterSaveState.key(mode: .daily)

    /// An unfinished Daily from a day that is not today.
    private static func earlierDaily() -> FiveLetterSaveState {
        let valid = SaveFixtures.fiveLetterValid()
        return FiveLetterSaveState(
            answer: valid.answer, guesses: valid.guesses, mode: FiveLetterMode.daily.rawValue,
            puzzleId: "2001-01-01", elapsedSeconds: 30, savedAt: .now
        )
    }

    @Test("Five Letter: .resume restores the stored save in init and leaves nothing pending")
    func fiveLetterResume() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.fiveLetterValid()
        SaveFixtures.store(save, key: Self.fiveLetterUnlimitedKey, in: defaults)

        let viewModel = FiveLetterViewModel(mode: .unlimited, userDefaults: defaults, entry: .resume)

        #expect(viewModel.pendingSaveState == nil)
        #expect(viewModel.guesses == save.guesses)
        #expect(viewModel.answer == save.answer)
        #expect(viewModel.state == .playing)
    }

    @Test("Five Letter: .ask leaves the stored save pending, so the prompt shows")
    func fiveLetterAsk() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.fiveLetterValid()
        SaveFixtures.store(save, key: Self.fiveLetterUnlimitedKey, in: defaults)

        let viewModel = FiveLetterViewModel(mode: .unlimited, userDefaults: defaults, entry: .ask)

        let pending = try #require(viewModel.pendingSaveState)
        #expect(try saveBytes(pending) == saveBytes(save))
        #expect(viewModel.guesses.isEmpty)
    }

    @Test("Five Letter: consuming a second time finds nothing pending and changes nothing")
    func fiveLetterResumeIsIdempotent() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.fiveLetterValid()
        SaveFixtures.store(save, key: Self.fiveLetterUnlimitedKey, in: defaults)
        let viewModel = FiveLetterViewModel(mode: .unlimited, userDefaults: defaults, entry: .resume)
        let guessesBefore = viewModel.guesses
        let puzzleBefore = viewModel.puzzleId

        viewModel.consumePendingSave(.resume)

        #expect(viewModel.pendingSaveState == nil)
        #expect(viewModel.guesses == guessesBefore)
        #expect(viewModel.puzzleId == puzzleBefore)
    }

    @Test("Five Letter: a mode switch rereads the save and keeps asking; restart never restores it")
    func fiveLetterModeSwitchAndRestartKeepAsking() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.fiveLetterValid()
        SaveFixtures.store(save, key: Self.fiveLetterUnlimitedKey, in: defaults)
        let viewModel = FiveLetterViewModel(mode: .unlimited, userDefaults: defaults, entry: .ask)

        viewModel.setMode(.unlimited)
        let pending = try #require(viewModel.pendingSaveState)
        #expect(try saveBytes(pending) == saveBytes(save))
        #expect(viewModel.guesses.isEmpty)

        viewModel.restart()
        #expect(viewModel.pendingSaveState != nil)
        #expect(viewModel.guesses.isEmpty)
    }

    @Test("Five Letter: an unfinished Daily from an earlier day resumes as the game resumes it")
    func fiveLetterEarlierDailyResumes() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = Self.earlierDaily()
        SaveFixtures.store(save, key: Self.fiveLetterDailyKey, in: defaults)
        #expect(SaveSlotCatalog(userDefaults: defaults).resumable().count == 1)

        let viewModel = FiveLetterViewModel(mode: .daily, userDefaults: defaults, entry: .resume)

        #expect(viewModel.pendingSaveState == nil)
        #expect(viewModel.puzzleId == save.puzzleId)
        #expect(viewModel.guesses == save.guesses)
        #expect(viewModel.mode == .daily)
    }

    @Test("Five Letter: with today's Daily complete, .resume opens on Daily complete and keeps the save's bytes")
    func fiveLetterCompletedDailyKeepsSave() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let first = FiveLetterViewModel(mode: .daily, userDefaults: defaults)
        for letter in first.answer { first.input(letter) }
        first.submit()
        #expect(first.state == .won)
        SaveFixtures.store(Self.earlierDaily(), key: Self.fiveLetterDailyKey, in: defaults)
        let stored = try #require(defaults.data(forKey: Self.fiveLetterDailyKey))

        let second = FiveLetterViewModel(mode: .daily, userDefaults: defaults, entry: .resume)

        #expect(second.state == .won)
        #expect(second.pendingSaveState == nil)
        #expect(defaults.data(forKey: Self.fiveLetterDailyKey) == stored)
    }

    @Test("Five Letter: with no save, .resume gives the same fresh board as .ask")
    func fiveLetterEmptyResumeEqualsAsk() {
        let resumed = FiveLetterViewModel(mode: .unlimited, userDefaults: SaveFixtures.isolatedDefaults(), entry: .resume)
        let asked = FiveLetterViewModel(mode: .unlimited, userDefaults: SaveFixtures.isolatedDefaults(), entry: .ask)

        for viewModel in [resumed, asked] {
            #expect(viewModel.pendingSaveState == nil)
            #expect(viewModel.guesses.isEmpty)
            #expect(viewModel.state == .playing)
            #expect(viewModel.mode == .unlimited)
        }
    }
}

// MARK: - Word Grid

extension SaveResumableTests {

    private static let wordGridRelaxedKey = WordGridSaveState.key(mode: .relaxed)

    @Test("Word Grid: .resume restores the stored save in init and leaves nothing pending")
    func wordGridResume() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.wordGridValid()
        SaveFixtures.store(save, key: Self.wordGridRelaxedKey, in: defaults)

        let viewModel = WordGridViewModel(mode: .relaxed, userDefaults: defaults, entry: .resume)

        #expect(viewModel.pendingSaveState == nil)
        #expect(viewModel.foundWords == save.foundWords)
        #expect(viewModel.board.map { String($0) } == save.boardRows)
        #expect(viewModel.score == save.score)
        #expect(viewModel.state == .playing)
    }

    @Test("Word Grid: .ask leaves the stored save pending, and a mode switch keeps asking")
    func wordGridAskAndModeSwitch() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.wordGridValid()
        SaveFixtures.store(save, key: Self.wordGridRelaxedKey, in: defaults)

        let viewModel = WordGridViewModel(mode: .relaxed, userDefaults: defaults, entry: .ask)
        let pending = try #require(viewModel.pendingSaveState)
        #expect(try saveBytes(pending) == saveBytes(save))
        #expect(viewModel.foundWords.isEmpty)

        viewModel.setMode(.relaxed)
        #expect(viewModel.pendingSaveState != nil)
        #expect(viewModel.foundWords.isEmpty)
        #expect(defaults.data(forKey: Self.wordGridRelaxedKey) != nil)
    }

    @Test("Word Grid: switching into a mode keeps that mode's save and offers it")
    func wordGridModeSwitchKeepsDestinationSave() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.wordGridValid()
        SaveFixtures.store(save, key: Self.wordGridRelaxedKey, in: defaults)
        let stored = try #require(defaults.data(forKey: Self.wordGridRelaxedKey))

        let viewModel = WordGridViewModel(mode: .timed, userDefaults: defaults, entry: .ask)
        #expect(viewModel.pendingSaveState == nil)

        viewModel.setMode(.relaxed)

        #expect(defaults.data(forKey: Self.wordGridRelaxedKey) == stored)
        let pending = try #require(viewModel.pendingSaveState)
        #expect(try saveBytes(pending) == saveBytes(save))
        #expect(viewModel.foundWords.isEmpty)
    }

    @Test("Word Grid: a malformed save is never offered, and .resume leaves its bytes alone")
    func wordGridMalformedNeverOffered() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        SaveFixtures.store(SaveFixtures.wordGridMalformed(), key: Self.wordGridRelaxedKey, in: defaults)
        let stored = try #require(defaults.data(forKey: Self.wordGridRelaxedKey))

        #expect(SaveSlotCatalog(userDefaults: defaults).resumable().isEmpty)
        let viewModel = WordGridViewModel(mode: .relaxed, userDefaults: defaults, entry: .resume)

        #expect(viewModel.pendingSaveState == nil)
        #expect(viewModel.foundWords.isEmpty)
        #expect(defaults.data(forKey: Self.wordGridRelaxedKey) == stored)
    }

    @Test("Word Grid: with no save, .resume gives the same fresh board as .ask")
    func wordGridEmptyResumeEqualsAsk() {
        let resumed = WordGridViewModel(mode: .relaxed, userDefaults: SaveFixtures.isolatedDefaults(), entry: .resume)
        let asked = WordGridViewModel(mode: .relaxed, userDefaults: SaveFixtures.isolatedDefaults(), entry: .ask)

        for viewModel in [resumed, asked] {
            #expect(viewModel.pendingSaveState == nil)
            #expect(viewModel.foundWords.isEmpty)
            #expect(viewModel.score == 0)
            #expect(viewModel.state == .playing)
        }
    }
}

// MARK: - Math Crossword

extension SaveResumableTests {

    private static let mathEasyKey = MathCrosswordSaveState.key(difficulty: .easy)

    @Test("Math Crossword: .resume restores the stored session in init and leaves nothing pending")
    func mathCrosswordResume() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.mathCrosswordValid()
        SaveFixtures.store(save, key: Self.mathEasyKey, in: defaults)

        let viewModel = MathCrosswordViewModel(initialDifficulty: "easy", userDefaults: defaults, entry: .resume)

        #expect(viewModel.pendingSaveState == nil)
        // Compared by value: the session's [GridPos: Int] maps encode in
        // hash order, so two equal sessions need not give equal bytes.
        let session = try #require(viewModel.session)
        #expect(session.placements == save.session.placements)
        #expect(session.puzzle.seed == save.session.puzzle.seed)
        #expect(session.puzzle.solution == save.session.puzzle.solution)
        #expect(session.history.count == save.session.history.count)
        #expect(viewModel.state == .playing)
        #expect(viewModel.difficulty == .easy)
    }

    @Test("Math Crossword: .ask leaves the stored save pending, so the prompt shows")
    func mathCrosswordAsk() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.mathCrosswordValid()
        SaveFixtures.store(save, key: Self.mathEasyKey, in: defaults)

        let viewModel = MathCrosswordViewModel(initialDifficulty: "easy", userDefaults: defaults, entry: .ask)

        let pending = try #require(viewModel.pendingSaveState)
        #expect(pending.savedAt == save.savedAt)
        #expect(pending.session.placements == save.session.placements)
        #expect(pending.session.puzzle.seed == save.session.puzzle.seed)
        #expect(viewModel.session == nil)
    }

    @Test("Math Crossword: a save from another schema is never offered; .resume reports it and keeps its bytes")
    func mathCrosswordUnreadableKept() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let future = SaveFixtures.reencoded(SaveFixtures.mathCrosswordValid()) { $0["schemaVersion"] = 99 }
        SaveFixtures.store(future, key: Self.mathEasyKey, in: defaults)
        let stored = try #require(defaults.data(forKey: Self.mathEasyKey))

        #expect(SaveSlotCatalog(userDefaults: defaults).resumable().isEmpty)
        let viewModel = MathCrosswordViewModel(initialDifficulty: "easy", userDefaults: defaults, entry: .resume)

        #expect(viewModel.pendingSaveState == nil)
        #expect(viewModel.hasUnreadableSave)
        #expect(viewModel.state != .playing)
        #expect(viewModel.session == nil)
        #expect(defaults.data(forKey: Self.mathEasyKey) == stored)
    }

    @Test("Math Crossword: with an empty slot, .resume starts generating exactly as .ask does")
    func mathCrosswordEmptyResumeEqualsAsk() {
        let resumed = MathCrosswordViewModel(initialDifficulty: "easy", userDefaults: SaveFixtures.isolatedDefaults(), entry: .resume)
        let asked = MathCrosswordViewModel(initialDifficulty: "easy", userDefaults: SaveFixtures.isolatedDefaults(), entry: .ask)

        for viewModel in [resumed, asked] {
            #expect(viewModel.pendingSaveState == nil)
            #expect(viewModel.hasUnreadableSave == false)
            #expect(viewModel.state == .loading)
            #expect(viewModel.difficulty == .easy)
        }
    }
}
