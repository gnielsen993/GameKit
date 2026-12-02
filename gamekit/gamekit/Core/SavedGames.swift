//
//  SavedGames.swift
//  gamekit
//
//  The saved games both tabs read (Phase 20, research Q3 gap 2). One
//  snapshot per rescan: a single header pass over the 32 slots, each slot
//  read in full at most once, giving Library each game's newest face, Home
//  the newest few saves, and the faces of pinned mode slots.
//
//  The root owns one `SavedGames` and rescans it on first appearance, when
//  either tab's stack returns to its root, when the app becomes active and
//  when a sheet closes. Neither tab scans on its own.
//
//  Read-only, like the catalog under it (D-09): nothing here stores or
//  removes a default. A rescan that finds nothing new writes no observable
//  property, so views redraw only when a save actually changed.
//

import Foundation
import Observation
import os

/// Main-actor isolated, not `nonisolated`: `GameRoute`'s Equatable conformance is
/// main-actor isolated, and every reader runs on the main actor.
struct SavedGamesSnapshot: Equatable, Sendable {
    /// Each game's newest save that reads as a face (Library's tiles).
    var newestByGame: [GameKind: SavedFace] = [:]
    /// The newest saves across all games, newest first, at most the
    /// snapshot's `continueLimit` (Home's lead and Continue).
    var newest: [SavedFace] = []
    /// For each requested pinned route, the face of the slot it opens, when
    /// that slot is present and reads as a face.
    var pinned: [GameRoute: SavedFace] = [:]

    static let empty = SavedGamesSnapshot()
}

extension SaveSlotCatalog {
    /// Everything both tabs need from one `headers()` call. Walks the slots
    /// newest first and reads a slot in full only when it can still supply
    /// `newest` or a game's first face; then reads each pinned route's slot,
    /// reusing a read already made. No slot is read twice in one call and
    /// nothing is written.
    func snapshot(pinned routes: [GameRoute], continueLimit: Int) -> SavedGamesSnapshot {
        let slots = headers()
        var memo: [String: SavedFace?] = [:]
        func read(_ slot: SavedSlot) -> SavedFace? {
            if let cached = memo[slot.key] { return cached }
            let saved = savedFace(for: slot)
            memo[slot.key] = .some(saved)
            return saved
        }

        var result = SavedGamesSnapshot()
        for slot in slots {
            let wantsNewest = result.newest.count < continueLimit
            let wantsGame = result.newestByGame[slot.kind] == nil
            guard wantsNewest || wantsGame, let saved = read(slot) else { continue }
            if wantsNewest { result.newest.append(saved) }
            if wantsGame { result.newestByGame[slot.kind] = saved }
        }

        guard !routes.isEmpty else { return result }
        let byKey = Dictionary(slots.map { ($0.key, $0) }, uniquingKeysWith: { first, _ in first })
        for route in routes where result.pinned[route] == nil {
            guard let key = key(opening: route), let slot = byKey[key], let saved = read(slot) else { continue }
            result.pinned[route] = saved
        }
        return result
    }
}

/// The root's one view of the saved games. Both tabs take it as a prop and
/// read `snapshot`; See all reads `all` while it is open.
@Observable
@MainActor
final class SavedGames {
    private(set) var snapshot: SavedGamesSnapshot = .empty
    /// False until the first rescan finishes, so Home can wait for it
    /// rather than flash the first-game lead before a returning player's save.
    private(set) var hasScanned = false
    /// Every resumable save, newest first, while See all is open; nil
    /// otherwise, so a rescan does not pay for it.
    private(set) var all: [SavedFace]?

    @ObservationIgnored private let catalog: SaveSlotCatalog

    /// How many of the newest saves a rescan reads in full. Task 2 moves
    /// this to `HomeContent.continueReadLimit`.
    static let continueLimit = 4

    init(catalog: SaveSlotCatalog = SaveSlotCatalog()) {
        self.catalog = catalog
    }

    /// Rebuild the snapshot, inside the signposted interval
    /// `savedGames.scan`. Assigns only what changed.
    func rescan(pinned: [GameRoute] = []) {
        let state = AppLog.signposter.beginInterval("savedGames.scan")
        let next = catalog.snapshot(pinned: pinned, continueLimit: Self.continueLimit)
        AppLog.signposter.endInterval("savedGames.scan", state)
        if next != snapshot { snapshot = next }
        if !hasScanned { hasScanned = true }
        if all != nil {
            let nextAll = catalog.resumable()
            if nextAll != all { all = nextAll }
        }
    }

    /// Read every resumable save, for See all.
    func loadAll() {
        let next = catalog.resumable()
        if next != all { all = next }
    }

    /// Drop the full list once See all closes.
    func releaseAll() {
        if all != nil { all = nil }
    }
}
