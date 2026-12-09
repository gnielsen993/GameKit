//
//  HomeReviewFixesTests.swift
//  gamekitTests
//
//  The Phase 20 code review's fixes (20-REVIEW.md): pins move by identity,
//  a FreeCell save counts only for its own mode's pin, and the backup's pins
//  are read entry by entry and never written as "no pins" by default.
//

import Testing
import Foundation
@testable import gamekit

@Suite("Home review fixes")
@MainActor
struct HomeReviewFixesTests {

    private let known: [PinID] = Array(PinID.catalog.prefix(4))

    // MARK: - CR-01: move by identity

    @Test("move by identity lands the pin where the target is, past a hidden pin between them")
    func moveByIdentity() {
        let defaults = SaveFixtures.isolatedDefaults()
        let pins = PinStore(userDefaults: defaults)
        for pin in known.prefix(3) { pins.pin(pin) }
        // Home shows [0, 2] when pin 1 is hidden; "Move later" on pin 0 moves
        // it to pin 2's place, not to index 1 of the stored list.
        pins.move(known[0], toPositionOf: known[2])
        #expect(pins.pins == [known[1], known[2], known[0]])
        #expect(PinStore(userDefaults: defaults).pins == [known[1], known[2], known[0]])
    }

    @Test("move by identity with a pin that is not stored changes nothing")
    func moveByIdentityMissing() {
        let pins = PinStore(userDefaults: SaveFixtures.isolatedDefaults())
        for pin in known.prefix(2) { pins.pin(pin) }
        pins.move(known[0], toPositionOf: known[3])
        pins.move(known[3], toPositionOf: known[0])
        #expect(pins.pins == [known[0], known[1]])
    }

    // MARK: - WR-01: FreeCell's shared slot

    @Test("a FreeCell save fills only the pin for its own mode")
    func freeCellSaveFillsOnlyItsMode() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        SaveFixtures.store(SaveFixtures.freeCellValid(), key: "freeCell.saveState.current", in: defaults)
        let catalog = SaveSlotCatalog(userDefaults: defaults)
        let saved = try #require(catalog.snapshot(pinned: [], continueLimit: 4).newest.first)
        let savedRoute = try #require(saved.route)

        let freeCellRoutes = PinID.catalog.compactMap(\.route).filter {
            $0.kind == .freeCell && $0.modeKey != nil
        }
        #expect(freeCellRoutes.count > 1, "FreeCell has several mode pins sharing one slot")
        let snapshot = catalog.snapshot(pinned: freeCellRoutes, continueLimit: 4)
        for route in freeCellRoutes {
            #expect((snapshot.pinned[route] != nil) == (route.modeKey == savedRoute.modeKey), "\(route)")
        }
    }

    // MARK: - WR-03 / WR-04: backup pins

    private func encoded(_ envelope: StatsExportEnvelope) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(envelope)
    }

    private func envelope(pins: [PinID]?) -> StatsExportEnvelope {
        StatsExportEnvelope(
            schemaVersion: 3,
            exportedAt: Date(timeIntervalSinceReferenceDate: 700_000_000),
            gameRecords: [],
            bestTimes: [],
            bestScores: [],
            pins: pins
        )
    }

    private func decoded(_ data: Data) throws -> StatsExportEnvelope {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(StatsExportEnvelope.self, from: data)
    }

    @Test("an envelope that says nothing about pins is written without a pins key")
    func absentPinsStayAbsent() throws {
        let data = try encoded(envelope(pins: nil))
        let object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(object["pins"] == nil)
        #expect(try decoded(data).pins == nil)
        let empty = try #require(try JSONSerialization.jsonObject(with: try encoded(envelope(pins: []))) as? [String: Any])
        #expect((empty["pins"] as? [Any])?.isEmpty == true)
    }

    @Test("one damaged pin in a backup drops only itself")
    func damagedPinDropsOnlyItself() throws {
        let data = try encoded(envelope(pins: [known[0], known[1]]))
        var object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        var list = try #require(object["pins"] as? [Any])
        list.insert(42, at: 1)
        object["pins"] = list
        let damaged = try JSONSerialization.data(withJSONObject: object)
        #expect(try decoded(damaged).pins == [known[0], known[1]])

        object["pins"] = "not a list"
        let wrongType = try JSONSerialization.data(withJSONObject: object)
        #expect(try decoded(wrongType).pins == nil)
    }
}
