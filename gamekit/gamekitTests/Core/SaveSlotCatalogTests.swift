//
//  SaveSlotCatalogTests.swift
//  gamekitTests
//
//  The read-only save-slot catalog (Phase 19.2, D-09): it finds a game's
//  saved face, skips what it cannot read, and never changes a stored byte.
//

import Testing
import Foundation
@testable import gamekit

@Suite("SaveSlotCatalog")
@MainActor
struct SaveSlotCatalogTests {

    private let easyFree = SudokuSaveState.key(difficulty: .easy, gameMode: .free)

    @Test("one valid Sudoku save gives one header and its own face")
    func validSaveGivesItsFace() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let save = SaveFixtures.sudokuValid()
        SaveFixtures.store(save, key: easyFree, in: defaults)
        let catalog = SaveSlotCatalog(userDefaults: defaults)

        let headers = catalog.headers()
        #expect(headers.count == 1)
        let header = try #require(headers.first)
        #expect(header.kind == .sudoku)
        #expect(header.key == easyFree)

        let expected = try #require(SudokuFace.face(from: save))
        #expect(catalog.face(for: header) == expected)
        #expect(catalog.newestFaceByGame()[.sudoku]?.face == expected)
    }

    @Test("no slot present: no headers, no saved faces, an empty map")
    func emptyStore() {
        let catalog = SaveSlotCatalog(userDefaults: SaveFixtures.isolatedDefaults())
        #expect(catalog.headers().isEmpty)
        #expect(catalog.resumable().isEmpty)
        #expect(catalog.newestFaceByGame().isEmpty)
    }

    @Test("a catalog with zero descriptors returns nothing, even with data stored")
    func zeroDescriptors() {
        let defaults = SaveFixtures.isolatedDefaults()
        SaveFixtures.store(SaveFixtures.sudokuValid(), key: easyFree, in: defaults)
        let catalog = SaveSlotCatalog(userDefaults: defaults, descriptors: [])
        #expect(catalog.headers().isEmpty)
        #expect(catalog.resumable().isEmpty)
        #expect(catalog.newestFaceByGame().isEmpty)
    }

    // MARK: - Stub slots: order, ties, limits and read counts

    @Test("headers skip a missing key and bytes with no savedAt, newest first")
    func headersSkipMissingAndUndecodable() {
        let stubs = StubSlots()
        let defaults = SaveFixtures.isolatedDefaults()
        defaults.set(SaveFixtures.headerOnly(savedAt: date(1_000)), forKey: "a")
        defaults.set(SaveFixtures.headerOnly(savedAt: date(3_000)), forKey: "c")
        defaults.set(Data("{\"other\":1}".utf8), forKey: "d")
        let catalog = stubs.catalog(defaults, [("a", .sudoku), ("b", .sudoku), ("c", .sudoku), ("d", .sudoku)])

        #expect(catalog.headers().map(\.key) == ["c", "a"])
        #expect(catalog.headers().map(\.savedAt) == [date(3_000), date(1_000)])
    }

    @Test("an identical savedAt comes back in ascending key order on every scan")
    func tiesBreakByAscendingKey() {
        let stubs = StubSlots()
        let defaults = SaveFixtures.isolatedDefaults()
        for key in ["m", "b", "x", "a"] {
            defaults.set(SaveFixtures.headerOnly(savedAt: date(500)), forKey: key)
        }
        defaults.set(SaveFixtures.headerOnly(savedAt: date(900)), forKey: "z")
        let catalog = stubs.catalog(defaults, [("m", .sudoku), ("z", .stack), ("b", .snake), ("x", .sudoku), ("a", .merge)])

        #expect(catalog.headers().map(\.key) == ["z", "a", "b", "m", "x"])
        #expect(catalog.headers().map(\.key) == ["z", "a", "b", "m", "x"])
    }

    @Test("resumable with no limit: every slot that reads as a face, newest first")
    func resumableListsEveryFace() {
        let stubs = StubSlots()
        stubs.readings["b"] = .notResumable
        stubs.readings["d"] = .noFace
        let defaults = SaveFixtures.isolatedDefaults()
        for (offset, key) in ["a", "b", "c", "d", "e"].enumerated() {
            defaults.set(SaveFixtures.headerOnly(savedAt: date(Double(offset) * 100)), forKey: key)
        }
        let catalog = stubs.catalog(defaults, ["a", "b", "c", "d", "e"].map { ($0, .sudoku) })

        let faces = catalog.resumable()
        #expect(faces.map(\.slot.key) == ["e", "c", "a"])
        #expect(faces.map(\.face) == [stubs.face("e"), stubs.face("c"), stubs.face("a")])
    }

    @Test("resumable(limit: 3) stops at the third face and reads no slot after it")
    func resumableStopsAtLimit() {
        let stubs = StubSlots()
        stubs.readings["k5"] = .notResumable
        let defaults = SaveFixtures.isolatedDefaults()
        let keys = ["k1", "k2", "k3", "k4", "k5", "k6", "k7"]
        for (offset, key) in keys.enumerated() {
            defaults.set(SaveFixtures.headerOnly(savedAt: date(10_000 - Double(offset) * 100)), forKey: key)
        }
        let catalog = stubs.catalog(defaults, keys.map { ($0, .sudoku) })

        let faces = catalog.resumable(limit: 3)
        #expect(faces.map(\.slot.key) == ["k1", "k2", "k3"])
        #expect(stubs.reads == ["k1", "k2", "k3"])

        stubs.reads = []
        stubs.readings["k2"] = .undecodable
        #expect(catalog.resumable(limit: 3).map(\.slot.key) == ["k1", "k3", "k4"])
        #expect(stubs.reads == ["k1", "k2", "k3", "k4"])
    }

    @Test("resumable skips a newer save that is not resumable and returns the older resumable one")
    func resumableSkipsNewerNotResumable() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let older = SaveFixtures.sudokuValid(savedAt: date(1_000))
        let newerBroken = SaveFixtures.sudoku(
            cells: SaveFixtures.sudokuCells(), solution: "not a board", savedAt: date(2_000)
        )
        let hardFree = SudokuSaveState.key(difficulty: .hard, gameMode: .free)
        SaveFixtures.store(older, key: easyFree, in: defaults)
        SaveFixtures.store(newerBroken, key: hardFree, in: defaults)
        let catalog = SaveSlotCatalog(userDefaults: defaults)

        #expect(catalog.headers().map(\.key) == [hardFree, easyFree])
        let faces = catalog.resumable()
        #expect(faces.map(\.slot.key) == [easyFree])
        #expect(faces.first?.face == SudokuFace.face(from: older))
    }

    @Test("newestFaceByGame: one entry per kind, the newest resumable slot; a kind with none is absent")
    func newestFacePerKind() {
        let stubs = StubSlots()
        stubs.readings["s3"] = .notResumable
        stubs.readings["k1"] = .notResumable
        stubs.readings["k2"] = .undecodable
        let defaults = SaveFixtures.isolatedDefaults()
        let times: [String: Double] = ["s1": 100, "s2": 200, "s3": 300, "n1": 150, "k1": 400, "k2": 50]
        for (key, time) in times {
            defaults.set(SaveFixtures.headerOnly(savedAt: date(time)), forKey: key)
        }
        let catalog = stubs.catalog(defaults, [
            ("s1", .sudoku), ("s2", .sudoku), ("s3", .sudoku),
            ("n1", .snake),
            ("k1", .stack), ("k2", .stack),
        ])

        let map = catalog.newestFaceByGame()
        #expect(Set(map.keys) == [.sudoku, .snake])
        #expect(map[.sudoku]?.slot.key == "s2")
        #expect(map[.sudoku]?.face == stubs.face("s2"))
        #expect(map[.snake]?.slot.key == "n1")
        #expect(map[.stack] == nil)
    }

    // MARK: - Read-only and idempotent

    @Test("a scan never writes: every descriptor key's bytes are identical after all three scans")
    func scansNeverWrite() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let hardFree = SudokuSaveState.key(difficulty: .hard, gameMode: .free)
        let extremeFree = SudokuSaveState.key(difficulty: .extreme, gameMode: .free)
        SaveFixtures.store(SaveFixtures.sudokuValid(), key: easyFree, in: defaults)
        defaults.set(Data("garbage blob".utf8), forKey: hardFree)
        SaveFixtures.store(
            SaveFixtures.sudoku(cells: SaveFixtures.sudokuCells(), solution: "not a board"),
            key: extremeFree, in: defaults
        )
        let keys = SaveSlotCatalog.allDescriptors.map(\.key)
        let before = keys.map { defaults.data(forKey: $0) }
        #expect(before.compactMap { $0 }.count == 3)

        let catalog = SaveSlotCatalog(userDefaults: defaults)
        _ = catalog.headers()
        _ = catalog.resumable()
        _ = catalog.resumable(limit: 1)
        _ = catalog.newestFaceByGame()

        #expect(keys.map { defaults.data(forKey: $0) } == before)
    }

    @Test("two scans in a row return equal results")
    func scansAreIdempotent() {
        let defaults = SaveFixtures.isolatedDefaults()
        SaveFixtures.store(SaveFixtures.sudokuValid(savedAt: date(1_000)), key: easyFree, in: defaults)
        SaveFixtures.store(
            SaveFixtures.sudokuValid(savedAt: date(1_000)),
            key: SudokuSaveState.key(difficulty: .medium, gameMode: .free), in: defaults
        )
        let catalog = SaveSlotCatalog(userDefaults: defaults)

        #expect(catalog.headers() == catalog.headers())
        #expect(catalog.resumable() == catalog.resumable())
        #expect(catalog.newestFaceByGame() == catalog.newestFaceByGame())
        #expect(catalog.resumable().count == 2)
    }

    private func date(_ seconds: Double) -> Date { Date(timeIntervalSince1970: seconds) }

    @Test("garbage under a real key is skipped and its bytes are untouched")
    func garbageIsSkippedAndKept() {
        let defaults = SaveFixtures.isolatedDefaults()
        let garbage = Data("not json at all".utf8)
        defaults.set(garbage, forKey: easyFree)
        let catalog = SaveSlotCatalog(userDefaults: defaults)

        #expect(catalog.headers().isEmpty)
        #expect(catalog.newestFaceByGame().isEmpty)
        #expect(defaults.data(forKey: easyFree) == garbage)
    }

    @Test("a save that is not resumable is skipped and its bytes are untouched")
    func notResumableIsSkippedAndKept() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let broken = SaveFixtures.sudoku(cells: SaveFixtures.sudokuCells(), solution: "not a board")
        SaveFixtures.store(broken, key: easyFree, in: defaults)
        let before = try #require(defaults.data(forKey: easyFree))
        let catalog = SaveSlotCatalog(userDefaults: defaults)

        #expect(catalog.headers().count == 1)
        #expect(catalog.newestFaceByGame().isEmpty)
        #expect(defaults.data(forKey: easyFree) == before)
    }

    @Test("the newest resumable save wins; an older one is not used")
    func newestSaveWins() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let older = SaveFixtures.sudokuValid(savedAt: Date(timeIntervalSince1970: 1_000))
        let newer = SaveFixtures.sudoku(
            cells: SaveFixtures.sudokuCells(entries: [2: 9]),
            savedAt: Date(timeIntervalSince1970: 2_000)
        )
        let hardFree = SudokuSaveState.key(difficulty: .hard, gameMode: .free)
        SaveFixtures.store(older, key: easyFree, in: defaults)
        SaveFixtures.store(newer, key: hardFree, in: defaults)
        let catalog = SaveSlotCatalog(userDefaults: defaults)

        #expect(catalog.headers().map(\.key) == [hardFree, easyFree])
        let saved = try #require(catalog.newestFaceByGame()[.sudoku])
        #expect(saved.slot.key == hardFree)
        #expect(saved.face == SudokuFace.face(from: newer))
    }
}

/// Stub slots with no game type behind them: each key reads as its own
/// one-cell face unless `readings` says otherwise, and every full read is
/// recorded in `reads`.
@MainActor
private final class StubSlots {
    var readings: [String: SlotReading] = [:]
    var reads: [String] = []

    func face(_ key: String) -> BoardFace {
        BoardFace(columns: 1, rows: 1, cells: [FaceCell(glyph: key, tone: .plain)]) ?? .empty
    }

    func catalog(_ defaults: UserDefaults, _ slots: [(String, GameKind)]) -> SaveSlotCatalog {
        let descriptors = slots.map { key, kind in
            SaveSlotDescriptor(kind: kind, key: key) { [unowned self] _ in
                self.reads.append(key)
                return self.readings[key] ?? .face(self.face(key))
            }
        }
        return SaveSlotCatalog(userDefaults: defaults, descriptors: descriptors)
    }
}
