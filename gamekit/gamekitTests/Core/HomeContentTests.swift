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

    // MARK: - make(snapshot:) — lead, Continue and See all (20-06)

    private func content(_ saves: [SavedFace]) -> HomeContent {
        HomeContent.make(snapshot: SavedGamesSnapshot(newest: saves))
    }

    private func sudoku(_ key: String, at seconds: TimeInterval) -> SavedFace {
        saved(key, route: .sudoku(.easy, .free), at: seconds)
    }

    @Test("empty snapshot: the first game leads, no Continue, no See all")
    func makeEmpty() {
        let home = HomeContent.make(snapshot: .empty)
        #expect(home.lead == .featured(HomeContent.featuredRoute))
        #expect(home.continueRest.isEmpty)
        #expect(!home.showsSeeAll)
        #expect(HomeContent.continueShown == 3)
        #expect(HomeContent.continueReadLimit == 4)
    }

    @Test("one save: it leads, Continue is empty, no See all")
    func makeOneSave() {
        let only = sudoku("a", at: 1)
        let home = content([only])
        #expect(home.lead == .resume(only))
        #expect(home.continueRest.isEmpty)
        #expect(!home.showsSeeAll)
    }

    @Test("three saves: Continue is the second and third, newest first, no See all")
    func makeThreeSaves() {
        let saves = [sudoku("a", at: 3), sudoku("b", at: 2), sudoku("c", at: 1)]
        let home = content(saves)
        #expect(home.lead == .resume(saves[0]))
        #expect(home.continueRest == [saves[1], saves[2]])
        #expect(!home.showsSeeAll)
    }

    @Test("four saves: Continue is the second and third, and See all shows")
    func makeFourSaves() {
        let saves = [sudoku("a", at: 4), sudoku("b", at: 3), sudoku("c", at: 2), sudoku("d", at: 1)]
        let home = content(saves)
        #expect(home.continueRest == [saves[1], saves[2]])
        #expect(home.showsSeeAll)
    }

    @Test("a newest Math Crossword save leads; no Stack or Snake ever appears")
    func makeMathCrosswordLeads() throws {
        let math = saved("mathCrossword.saveState.easy", route: .mathCrossword("Easy"), at: 9)
        let home = content([math, sudoku("b", at: 2), sudoku("c", at: 1)])
        #expect(home.lead == .resume(math))
        // The real slots: none belongs to Stack or Snake, so no snapshot can hold one.
        let kinds = Set(SaveSlotCatalog.allDescriptors.map(\.kind))
        #expect(!kinds.contains(.stack) && !kinds.contains(.snake))
        #expect(!home.continueRest.contains { $0.slot.kind == .stack || $0.slot.kind == .snake })
    }

    @Test("a save with no route is skipped and the next takes its place")
    func makeSkipsRouteless() {
        let routeless = saved("a", route: nil, at: 5)
        let saves = [routeless, sudoku("b", at: 4), sudoku("c", at: 3), sudoku("d", at: 2)]
        let home = content(saves)
        #expect(home.lead == .resume(saves[1]))
        #expect(home.continueRest == [saves[2], saves[3]])
        #expect(!home.showsSeeAll)
    }

    @Test("equal savedAt keeps the snapshot's order (ascending key) in lead and Continue")
    func makeKeepsTieOrder() {
        let saves = [sudoku("a", at: 7), sudoku("b", at: 7), sudoku("c", at: 7)]
        let home = content(saves)
        #expect(home.lead == .resume(saves[0]))
        #expect(home.continueRest.map(\.slot.key) == ["b", "c"])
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
