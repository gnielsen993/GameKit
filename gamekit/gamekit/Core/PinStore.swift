//
//  PinStore.swift
//  gamekit
//
//  The player's pins (Phase 20, D-12): at most six, in the order the player
//  set, stored as one JSON list under `gamekit.pins`.
//
//  Pins are preferences, like the theme. They survive Reset stats
//  (`GameStats.resetAll` clears stats and save slots, never this key), and
//  they are not synced to iCloud (deferred). A stats backup carries them;
//  Settings applies a backup's pins through `replace(with:)` only after the
//  stats import succeeded.
//
//  Loading is lenient and never writes: an entry that does not decode, an
//  unknown identity, a duplicate or anything past the sixth is dropped and
//  logged by count, and the stored bytes stay as they were until the next
//  change. Every change writes the whole list.
//
//  Same shape as `SettingsStore`: `@Observable @MainActor` with injected
//  `UserDefaults` and a custom `EnvironmentKey`.
//

import Foundation
import os
import SwiftUI

@Observable
@MainActor
final class PinStore {

    /// UserDefaults key for the pin list. Renaming loses every player's pins.
    static let key = "gamekit.pins"

    /// The most pins Home shows.
    static let capacity = 6

    private(set) var pins: [PinID]

    @ObservationIgnored private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.pins = Self.load(from: userDefaults)
    }

    var isFull: Bool { pins.count >= Self.capacity }

    func contains(_ pin: PinID) -> Bool { pins.contains(pin) }

    /// Appends `pin` at the end. Refused (false, nothing changes) when the
    /// pin is unknown, already pinned, or the store is full.
    @discardableResult
    func pin(_ pin: PinID) -> Bool {
        guard pin.isKnown, !contains(pin), !isFull else { return false }
        pins.append(pin)
        save()
        return true
    }

    func unpin(_ pin: PinID) {
        guard let index = pins.firstIndex(of: pin) else { return }
        pins.remove(at: index)
        save()
    }

    /// Moves the pin at `from` so it ends at index `to`. Either index out of
    /// range changes nothing.
    func move(from: Int, to: Int) {
        guard pins.indices.contains(from), pins.indices.contains(to), from != to else { return }
        let pin = pins.remove(at: from)
        pins.insert(pin, at: to)
        save()
    }

    /// Moves `pin` to where `target` is now. Home hands over positions in the
    /// pins it shows, which leave out hidden pins (20-13), so it moves by
    /// identity: an index there is not an index here. Either pin missing
    /// changes nothing.
    func move(_ pin: PinID, toPositionOf target: PinID) {
        guard let from = pins.firstIndex(of: pin), let to = pins.firstIndex(of: target) else { return }
        move(from: from, to: to)
    }

    /// Replaces every pin with `newPins`, validated (a backup's list).
    func replace(with newPins: [PinID]) {
        pins = Self.validated(newPins)
        save()
    }

    /// The first `capacity` known pins of `list`, in order, keeping the first
    /// of any duplicate. What is dropped is logged by count.
    static func validated(_ list: [PinID]) -> [PinID] {
        var seen = Set<PinID>()
        var result: [PinID] = []
        for pin in list where result.count < capacity && pin.isKnown && seen.insert(pin).inserted {
            result.append(pin)
        }
        let dropped = list.count - result.count
        if dropped > 0 {
            AppLog.storage.warning("Pins: dropped \(dropped, privacy: .public) of \(list.count, privacy: .public) entries")
        }
        return result
    }

    // MARK: - Private

    private func save() {
        guard let data = try? JSONEncoder().encode(pins) else {
            AppLog.storage.error("Pins: encode failed; stored list left as it was")
            return
        }
        userDefaults.set(data, forKey: Self.key)
    }

    private static func load(from userDefaults: UserDefaults) -> [PinID] {
        guard let data = userDefaults.data(forKey: key) else { return [] }
        guard let entries = try? JSONDecoder().decode([LossyPin].self, from: data) else {
            AppLog.storage.error("Pins: stored list does not decode; loading none and leaving it as it was")
            return []
        }
        let undecodable = entries.filter { $0.pin == nil }.count
        if undecodable > 0 {
            AppLog.storage.warning("Pins: \(undecodable, privacy: .public) stored entries do not decode")
        }
        return validated(entries.compactMap(\.pin))
    }
}

/// One stored entry that may not decode, so one bad entry drops only itself.
nonisolated struct LossyPin: Decodable {
    let pin: PinID?

    init(from decoder: Decoder) throws {
        pin = try? PinID(from: decoder)
    }
}

// MARK: - EnvironmentKey injection (same seam as SettingsStore)

private struct PinStoreKey: EnvironmentKey {
    @MainActor static let defaultValue = PinStore()
}

extension EnvironmentValues {
    var pinStore: PinStore {
        get { self[PinStoreKey.self] }
        set { self[PinStoreKey.self] = newValue }
    }
}
