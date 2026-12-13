//
//  HomeDailyDayTests.swift
//  gamekitTests
//
//  Daily stays on its day (20-13, Gabe's call 8): an unfinished Five Letter
//  Daily from an earlier day is not offered in Home's lead, Continue or See
//  all, while today's Daily still is. Library keeps showing it and the save's
//  bytes never change (CLAUDE.md §1). Every test runs on a fixed clock.
//

import Testing
import Foundation
@testable import gamekit

@Suite("Daily stays on its day") @MainActor
struct HomeDailyDayTests {

    /// Noon on 2026-12-06 in the device's time zone, so the day never
    /// depends on when the suite runs.
    private static let noon: Date = {
        var parts = DateComponents()
        parts.year = 2026; parts.month = 12; parts.day = 6; parts.hour = 12
        return Calendar(identifier: .gregorian).date(from: parts)!
    }()
    private static let today = "2026-12-06"
    private static let yesterday = "2026-12-05"

    private static let dailyKey = FiveLetterSaveState.key(mode: .daily)
    private static let unlimitedKey = FiveLetterSaveState.key(mode: .unlimited)
    private static let sudokuKey = SudokuSaveState.key(difficulty: .easy, gameMode: .free)

    private static func fiveLetter(_ mode: FiveLetterMode, puzzleId: String, savedAt: Date) -> FiveLetterSaveState {
        let answer = "SHORE"
        let guesses = ["CRANE", "SLOTH"].map { word in
            FiveLetterGuess(word: word, marks: FiveLetterFeedback.evaluate(guess: word, answer: answer))
        }
        return FiveLetterSaveState(
            answer: answer, guesses: guesses, mode: mode.rawValue,
            puzzleId: puzzleId, elapsedSeconds: 40, savedAt: savedAt
        )
    }

    private static func at(_ seconds: Double) -> Date { Date(timeIntervalSince1970: seconds) }

    /// A daily save for `day` (newest), an Unlimited save and a Sudoku save.
    private static func defaults(dailyDay day: String) -> UserDefaults {
        let defaults = SaveFixtures.isolatedDefaults()
        SaveFixtures.store(fiveLetter(.daily, puzzleId: day, savedAt: at(3_000)), key: dailyKey, in: defaults)
        SaveFixtures.store(fiveLetter(.unlimited, puzzleId: "u-1", savedAt: at(2_000)), key: unlimitedKey, in: defaults)
        SaveFixtures.store(SaveFixtures.sudokuValid(savedAt: at(1_000)), key: sudokuKey, in: defaults)
        return defaults
    }

    // MARK: - The rule

    @Test("today is the Daily's day name for the clock's date")
    func todayName() {
        #expect(HomeContent.today(now: Self.noon) == Self.today)
        #expect(HomeContent.today(now: Self.noon) == FiveLetterViewModel.dailyPuzzleId(now: Self.noon))
    }

    @Test("a save with no day is always offered; a daily save only on its day")
    func offeredRule() {
        let slot = SavedSlot(kind: .fiveLetter, key: Self.dailyKey, savedAt: Self.at(1))
        let face = BoardFace.empty
        #expect(HomeContent.isOffered(SavedFace(slot: slot, face: face), today: Self.today))
        #expect(HomeContent.isOffered(SavedFace(slot: slot, face: face, day: Self.today), today: Self.today))
        #expect(!HomeContent.isOffered(SavedFace(slot: slot, face: face, day: Self.yesterday), today: Self.today))
    }

    @Test("the Daily slot reads its puzzle's day; Unlimited and other games read none")
    func slotsReadTheDay() throws {
        let defaults = Self.defaults(dailyDay: Self.yesterday)
        let saves = SaveSlotCatalog(userDefaults: defaults).resumable()
        let byKey = Dictionary(uniqueKeysWithValues: saves.map { ($0.slot.key, $0) })
        #expect(try #require(byKey[Self.dailyKey]).day == Self.yesterday)
        #expect(try #require(byKey[Self.unlimitedKey]).day == nil)
        #expect(try #require(byKey[Self.sudokuKey]).day == nil)
    }

