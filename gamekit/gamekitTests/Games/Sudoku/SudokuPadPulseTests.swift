//
//  SudokuPadPulseTests.swift
//  gamekitTests
//
//  The pulse of a used-up digit's pad key (Phase 19.1 gap 1, DESIGN.md §10.2).
//  With animations off or Reduce Motion on the key must not pop at all: it
//  already says it is used up by sitting flat with its strike (D-10). The view
//  takes its scale from this rule and from nowhere else.
//

import Testing
import CoreGraphics
@testable import gamekit

@Suite("SudokuPadPulse")
nonisolated struct SudokuPadPulseTests {

    @Test
    func pulsesToPeakWithMotionOn() {
        #expect(SudokuPadPulse.scale(pulsing: true, motion: true) == SudokuPadPulse.peakScale)
        #expect(SudokuPadPulse.peakScale == 1.12)
    }

    @Test
    func staysFlatWithMotionOff() {
        #expect(SudokuPadPulse.scale(pulsing: true, motion: false) == 1)
    }

    @Test
    func neverScalesWhenNotPulsing() {
        #expect(SudokuPadPulse.scale(pulsing: false, motion: true) == 1)
        #expect(SudokuPadPulse.scale(pulsing: false, motion: false) == 1)
    }
}
