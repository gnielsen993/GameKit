import Foundation
import Testing
@testable import gamekit

@Suite("Five Letter piece feedback")
struct FiveLetterPieceFeedbackTests {
    @MainActor
    @Test("typing lands immediately while empty input stays still")
    func typingLandsImmediately() {
        let defaults = isolatedDefaults()
        let viewModel = FiveLetterViewModel(mode: .unlimited, userDefaults: defaults)

        viewModel.input("1")
        #expect(viewModel.currentGuess.isEmpty)

        viewModel.input("C")

        #expect(viewModel.currentGuess == "C")
    }

    @MainActor
    @Test("accepted submission exposes its marks in submitted column order")
    func acceptedSubmissionExposesOrderedEvaluation() {
        let defaults = isolatedDefaults()
        let viewModel = FiveLetterViewModel(mode: .unlimited, userDefaults: defaults)
        let guess = viewModel.answer == "CRANE" ? "SLATE" : "CRANE"

        for letter in guess { viewModel.input(letter) }
        viewModel.submit()

        #expect(viewModel.guesses.last?.word == guess)
        #expect(viewModel.guesses.last?.marks == FiveLetterFeedback.evaluate(guess: guess, answer: viewModel.answer))
        #expect(viewModel.evaluatingRow == 0)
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
        #expect(viewModel.evaluatingRow == nil)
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
        #expect(viewModel.rejectedRow == 0)

        viewModel.deleteLast()

        #expect(viewModel.currentGuess == "GGGG")
        #expect(viewModel.rejectedRow == nil)
        #expect(viewModel.message == nil)
    }

    private func isolatedDefaults() -> UserDefaults {
        let suiteName = "FiveLetterPieceFeedbackTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }
}
