import XCTest

@MainActor
final class PiecesMathCrosswordTests: XCTestCase {
    func testInvalidUndoDragCrossingAndAlternateWin() {
        let app = openLogicGame("Math Crossword", choices: ["Easy"])
        let target = app.buttons["math-cell-0-0"]
        XCTAssertTrue(target.waitForExistence(timeout: 5))
        target.tap()
        app.buttons["Place 3"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(
            format: "label BEGINSWITH 'The highlighted equation'"
        )).firstMatch.waitForExistence(timeout: 3))
        app.buttons["Undo last tile"].tap()
        XCTAssertEqual(target.value as? String, "empty")
        app.buttons["Place 1"].firstMatch.press(forDuration: 0.2, thenDragTo: target)
        XCTAssertEqual(target.value as? String, "1")
        XCTAssertEqual(app.staticTexts.matching(NSPredicate(format: "label == 'Balanced equation'")).count, 2)
        logicHome(app, game: "Math Crossword", resume: true)
        XCTAssertTrue(target.waitForExistence(timeout: 5))
        XCTAssertEqual(target.value as? String, "1")
        app.buttons["math-cell-2-2"].tap()
        app.buttons["Place 3"].firstMatch.tap()
        app.buttons["math-cell-2-4"].tap()
        app.buttons["Place 1"].firstMatch.tap()
        let primary = app.buttons["mathCrossword.endCard.primary"]
        XCTAssertTrue(primary.waitForExistence(timeout: 5))
        XCTAssertEqual(primary.label, "New puzzle")
        logicCapture(app, name: "Math-win")
        app.buttons["mathCrossword.endCard.secondary"].tap()
        XCTAssertTrue(primary.waitForNonExistence(timeout: 4))
        logicHome(app, game: "Math Crossword")
    }

    func testTapCrossingReturnToBankAndNewPuzzle() {
        let app = openLogicGame("Math Crossword", choices: ["Easy"], args: ["-gamekit.animationsEnabled", "<false/>"])
        let target = app.buttons["math-cell-0-0"]
        XCTAssertTrue(target.waitForExistence(timeout: 5))
        target.tap()
        app.buttons["Place 1"].firstMatch.tap()
        XCTAssertEqual(target.value as? String, "1")
        XCTAssertEqual(app.staticTexts.matching(NSPredicate(format: "label == 'Balanced equation'")).count, 2)
        target.press(forDuration: 0.2, thenDragTo: app.buttons["Place 3"].firstMatch)
        XCTAssertEqual(target.value as? String, "empty")
        for (cell, tile) in [("0-0", "1"), ("2-2", "1"), ("2-4", "3")] {
            app.buttons["math-cell-" + cell].tap()
            app.buttons["Place " + tile].firstMatch.tap()
        }
        let primary = app.buttons["mathCrossword.endCard.primary"]
        XCTAssertTrue(primary.waitForExistence(timeout: 4))
        primary.tap()
        XCTAssertTrue(primary.waitForNonExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Show a Math Crossword hint"].waitForExistence(timeout: 15))
    }

    func testPlayControlsPreserveProgressUntilConfirmed() {
        let app = openLogicGame("Math Crossword", choices: ["Easy"], args: [
            "-designkit.theme.preset", "dracula", "-designkit.theme.mode", "dark"
        ])
        let cell = app.buttons["math-cell-0-0"]
        XCTAssertTrue(cell.waitForExistence(timeout: 5))
        cell.tap()
        app.buttons["Place 1"].firstMatch.tap()
        logicCapture(app, name: "Math-play")
        app.buttons["Restart puzzle"].tap()
        app.buttons["Keep playing"].tap()
        XCTAssertEqual(cell.value as? String, "1")
        app.buttons["Change difficulty"].tap()
        app.buttons["Cancel"].tap()
        XCTAssertEqual(cell.value as? String, "1")
        app.buttons["Restart puzzle"].tap()
        app.buttons["Restart"].tap()
        XCTAssertEqual(cell.value as? String, "empty")
    }

    func testPresetMatrix() {
        logicMatrix(game: "Math Crossword", choices: ["Easy"], control: "Place 3")
    }
}
