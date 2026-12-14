import Testing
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
        #expect(event.rowPath == [3, 2, 1, 0])
        #expect(event.columnPath == [2, 1, 0])
    }

    @Test func removalIsSilentAndLineCanCompleteAgain() throws {
        #expect(Lines(row: 0, col: 1, before: [.row, .column], after: [.column]) == nil)
        let event = try #require(Lines(row: 0, col: 1, before: [.column], after: [.row, .column]))
        #expect(event.rowPath == [1, 0])
        #expect(event.columnPath.isEmpty)
    }
}
