//
//  PinReorderTests.swift
//  gamekitTests
//
//  The pin drag's drop index (Phase 20, 20-09, D-10): the finger's travel
//  in whole cells, read in reading order across the grid's columns, and
//  clamped to the pins that exist.
//

import Testing
import Foundation
import CoreGraphics
@testable import gamekit

@Suite("PinReorder")
struct PinReorderTests {

    private let cell = CGSize(width: 100, height: 100)

    private func target(from: Int, _ dx: CGFloat, _ dy: CGFloat, count: Int = 6, cellSize: CGSize? = nil) -> Int {
        PinReorder.targetIndex(
            from: from,
            translation: CGSize(width: dx, height: dy),
            cellSize: cellSize ?? cell,
            columns: 3,
            count: count
        )
    }

    @Test("no movement keeps the index")
    func noMovement() {
        #expect(target(from: 2, 0, 0) == 2)
    }

    @Test("one cell right moves one place; one cell down moves one row")
    func oneCell() {
        #expect(target(from: 2, 100, 0) == 3)
        #expect(target(from: 1, 0, 100) == 4)
        #expect(target(from: 4, -100, 0) == 3)
        #expect(target(from: 4, 0, -100) == 1)
    }

    @Test("under half a cell stays; over half a cell moves")
    func halfCell() {
        #expect(target(from: 2, 49, 0) == 2)
        #expect(target(from: 2, 51, 0) == 3)
    }

    @Test("anything past either end clamps")
    func clamps() {
        #expect(target(from: 2, 1000, 1000) == 5)
        #expect(target(from: 2, -1000, -1000) == 0)
        #expect(target(from: 0, 0, 300, count: 4) == 3)
    }

    @Test("one pin always stays at 0")
    func single() {
        #expect(target(from: 0, 300, 300, count: 1) == 0)
        #expect(target(from: 0, -300, 0, count: 1) == 0)
    }

    /// The drop index feeds `PinStore.move(from:to:)` as is: the store leaves
    /// the pin at that index, so no insertion-offset conversion is needed.
    @Test("a drop down and a drop up land the pin where the index says")
    @MainActor
    func dropFeedsTheStore() {
        let store = PinStore(userDefaults: SaveFixtures.isolatedDefaults())
        let three = Array(PinID.catalog.prefix(3))
        three.forEach { store.pin($0) }

        let down = target(from: 0, 200, 0, count: 3)
        store.move(from: 0, to: down)
        #expect(store.pins == [three[1], three[2], three[0]])

        let up = target(from: 2, -100, 0, count: 3)
        store.move(from: 2, to: up)
        #expect(store.pins == [three[1], three[0], three[2]])
    }

    @Test("a zero cell size keeps the index")
    func zeroCell() {
        #expect(target(from: 3, 500, 0, cellSize: .zero) == 3)
        #expect(target(from: 3, 0, 500, cellSize: CGSize(width: 100, height: 0)) == 3)
    }
}
