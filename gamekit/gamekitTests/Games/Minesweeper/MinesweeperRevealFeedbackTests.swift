//
//  MinesweeperRevealFeedbackTests.swift
//  gamekitTests
//
//  Presentation-only decisions for the ordered RevealEngine result used by
//  the Phase 20.1 piece cascade. Gameplay state remains synchronous.
//

import Foundation
import Testing
@testable import gamekit

@Suite("MinesweeperRevealFeedback")
struct MinesweeperRevealFeedbackTests {

    @Test
    func emptyReveal_hasNoGroupsOrDecorativeDuration() {
        let feedback = MinesweeperRevealFeedback.make(from: [], motionEnabled: true)

        #expect(feedback.groups.isEmpty)
        #expect(feedback.decorativeDuration == 0)
    }

    @Test
    func oneRevealedCell_isAnImmediateFinalStateEvent() {
        let tapped = MinesweeperIndex(row: 3, col: 4)
        let feedback = MinesweeperRevealFeedback.make(from: [tapped], motionEnabled: true)

        #expect(feedback.groups == [[tapped]])
        #expect(feedback.decorativeDuration == 0)
    }

    @Test
    func multiCellReveal_preservesEngineOrderInShortGroups() {
        let cells = [
            MinesweeperIndex(row: 3, col: 4),
            MinesweeperIndex(row: 3, col: 5),
            MinesweeperIndex(row: 4, col: 4),
            MinesweeperIndex(row: 4, col: 5),
            MinesweeperIndex(row: 5, col: 4)
        ]

        let feedback = MinesweeperRevealFeedback.make(from: cells, motionEnabled: true)

        #expect(feedback.groups.flatMap { $0 } == cells)
        #expect(feedback.groups.allSatisfy { $0.count <= MinesweeperRevealFeedback.maxGroupSize })
        #expect(feedback.groups.first == [cells[0]])
    }

    @Test
    func largeReveal_isBoundedAndMotionOffSuppressesGrouping() {
        let cells = (0..<500).map { MinesweeperIndex(row: $0 / 25, col: $0 % 25) }
        let animated = MinesweeperRevealFeedback.make(from: cells, motionEnabled: true)
        let immediate = MinesweeperRevealFeedback.make(from: cells, motionEnabled: false)

        let delays = animated.delays
        #expect(delays.count == cells.count)
        #expect(delays[cells[0]] == 0)
        #expect(delays[cells[499]] == animated.decorativeDuration)
        let starts = animated.groups.compactMap { $0.first }.compactMap { delays[$0] }
        #expect(zip(starts, starts.dropFirst()).allSatisfy { $0 < $1 })
        #expect(animated.decorativeDuration <= MinesweeperRevealFeedback.maximumDecorativeDuration)
        #expect(immediate.groups == [cells])
        #expect(immediate.decorativeDuration == 0)
    }

    @Test
    func laterInput_replacesRatherThanExtendsPriorDecorativeGroups() {
        let firstReveal = [
            MinesweeperIndex(row: 0, col: 0),
            MinesweeperIndex(row: 0, col: 1),
            MinesweeperIndex(row: 1, col: 0)
        ]
        _ = MinesweeperRevealFeedback.make(from: firstReveal, motionEnabled: true)
        let laterCell = MinesweeperIndex(row: 8, col: 8)
        let laterFeedback = MinesweeperRevealFeedback.make(from: [laterCell], motionEnabled: true)

        #expect(laterFeedback.groups == [[laterCell]])
        #expect(laterFeedback.decorativeDuration == 0)
    }
}
