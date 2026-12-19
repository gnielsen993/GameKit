import XCTest

@MainActor
final class PiecesWordGamesTests: XCTestCase {
    func testFiveLetterPlacementRejectionEndingAndReturnHome() {
        let app = openLogicGame("Five Letter", choices: ["Unlimited"], args: ["--word-game-fixture"])
        checkSettings(app, mode: "Unlimited")
        enter("GGGGG", in: app)
        XCTAssertTrue(app.staticTexts["Not in word list"].waitForExistence(timeout: 3))
        logicCapture(app, name: "FiveLetter-rejection")
        for _ in 0..<5 { app.buttons["Delete"].tap() }
        XCTAssertFalse(app.staticTexts["Not in word list"].exists)
        enter("SLATE", in: app)
        logicHome(app, game: "Five Letter", resume: true)
        enter("CRANE", in: app)
        inspectResult(app, game: "Five Letter", identifier: "fiveLetter")
    }

    func testWordGridPathRejectionEndingAndReturnHome() {
        let app = openLogicGame("Word Grid", choices: ["Relaxed"], args: [
            "--word-game-fixture", "-gamekit.animationsEnabled", "<false/>"
        ])
        checkSettings(app, mode: "Relaxed")
        let first = tile(1, in: app)
        first.tap()
        tile(2, in: app).tap()
        app.buttons["wordGrid.submit"].tap()
        XCTAssertTrue(app.staticTexts["Too short"].waitForExistence(timeout: 3))
        logicCapture(app, name: "WordGrid-rejection")
        first.press(forDuration: 0.2, thenDragTo: tile(3, in: app))
        XCTAssertTrue(app.staticTexts["CAT"].waitForExistence(timeout: 3))
        app.buttons["wordGrid.submit"].tap()
        logicHome(app, game: "Word Grid", resume: true)
        app.buttons["wordGrid.finish"].tap()
        inspectResult(app, game: "Word Grid", identifier: "wordGrid")
    }

    func testFiveLetterMatrix() {
        logicMatrix(game: "Five Letter", choices: ["Unlimited"], control: "Letter A")
    }

    func testWordGridMatrix() {
        logicMatrix(game: "Word Grid", choices: ["Relaxed"], control: "wordGrid.submit")
    }

    private func checkSettings(_ app: XCUIApplication, mode: String) {
        app.buttons["Mode"].tap()
        XCTAssertTrue(app.buttons[mode].waitForExistence(timeout: 4))
        XCTAssertTrue(app.buttons[mode].isSelected)
        app.buttons["Cancel"].tap()
    }

    private func enter(_ word: String, in app: XCUIApplication) {
        for letter in word { app.buttons["Letter \(letter)"].tap() }
        app.buttons["Enter"].tap()
    }

    private func tile(_ column: Int, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(
            format: "label CONTAINS %@", "row 1, column \(column)"
        )).firstMatch
    }

    private func inspectResult(_ app: XCUIApplication, game: String, identifier: String) {
        let primary = app.buttons[identifier + ".endCard.primary"]
        XCTAssertTrue(primary.waitForExistence(timeout: 5))
        logicCapture(app, name: identifier + "-result")
        app.buttons["View board"].tap()
        XCTAssertTrue(primary.waitForNonExistence(timeout: 3))
        logicCapture(app, name: identifier + "-inspection")
        logicHome(app, game: game)
    }
}
