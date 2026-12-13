//
//  PinStoreTests.swift
//  gamekitTests
//
//  The ordered pin store (Phase 20, 20-07, D-12): six at most, in the
//  player's order, no duplicates, no unknown identities, and the same order
//  in a new instance. Each test runs on its own UserDefaults suite.
//

import Testing
import Foundation
@testable import gamekit

@Suite("PinStore")
@MainActor
struct PinStoreTests {

    /// Seven distinct known pins, in catalog order.
    private let seven: [PinID] = Array(PinID.catalog.prefix(7))

    private func store(_ defaults: UserDefaults) -> PinStore {
        PinStore(userDefaults: defaults)
    }

    private func write(_ text: String, to defaults: UserDefaults) {
        defaults.set(Data(text.utf8), forKey: PinStore.key)
    }

    // MARK: - Order, cap, duplicates

    @Test("a new store is empty")
    func emptyAtFirst() {
        let pins = store(SaveFixtures.isolatedDefaults())
        #expect(pins.pins.isEmpty)
        #expect(pins.isFull == false)
    }

    @Test("pin appends at the end; a duplicate is refused and changes nothing")
    func pinAppendsAndRefusesDuplicates() {
        let pins = store(SaveFixtures.isolatedDefaults())
        #expect(pins.pin(seven[0]))
        #expect(pins.pin(seven[1]))
        #expect(pins.pins == [seven[0], seven[1]])
        #expect(pins.contains(seven[1]))
        #expect(pins.pin(seven[0]) == false)
        #expect(pins.pins == [seven[0], seven[1]])
    }

    @Test("the seventh pin is refused and the store reports full")
    func capacityIsSix() {
        let pins = store(SaveFixtures.isolatedDefaults())
        for pin in seven.prefix(6) { #expect(pins.pin(pin)) }
        #expect(pins.isFull)
        #expect(pins.pin(seven[6]) == false)
        #expect(pins.pins == Array(seven.prefix(6)))
        #expect(PinStore.capacity == 6)
    }

    @Test("an unknown identity is refused")
    func unknownIsRefused() {
        let pins = store(SaveFixtures.isolatedDefaults())
        #expect(pins.pin(PinID(gameKindRaw: "chess", modeRaw: nil)) == false)
        #expect(pins.pin(PinID(gameKindRaw: "sudoku", modeRaw: "bogus")) == false)
        #expect(pins.pins.isEmpty)
    }

    @Test("unpin removes only that pin")
    func unpinRemoves() {
        let pins = store(SaveFixtures.isolatedDefaults())
        for pin in seven.prefix(3) { pins.pin(pin) }
        pins.unpin(seven[1])
        #expect(pins.pins == [seven[0], seven[2]])
        pins.unpin(seven[5])
        #expect(pins.pins == [seven[0], seven[2]])
    }

    @Test("move puts the pin at the destination index; an index out of range changes nothing")
    func moveReorders() {
        let defaults = SaveFixtures.isolatedDefaults()
        let pins = store(defaults)
        for pin in seven.prefix(3) { pins.pin(pin) }
        pins.move(from: 0, to: 2)
        #expect(pins.pins == [seven[1], seven[2], seven[0]])
        pins.move(from: 2, to: 0)
        #expect(pins.pins == [seven[0], seven[1], seven[2]])
        pins.move(from: 3, to: 0)
        pins.move(from: 0, to: 3)
        pins.move(from: -1, to: 1)
        #expect(pins.pins == [seven[0], seven[1], seven[2]])
        pins.move(from: 1, to: 2)
        #expect(store(defaults).pins == [seven[0], seven[2], seven[1]])
    }

    // MARK: - Persistence

    @Test("a new store over the same defaults has the same pins in the same order")
    func survivesRelaunch() {
        let defaults = SaveFixtures.isolatedDefaults()
        let first = store(defaults)
        first.pin(seven[4])
        first.pin(seven[0])
        first.pin(seven[2])
        #expect(store(defaults).pins == [seven[4], seven[0], seven[2]])
    }

    @Test("a damaged list loads as the first six known, distinct pins, and its bytes are left alone")
    func damagedListLoadsCleanly() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let unknown = PinID(gameKindRaw: "chess", modeRaw: nil)
        let stored = [seven[0], unknown, seven[1], seven[0], seven[2], seven[3], seven[4], seven[5]]
        let bytes = try JSONEncoder().encode(stored)
        defaults.set(bytes, forKey: PinStore.key)

        let pins = store(defaults)
        #expect(pins.pins == Array(seven.prefix(6)))
        #expect(defaults.data(forKey: PinStore.key) == bytes)

        pins.unpin(seven[5])
        let rewritten = try JSONDecoder().decode([PinID].self, from: try #require(defaults.data(forKey: PinStore.key)))
        #expect(rewritten == Array(seven.prefix(5)))
    }

    @Test("bytes that are not a list load as no pins and are left alone; one bad entry drops only itself")
    func garbageLoadsEmpty() {
        let defaults = SaveFixtures.isolatedDefaults()
        write("not json", to: defaults)
        #expect(store(defaults).pins.isEmpty)
        #expect(defaults.data(forKey: PinStore.key) == Data("not json".utf8))

        write(#"[{"gameKindRaw":"stack"},{"modeRaw":"easy"},42,{"gameKindRaw":"snake"}]"#, to: defaults)
        #expect(store(defaults).pins == [PinID(kind: .stack), PinID(kind: .snake)])
    }

    // MARK: - validated / replace

    @Test("validated keeps known, first of each duplicate, and six at most; empty gives empty")
    func validatedRules() {
        #expect(PinStore.validated([]).isEmpty)
        let unknown = PinID(gameKindRaw: "sudoku", modeRaw: "bogus")
        let list = [unknown, seven[3], seven[3]] + seven
        #expect(PinStore.validated(list) == [seven[3], seven[0], seven[1], seven[2], seven[4], seven[5]])
    }

    @Test("replace validates, persists, and gives the same pins when repeated")
    func replaceIsIdempotent() {
        let defaults = SaveFixtures.isolatedDefaults()
        let pins = store(defaults)
        pins.pin(seven[6])
        let incoming = [seven[2], seven[2], PinID(gameKindRaw: "chess", modeRaw: nil), seven[1]]
        pins.replace(with: incoming)
        #expect(pins.pins == [seven[2], seven[1]])
        pins.replace(with: incoming)
        #expect(pins.pins == [seven[2], seven[1]])
        #expect(store(defaults).pins == [seven[2], seven[1]])
        pins.replace(with: [])
        #expect(pins.pins.isEmpty)
        #expect(store(defaults).pins.isEmpty)
    }
}
