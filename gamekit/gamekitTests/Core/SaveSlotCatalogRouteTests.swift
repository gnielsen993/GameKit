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

    @Test("every Klondike slot opens exactly its own difficulty")
    func klondikeSlotsOpenTheirRoute() throws {
        try expectOneRoutePerSlot(.klondike, prefix: "solitaire.saveState.", count: 3)
        for difficulty in SolitaireDifficulty.allCases {
            let descriptor = try #require(SaveSlotCatalog.allDescriptors.first {
                $0.key == SolitaireSaveState.key(difficulty: difficulty)
            })
            #expect(descriptor.opens == [.klondike(difficulty)])
        }
    }

    @Test("a stored valid Klondike save reads back with the route that resumes it")
    func storedKlondikeReadsBackWithRoute() throws {
        let route = try storedRoute(SaveFixtures.solitaireValid(), key: SolitaireSaveState.key(difficulty: .easy))
        #expect(route == .klondike(.easy))
    }

    @Test("FreeCell's one slot opens all five FreeCell chip routes")
    func freeCellSlotOpensEveryMode() throws {
        let freeCell = SaveSlotCatalog.allDescriptors.filter { $0.kind == .freeCell }
        let descriptor = try #require(freeCell.first)
        #expect(freeCell.count == 1)
        let expected: [GameRoute] = FreeCellDifficulty.allCases.map { .freeCell(.random($0)) } + [.freeCell(.enterDeal)]
        #expect(descriptor.opens == expected)
        let chipRoutes = GameDescriptor.all.first { $0.kind == .freeCell }?.modes.compactMap(\.route) ?? []
        #expect(Set(chipRoutes) == Set(expected))
    }

    private static func freeCellSave(dealNumber: Int, difficulty: String?) -> FreeCellSaveState {
        FreeCellSaveState(board: FreeCellBoard(dealNumber: dealNumber), dealNumber: dealNumber,
                          difficulty: difficulty, elapsedSeconds: 30, savedAt: .now)
    }

    @Test("a FreeCell save on Hard resumes as a Hard random deal")
    func freeCellHardSaveRoute() throws {
        let route = try storedRoute(Self.freeCellSave(dealNumber: 77, difficulty: "hard"), key: FreeCellSaveState.currentKey)
        #expect(route == .freeCell(.random(.hard)))
    }

    @Test("a FreeCell custom deal resumes as that deal, never as the deal-entry route")
    func freeCellCustomDealRoute() throws {
        let route = try storedRoute(Self.freeCellSave(dealNumber: 1234, difficulty: nil), key: FreeCellSaveState.currentKey)
        #expect(route == .freeCell(.deal(1234)))
        #expect(route != .freeCell(.enterDeal))
    }

    @Test("a FreeCell save with an unknown difficulty falls back to its deal (T-20-07)")
    func freeCellUnknownDifficultyRoute() throws {
        let route = try storedRoute(Self.freeCellSave(dealNumber: 9, difficulty: "nightmare"), key: FreeCellSaveState.currentKey)
        #expect(route == .freeCell(.deal(9)))
    }

    @Test("FreeCell's launch route is nil for bytes that do not decode")
    func freeCellGarbageHasNoRoute() throws {
        let descriptor = try #require(SaveSlotCatalog.allDescriptors.first { $0.kind == .freeCell })
        #expect(descriptor.launchRoute(Data("not json".utf8)) == nil)
    }
}

// MARK: - Five Letter, Word Grid (20-05)

extension SaveSlotCatalogTests {

    @Test("every Five Letter slot opens exactly its own mode")
    func fiveLetterSlotsOpenTheirRoute() throws {
        try expectOneRoutePerSlot(.fiveLetter, prefix: "fiveLetter.saveState.", count: 2)
        for mode in FiveLetterMode.allCases {
            let descriptor = try #require(SaveSlotCatalog.allDescriptors.first {
                $0.key == FiveLetterSaveState.key(mode: mode)
            })
            #expect(descriptor.opens == [.fiveLetter(mode)])
        }
    }

    @Test("a stored valid Five Letter save reads back with the route that resumes it")
    func storedFiveLetterReadsBackWithRoute() throws {
        let route = try storedRoute(SaveFixtures.fiveLetterValid(), key: FiveLetterSaveState.key(mode: .unlimited))
        #expect(route == .fiveLetter(.unlimited))
    }

    @Test("every Word Grid slot opens exactly its own mode")
    func wordGridSlotsOpenTheirRoute() throws {
        try expectOneRoutePerSlot(.wordGrid, prefix: "wordGrid.saveState.", count: 2)
        for mode in WordGridMode.allCases {
            let descriptor = try #require(SaveSlotCatalog.allDescriptors.first {
                $0.key == WordGridSaveState.key(mode: mode)
            })
            #expect(descriptor.opens == [.wordGrid(mode)])
        }
    }

    @Test("a stored valid Word Grid save reads back with the route that resumes it")
    func storedWordGridReadsBackWithRoute() throws {
        let route = try storedRoute(SaveFixtures.wordGridValid(), key: WordGridSaveState.key(mode: .relaxed))
        #expect(route == .wordGrid(.relaxed))
    }
}

// MARK: - Math Crossword and every slot (20-05)

extension SaveSlotCatalogTests {

    @Test("every Math Crossword slot opens exactly its own difficulty, keyed by the lowercase raw value")
    func mathCrosswordSlotsOpenTheirRoute() throws {
        try expectOneRoutePerSlot(.mathCrossword, prefix: "mathCrossword.saveState.", count: 3)
        for difficulty in MathCrosswordDifficulty.allCases {
            let descriptor = try #require(SaveSlotCatalog.allDescriptors.first {
                $0.key == MathCrosswordSaveState.key(difficulty: difficulty)
            })
            #expect(descriptor.opens == [.mathCrossword(difficulty.rawValue)])
            #expect(descriptor.opens.first?.modeKey == difficulty.rawValue)
        }
    }

    @Test("a stored valid Math Crossword save reads back with the route that resumes it")
    func storedMathCrosswordReadsBackWithRoute() throws {
        let route = try storedRoute(SaveFixtures.mathCrosswordValid(), key: MathCrosswordSaveState.key(difficulty: .easy))
        #expect(route == .mathCrossword("easy"))
    }

    @Test("all 32 slots carry a route that opens them and that Home can label")
    func everySlotCarriesItsRoute() throws {
        let descriptors = SaveSlotCatalog.allDescriptors
        #expect(descriptors.count == 32)
        for descriptor in descriptors {
            #expect(!descriptor.opens.isEmpty, "\(descriptor.key)")
            for route in descriptor.opens {
                #expect(route.kind == descriptor.kind, "\(descriptor.key)")
                #expect(GameDescriptor.modeLabel(for: route) != nil, "\(descriptor.key) \(route)")
            }
            guard descriptor.key != FreeCellSaveState.currentKey else { continue }
            #expect(descriptor.opens.count == 1, "\(descriptor.key)")
            let suffix = try #require(descriptor.key.range(of: ".saveState.")).upperBound
            #expect(descriptor.opens.first?.modeKey == String(descriptor.key[suffix...]), "\(descriptor.key)")
        }
    }
}
