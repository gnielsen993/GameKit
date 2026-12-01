//
//  FacePlayback.swift
//  gamekit
//
//  One-at-a-time self-play for the drawer's unsaved faces (Phase 19.2, D-04,
//  D-05). A pure value: the ordered faces allowed to play, which one is
//  playing, and how far it is. Each tick plays one move on the active face;
//  after its last move it rests one tick and the turn passes to the next
//  face (sketch 011's attract mode). Only the active face is ever off its
//  opening, so "at most one face plays" holds by construction.
//
//  A saved face is never in the list: `entries(order:saved:stepCounts:)`
//  removes it (D-04). The tick source and the motion gate live in
//  `FacePlaybackLoop`.
//

import Foundation

nonisolated struct FacePlayback<ID: Hashable & Sendable>: Equatable, Sendable {

    nonisolated struct Entry: Equatable, Sendable {
        let id: ID
        let stepCount: Int
    }

    private(set) var entries: [Entry] = []
    private var activeIndex = 0
    /// Ticks the active entry has had this turn: its frame up to its step
    /// count, one tick of rest on the last frame, then the turn passes.
    private var ticksThisTurn = 0

    init(entries: [Entry] = []) {
        self.entries = entries
    }

    /// The face whose turn it is, or nil with no entries.
    var activeID: ID? {
        entries.indices.contains(activeIndex) ? entries[activeIndex].id : nil
    }

    /// How many moves `id` shows: the active entry's progress, 0 for any
    /// other id.
    func frameIndex(for id: ID) -> Int {
        guard entries.indices.contains(activeIndex), entries[activeIndex].id == id else { return 0 }
        return min(ticksThisTurn, entries[activeIndex].stepCount)
    }

    /// One tick: a move on the active face, a rest on its last frame, or
    /// the turn passing to the next face (wrapping), which starts at its
    /// opening.
    mutating func advance() {
        guard entries.indices.contains(activeIndex) else { return }
        ticksThisTurn += 1
        if ticksThisTurn > entries[activeIndex].stepCount + 1 {
            activeIndex = (activeIndex + 1) % entries.count
            ticksThisTurn = 0
        }
    }

    /// Replace the list. The active face keeps its turn and frame while it
    /// is still listed; otherwise playback restarts on the first entry.
    mutating func setEntries(_ next: [Entry]) {
        guard next != entries else { return }
        if let id = activeID, let index = next.firstIndex(where: { $0.id == id }) {
            activeIndex = index
            ticksThisTurn = min(ticksThisTurn, next[index].stepCount + 1)
        } else {
            activeIndex = 0
            ticksThisTurn = 0
        }
        entries = next
    }

    /// Every face back on its opening; the turn stays where it was.
    mutating func reset() {
        ticksThisTurn = 0
    }

    /// The faces allowed to play, in `order`: any id in `saved` (D-04) or
    /// with no step count is dropped.
    static func entries(order: [ID], saved: Set<ID>, stepCounts: [ID: Int]) -> [Entry] {
        order.compactMap { id in
            guard !saved.contains(id), let count = stepCounts[id] else { return nil }
            return Entry(id: id, stepCount: count)
        }
    }
}

/// Everything that should stop face playback. The loop's `.task(id:)` is
/// keyed on this, so any change cancels the running loop.
nonisolated struct FacePlaybackKey: Equatable, Sendable {
    /// Animations on in Settings and Reduce Motion off (`MotionGate`'s reads).
    let motion: Bool
    /// The app is in the foreground.
    let sceneActive: Bool
    /// The drawer grid is on screen: root, nothing expanded, no sheet.
    let visible: Bool

    var allowsPlayback: Bool { motion && sceneActive && visible }
}

nonisolated extension FacePlaybackKey {
    /// The playback gate from its raw inputs, the one place they combine:
    /// the Settings animations switch, the system Reduce Motion setting,
    /// the scene being active, and the grid being visible (nothing open).
    /// Reduce Motion on, or animations off, stops playback whatever else
    /// holds (DESIGN.md §3.9).
    init(animationsEnabled: Bool, reduceMotion: Bool, sceneActive: Bool, visible: Bool) {
        self.init(motion: animationsEnabled && !reduceMotion, sceneActive: sceneActive, visible: visible)
    }
}

nonisolated enum FacePlaybackTiming {
    /// One move per tick (sketch 011). Slow on purpose: a face must never
    /// compete with a video the player is watching (DESIGN.md §0).
    static let tick: Duration = .milliseconds(900)
}
