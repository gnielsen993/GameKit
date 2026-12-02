//
//  PinIdentityTests.swift
//  gamekitTests
//
//  The pin identity (Phase 20, 20-07): its written form, which Gabe
//  confirmed on 2026-12-02 (option A: GameKind raw value plus the mode's
//  save-slot suffix, backup version unchanged), and the catalog derived
//  from `GameDescriptor.all`.
//

import Testing
import Foundation
@testable import gamekit

@Suite("PinIdentity")
@MainActor
struct PinIdentityTests {

    private func json(_ pin: PinID) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return String(decoding: try encoder.encode(pin), as: UTF8.self)
    }

    private func decode(_ text: String) throws -> PinID {
        try JSONDecoder().decode(PinID.self, from: Data(text.utf8))
    }

    // MARK: - Catalog

    @Test("the catalog holds 47 distinct pins: 11 whole games and 36 modes")
    func catalogCounts() {
        let catalog = PinID.catalog
        #expect(catalog.count == 47)
        #expect(Set(catalog).count == 47)
        #expect(catalog.filter(\.isWholeGame).count == 11)
        #expect(catalog.filter { !$0.isWholeGame }.count == 36)
        #expect(Set(catalog.filter(\.isWholeGame).compactMap(\.kind)) == Set(GameKind.allCases))
        #expect(catalog.filter { !$0.isKnown }.isEmpty)
    }

    @Test("every mode pin launches its own chip and opens exactly one save slot")
    func modePinsOpenOneSlot() throws {
        let slots = SaveSlotCatalog.allDescriptors
        let lookup = SaveSlotCatalog(userDefaults: SaveFixtures.isolatedDefaults())
        for pin in PinID.catalog where !pin.isWholeGame {
            let route = try #require(pin.route, "\(pin)")
            #expect(route.kind.rawValue == pin.gameKindRaw, "\(pin)")
            #expect(route.modeKey == pin.modeRaw, "\(pin)")
            #expect(GameDescriptor.modeLabel(for: route) != nil, "\(pin)")
            let opening = slots.filter { slot in
                slot.opens.contains { $0.kind == route.kind && $0.modeKey == route.modeKey }
            }
            #expect(opening.count == 1, "\(pin)")
            #expect(lookup.key(opening: route) == opening.first?.key, "\(pin)")
        }
    }

    @Test("Stack and Snake have only whole-game pins, which launch the game; a whole Sudoku pin opens its panel")
    func wholeGameRoutes() {
        #expect(PinID.catalog.filter { $0.kind == .stack } == [PinID(kind: .stack)])
        #expect(PinID.catalog.filter { $0.kind == .snake } == [PinID(kind: .snake)])
        #expect(PinID(kind: .stack).route == .stack)
        #expect(PinID(kind: .snake).route == .snake)
        #expect(PinID(kind: .sudoku).route == nil)
        #expect(PinID(kind: .freeCell).route == nil)
        #expect(PinID(kind: .sudoku).isWholeGame)
    }

    // MARK: - From a route

    @Test("a mode route gives its save name; a route with no mode gives no pin")
    func fromRoute() {
        #expect(PinID(route: .sudoku(.easy, .free))?.modeRaw == "easy.free")
        #expect(PinID(route: .nonogram(.large, .lives))?.modeRaw == "large.lives")
        #expect(PinID(route: .minesweeper(.hard))?.modeRaw == "hard")
        #expect(PinID(route: .freeCell(.random(.expert)))?.modeRaw == "expert")
        #expect(PinID(route: .freeCell(.enterDeal))?.modeRaw == "deal")
        #expect(PinID(route: .freeCell(.deal(7)))?.modeRaw == "deal")
        #expect(PinID(route: .mathCrossword("Medium"))?.modeRaw == "medium")
        #expect(PinID(route: .sudoku(nil, nil)) == nil)
        #expect(PinID(route: .minesweeper(nil)) == nil)
        #expect(PinID(route: .stack) == nil)
        #expect(PinID(route: .sudoku(.easy, .free))?.gameKindRaw == "sudoku")
    }

    // MARK: - Written form (the backup contract)

    @Test("a pin is written as the game's raw value and the mode's save name; a whole game has no mode key")
    func writtenForm() throws {
        let sudoku = try #require(PinID(route: .sudoku(.easy, .free)))
        #expect(try json(sudoku) == #"{"gameKindRaw":"sudoku","modeRaw":"easy.free"}"#)
        #expect(try json(PinID(kind: .stack)) == #"{"gameKindRaw":"stack"}"#)
        let deal = try #require(PinID(route: .freeCell(.enterDeal)))
        #expect(try json(deal) == #"{"gameKindRaw":"freeCell","modeRaw":"deal"}"#)
    }

    @Test("every catalog pin survives a round trip through its written form")
    func roundTrip() throws {
        let data = try JSONEncoder().encode(PinID.catalog)
        #expect(try JSONDecoder().decode([PinID].self, from: data) == PinID.catalog)
    }

    @Test("a mode or game not in the catalog decodes but is not known")
    func unknownIdentities() throws {
        let bogusMode = try decode(#"{"gameKindRaw":"sudoku","modeRaw":"bogus"}"#)
        #expect(bogusMode.isKnown == false)
        #expect(bogusMode.route == nil)
        let chess = try decode(#"{"gameKindRaw":"chess"}"#)
        #expect(chess.isKnown == false)
        #expect(chess.kind == nil)
        #expect(chess.route == nil)
        // A chip id is not a save name, so it is not a pin.
        let chipId = try decode(#"{"gameKindRaw":"sudoku","modeRaw":"sudoku-free-easy"}"#)
        #expect(chipId.isKnown == false)
    }
}
