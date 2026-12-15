import Testing
import Foundation
@testable import gamekit

struct NonogramLineFeedbackTests {
    typealias Lines = NonogramLineFeedback

    @Test func emptyAndRepeatedLinesAreSilent() {
        #expect(Lines.completed([]) == false)
        #expect(!Lines.completed([true, false]))
        #expect(Lines.completed([true, true]))
        #expect(Lines(row: 1, col: 2, before: [.row], after: [.row]) == nil)
        #expect(Lines(row: 0, col: 0, before: [], after: []) == nil)
    }

    @Test func oneStrokeReachesBothClues() throws {
        let event = try #require(Lines(row: 2, col: 3, before: [], after: [.row, .column]))
        #expect(event.completes(.row, at: 2))
        #expect(event.completes(.column, at: 3))
        #expect(!event.completes(.column, at: 2))
        #expect(event.rowPath == [3, 2, 1, 0])
        #expect(event.columnPath == [2, 1, 0])
    }

    @Test func removalIsSilentAndLineCanCompleteAgain() throws {
        #expect(Lines(row: 0, col: 1, before: [.row, .column], after: [.column]) == nil)
        let event = try #require(Lines(row: 0, col: 1, before: [.column], after: [.row, .column]))
        #expect(event.rowPath == [1, 0])
        #expect(event.columnPath.isEmpty)
        #expect(!event.completes(.column, at: 1))
    }

    @MainActor @Test func crossingAndEraseUseOnlyOneMilestone() throws {
        let name = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let vm = NonogramViewModel(difficulty: .tiny, mode: .free, userDefaults: defaults)
        vm.currentPuzzle = NonogramPuzzle(id: "cross", title: "Cross", grid: "1111110000100001000010001")
        vm.refreshCrossOff()
        for offset in 1...4 {
            vm.handleTap(at: 0, col: offset)
            vm.handleTap(at: offset, col: 0)
        }
        let baseline = vm.lineCompletionCount
        let ordinary = vm.placeCount
        vm.handleTap(at: 0, col: 0)
        #expect(vm.lineFeedback?.rowPath == [0])
        #expect(vm.lineFeedback?.columnPath == [0])
        #expect(vm.lineCompletionCount == baseline + 1)
        #expect(vm.placeCount == ordinary)
        vm.handleTap(at: 0, col: 0)
        #expect(vm.lineFeedback == nil)
        #expect(vm.lineCompletionCount == baseline + 1)
        #expect(vm.placeCount == ordinary)
        vm.handleTap(at: 0, col: 0)
        #expect(vm.lineCompletionCount == baseline + 2)
        vm.handleTap(at: 4, col: 4)
        #expect(vm.state == .won)
        #expect(vm.lineCompletionCount == baseline + 2)
    }
}
