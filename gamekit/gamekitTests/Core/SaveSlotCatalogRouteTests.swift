//
//  SaveSlotCatalogRouteTests.swift
//  gamekitTests
//
//  Slot routes for the games that gained them in 20-04 (D-07): every slot
//  opens the mode its key names, and a stored valid save reads back through
//  `resumable()` with the route that resumes it. Kept beside
//  SaveSlotCatalogTests.swift as an extension of the same suite, so that
//  file stays under the size cap.
//

import Testing
import Foundation
@testable import gamekit

extension SaveSlotCatalogTests {

    /// Every descriptor of `kind` has exactly one route, of that kind, whose
    /// `modeKey` is the key's suffix after `prefix`.
    private func expectOneRoutePerSlot(_ kind: GameKind, prefix: String, count: Int) throws {
        let descriptors = SaveSlotCatalog.allDescriptors.filter { $0.kind == kind }
        #expect(descriptors.count == count)
        for descriptor in descriptors {
            #expect(descriptor.key.hasPrefix(prefix), "\(descriptor.key)")
            let route = try #require(descriptor.opens.first, "\(descriptor.key)")
            #expect(descriptor.opens.count == 1, "\(descriptor.key)")
            #expect(route.kind == kind, "\(descriptor.key)")
            #expect(route.modeKey == String(descriptor.key.dropFirst(prefix.count)), "\(descriptor.key)")
        }
    }

    /// The one face a store holding only `value` under `key` gives, with its route.
    private func storedRoute<T: Encodable>(_ value: T, key: String) throws -> GameRoute? {
        let defaults = SaveFixtures.isolatedDefaults()
        SaveFixtures.store(value, key: key, in: defaults)
        let faces = SaveSlotCatalog(userDefaults: defaults).resumable()
        #expect(faces.count == 1)
        return try #require(faces.first).route
    }

    @Test("every Minesweeper slot opens one route, whose modeKey is the key's suffix")
    func minesweeperSlotsOpenTheirRoute() throws {
        try expectOneRoutePerSlot(.minesweeper, prefix: "mines.saveState.", count: 3)
    }

    @Test("a stored valid Minesweeper save reads back with the route that resumes it")
    func storedMinesweeperReadsBackWithRoute() throws {
        let route = try storedRoute(SaveFixtures.minesweeperValid(), key: MinesweeperSaveState.key(difficulty: .easy))
        #expect(route == .minesweeper(.easy))
    }

    @Test("every Merge slot opens one route, whose modeKey is the key's suffix")
    func mergeSlotsOpenTheirRoute() throws {
        try expectOneRoutePerSlot(.merge, prefix: "merge.saveState.", count: 2)
    }

    @Test("a stored valid Merge save reads back with the route that resumes it")
    func storedMergeReadsBackWithRoute() throws {
        let route = try storedRoute(SaveFixtures.mergeValid(), key: MergeSaveState.key(mode: .winMode))
        #expect(route == .merge(.winMode))
    }

    @Test("every Nonogram slot opens one route, whose modeKey is the key's suffix")
    func nonogramSlotsOpenTheirRoute() throws {
        try expectOneRoutePerSlot(.nonogram, prefix: "nonogram.saveState.", count: 8)
    }

    @Test("a stored valid Nonogram save reads back with the route that resumes it")
    func storedNonogramReadsBackWithRoute() throws {
        let save = SaveFixtures.nonogramValid(size: NonogramDifficulty.medium.size, mode: .lives)
        let route = try storedRoute(save, key: NonogramSaveState.key(difficulty: .medium, gameMode: .lives))
        #expect(route == .nonogram(.medium, .lives))
    }
}
