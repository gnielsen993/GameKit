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

    // MARK: - make(snapshot:pins:) — Pinned (20-08)

    private let sudokuFreeMedium = PinID(gameKindRaw: "sudoku", modeRaw: "medium.free")
    private let sudokuFreeEasy = PinID(gameKindRaw: "sudoku", modeRaw: "easy.free")

    @Test("no pins: Pinned is empty")
    func pinnedEmpty() {
        #expect(HomeContent.make(snapshot: .empty, pins: []).pinned.isEmpty)
        #expect(HomeContent.make(snapshot: .empty).pinned.isEmpty)
    }

    @Test("a mode pin, a whole-game pin and a modeless game keep their order, titles, taps and words")
    func pinnedKindsWithoutSaves() {
        let pins = [sudokuFreeMedium, PinID(kind: .merge), PinID(kind: .stack)]
        let pinned = HomeContent.make(snapshot: .empty, pins: pins).pinned
        #expect(pinned.map(\.pin) == pins)
        #expect(pinned.map(\.title) == ["Sudoku · Free · Medium", "Merge", "Stack"])
        #expect(pinned.map(\.tap) == [
            .launch(GameLaunch(route: .sudoku(.medium, .free), entry: .ask)),
            .openPanel(.merge),
            .launch(GameLaunch(route: .stack))
        ])
        #expect(pinned.map(\.accessibilityText) == [
            "Play Sudoku · Free · Medium", "Choose a mode for Merge", "Play Stack"
        ])
        #expect(pinned.map(\.caption) == ["Free · Medium", "All modes", ""])
        #expect(pinned.map(\.name) == ["Sudoku", "Merge", "Stack"])
        #expect(pinned.allSatisfy { $0.savedFace == nil })
        #expect(pinned.map(\.kind) == [.sudoku, .merge, .stack])
    }

    @Test("a pinned mode with a save wears it, keeps its mode caption, is hidden outside Edit, and the save leads")
    func pinnedModeWithSave() {
        let save = saved("sudoku.saveState.easy.free", route: .sudoku(.easy, .free), at: 9)
        let snapshot = SavedGamesSnapshot(newest: [save], pinned: [.sudoku(.easy, .free): save])
        let home = HomeContent.make(snapshot: snapshot, pins: [sudokuFreeEasy])
        let piece = home.pinned.first
        #expect(home.pinned.count == 1)
        #expect(piece?.savedFace == save.face)
        #expect(piece?.caption == "Free · Easy")
        #expect(piece?.tap == .launch(GameLaunch(route: .sudoku(.easy, .free), entry: .ask)))
        #expect(piece?.isHidden == true)
        #expect(home.visiblePinned.isEmpty)
        #expect(home.lead == .resume(save))
    }

    @Test("a whole-game pin wears the game's newest offered save, and is hidden outside Edit")
    func pinnedWholeGameWithSave() {
        let save = saved("sudoku.saveState.hard.lives", route: .sudoku(.hard, .lives), at: 4)
        let snapshot = SavedGamesSnapshot(newestByGame: [.sudoku: save], offeredByGame: [.sudoku: save])
        let piece = HomeContent.make(snapshot: snapshot, pins: [PinID(kind: .sudoku)]).pinned.first
        #expect(piece?.savedFace == save.face)
        #expect(piece?.caption == "All modes")
        #expect(piece?.tap == .openPanel(.sudoku))
        #expect(piece?.accessibilityText == "Choose a mode for Sudoku")
        #expect(piece?.isHidden == true)
    }

    @Test("an unknown pin is skipped and the others keep their order")
    func pinnedSkipsUnknown() {
        let pins = [
            PinID(kind: .merge),
            PinID(gameKindRaw: "chess", modeRaw: nil),
            PinID(gameKindRaw: "sudoku", modeRaw: "impossible.free"),
            PinID(kind: .snake)
        ]
        let pinned = HomeContent.make(snapshot: .empty, pins: pins).pinned
        #expect(pinned.map(\.pin) == [PinID(kind: .merge), PinID(kind: .snake)])
    }

    @Test("a game pinned whole and as a mode gives two pieces with different titles")
    func pinnedWholeAndMode() {
        let pins = [PinID(kind: .sudoku), sudokuFreeMedium]
        let pinned = HomeContent.make(snapshot: .empty, pins: pins).pinned
        #expect(pinned.count == 2)
        #expect(pinned.map(\.title) == ["Sudoku", "Sudoku · Free · Medium"])
        #expect(Set(pinned.map(\.id)).count == 2)
    }

    // MARK: - Featured, suggestions and Best While Watching (20-10)

    /// A snapshot where each named game has one routed save.
    private func snapshot(saving kinds: [GameKind]) -> SavedGamesSnapshot {
        var byGame: [GameKind: SavedFace] = [:]
        var newest: [SavedFace] = []
        for (offset, kind) in kinds.enumerated() {
            guard let route = GameDescriptor.all.first(where: { $0.kind == kind })?.route else { continue }
            let save = saved("\(kind.rawValue).saveState", route: route, at: TimeInterval(100 - offset))
            byGame[kind] = save
            newest.append(save)
        }
        return SavedGamesSnapshot(newestByGame: byGame, newest: newest, offeredByGame: byGame)
    }

    @Test("the catalog marks Merge, Nonogram, Sudoku and FreeCell watch-friendly, and features Minesweeper Easy")
    func catalogCuration() {
        let marked = GameDescriptor.all.filter(\.watchFriendly).map(\.kind)
        #expect(marked == [.merge, .nonogram, .sudoku, .freeCell])
        #expect(GameDescriptor.featured == .minesweeper(.easy))
        #expect(HomeContent.featuredRoute == GameDescriptor.featured)
        #expect(HomeContent.suggestionLimit == 3)
        #expect(HomeContent.watchingLimit == 4)
    }

    @Test("first visit: Featured leads, three suggestions, four to watch, no Pinned or Continue")
    func firstVisit() {
        let home = HomeContent.make(snapshot: .empty, pins: [])
        #expect(home.lead == .featured(.minesweeper(.easy)))
        #expect(home.suggestions == [.mathCrossword, .klondike, .fiveLetter])
        #expect(home.watching == [.merge, .nonogram, .sudoku, .freeCell])
        #expect(home.pinned.isEmpty)
        #expect(home.continueRest.isEmpty)
    }

    @Test("Featured skips the whole game even when only one difficulty is pinned")
    func featuredSkipsPinnedGame() throws {
        let mines = PinID(kind: .minesweeper)
        let easy = try #require(PinID(route: .minesweeper(.easy)))
        let hard = try #require(PinID(route: .minesweeper(.hard)))
        for pin in [mines, easy, hard] {
            let home = HomeContent.make(snapshot: .empty, pins: [pin])
            #expect(home.lead == .featured(.mathCrossword("Easy")))
            #expect(home.visiblePinned.map(\.pin) == [pin])
            #expect(home.suggestions == [.klondike, .fiveLetter, .wordGrid])
            #expect(home.watching == [.merge, .nonogram, .sudoku, .freeCell])
        }
    }

    @Test("Featured follows catalog order through six pins and leaves both discovery rows")
    func featuredFollowsCatalog() {
        let kinds: [GameKind] = [.minesweeper, .mathCrossword, .merge, .nonogram, .sudoku, .klondike]
        let pins = kinds.map { PinID(kind: $0) }
        let two = HomeContent.make(snapshot: .empty, pins: Array(pins.prefix(2)))
        #expect(two.lead == .featured(.merge(.winMode)))
        #expect(two.watching == [.nonogram, .sudoku, .freeCell])
        #expect(two.suggestions == [.klondike, .fiveLetter, .wordGrid])
        let full = HomeContent.make(snapshot: .empty, pins: pins)
        #expect(full.visiblePinned.map(\.pin) == pins)
        #expect(full == HomeContent.make(snapshot: .empty, pins: pins))
        guard case .featured(let route) = full.lead else {
            Issue.record("Expected Featured")
            return
        }
        #expect(route.kind == .freeCell)
        #expect(!(full.suggestions + full.watching).contains(route.kind))
    }

    @Test("the newest routed save leads even when its game is pinned")
    func pinnedSaveStillLeads() {
        let newest = saved("mines.saveState.easy", route: .minesweeper(.easy), at: 2)
        let snapshot = SavedGamesSnapshot(newest: [newest, sudoku("older", at: 1)])
        let home = HomeContent.make(snapshot: snapshot, pins: [PinID(kind: .minesweeper)])
        #expect(home.lead == .resume(newest))
    }

    @Test("a Sudoku save leaves watching, and with the save leading Minesweeper is suggested in order")
    func sudokuSave() {
        let home = HomeContent.make(snapshot: snapshot(saving: [.sudoku]))
        guard case .resume = home.lead else {
            Issue.record("the Sudoku save leads")
            return
        }
        #expect(home.watching == [.merge, .nonogram, .freeCell])
        #expect(home.suggestions == [.mathCrossword, .minesweeper, .klondike])
    }

    @Test("a whole-game Merge pin and a Klondike mode pin leave their sections, and the next game fills in")
    func pinsLeaveTheirSections() {
        let pins = [PinID(kind: .merge), PinID(gameKindRaw: "klondike", modeRaw: "easy")]
        let home = HomeContent.make(snapshot: .empty, pins: pins)
        #expect(home.watching == [.nonogram, .sudoku, .freeCell])
        #expect(home.suggestions == [.mathCrossword, .fiveLetter, .wordGrid])
    }

    @Test("every game saved or pinned: no suggestions and nothing to watch")
    func everythingTaken() {
        let saving: [GameKind] = [.mathCrossword, .minesweeper, .merge, .nonogram, .sudoku, .klondike, .freeCell, .fiveLetter, .wordGrid]
        let home = HomeContent.make(snapshot: snapshot(saving: saving), pins: [PinID(kind: .stack), PinID(kind: .snake)])
        #expect(home.suggestions.isEmpty)
        #expect(home.watching.isEmpty)
    }

    @Test("no game appears twice among the lead, suggestions and watching; Stack and Snake can be suggested")
    func noGameTwice() {
        let cases: [(SavedGamesSnapshot, [PinID])] = [
            (.empty, []),
            (snapshot(saving: [.sudoku]), []),
            (.empty, [PinID(kind: .merge)]),
            (snapshot(saving: [.mathCrossword, .klondike, .fiveLetter, .wordGrid]), []),
        ]
        for (snap, pins) in cases {
            let home = HomeContent.make(snapshot: snap, pins: pins)
            var leadKind: [GameKind] = []
            switch home.lead {
            case .featured(let route): leadKind = [route.kind]
            case .resume(let save): leadKind = [save.slot.kind]
            }
            let all = leadKind + home.suggestions + home.watching
            #expect(Set(all).count == all.count, "\(all)")
            let taken = Set(snap.newestByGame.keys).union(pins.compactMap(\.kind))
            #expect(taken.isDisjoint(with: home.suggestions + home.watching))
        }
        let late = HomeContent.make(snapshot: snapshot(saving: [.mathCrossword, .klondike, .fiveLetter, .wordGrid]))
        #expect(late.suggestions == [.minesweeper, .stack, .snake])
    }

    @Test("the same snapshot and pins give the same content twice")
    func deterministic() {
        let snap = snapshot(saving: [.sudoku, .klondike])
        let pins = [PinID(kind: .merge)]
        #expect(HomeContent.make(snapshot: snap, pins: pins) == HomeContent.make(snapshot: snap, pins: pins))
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
