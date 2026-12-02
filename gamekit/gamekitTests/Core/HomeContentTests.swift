//
//  HomeContentTests.swift
//  gamekitTests
//
//  Home's lead (Phase 20, D-19, D-21) and the routing helpers it reads:
//  `GameRoute.modeKey` and `GameDescriptor.modeLabel(for:)`.
//

import Testing
import Foundation
@testable import gamekit

@Suite("HomeContent")
@MainActor
struct HomeContentTests {

    private func saved(_ key: String, route: GameRoute?, at seconds: TimeInterval) -> SavedFace {
        let slot = SavedSlot(kind: route?.kind ?? .sudoku, key: key, savedAt: Date(timeIntervalSince1970: seconds))
        let face = BoardFace(columns: 1, rows: 1, cells: [FaceCell(glyph: key, tone: .plain)]) ?? .empty
        return SavedFace(slot: slot, face: face, route: route)
    }

    // MARK: - lead(from:)

    @Test("no saves: the lead is the first game, Minesweeper Easy")
    func emptyLeadsWithFirstGame() {
        #expect(HomeContent.lead(from: []) == .featured(.minesweeper(.easy)))
        #expect(HomeContent.featuredRoute == .minesweeper(.easy))
    }

    @Test("saves without a route are skipped")
    func routelessSavesAreSkipped() {
        let saves = [saved("a", route: nil, at: 3), saved("b", route: nil, at: 2)]
        #expect(HomeContent.lead(from: saves) == .featured(.minesweeper(.easy)))
    }

    @Test("the first save with a route leads")
    func firstRoutedSaveLeads() {
        let routeless = saved("a", route: nil, at: 3)
        let sudoku = saved("sudoku.saveState.easy.free", route: .sudoku(.easy, .free), at: 2)
        let mines = saved("mines.saveState.easy", route: .minesweeper(.easy), at: 1)
        #expect(HomeContent.lead(from: [routeless, sudoku, mines]) == .resume(sudoku))
    }

    // MARK: - GameRoute.modeKey

    @Test("modeKey for one route per game")
    func modeKeyPerGame() {
        #expect(GameRoute.sudoku(.easy, .free).modeKey == "easy.free")
        #expect(GameRoute.nonogram(.tiny, .lives).modeKey == "tiny.lives")
        #expect(GameRoute.minesweeper(.hard).modeKey == "hard")
        #expect(GameRoute.klondike(.medium).modeKey == "medium")
        #expect(GameRoute.merge(.winMode).modeKey == "win")
        #expect(GameRoute.fiveLetter(.daily).modeKey == "daily")
        #expect(GameRoute.wordGrid(.relaxed).modeKey == "relaxed")
        #expect(GameRoute.freeCell(.random(.expert)).modeKey == "expert")
        #expect(GameRoute.freeCell(.enterDeal).modeKey == "deal")
        #expect(GameRoute.freeCell(.deal(7)).modeKey == "deal")
        #expect(GameRoute.mathCrossword("Easy").modeKey == "easy")
        #expect(GameRoute.stack.modeKey == nil)
        #expect(GameRoute.snake.modeKey == nil)
    }

    @Test("a route that names no mode has no modeKey")
    func nilPayloadsHaveNoModeKey() {
        #expect(GameRoute.sudoku(nil, nil).modeKey == nil)
        #expect(GameRoute.sudoku(.easy, nil).modeKey == nil)
        #expect(GameRoute.minesweeper(nil).modeKey == nil)
        #expect(GameRoute.freeCell(nil).modeKey == nil)
        #expect(GameRoute.mathCrossword(nil).modeKey == nil)
        #expect(GameRoute.mathCrossword("Impossible").modeKey == nil)
    }

    @Test("kind matches the game for every catalog route")
    func kindMatchesCatalog() {
        for descriptor in GameDescriptor.all {
            #expect(descriptor.route.kind == descriptor.kind, "\(descriptor.kind)")
        }
    }

    // MARK: - GameDescriptor.modeLabel(for:)

    @Test("modeLabel names the game, the parent chip and the leaf chip")
    func modeLabels() {
        #expect(GameDescriptor.modeLabel(for: .sudoku(.easy, .free)) == "Sudoku · Free · Easy")
        #expect(GameDescriptor.modeLabel(for: .minesweeper(.easy)) == "Minesweeper · Easy")
        #expect(GameDescriptor.modeLabel(for: .mathCrossword("Medium")) == "Math Crossword · Medium")
        #expect(GameDescriptor.modeLabel(for: .stack) == nil)
        #expect(GameDescriptor.modeLabel(for: .sudoku(nil, nil)) == nil)
    }
}
