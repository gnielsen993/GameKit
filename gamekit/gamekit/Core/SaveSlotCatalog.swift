//
//  SaveSlotCatalog.swift
//  gamekit
//
//  Read-only catalog of the games' save slots (Phase 19.2). The drawer reads
//  every slot to find each game's newest resumable save and its face. Two
//  passes: a cheap header pass that decodes only `savedAt`, then a full read
//  of the slots it needs (20-RESEARCH Q3).
//
//  The catalog only reads (D-09). It holds no call that stores or deletes a
//  default and is never handed the view models' discard paths: a slot that
//  will not decode or is not resumable is skipped, and left exactly as it
//  was. A skipped slot is logged by its key and one reason word, never by
//  anything decoded from it.
//
//  Phase 20: `snapshot(pinned:continueLimit:)` (SavedGames.swift) is the one
//  pass both tabs use, a single header pass that reads each slot in full at
//  most once. It is built from the read calls below and adds no write path.
//

import Foundation
import os

nonisolated struct SavedSlot: Equatable, Sendable {
    let kind: GameKind
    let key: String
    let savedAt: Date
}

enum SlotReading: Equatable {
    case face(BoardFace)
    case undecodable
    case notResumable
    case noFace
}

/// One save slot: which game, its UserDefaults key, the routes that open it,
/// and how to turn its bytes into a reading using the game's own resumable
/// rule and mapper.
struct SaveSlotDescriptor {
    let kind: GameKind
    let key: String
    /// The mode routes that open this slot (Phase 20). Empty for a game whose
    /// slots have not been given routes yet.
    let opens: [GameRoute]
    /// The route that resumes the save these bytes hold, or nil. Total: bytes
    /// that do not decode give nil, never a trap.
    let launchRoute: (Data) -> GameRoute?
    /// The one day the save belongs to ("yyyy-MM-dd"), for a slot that holds
    /// a daily puzzle (Five Letter's Daily, 20-13); nil for every other slot.
    let day: (Data) -> String?
    let read: (Data) -> SlotReading

    /// `read` is last so a trailing closure still binds to it.
    init(
        kind: GameKind,
        key: String,
        opens: [GameRoute] = [],
        launchRoute: @escaping (Data) -> GameRoute? = { _ in nil },
        day: @escaping (Data) -> String? = { _ in nil },
        read: @escaping (Data) -> SlotReading
    ) {
        self.kind = kind
        self.key = key
        self.opens = opens
        self.launchRoute = launchRoute
        self.day = day
        self.read = read
    }

    /// `launch` reads the route from the save itself, for a slot several
    /// modes share; without it the slot resumes through `opens.first`, and
    /// the bytes are not decoded a second time.
    static func make<S: Decodable>(
        kind: GameKind,
        key: String,
        as type: S.Type,
        opens: [GameRoute] = [],
        launch: ((S) -> GameRoute)? = nil,
        day: ((S) -> String?)? = nil,
        isResumable: @escaping (S) -> Bool,
        face: @escaping (S) -> BoardFace?
    ) -> SaveSlotDescriptor {
        let readDay: (Data) -> String? = { data in
            guard let day, let save = try? JSONDecoder().decode(S.self, from: data) else { return nil }
            return day(save)
        }
        let firstOpen = opens.first
        let launchRoute: (Data) -> GameRoute?
        if let launch {
            launchRoute = { data in
                guard let save = try? JSONDecoder().decode(S.self, from: data) else { return nil }
                return launch(save)
            }
        } else {
            launchRoute = { _ in firstOpen }
        }
        return SaveSlotDescriptor(kind: kind, key: key, opens: opens, launchRoute: launchRoute, day: readDay) { data in
            guard let save = try? JSONDecoder().decode(S.self, from: data) else { return .undecodable }
            guard isResumable(save) else { return .notResumable }
            guard let board = face(save) else { return .noFace }
            return .face(board)
        }
    }
}

struct SavedFace: Equatable, Sendable {
    let slot: SavedSlot
    let face: BoardFace
    /// The route that resumes this save, when its slot has one (Phase 20).
    let route: GameRoute?
    /// The day a daily save belongs to ("yyyy-MM-dd"); nil for a save that
    /// is not tied to a day. Home offers a save with a day only on that day
    /// (`HomeContent.isOffered`, 20-13).
    let day: String?

