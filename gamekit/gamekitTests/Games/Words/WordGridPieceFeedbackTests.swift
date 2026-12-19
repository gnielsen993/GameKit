import Foundation
import Testing
@testable import gamekit

@Suite("Word Grid piece feedback")
struct WordGridPieceFeedbackTests {
    @MainActor
    @Test("ordered adjacent cells stay visible under the finger without accepting a duplicate")
    func orderedSampledCellsRemainCurrentPath() {
        let viewModel = fixtureViewModel()
        let first = WordGridPosition(row: 0, column: 0)
        let second = WordGridPosition(row: 0, column: 1)

        viewModel.select(first)
        viewModel.select(second)
        viewModel.select(first)

        #expect(viewModel.selectedPath == [first, second])
        #expect(viewModel.settledPath.isEmpty)
        #expect(viewModel.rejectedPath.isEmpty)
    }

    @MainActor
    @Test("accepted word settles its submitted path and enters the found list")
    func acceptedWordSettlesPath() {
        let viewModel = fixtureViewModel()
        let path = [
            WordGridPosition(row: 0, column: 0),
            WordGridPosition(row: 0, column: 1),
            WordGridPosition(row: 0, column: 2)
        ]

        path.forEach(viewModel.select)
        viewModel.submitSelection()

        #expect(viewModel.selectedPath.isEmpty)
        #expect(viewModel.settledPath == path)
        #expect(viewModel.rejectedPath.isEmpty)
        #expect(viewModel.foundWords == ["CAT"])
        #expect(viewModel.submitCount == 1)
    }

    @MainActor
    @Test("rejected word retains its geometry and reason until a new stroke")
    func rejectionRetainsPathUntilNextStroke() {
        let viewModel = fixtureViewModel()
        let rejected = [
            WordGridPosition(row: 0, column: 0),
            WordGridPosition(row: 0, column: 1)
        ]

        rejected.forEach(viewModel.select)
        viewModel.submitSelection()

        #expect(viewModel.selectedPath.isEmpty)
        #expect(viewModel.rejectedPath == rejected)
        #expect(viewModel.message == "Too short")
        #expect(viewModel.submitCount == 0)

        viewModel.select(WordGridPosition(row: 1, column: 0))

        #expect(viewModel.rejectedPath.isEmpty)
        #expect(viewModel.message == nil)
    }

    @MainActor
    @Test("finish supersedes accepted and rejected path transients")
    func finishSupersedesPathTransients() {
        let viewModel = fixtureViewModel()
        let path = [
            WordGridPosition(row: 0, column: 0),
            WordGridPosition(row: 0, column: 1),
            WordGridPosition(row: 0, column: 2)
        ]

        path.forEach(viewModel.select)
        viewModel.submitSelection()
        viewModel.finish()

        #expect(viewModel.settledPath.isEmpty)
        #expect(viewModel.rejectedPath.isEmpty)
    }

    @MainActor
    @Test("empty and single-cell submissions do not manufacture accepted progress")
    func incompleteSubmissionsDoNotManufactureProgress() {
        let viewModel = fixtureViewModel()

        viewModel.submitSelection()
        #expect(viewModel.submitCount == 0)
        #expect(viewModel.settledPath.isEmpty)
        #expect(viewModel.rejectedPath.isEmpty)

        let single = WordGridPosition(row: 0, column: 0)
        viewModel.select(single)
        viewModel.submitSelection()

        #expect(viewModel.submitCount == 0)
        #expect(viewModel.settledPath.isEmpty)
        #expect(viewModel.rejectedPath == [single])
        #expect(viewModel.message == "Too short")
    }

    @MainActor
    @Test("settled feedback expires without waiting for another stroke")
    func feedbackExpires() async throws {
        let viewModel = fixtureViewModel()
        [
            WordGridPosition(row: 0, column: 0),
            WordGridPosition(row: 0, column: 1),
            WordGridPosition(row: 0, column: 2)
        ].forEach(viewModel.select)
        viewModel.submitSelection()

        try await Task.sleep(for: .milliseconds(900))

        #expect(viewModel.settledPath.isEmpty)
        #expect(viewModel.rejectedPath.isEmpty)
        #expect(viewModel.message == nil)
    }

    @MainActor
    @Test("rejected geometry expires while the explanation remains until input")
    func reasonOutlastsGeometry() async throws {
        let model = fixtureViewModel()
        let start = WordGridPosition(row: 0, column: 0)
        model.select(start)
        model.submitSelection()
        try await Task.sleep(for: .milliseconds(950))
        #expect(model.rejectedPath.isEmpty)
        #expect(model.message == "Too short")
        model.select(start)
        #expect(model.message == nil)
    }

    @MainActor
    private func fixtureViewModel() -> WordGridViewModel {
        let suiteName = "WordGridPieceFeedbackTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        let viewModel = WordGridViewModel(mode: .relaxed, userDefaults: defaults)
        viewModel.restoreState(
            WordGridSaveState(
                boardRows: ["CATS", "ROPE", "LINT", "MUDS"],
                foundWords: [],
                mode: WordGridMode.relaxed.rawValue,
                score: 0,
                remainingSeconds: 0,
                savedAt: .now
            )
        )
        return viewModel
    }
}
