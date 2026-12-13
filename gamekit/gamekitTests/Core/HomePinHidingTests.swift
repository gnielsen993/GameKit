//
//  HomePinHidingTests.swift
//  gamekitTests
//
//  Pins hide while in progress (20-13, Gabe; supersedes call 3): a pin is
//  left out of Home's Pinned while a save it would open is offered, so an
//  unfinished game shows once, through the lead, Continue or See all. A
//  mode pin hides for its mode's save; a whole-game pin for any offered save
//  of its game, so an earlier day's Daily hides nothing. Edit still lists
//  every pin, and nothing here changes the pins.
//

import Testing
import Foundation
@testable import gamekit

@Suite("Pins hide while in progress") @MainActor
struct HomePinHidingTests {

    private let sudokuFreeEasy = PinID(gameKindRaw: "sudoku", modeRaw: "easy.free")
    private let sudokuFreeMedium = PinID(gameKindRaw: "sudoku", modeRaw: "medium.free")

    private func saved(_ key: String, route: GameRoute, at seconds: TimeInterval, day: String? = nil) -> SavedFace {
        let slot = SavedSlot(kind: route.kind, key: key, savedAt: Date(timeIntervalSince1970: seconds))
        let face = BoardFace(columns: 1, rows: 1, cells: [FaceCell(glyph: key, tone: .plain)]) ?? .empty
        return SavedFace(slot: slot, face: face, route: route, day: day)
    }

    @Test("a mode pin with its mode's save is hidden from Home and kept for Edit, in order")
    func modePinHides() {
        let save = saved("sudoku.saveState.easy.free", route: .sudoku(.easy, .free), at: 9)
        let snapshot = SavedGamesSnapshot(
            newestByGame: [.sudoku: save], newest: [save],
            pinned: [.sudoku(.easy, .free): save], offeredByGame: [.sudoku: save]
        )
        let pins = [PinID(kind: .merge), sudokuFreeEasy, sudokuFreeMedium]
        let home = HomeContent.make(snapshot: snapshot, pins: pins)
        #expect(home.pinned.map(\.pin) == pins)
        #expect(home.pinned.map(\.isHidden) == [false, true, false])
        #expect(home.visiblePinned.map(\.pin) == [PinID(kind: .merge), sudokuFreeMedium])
        #expect(home.lead == .resume(save))
    }

    @Test("a whole-game pin hides while any of its game's saves is offered")
    func wholeGamePinHides() {
        let save = saved("sudoku.saveState.hard.lives", route: .sudoku(.hard, .lives), at: 4)
        let snapshot = SavedGamesSnapshot(newestByGame: [.sudoku: save], newest: [save], offeredByGame: [.sudoku: save])
        let home = HomeContent.make(snapshot: snapshot, pins: [PinID(kind: .sudoku), PinID(kind: .merge)])
        #expect(home.pinned.map(\.isHidden) == [true, false])
        #expect(home.visiblePinned.map(\.pin) == [PinID(kind: .merge)])
    }

    @Test("Stack and Snake pins never hide; a pin with no save shows")
    func pinsWithoutSavesShow() {
        let pins = [PinID(kind: .stack), PinID(kind: .snake), PinID(kind: .merge), sudokuFreeMedium]
        let home = HomeContent.make(snapshot: .empty, pins: pins)
        #expect(home.visiblePinned.map(\.pin) == pins)
        #expect(home.pinned.allSatisfy { !$0.isHidden })
    }

    @Test("every pin in progress: nothing visible, every pin still listed for Edit")
    func everyPinHidden() {
        let easy = saved("sudoku.saveState.easy.free", route: .sudoku(.easy, .free), at: 9)
        let merge = saved("merge.saveState.win", route: .merge(.winMode), at: 8)
        let snapshot = SavedGamesSnapshot(
            newestByGame: [.sudoku: easy, .merge: merge], newest: [easy, merge],
            pinned: [.sudoku(.easy, .free): easy], offeredByGame: [.sudoku: easy, .merge: merge]
        )
        let pins = [sudokuFreeEasy, PinID(kind: .merge)]
        let home = HomeContent.make(snapshot: snapshot, pins: pins)
        #expect(home.visiblePinned.isEmpty)
        #expect(home.pinned.map(\.pin) == pins)
    }

    @Test("an earlier day's Daily hides neither the Daily pin nor a whole-game Five Letter pin")
    func staleDailyHidesNothing() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let answer = "SHORE"
        let guesses = ["CRANE"].map {
            FiveLetterGuess(word: $0, marks: FiveLetterFeedback.evaluate(guess: $0, answer: answer))
        }
        let daily = FiveLetterSaveState(
            answer: answer, guesses: guesses, mode: FiveLetterMode.daily.rawValue,
            puzzleId: "2026-12-05", elapsedSeconds: 10, savedAt: Date(timeIntervalSince1970: 5)
        )
        SaveFixtures.store(daily, key: FiveLetterSaveState.key(mode: .daily), in: defaults)
        let snapshot = SaveSlotCatalog(userDefaults: defaults).snapshot(
            pinned: [.fiveLetter(.daily)], continueLimit: 4, today: "2026-12-06"
        )
        let dailyPin = try #require(PinID(route: .fiveLetter(.daily)))
        let pins = [dailyPin, PinID(kind: .fiveLetter)]
        let home = HomeContent.make(snapshot: snapshot, pins: pins)
        #expect(home.visiblePinned.map(\.pin) == pins)
        #expect(home.pinned.allSatisfy { $0.savedFace == nil })
        #expect(home.lead == .featured(HomeContent.featuredRoute))
    }

    @Test("hiding leaves the pin store, its order and its stored bytes as they were")
    func hidingChangesNoPins() {
        let defaults = SaveFixtures.isolatedDefaults()
        let store = PinStore(userDefaults: defaults)
        store.pin(PinID(kind: .merge))
        store.pin(sudokuFreeEasy)
        let before = store.pins
        let bytes = defaults.data(forKey: PinStore.key)
        let save = saved("sudoku.saveState.easy.free", route: .sudoku(.easy, .free), at: 9)
        let snapshot = SavedGamesSnapshot(newest: [save], pinned: [.sudoku(.easy, .free): save], offeredByGame: [.sudoku: save])
        let home = HomeContent.make(snapshot: snapshot, pins: store.pins)
        #expect(home.visiblePinned.count == 1)
        #expect(store.pins == before)
        #expect(defaults.data(forKey: PinStore.key) == bytes)
    }

    @Test("a hidden pin takes no playback turn")
    func hiddenPinDoesNotPlay() {
        let save = saved("sudoku.saveState.easy.free", route: .sudoku(.easy, .free), at: 9)
        let snapshot = SavedGamesSnapshot(newest: [save], pinned: [.sudoku(.easy, .free): save], offeredByGame: [.sudoku: save])
        let order = HomeFaces.order(for: HomeContent.make(snapshot: snapshot, pins: [sudokuFreeEasy, sudokuFreeMedium]))
        #expect(!order.contains(.pin(sudokuFreeEasy)))
        #expect(order.contains(.pin(sudokuFreeMedium)))
    }
}