    init(slot: SavedSlot, face: BoardFace, route: GameRoute? = nil, day: String? = nil) {
        self.slot = slot
        self.face = face
        self.route = route
        self.day = day
    }
}

/// Read-only view of every registered save slot (D-09). The type exposes no
/// call that stores or removes a default: it reads a slot's bytes, asks the
/// slot's descriptor what they hold, and leaves them exactly as they were,
/// whatever the answer. Two passes keep it cheap: `headers()` decodes only
/// `savedAt` per present slot; a full read happens only for a slot that is
/// being returned or tested.
struct SaveSlotCatalog {
    private let userDefaults: UserDefaults
    private let descriptors: [SaveSlotDescriptor]

    init(
        userDefaults: UserDefaults = .standard,
        descriptors: [SaveSlotDescriptor] = SaveSlotCatalog.allDescriptors
    ) {
        self.userDefaults = userDefaults
        self.descriptors = descriptors
    }

    /// Every slot that holds data with a readable `savedAt`, newest first;
    /// ties broken by ascending key.
    func headers() -> [SavedSlot] {
        let decoder = JSONDecoder()
        var slots: [SavedSlot] = []
        for descriptor in descriptors {
            guard let data = userDefaults.data(forKey: descriptor.key) else { continue }
            guard let header = try? decoder.decode(SlotHeader.self, from: data) else {
                log(descriptor.key, "header")
                continue
            }
            slots.append(SavedSlot(kind: descriptor.kind, key: descriptor.key, savedAt: header.savedAt))
        }
        return slots.sorted { lhs, rhs in
            lhs.savedAt != rhs.savedAt ? lhs.savedAt > rhs.savedAt : lhs.key < rhs.key
        }
    }

    /// The slot's face, read again from its bytes, or nil.
    func face(for slot: SavedSlot) -> BoardFace? {
        savedFace(for: slot)?.face
    }

    /// Every slot that reads as a face, newest first, across all games;
    /// ties by ascending key, as `headers()`. With a `limit`, the walk stops
    /// at the slot that supplies the last face, so no older slot is read.
    /// This is what Phase 20's Continue reads.
    func resumable(limit: Int? = nil) -> [SavedFace] {
        if let limit, limit <= 0 { return [] }
        var result: [SavedFace] = []
        for slot in headers() {
            guard let saved = savedFace(for: slot) else { continue }
            result.append(saved)
            if let limit, result.count >= limit { break }
        }
        return result
    }

    /// For each game, the face of its newest slot that reads as a face.
    /// Once a game has one, its older slots are not read.
    func newestFaceByGame() -> [GameKind: SavedFace] {
        var result: [GameKind: SavedFace] = [:]
        for slot in headers() where result[slot.kind] == nil {
            if let saved = savedFace(for: slot) {
                result[slot.kind] = saved
            }
        }
        return result
    }

    /// The key of the slot `route` opens, or nil when no slot opens it.
    /// Matched on the game and the save name (`modeKey`), not the literal
    /// route: Math Crossword's chips say "Easy" where its slot says "easy",
    /// and FreeCell's numbered deals share the Deal # slot (20-07).
    func key(opening route: GameRoute) -> String? {
        guard let mode = route.modeKey else { return nil }
        return descriptors.first { descriptor in
            descriptor.opens.contains { $0.kind == route.kind && $0.modeKey == mode }
        }?.key
    }

    /// The slot's face and its resume route, from one read of its bytes, or
    /// nil when the slot is absent or does not read as a face. It never
    /// writes: a skip is logged and the bytes are left as they were.
    func savedFace(for slot: SavedSlot) -> SavedFace? {
        guard let descriptor = descriptors.first(where: { $0.key == slot.key }),
              let data = userDefaults.data(forKey: slot.key) else { return nil }
        let reading = descriptor.read(data)
        switch reading {
        case .face(let board):
            return SavedFace(slot: slot, face: board, route: descriptor.launchRoute(data), day: descriptor.day(data))
        case .undecodable: log(slot.key, "undecodable")
        case .notResumable: log(slot.key, "notResumable")
        case .noFace: log(slot.key, "noFace")
        }
        return nil
    }

    private func log(_ key: String, _ reason: String) {
        AppLog.storage.info("save slot skipped: \(key, privacy: .public) \(reason, privacy: .public)")
    }
}

/// The one field every save state carries that the header pass needs.
private struct SlotHeader: Decodable {
    let savedAt: Date
}
