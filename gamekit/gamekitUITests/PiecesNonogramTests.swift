import XCTest

@MainActor
final class PiecesNonogramTests: XCTestCase {
    func testGeneratedPuzzleOpensAndResumes() {
        let app = openLogicGame("Nonogram", choices: ["Free", "10×10"], args: [
            "-designkit.theme.preset", "classicMuted", "-designkit.theme.mode", "dark"
        ], fixture: false)
        let cell = app.buttons["nonogram.cell.9.9"]
        XCTAssertTrue(cell.waitForExistence(timeout: 15))
        cell.tap()
        XCTAssertEqual(cell.label, "Filled square")
        logicHome(app, game: "Nonogram", resume: true)
        XCTAssertTrue(cell.waitForExistence(timeout: 5))
        XCTAssertEqual(cell.label, "Filled square")
    }

    func testDragLineAndResume() {
        let app = openLogicGame("Nonogram", choices: ["Free", "5×5"])
        let start = app.buttons["nonogram.cell.0.0"]
        let end = app.buttons["nonogram.cell.0.4"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        start.press(forDuration: 0.15, thenDragTo: end)
        XCTAssertEqual(end.label, "Filled square")
        XCTAssertTrue((end.value as? String)?.contains("Row complete") == true, "The row clue is crossed off")
        logicHome(app, game: "Nonogram", resume: true)
        XCTAssertTrue(end.waitForExistence(timeout: 5))
        XCTAssertEqual(end.label, "Filled square")
        app.buttons["Toggle mode"].tap()
        app.buttons["nonogram.cell.1.1"].tap()
        XCTAssertEqual(app.buttons["nonogram.cell.1.1"].label, "Square marked with X")
    }

    func testLivesPracticeAndInspection() {
        let app = openLogicGame("Nonogram", choices: ["Lives", "5×5"])
        let primary = app.buttons["nonogram.endCard.primary"]
        for col in 1...3 {
            let cell = app.buttons["nonogram.cell.1.\(col)"]
            XCTAssertTrue(cell.waitForExistence(timeout: 5))
            cell.tap()
            if col == 1 { XCTAssertEqual(cell.label, "Square marked with X") }
        }
        XCTAssertTrue(primary.waitForExistence(timeout: 5))
        XCTAssertEqual(primary.label, "Keep solving")
        let practice = app.descendants(matching: .any).matching(NSPredicate(format: "label == 'Practice mode'")).firstMatch
        XCTAssertFalse(practice.exists)
        logicCapture(app, name: "Nonogram-out-of-lives")
        XCTAssertEqual(app.buttons["nonogram.endCard.secondary"].label, "Retry this puzzle")
        primary.tap()
        XCTAssertTrue(practice.waitForExistence(timeout: 4))
        finish(app)
        XCTAssertTrue(primary.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Finished in practice"].firstMatch.exists)
        XCTAssertEqual(primary.label, "Retry this puzzle")
        app.buttons["View board"].tap()
        logicHome(app, game: "Nonogram")
    }

    func testRankedWinAndNextPuzzle() {
        let app = openLogicGame("Nonogram", choices: ["Free", "5×5"])
        finish(app)
        let primary = app.buttons["nonogram.endCard.primary"]
        XCTAssertTrue(primary.waitForExistence(timeout: 5))
        XCTAssertEqual(primary.label, "New puzzle")
        logicCapture(app, name: "Nonogram-win")
        primary.tap()
        XCTAssertTrue(primary.waitForNonExistence(timeout: 5))
    }

    private func finish(_ app: XCUIApplication) {
        for col in 0...4 { app.buttons["nonogram.cell.0.\(col)"].tap() }
        app.buttons["nonogram.cell.4.4"].tap()
    }

    func testPlayControlsPreserveProgressUntilConfirmed() {
        let app = openLogicGame("Nonogram", choices: ["Free", "5×5"], args: [
            "-designkit.theme.preset", "voltage", "-designkit.theme.mode", "dark"
        ])
        let cell = app.buttons["nonogram.cell.0.0"]
        XCTAssertTrue(cell.waitForExistence(timeout: 5))
        cell.tap()
        logicCapture(app, name: "Nonogram-play")
        app.buttons["Restart game"].tap()
        app.buttons["Keep playing"].tap()
        XCTAssertEqual(cell.label, "Filled square")
        app.buttons["Game settings"].tap()
        XCTAssertTrue(app.staticTexts["Mode"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["Size"].exists)
        XCTAssertTrue(app.buttons["Free"].isSelected)
        app.buttons["Cancel"].tap()
        XCTAssertEqual(cell.label, "Filled square")
        app.buttons["Game settings"].tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Small'")).firstMatch.tap()
        app.buttons["Keep playing"].tap()
        XCTAssertEqual(cell.label, "Filled square")
        app.buttons["Game settings"].tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Lives'")).firstMatch.tap()
        app.buttons["Keep playing"].tap()
        XCTAssertEqual(cell.label, "Filled square")
        app.buttons["Restart game"].tap()
        app.buttons["Restart"].tap()
        XCTAssertNotEqual(cell.label, "Filled square")
    }

    func testPresetMatrix() {
        logicMatrix(game: "Nonogram", choices: ["Free", "5×5"], control: "Toggle mode") { app, preset, variant in
            let compact = variant.contains("largeTop")
            let restart = app.buttons["Restart game"]
            if compact {
                app.buttons["nonogram.cell.0.0"].tap()
                restart.press(forDuration: 0.8)
            } else {
                app.buttons["Game settings"].tap()
            }
            XCTAssertTrue(app.staticTexts["Mode"].waitForExistence(timeout: 4))
            self.logicCapture(app, name: "Nonogram-settings-" + preset)
            let cancel = app.buttons["Cancel"]
            if !cancel.isHittable { app.swipeUp() }
            cancel.tap()
            XCTAssertTrue(app.buttons["Toggle mode"].waitForExistence(timeout: 3))
            if compact {
                restart.tap()
                XCTAssertTrue(app.staticTexts["Restart this puzzle?"].waitForExistence(timeout: 3))
                app.buttons["Keep playing"].tap()
                XCTAssertEqual(app.buttons["nonogram.cell.0.0"].label, "Filled square")
            }
        }
    }
}
