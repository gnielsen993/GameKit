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

/// One save slot: which game, its UserDefaults key, and how to turn its
/// bytes into a reading using the game's own resumable rule and mapper.
struct SaveSlotDescriptor {
    let kind: GameKind
    let key: String
    let read: (Data) -> SlotReading

    static func make<S: Decodable>(
        kind: GameKind,
        key: String,
        as type: S.Type,
        isResumable: @escaping (S) -> Bool,
        face: @escaping (S) -> BoardFace?
    ) -> SaveSlotDescriptor {
        SaveSlotDescriptor(kind: kind, key: key) { data in
            guard let save = try? JSONDecoder().decode(S.self, from: data) else { return .undecodable }
            guard isResumable(save) else { return .notResumable }
            guard let board = face(save) else { return .noFace }
            return .face(board)
        }
    }
}

struct SavedFace: Equatable {
    let slot: SavedSlot
    let face: BoardFace
}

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
        if case .face(let board) = reading(for: slot) { return board }
        return nil
    }

    /// For each game, the face of its newest slot that reads as a face.
    /// Once a game has one, its older slots are not read.
    func newestFaceByGame() -> [GameKind: SavedFace] {
        var result: [GameKind: SavedFace] = [:]
        for slot in headers() where result[slot.kind] == nil {
            if case .face(let board) = reading(for: slot) {
                result[slot.kind] = SavedFace(slot: slot, face: board)
            }
        }
        return result
    }

    private func reading(for slot: SavedSlot) -> SlotReading? {
        guard let descriptor = descriptors.first(where: { $0.key == slot.key }),
              let data = userDefaults.data(forKey: slot.key) else { return nil }
        let reading = descriptor.read(data)
        switch reading {
        case .face: break
        case .undecodable: log(slot.key, "undecodable")
        case .notResumable: log(slot.key, "notResumable")
        case .noFace: log(slot.key, "noFace")
        }
        return reading
    }

    private func log(_ key: String, _ reason: String) {
        AppLog.storage.info("save slot skipped: \(key, privacy: .public) \(reason, privacy: .public)")
    }
}

/// The one field every save state carries that the header pass needs.
private struct SlotHeader: Decodable {
    let savedAt: Date
}