    // MARK: - The snapshot

    @Test("snapshot: an earlier day's Daily is left out of Home's lists, kept for Library, bytes unchanged")
    func snapshotSkipsStaleDaily() throws {
        let defaults = Self.defaults(dailyDay: Self.yesterday)
        let before = defaults.data(forKey: Self.dailyKey)
        let snapshot = SaveSlotCatalog(userDefaults: defaults).snapshot(
            pinned: [.fiveLetter(.daily), .fiveLetter(.unlimited)],
            continueLimit: 4,
            today: Self.today
        )
        #expect(snapshot.newest.map(\.slot.key) == [Self.unlimitedKey, Self.sudokuKey])
        #expect(snapshot.offeredByGame[.fiveLetter]?.slot.key == Self.unlimitedKey)
        #expect(snapshot.newestByGame[.fiveLetter]?.slot.key == Self.dailyKey)
        #expect(snapshot.pinned[.fiveLetter(.daily)] == nil)
        #expect(snapshot.pinned[.fiveLetter(.unlimited)]?.slot.key == Self.unlimitedKey)
        #expect(defaults.data(forKey: Self.dailyKey) == before)
    }

    @Test("snapshot: today's Daily is offered and leads")
    func snapshotKeepsTodaysDaily() {
        let defaults = Self.defaults(dailyDay: Self.today)
        let snapshot = SaveSlotCatalog(userDefaults: defaults).snapshot(
            pinned: [.fiveLetter(.daily)], continueLimit: 4, today: Self.today
        )
        #expect(snapshot.newest.map(\.slot.key) == [Self.dailyKey, Self.unlimitedKey, Self.sudokuKey])
        #expect(snapshot.offeredByGame[.fiveLetter]?.slot.key == Self.dailyKey)
        #expect(snapshot.pinned[.fiveLetter(.daily)]?.slot.key == Self.dailyKey)
        let content = HomeContent.make(snapshot: snapshot)
        guard case .resume(let lead) = content.lead else {
            Issue.record("expected today's Daily to lead")
            return
        }
        #expect(lead.route == .fiveLetter(.daily))
    }

    @Test("Home: an earlier day's Daily never leads, sits in Continue, or counts toward See all")
    func homeLeavesStaleDailyOut() {
        let defaults = Self.defaults(dailyDay: Self.yesterday)
        let snapshot = SaveSlotCatalog(userDefaults: defaults).snapshot(
            pinned: [], continueLimit: HomeContent.continueReadLimit, today: Self.today
        )
        let content = HomeContent.make(snapshot: snapshot)
        guard case .resume(let lead) = content.lead else {
            Issue.record("expected the Unlimited save to lead")
            return
        }
        #expect(lead.route == .fiveLetter(.unlimited))
        #expect(content.continueRest.map(\.slot.key) == [Self.sudokuKey])
        #expect(!content.showsSeeAll)
    }

    // MARK: - SavedGames on a fixed clock

    @Test("SavedGames: rescan and See all leave out an earlier day's Daily, and keep it on its day")
    func savedGamesFollowTheClock() {
        let defaults = Self.defaults(dailyDay: Self.yesterday)
        let before = defaults.data(forKey: Self.dailyKey)
        let catalog = SaveSlotCatalog(userDefaults: defaults)

        let later = SavedGames(catalog: catalog, now: { Self.noon })
        later.rescan()
        later.loadAll()
        #expect(!later.snapshot.newest.contains { $0.slot.key == Self.dailyKey })
        #expect(later.all?.map(\.slot.key) == [Self.unlimitedKey, Self.sudokuKey])
        #expect(later.snapshot.newestByGame[.fiveLetter]?.slot.key == Self.dailyKey)

        let sameDay = SavedGames(catalog: catalog, now: { Self.noon.addingTimeInterval(-86_400) })
        sameDay.rescan()
        sameDay.loadAll()
        #expect(sameDay.snapshot.newest.first?.slot.key == Self.dailyKey)
        #expect(sameDay.all?.first?.slot.key == Self.dailyKey)
        #expect(defaults.data(forKey: Self.dailyKey) == before)
    }
}
