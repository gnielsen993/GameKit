//
//  PinReorder.swift
//  gamekit
//
//  Where a dragged pin lands (Phase 20, 20-09, D-10). Pinned is a grid read
//  left to right, top to bottom. The finger's travel is counted in whole
//  cells (rounded, so past half a cell moves one place), rows count as a
//  full row of columns, and the result is clamped to the pins that exist.
//  `PinStore.move(from:to:)` leaves the pin at exactly this index.
//
//  Replacement: once the deployment target reaches iOS 27, the custom drag
//  in `HomePinnedSection` and this math give way to SwiftUI's
//  `reorderable()` with `reorderContainer(for:isEnabled:move:)`. Until then
//  one hand-rolled drag serves every supported system (research Q6).
//
//  Foundation-only — no SwiftUI imports.
//

import Foundation
import CoreGraphics

nonisolated enum PinReorder {

    /// The index the pin at `from` lands on after the finger travels
    /// `translation`, in a grid of `columns` columns whose cells measure
    /// `cellSize` (item plus spacing). `from` when there is nothing to
    /// reorder or the grid has not been measured.
    static func targetIndex(from: Int, translation: CGSize, cellSize: CGSize, columns: Int, count: Int) -> Int {
        guard count > 1, columns > 0, cellSize.width > 0, cellSize.height > 0 else { return from }
        let rows = Int((translation.height / cellSize.height).rounded())
        let cols = Int((translation.width / cellSize.width).rounded())
        let target = from + rows * columns + cols
        return min(max(target, 0), count - 1)
    }
}
