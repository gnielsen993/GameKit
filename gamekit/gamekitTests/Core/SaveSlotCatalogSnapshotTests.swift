//
//  SaveSlotCatalogSnapshotTests.swift
//  gamekitTests
//
//  The one saved-games snapshot both tabs read (20-06, research Q3 gap 2):
//  one header pass, each slot read in full at most once, the same answers
//  as `newestFaceByGame()` and `resumable(limit:)`, pinned routes resolved
//  to their slot's face, and no byte written. Kept beside
//  SaveSlotCatalogTests.swift as an extension of the same suite, so that
//  file stays under the size cap.
//

import Testing
import Foundation
import os
@testable import gamekit

extension SaveSlotCatalogTests {

    private var easyFreeKey: String { SudokuSaveState.key(difficulty: .easy, gameMode: .free) }

    private func bytes(_ defaults: UserDefaults) -> [Data?] {
        SaveSlotCatalog.allDescriptors.map { defaults.data(forKey: $0.key) }
    }

    @Test("snapshot: empty defaults give the empty snapshot")
    func snapshotEmpty() {
        let catalog = SaveSlotCatalog(userDefaults: SaveFixtures.isolatedDefaults())
        #expect(catalog.snapshot(pinned: [], continueLimit: 4) == .empty)
    }

    @Test("snapshot: one Sudoku save is the newest, its game's face, and nothing is pinned")
    func snapshotOneSudoku() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        SaveFixtures.store(SaveFixtures.sudokuValid(), key: easyFreeKey, in: defaults)
        let snapshot = SaveSlotCatalog(userDefaults: defaults).snapshot(pinned: [], continueLimit: 4)

