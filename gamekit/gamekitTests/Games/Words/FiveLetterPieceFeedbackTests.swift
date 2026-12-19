import Foundation
import Testing
@testable import gamekit

@Suite("Five Letter piece feedback")
struct FiveLetterPieceFeedbackTests {
    @MainActor
    @Test("typing emits one immediate placement for each accepted key")
    func typingEmitsImmediatePlacement() {
        let defaults = isolatedDefaults()
        let viewModel = FiveLetterViewModel(mode: .unlimited, userDefaults: defaults)

        #expect(viewModel.letterPlacementCount == 0)

        viewModel.input("C")

        #expect(viewModel.currentGuess == "C")
        #expect(viewModel.letterPlacementCount == 1)
    }

    @MainActor
    @Test("accepted submission exposes its marks in submitted column order")
    func acceptedSubmissionExposesOrderedEvaluation() {
        let defaults = isolatedDefaults()
        let viewModel = FiveLetterViewModel(mode: .unlimited, userDefaults: defaults)
        let guess = viewModel.answer == "CRANE" ? "SLATE" : "CRANE"

        for letter in guess { viewModel.input(letter) }
        viewModel.submit()

        #expect(viewModel.evaluatedRow?.word == guess)
        #expect(viewModel.evaluatedRow?.marks == FiveLetterFeedback.evaluate(guess: guess, answer: viewModel.answer))
        #expect(viewModel.evaluationCount == 1)
    }

    @MainActor
    @Test("new input supersedes a stale accepted evaluation")
    func newInputSupersedesStaleEvaluation() {
        let defaults = isolatedDefaults()
        let viewModel = FiveLetterViewModel(mode: .unlimited, userDefaults: defaults)
        let guess = viewModel.answer == "CRANE" ? "SLATE" : "CRANE"

        for letter in guess { viewModel.input(letter) }
        viewModel.submit()
        viewModel.input("A")

        #expect(viewModel.currentGuess == "A")
        #expect(viewModel.evaluatedRow == nil)
    }

    @MainActor
    @Test("rejection keeps the active row editable and carries the existing reason")
    func rejectionPreservesEditableRowAndReason() {
        let defaults = isolatedDefaults()
        let viewModel = FiveLetterViewModel(mode: .unlimited, userDefaults: defaults)

        for letter in "GGGGG" { viewModel.input(letter) }
        viewModel.submit()

        #expect(viewModel.currentGuess == "GGGGG")
        #expect(viewModel.guesses.isEmpty)
        #expect(viewModel.message == "Not in word list")
        #expect(viewModel.rejectionCount == 1)
    }

    private func isolatedDefaults() -> UserDefaults {
        let suiteName = "FiveLetterPieceFeedbackTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }
}
