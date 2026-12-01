#if DEBUG
//
//  FaceGalleryFixturesTests.swift
//  gamekitTests
//
//  The DEBUG face gallery's fixture saves (Phase 19.2, plan 07): one or more
//  for each of the nine saving games, every one a face, the worst cases
//  present, idempotent, and the player's 32 real slots untouched (D-09,
//  T-19.2-18).
//

import Testing
import Foundation
@testable import gamekit

@Suite("FaceGalleryFixtures")
@MainActor
struct FaceGalleryFixturesTests {

    private static let savingGames: Set<GameKind> = [
        .sudoku, .minesweeper, .merge, .nonogram, .klondike, .freeCell, .fiveLetter, .wordGrid, .mathCrossword,
    ]

    private func seeded() -> UserDefaults {
        let defaults = SaveFixtures.isolatedDefaults()
        FaceGalleryFixtures.seed(into: defaults, now: Date(timeIntervalSinceReferenceDate: 800_000_000))
        return defaults
    }

    /// Every catalog key that holds data in `defaults`, with its bytes.
    private func snapshot(_ defaults: UserDefaults) -> [String: Data] {
        var result: [String: Data] = [:]
        for descriptor in SaveSlotCatalog.allDescriptors {
            if let data = defaults.data(forKey: descriptor.key) { result[descriptor.key] = data }
        }
        return result
    }

    @Test("seeding writes a slot for each of the nine saving games, all under catalog keys")
    func everySavingGameHasASlot() {
        let defaults = seeded()
        let known = Set(SaveSlotCatalog.allDescriptors.map(\.key))
        let written = snapshot(defaults)
        let kinds = Set(SaveSlotCatalog.allDescriptors.filter { written[$0.key] != nil }.map(\.kind))
        #expect(kinds == Self.savingGames)
        #expect(Set(written.keys).isSubset(of: known))
        // Nothing but the slots and the version marker.
        let domainKeys = Set(defaults.dictionaryRepresentation().keys)
        #expect(domainKeys.intersection(known) == Set(written.keys))
    }

    @Test("every seeded slot reads as a face through the catalog")
    func everySlotIsAFace() {
        let defaults = seeded()
        let written = snapshot(defaults)
        #expect(written.count >= 9)
        for descriptor in SaveSlotCatalog.allDescriptors {
            guard let data = written[descriptor.key] else { continue }
            let reading = descriptor.read(data)
            if case .face = reading { continue }
            Issue.record("\(descriptor.key) read as \(reading)")
        }
        let catalog = SaveSlotCatalog(userDefaults: defaults)
        #expect(catalog.resumable(limit: nil).count == written.count)
        #expect(catalog.headers().count == written.count)
        #expect(Set(catalog.newestFaceByGame().keys) == Self.savingGames)
    }

    @Test("the worst cases are present: Minesweeper Hard, a 20 Nonogram, a 1024 tile, hidden cards under a column top")
    func worstCasesPresent() throws {
        let defaults = seeded()
        let decoder = JSONDecoder()

        let mines = try #require(defaults.data(forKey: MinesweeperSaveState.key(difficulty: .hard)))
        let hard = try decoder.decode(MinesweeperSaveState.self, from: mines)
        #expect(hard.difficulty == .hard)
        #expect(hard.board.rows == MinesweeperDifficulty.hard.rows)
        #expect(hard.board.cells.contains { $0.state == .revealed })

        let nonogramData = try #require(defaults.data(forKey: NonogramSaveState.key(difficulty: .large, gameMode: .free)))
        let large = try decoder.decode(NonogramSaveState.self, from: nonogramData)
        #expect(large.size == 20)
        let origin = NonogramFace.windowOrigin(size: large.size, cells: large.cells)
        #expect(origin.row > 0 && origin.col > 0, "the large Nonogram is worked away from its corner")

        let mergeData = try #require(defaults.data(forKey: MergeSaveState.key(mode: .winMode)))
        let merge = try decoder.decode(MergeSaveState.self, from: mergeData)
        #expect((merge.board.cells.compactMap { $0?.value }.max() ?? 0) >= 1024)

        let solitaireData = try #require(defaults.data(forKey: SolitaireSaveState.key(difficulty: .easy)))
        let solitaire = try decoder.decode(SolitaireSaveState.self, from: solitaireData)
        let shown = solitaire.board.tableau.filter { !$0.isEmpty }.prefix(4)
        let hidesACard = shown.contains { column in
            guard column.count >= 2, let top = column.last else { return false }
            return top.isFaceUp && !column[column.count - 2].isFaceUp
        }
        #expect(hidesACard)
        // The face shows the face-up top, never the card hidden beneath it.
        let face = try #require(SolitaireFace.face(from: solitaire))
        #expect(!face.cells.contains { $0.tone == .cardBack && !$0.glyph.isEmpty })
    }

    @Test("seeding twice leaves the suite's slots byte-identical the second time")
    func seedingIsIdempotent() {
        let defaults = seeded()
        let first = snapshot(defaults)
        FaceGalleryFixtures.seed(into: defaults, now: Date(timeIntervalSinceReferenceDate: 900_000_000))
        #expect(snapshot(defaults) == first)
        #expect(!first.isEmpty)
    }

    @Test("the version is recorded only when every fixture built, so a failed one is retried on the next seed")
    func versionOnlyWhenComplete() {
        let defaults = SaveFixtures.isolatedDefaults()
        let partial = [
            FaceGalleryFixtures.Fixture(key: "built", data: Data([1])),
            FaceGalleryFixtures.Fixture(key: "failed", data: nil),
        ]
        FaceGalleryFixtures.store(partial, into: defaults)
        #expect(defaults.data(forKey: "built") == Data([1]))
        #expect(defaults.object(forKey: "failed") == nil)
        #expect(defaults.integer(forKey: FaceGalleryFixtures.versionKey) == 0)

        // Not marked seeded, so the next seed writes every fixture again.
        FaceGalleryFixtures.seed(into: defaults)
        #expect(defaults.integer(forKey: FaceGalleryFixtures.versionKey) == FaceGalleryFixtures.version)
        #expect(defaults.data(forKey: MathCrosswordSaveState.key(difficulty: .easy)) != nil)

        let fresh = SaveFixtures.isolatedDefaults()
        FaceGalleryFixtures.store([FaceGalleryFixtures.Fixture(key: "built", data: Data([1]))], into: fresh)
        #expect(fresh.integer(forKey: FaceGalleryFixtures.versionKey) == FaceGalleryFixtures.version)
    }

    @Test("every fixture builds")
    func everyFixtureBuilds() {
        let fixtures = FaceGalleryFixtures.fixtures(now: Date(timeIntervalSinceReferenceDate: 800_000_000))
        #expect(fixtures.count == 12)
        #expect(fixtures.allSatisfy { $0.data != nil }, "\(fixtures.filter { $0.data == nil }.map(\.key))")
    }

    @Test("seeding leaves the player's 32 real slots byte-identical")
    func realSlotsUntouched() {
        let standard = UserDefaults.standard
        let keys = SaveSlotCatalog.allDescriptors.map(\.key)
        #expect(keys.count == 32)
        let before = keys.map { standard.data(forKey: $0) }

        FaceGalleryFixtures.seed(into: SaveFixtures.isolatedDefaults())
        FaceGalleryFixtures.seed(into: FaceGalleryFixtures.defaults())

        let after = keys.map { standard.data(forKey: $0) }
        #expect(after == before)
    }
}

#endif