        let first = try #require(snapshot.newest.first)
        #expect(snapshot.newest.count == 1)
        #expect(first.route == .sudoku(.easy, .free))
        #expect(snapshot.newestByGame[.sudoku] == first)
        #expect(snapshot.newestByGame.count == 1)
        #expect(snapshot.pinned.isEmpty)
    }

    @Test("snapshot: for mixed games and garbage, the same answers as newestFaceByGame and resumable(limit: 4)")
    func snapshotMatchesTheTwoReads() {
        let defaults = SaveFixtures.isolatedDefaults()
        let date = { (seconds: Double) in Date(timeIntervalSince1970: seconds) }
        SaveFixtures.store(SaveFixtures.sudokuValid(savedAt: date(1_000)), key: easyFreeKey, in: defaults)
        SaveFixtures.store(
            SaveFixtures.sudokuValid(savedAt: date(5_000)),
            key: SudokuSaveState.key(difficulty: .hard, gameMode: .lives), in: defaults
        )
        defaults.set(Data("garbage".utf8), forKey: SudokuSaveState.key(difficulty: .medium, gameMode: .free))
        let filled = AllSlotsFilled()
        for key in ["mines.saveState.easy", "merge.saveState.win", "freeCell.saveState.current",
                    "mathCrossword.saveState.easy", "fiveLetter.saveState.daily"] {
            defaults.set(filled.defaults.data(forKey: key), forKey: key)
        }
        let catalog = SaveSlotCatalog(userDefaults: defaults)

        let snapshot = catalog.snapshot(pinned: [], continueLimit: 4)
        #expect(snapshot.newestByGame == catalog.newestFaceByGame())
        #expect(snapshot.newest == catalog.resumable(limit: 4))
        #expect(snapshot.newest.count == 4)
    }

    @Test("snapshot: all 32 slots and six pins on the oldest slots read no slot twice, at most 19, fast")
    func snapshotAllSlotsWithSixPins() throws {
        let filled = AllSlotsFilled()
        let oldestSix = Array(filled.keysNewestFirst.suffix(6))
        let routes = try oldestSix.map { key in
            try #require(SaveSlotCatalog.allDescriptors.first { $0.key == key }?.opens.first, "\(key)")
        }

        let clock = ContinuousClock()
        var snapshot = SavedGamesSnapshot.empty
        let elapsed = clock.measure {
            snapshot = filled.catalog.snapshot(pinned: routes, continueLimit: 4)
        }

        #expect(Set(filled.reads).count == filled.reads.count, "no slot read twice: \(filled.reads)")
        #expect(filled.reads.count <= 19, "reads: \(filled.reads.count)")
        #expect(Set(snapshot.pinned.keys) == Set(routes))
        for (route, key) in zip(routes, oldestSix) {
            #expect(snapshot.pinned[route]?.slot.key == key, "\(key)")
        }
        #expect(snapshot.newest.map(\.slot.key) == Array(filled.keysNewestFirst.prefix(4)))
        #expect(snapshot.newestByGame.count == 9)
        #expect(elapsed < .milliseconds(250), "took \(elapsed)")
    }

    @Test("snapshot: a pinned route whose slot is empty or not resumable is absent, and its bytes stay")
    func snapshotPinnedMissingOrBroken() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let hardFree = SudokuSaveState.key(difficulty: .hard, gameMode: .free)
        SaveFixtures.store(
            SaveFixtures.sudoku(cells: SaveFixtures.sudokuCells(), solution: "not a board"),
            key: hardFree, in: defaults
        )
        let before = try #require(defaults.data(forKey: hardFree))
        let snapshot = SaveSlotCatalog(userDefaults: defaults).snapshot(
            pinned: [.sudoku(.hard, .free), .minesweeper(.easy)], continueLimit: 4
        )
        #expect(snapshot.pinned.isEmpty)
        #expect(defaults.data(forKey: hardFree) == before)
    }

    /// Both routes open the one FreeCell slot; the save counts only for the
    /// mode it is in (20 review WR-01), so a Hard pin is not hidden by an
    /// Easy save.
    @Test("snapshot: two FreeCell routes share the one slot, read once; only the save's own mode is filled")
    func snapshotTwoFreeCellPins() throws {
        let filled = AllSlotsFilled()
        let easy = GameRoute.freeCell(.random(.easy))
        let hard = GameRoute.freeCell(.random(.hard))
        let snapshot = filled.catalog.snapshot(pinned: [easy, hard], continueLimit: 0)

        let face = try #require(snapshot.pinned[easy])
        #expect(face.slot.key == "freeCell.saveState.current")
        #expect(snapshot.pinned[hard] == nil)
        #expect(filled.reads.filter { $0 == "freeCell.saveState.current" }.count == 1)
    }

    @Test("snapshot twice over unchanged defaults: equal values, every slot's bytes unchanged")
    func snapshotIsIdempotentAndReadOnly() {
        let filled = AllSlotsFilled()
        let before = bytes(filled.defaults)
        let routes = SaveSlotCatalog.allDescriptors.prefix(3).compactMap(\.opens.first)
        let first = filled.catalog.snapshot(pinned: routes, continueLimit: 4)
        let second = filled.catalog.snapshot(pinned: routes, continueLimit: 4)
        #expect(first == second)
        #expect(bytes(filled.defaults) == before)
    }

    @Test("snapshot: equal savedAt keeps the catalog's tie-break, ascending key")
    func snapshotKeepsTieBreak() {
        let defaults = SaveFixtures.isolatedDefaults()
        let stamp = Date(timeIntervalSince1970: 2_000)
        let keys = [
            SudokuSaveState.key(difficulty: .medium, gameMode: .free),
            SudokuSaveState.key(difficulty: .easy, gameMode: .lives),
            easyFreeKey,
        ]
        for key in keys {
            SaveFixtures.store(SaveFixtures.sudokuValid(savedAt: stamp), key: key, in: defaults)
        }
        let snapshot = SaveSlotCatalog(userDefaults: defaults).snapshot(pinned: [], continueLimit: 4)
        #expect(snapshot.newest.map(\.slot.key) == keys.sorted())
        #expect(snapshot.newestByGame[.sudoku]?.slot.key == keys.sorted().first)
    }

    // MARK: - SavedGames, the root-owned store

    @Test("SavedGames: a second rescan with no change writes no observable property")
    func savedGamesRescanIsQuiet() {
        let filled = AllSlotsFilled()
        let before = bytes(filled.defaults)
        let store = SavedGames(catalog: SaveSlotCatalog(userDefaults: filled.defaults))
        #expect(!store.hasScanned)
        store.rescan()
        #expect(store.hasScanned)
        let first = store.snapshot
        #expect(first.newest.count == 4)

        let changed = OSAllocatedUnfairLock(initialState: false)
        withObservationTracking {
            _ = store.snapshot
            _ = store.hasScanned
            _ = store.all
        } onChange: {
            changed.withLock { $0 = true }
        }
        store.rescan()
        #expect(!changed.withLock { $0 }, "no observable write on an unchanged rescan")
        #expect(store.snapshot == first)
        #expect(bytes(filled.defaults) == before)
    }

    @Test("SavedGames: loadAll lists every save, rescan refreshes it, releaseAll drops it")
    func savedGamesAllList() {
        let defaults = SaveFixtures.isolatedDefaults()
        SaveFixtures.store(SaveFixtures.sudokuValid(), key: easyFreeKey, in: defaults)
        let store = SavedGames(catalog: SaveSlotCatalog(userDefaults: defaults))
        store.rescan()
        #expect(store.all == nil)
        store.loadAll()
        #expect(store.all?.count == 1)

        defaults.removeObject(forKey: easyFreeKey)
        store.rescan()
        #expect(store.all == [])
        #expect(store.snapshot == .empty)

        store.releaseAll()
        store.rescan()
        #expect(store.all == nil)
    }
}
