//
//  MinesweeperRevealFeedback.swift
//  gamekit
//
//  Presentation-only grouping for RevealEngine's existing BFS output. The
//  board is already in its final state when this value is made; groups only
//  give a large opening a short, bounded visual emphasis.
//

import Foundation

nonisolated struct MinesweeperRevealFeedback: Equatable, Sendable {
    /// The first cell is its own group, so an ordinary one-cell reveal never
    /// waits on a cascade. Later cells preserve RevealEngine's BFS order.
    let groups: [[MinesweeperIndex]]
    let decorativeDuration: TimeInterval

    static let maxGroupSize = 4
    static let groupInterval: TimeInterval = 0.022
    static let maximumDecorativeDuration: TimeInterval = 0.14

    static func make(
        from revealed: [MinesweeperIndex],
        motionEnabled: Bool
    ) -> Self {
        guard !revealed.isEmpty else {
            return Self(groups: [], decorativeDuration: 0)
        }
        guard motionEnabled, revealed.count > 1 else {
            return Self(groups: [revealed], decorativeDuration: 0)
        }

        var groups: [[MinesweeperIndex]] = [[revealed[0]]]
        var start = 1
        while start < revealed.count {
            let end = min(start + maxGroupSize, revealed.count)
            groups.append(Array(revealed[start..<end]))
            start = end
        }

        let duration = min(
            TimeInterval(max(0, groups.count - 1)) * groupInterval,
            maximumDecorativeDuration
        )
        return Self(groups: groups, decorativeDuration: duration)
    }

    var delays: [MinesweeperIndex: TimeInterval] {
        var result: [MinesweeperIndex: TimeInterval] = [:]
        // Compress the whole opening evenly. Clamping individual groups
        // would make the tail of a large opening disappear all at once.
        let last = Double(max(1, groups.count - 1))
        for (offset, group) in groups.enumerated() {
            let delay = (Double(offset) / last) * decorativeDuration
            for cell in group { result[cell] = delay }
        }
        return result
    }
}
