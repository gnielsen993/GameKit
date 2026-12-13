//
//  StatsExporterPinsTests.swift
//  gamekitTests
//
//  Pins in the stats backup (Phase 20, 20-07). The envelope stays at
//  version 3 (Gabe, 2026-12-02, option A): a `pins` list is written on every
//  export; on import, an absent key means "this file says nothing about
//  pins" (nil, current pins untouched), an empty list means "no pins".
//  A sibling of StatsExporterTests, split to keep both under ~400 lines.
//

import Testing
import Foundation
import SwiftData
@testable import gamekit

@MainActor
@Suite("StatsExporterPins")
struct StatsExporterPinsTests {

    private let known: [PinID] = Array(PinID.catalog.prefix(8))

    private func makeContext() throws -> (ModelContext, ModelContainer) {
        let container = try InMemoryStatsContainer.make()
        return (ModelContext(container), container)
    }

    private func encoded(_ envelope: StatsExportEnvelope) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(envelope)
    }

    private func envelope(pins: [PinID]?) -> StatsExportEnvelope {
        StatsExportEnvelope(
            schemaVersion: 3,
            exportedAt: Date(timeIntervalSinceReferenceDate: 700_000_000),
            gameRecords: [
                StatsExportEnvelope.Record(
                    id: UUID(uuidString: "00000000-0000-0000-0000-000000000020")!,
                    gameKindRaw: "sudoku",
                    difficultyRaw: "easy",
                    outcomeRaw: "win",
                    durationSeconds: 90,
                    playedAt: Date(timeIntervalSinceReferenceDate: 700_000_000),
                    schemaVersion: 1
                )
            ],
            bestTimes: [],
            pins: pins
        )
    }

    @Test("the backup stays at version 3 and version 3 is accepted")
    func versionUnchanged() {
        #expect(StatsExporter.envelopeSchemaVersion == 3)
        #expect(StatsExporter.acceptedSchemaVersions == [1, 2, 3])
    }

    @Test("pins exported in order come back in order on import into a fresh store")
    func pinsRoundTrip() throws {
        let (ctx, _) = try makeContext()
        ctx.insert(GameRecord(difficulty: "easy", outcome: .win, durationSeconds: 30))
        try ctx.save()
        let pins = [known[5], known[1]]
        let data = try StatsExporter.export(modelContext: ctx, pins: pins)

        let (fresh, _) = try makeContext()
        let restored = try StatsExporter.importing(data, modelContext: fresh)
        #expect(restored == pins)
        #expect(try fresh.fetch(FetchDescriptor<GameRecord>()).count == 1)

        // Importing the same backup twice gives the same pins.
        #expect(try StatsExporter.importing(data, modelContext: fresh) == pins)
    }

    @Test("an export with no pins writes an empty list, which imports as no pins")
    func emptyPins() throws {
        let (ctx, _) = try makeContext()
        let data = try StatsExporter.export(modelContext: ctx, pins: [])
        let object = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let pins = try #require(object?["pins"] as? [Any])
        #expect(pins.isEmpty)
        #expect(try StatsExporter.importing(data, modelContext: ctx) == [])
    }

    /// The envelope's JSON with `pins` removed or replaced.
    private func edited(pins value: Any?) throws -> Data {
        let raw = try JSONSerialization.jsonObject(with: try encoded(envelope(pins: [known[0]]))) as? [String: Any]
        var object = try #require(raw)
        object["pins"] = value
        return try JSONSerialization.data(withJSONObject: object)
    }

    @Test("a 1.6 backup (no pins key) restores stats and says nothing about pins")
    func legacyBackupLeavesPinsAlone() throws {
        let legacyData = try edited(pins: nil)
        #expect(String(decoding: legacyData, as: UTF8.self).contains("pins") == false)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        #expect(try decoder.decode(StatsExportEnvelope.self, from: legacyData).pins == nil)

        let (ctx, _) = try makeContext()
        ctx.insert(GameRecord(difficulty: "hard", outcome: .loss, durationSeconds: 12))
        try ctx.save()
        let restored = try StatsExporter.importing(legacyData, modelContext: ctx)
        #expect(restored == nil)
        let records = try ctx.fetch(FetchDescriptor<GameRecord>())
        #expect(records.count == 1)
        #expect(records.first?.gameKindRaw == "sudoku")
    }

    @Test("unknown and duplicate pins are dropped; eight known pins come back as the first six")
    func importValidatesPins() throws {
        let (ctx, _) = try makeContext()
        let unknown = PinID(gameKindRaw: "chess", modeRaw: nil)
        let bogus = PinID(gameKindRaw: "sudoku", modeRaw: "bogus")
        let messy = [known[2], unknown, known[2], bogus, known[0]]
        #expect(try StatsExporter.importing(try encoded(envelope(pins: messy)), modelContext: ctx) == [known[2], known[0]])

        let eight = try StatsExporter.importing(try encoded(envelope(pins: known)), modelContext: ctx)
        #expect(eight == Array(known.prefix(6)))
    }

    @Test("a pins list that does not decode never stops the stats import and leaves the pins alone")
    func malformedPinsDoNotStopStats() throws {
        for value: Any in [[42], "pins", [["modeRaw": "easy"]]] {
            let (ctx, _) = try makeContext()
            ctx.insert(GameRecord(difficulty: "hard", outcome: .loss, durationSeconds: 12))
            try ctx.save()
            let restored = try StatsExporter.importing(try edited(pins: value), modelContext: ctx)
            #expect(restored == nil, "\(value)")
            let records = try ctx.fetch(FetchDescriptor<GameRecord>())
            #expect(records.map(\.gameKindRaw) == ["sudoku"], "\(value)")
        }
    }

    @Test("exporting the same store twice gives the same bytes apart from the export time")
    func exportDeterministicWithPins() throws {
        let (ctx, _) = try makeContext()
        ctx.insert(GameRecord(difficulty: "easy", outcome: .win, durationSeconds: 30))
        try ctx.save()
        let pins = [known[3], known[0]]
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let fixed = Date(timeIntervalSinceReferenceDate: 700_000_000)
        func normalized(_ data: Data) throws -> Data {
            let env = try decoder.decode(StatsExportEnvelope.self, from: data)
            return try encoded(StatsExportEnvelope(
                schemaVersion: env.schemaVersion, exportedAt: fixed, gameRecords: env.gameRecords,
                bestTimes: env.bestTimes, bestScores: env.bestScores, pins: env.pins
            ))
        }
        let a = try normalized(try StatsExporter.export(modelContext: ctx, pins: pins))
        let b = try normalized(try StatsExporter.export(modelContext: ctx, pins: pins))
        #expect(a == b)
        #expect(try encoded(envelope(pins: pins)) == (try encoded(envelope(pins: pins))))
    }
}
