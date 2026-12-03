//
//  HomeFacesTests.swift
//  gamekitTests
//
//  Home's face playback (Phase 20, 20-10, D-04, D-05): which pieces play,
//  in what order, and that only one is ever off its opening.
//

import Testing
import Foundation
@testable import gamekit

@Suite("HomeFaces")
@MainActor
struct HomeFacesTests {

    private let sudokuFreeEasy = PinID(gameKindRaw: "sudoku", modeRaw: "easy.free")

    private func savedSudoku() -> SavedFace {
        let slot = SavedSlot(kind: .sudoku, key: "sudoku.saveState.easy.free", savedAt: Date(timeIntervalSince1970: 9))
        let face = BoardFace(columns: 1, rows: 1, cells: [FaceCell(glyph: "5", tone: .plain)]) ?? .empty
        return SavedFace(slot: slot, face: face, route: .sudoku(.easy, .free))
    }

    @Test("first visit: the Featured lead, the suggestions, then Best While Watching")
    func firstVisitOrder() {
        let order = HomeFaces.order(for: HomeContent.make(snapshot: .empty, pins: []))
        #expect(order == [
            .featured(.minesweeper),
            .suggestion(.mathCrossword), .suggestion(.klondike), .suggestion(.fiveLetter),
            .watching(.merge), .watching(.nonogram), .watching(.sudoku), .watching(.freeCell),
        ])
    }

    @Test("a pin wearing a save never plays; the same pin without one plays right after the lead")
    func savedPinIsLeftOut() {
        let save = savedSudoku()
        let snapshot = SavedGamesSnapshot(newestByGame: [.sudoku: save], newest: [save], pinned: [.sudoku(.easy, .free): save])
        let saved = HomeFaces.order(for: HomeContent.make(snapshot: snapshot, pins: [sudokuFreeEasy]))
        #expect(!saved.contains(.pin(sudokuFreeEasy)))
        #expect(!saved.contains { if case .featured = $0 { return true } else { return false } })

        let unsaved = HomeFaces.order(for: HomeContent.make(snapshot: .empty, pins: [sudokuFreeEasy]))
        #expect(unsaved.prefix(2) == [.featured(.minesweeper), .pin(sudokuFreeEasy)])
    }

    @Test("a game pinned whole and by mode gives two ids that take turns")
    func wholeAndModePinsTakeTurns() {
        let whole = PinID(kind: .sudoku)
        let order = HomeFaces.order(for: HomeContent.make(snapshot: .empty, pins: [whole, sudokuFreeEasy]))
        #expect(order.contains(.pin(whole)) && order.contains(.pin(sudokuFreeEasy)))

        let faces = HomeFaces()
        faces.setOrder(order)
        var seen: [HomePieceID] = []
        for _ in 0..<40 {
            faces.tick()
            if let id = faces.playback.activeID, seen.last != id { seen.append(id) }
        }
        let wholeTurn = seen.firstIndex(of: .pin(whole))
        let modeTurn = seen.firstIndex(of: .pin(sudokuFreeEasy))
        #expect(wholeTurn != nil && modeTurn != nil)
        if let wholeTurn, let modeTurn { #expect(modeTurn == wholeTurn + 1) }
    }

    @Test("only the active piece is off its opening, and stop puts every piece back")
    func onlyTheActivePlays() {
        let content = HomeContent.make(snapshot: .empty, pins: [])
        let order = HomeFaces.order(for: content)
        let kinds: [HomePieceID: GameKind] = [
            .featured(.minesweeper): .minesweeper,
            .suggestion(.mathCrossword): .mathCrossword, .suggestion(.klondike): .klondike,
            .suggestion(.fiveLetter): .fiveLetter, .watching(.merge): .merge,
            .watching(.nonogram): .nonogram, .watching(.sudoku): .sudoku, .watching(.freeCell): .freeCell,
        ]
        let faces = HomeFaces()
        faces.setOrder(order)
        for ticks in 1...12 {
            faces.tick()
            let active = faces.playback.activeID
            for id in order {
                guard let kind = kinds[id] else { continue }
                if id != active {
                    #expect(faces.face(for: id, kind: kind) == kind.faceScript.opening, "tick \(ticks): \(id)")
                }
            }
        }
        #expect(faces.tickCount == 12)
        faces.stop()
        for id in order {
            guard let kind = kinds[id] else { continue }
            #expect(faces.face(for: id, kind: kind) == kind.faceScript.opening, "\(id) after stop")
        }
        #expect(faces.playingLabel == "none|12")
    }

    @Test("the active piece moves off its opening once it has a turn")
    func activePieceMoves() {
        let faces = HomeFaces()
        faces.setOrder([.featured(.minesweeper)])
        #expect(faces.playingLabel == "none|0")
        faces.tick()
        #expect(faces.playingLabel == "featured.minesweeper|1")
        #expect(faces.face(for: .featured(.minesweeper), kind: .minesweeper) != GameKind.minesweeper.faceScript.opening)
    }

    @Test("the same ids twice leave playback where it was")
    func sameOrderTwice() {
        let order = HomeFaces.order(for: HomeContent.make(snapshot: .empty, pins: []))
        let faces = HomeFaces()
        faces.setOrder(order)
        faces.tick()
        faces.tick()
        let before = faces.playback
        faces.setOrder(order)
        #expect(faces.playback == before)
    }

    @Test("probe names for each kind of piece")
    func shortNames() {
        #expect(HomePieceID.suggestion(.klondike).shortName == "suggestion.klondike")
        #expect(HomePieceID.watching(.freeCell).shortName == "watching.freeCell")
        #expect(HomePieceID.pin(PinID(kind: .stack)).shortName == "pin.stack")
        #expect(HomePieceID.pin(sudokuFreeEasy).shortName == "pin.sudoku.easy.free")
    }

    #if DEBUG
    // MARK: - Arrangements (20-11)

    @Test("Stacked's arrangement order is the built order")
    func stackedArrangementOrder() {
        let content = HomeContent.make(snapshot: .empty, pins: [sudokuFreeEasy, PinID(kind: .stack)])
        #expect(HomeFaces.order(for: content, arrangement: .stacked) == HomeFaces.order(for: content))
    }

    @Test("Shelf plays the lead, Jump back in's unsaved pins, then Discover's grid, suggestions first")
    func shelfArrangementOrder() {
        let stack = PinID(kind: .stack)
        let content = HomeContent.make(snapshot: .empty, pins: [sudokuFreeEasy, stack])
        #expect(HomeFaces.order(for: content, arrangement: .shelf) == [
            .featured(.minesweeper), .pin(sudokuFreeEasy), .pin(stack),
            .suggestion(.mathCrossword), .suggestion(.klondike), .suggestion(.fiveLetter),
            .watching(.merge), .watching(.nonogram), .watching(.freeCell),
        ])
    }

    @Test("Pins first plays the lead, Pinned, then the shelves; a saved lead and saved pins never play")
    func pinsFirstArrangementOrder() {
        let save = savedSudoku()
        let snapshot = SavedGamesSnapshot(newestByGame: [.sudoku: save], newest: [save], pinned: [.sudoku(.easy, .free): save])
        let stack = PinID(kind: .stack)
        let content = HomeContent.make(snapshot: snapshot, pins: [sudokuFreeEasy, stack])
        let order = HomeFaces.order(for: content, arrangement: .pinsFirst)
        #expect(order.first == .pin(stack))
        #expect(!order.contains(.pin(sudokuFreeEasy)))
        #expect(!order.contains { if case .featured = $0 { return true } else { return false } })
        #expect(order == [.pin(stack)] + content.suggestions.map { .suggestion($0) } + content.watching.map { .watching($0) })
    }
    #endif
}
