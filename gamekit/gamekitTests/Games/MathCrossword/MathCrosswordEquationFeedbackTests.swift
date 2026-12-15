import Testing
import Foundation
import MathCrosswordCore
@testable import gamekit

struct MathCrosswordEquationFeedbackTests {
    private let origin = GridPos(row: 0, col: 0)
    private func equation(down: Bool) -> Equation {
        func pos(_ step: Int) -> GridPos {
            GridPos(row: down ? step : 0, col: down ? 0 : step)
        }
        return Equation(a: origin, opCell: pos(1), b: pos(2), eqCell: pos(3), r: pos(4), op: .add)
    }

    @Test func finishStartsAtLastTileAndTravelsEquallyAlongBothAxes() {
        let delay = MathCrosswordEquationFeedback.finishDelay
        let last = GridPos(row: 4, col: 3)
        #expect(delay(nil, last) == 0)
        #expect(delay(last, last) == 0)
        #expect(delay(last, GridPos(row: 2, col: 3)) == delay(last, GridPos(row: 4, col: 5)))
        #expect(delay(last, origin) > delay(last, GridPos(row: 3, col: 3)))
        #expect(delay(last, GridPos(row: 25, col: 25)) <= 0.48)
    }

    @Test func incompleteOrInvalidNeverTrace() {
        let row = equation(down: false)
        for values in [[origin: 1], [origin: 1, row.b: 2, row.r: 4]] {
            let event = MathCrosswordEquationFeedback(target: origin, equations: [row], before: [:], after: values)
            #expect(event.lines.isEmpty)
        }
    }

    @Test func alternateBalancedArrangementsGiveTheSameLine() {
        let row = equation(down: false)
        for a in [1, 2] {
            let event = MathCrosswordEquationFeedback(target: origin, equations: [row], before: [:],
                after: [origin: a, row.b: 3 - a, row.r: 3])
            #expect(event.lines == [row])
        }
    }

    @Test func crossingIsOrderedOnceAndRemovalIsSilent() {
        let row = equation(down: false), column = equation(down: true)
        let full = [origin: 2, row.b: 3, row.r: 5, column.b: 1, column.r: 3]
        let partial = full.filter { $0.key != origin }
        func response(_ before: [GridPos: Int], _ after: [GridPos: Int]) -> [Equation] {
            MathCrosswordEquationFeedback(target: origin, equations: [column, row], before: before, after: after).lines
        }
        #expect(response(partial, full) == [row, column])
        #expect(response(full, full).isEmpty)
        #expect(response(full, partial).isEmpty)
    }

    #if DEBUG
    @MainActor @Test func tapAndDropAgreeWithoutExtraHaptics() throws {
        let name = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let session = try MathCrosswordSession(puzzle: MathCrosswordViewModel.crossingPuzzle())
        let tap = MathCrosswordViewModel(session: session, userDefaults: defaults)
        let drop = MathCrosswordViewModel(session: session, userDefaults: defaults)
        tap.select(origin)
        tap.place(1)
        drop.drop(1, at: origin)
        #expect(tap.landing == drop.landing)
        #expect(drop.landing?.lines.count == 2)
        #expect(drop.progressCount == 1)
        #expect(drop.selectionCount == 0)
        #expect(drop.placementCount == 0)
        drop.undo()
        #expect(drop.landing == nil)
        drop.drop(3, at: origin)
        #expect(drop.wrongAttemptCount == 1)
        #expect(drop.landing == nil)
        #expect(drop.progressCount == 1)
        drop.returnTile(at: origin, expectedValue: 3)
        #expect(drop.landing == nil)
        #expect(drop.progressCount == 1)
    }
    #endif
}
