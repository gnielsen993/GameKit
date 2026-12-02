import XCTest

/// Phase 20 (20-08): Pinned on Home. A mode pin with a save shows its board
/// and still asks; a whole-game pin raises the mode panel as a sheet and the
/// game it opens returns to Home; pins keep their order across a relaunch.
extension PersonalHomeTests {

    /// Answers the game's own Resume or New prompt, if it shows, with Continue.
    func continueIfAsked(_ app: XCUIApplication) {
        if app.buttons["Resume"].waitForExistence(timeout: 2) { app.buttons["Resume"].tap() }
        if app.buttons["Continue"].exists { app.buttons["Continue"].tap() }
    }

    func pinWholeGame(_ app: XCUIApplication, _ game: String) {
        let toggle = app.buttons["Pin the whole game, \(game)"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 5), "Pin the whole game, \(game)")
        toggle.tap()
        XCTAssertTrue(app.buttons["Unpin the whole game, \(game)"].waitForExistence(timeout: 3))
    }

    func showHome(_ app: XCUIApplication) {
        let home = app.tabBars.firstMatch.buttons["Home"]
        XCTAssertTrue(home.waitForExistence(timeout: 5))
        home.tap()
    }

    func testModePinWithSaveShowsInProgressAndAsks() {
        let app = launch(["--start-tab", "library", "--screenshots", "--reset-pins"])
        openPanel(app, "Sudoku")
        tapChoice(app, "Free")
        pin(app, "Sudoku · Free · Easy")
        showHome(app)

        let piece = app.buttons["Play Sudoku · Free · Easy"]
        XCTAssertTrue(piece.waitForExistence(timeout: 10), "the mode pin is on Home")
        let inProgress = expectation(for: NSPredicate(format: "value == %@", "In progress"), evaluatedWith: piece)
        wait(for: [inProgress], timeout: 5)
        XCTAssertTrue(resumePiece(app).exists, "the same save still leads (D-11)")
        keep(app, "home-pinned-mode-with-save")

        piece.tap()
        XCTAssertTrue(resumePrompt(app).waitForExistence(timeout: 5), "a mode pin asks (D-08)")
    }

    func testWholeGamePinRaisesThePanel() {
        let app = launch(["--start-tab", "library", "--reset-pins"])
        openPanel(app, "Sudoku")
        pinWholeGame(app, "Sudoku")
        showHome(app)

        let piece = app.buttons["Choose a mode for Sudoku"]
        XCTAssertTrue(piece.waitForExistence(timeout: 10), "the whole-game pin is on Home")
        piece.tap()
        XCTAssertTrue(wholeGameToggle(app, "Sudoku").waitForExistence(timeout: 5), "the panel rises")
        XCTAssertTrue(app.tabBars.firstMatch.buttons["Home"].isSelected, "over Home")
        keep(app, "home-panel-sheet")
        tapChoice(app, "Free")
        tapChoice(app, "Easy")
        continueIfAsked(app)

        let cell = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label ENDSWITH %@", ", row 1, column 1")).firstMatch
        XCTAssertTrue(cell.waitForExistence(timeout: 10), "the Sudoku board is showing")
        XCTAssertFalse(app.tabBars.firstMatch.exists, "the tab bar is hidden in a game")
        XCTAssertFalse(wholeGameToggle(app, "Sudoku").exists, "the sheet closed")

        app.buttons["Back"].tap()
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 5), "the tab bar returns")
        XCTAssertTrue(tabBar.buttons["Home"].isSelected, "Back lands on Home")
        XCTAssertTrue(piece.waitForExistence(timeout: 5), "Home again")
        XCTAssertFalse(wholeGameToggle(app, "Sudoku").exists, "no sheet is showing")
    }

    func testPinsKeepTheirOrderAfterRelaunch() {
        let app = launch(["--start-tab", "library", "--reset-pins"])
        openPanel(app, "Minesweeper")
        pin(app, "Minesweeper · Hard")
        closePanel(app, "Minesweeper")
        openPanel(app, "Merge")
        pinWholeGame(app, "Merge")
        closePanel(app, "Merge")
        openPanel(app, "Sudoku")
        tapChoice(app, "Free")
        pin(app, "Sudoku · Free · Easy")
        Thread.sleep(forTimeInterval: 1)
        app.terminate()

        let relaunched = launch()
        let labels = ["Play Minesweeper · Hard", "Choose a mode for Merge", "Play Sudoku · Free · Easy"]
        let pieces = labels.map { relaunched.buttons[$0] }
        for (label, piece) in zip(labels, pieces) {
            XCTAssertTrue(piece.waitForExistence(timeout: 30), label)
        }
        // Reading order: one row, left to right (three to a row).
        let frames = pieces.map(\.frame)
        XCTAssertEqual(frames[0].minY, frames[1].minY, accuracy: 1, "same row")
        XCTAssertEqual(frames[1].minY, frames[2].minY, accuracy: 1, "same row")
        XCTAssertLessThan(frames[0].minX, frames[1].minX, "Minesweeper before Merge")
        XCTAssertLessThan(frames[1].minX, frames[2].minX, "Merge before Sudoku")
        keep(relaunched, "home-pins-after-relaunch")
    }

    /// Home with four pins (a saved mode, an unsaved mode, a whole game with
    /// a save and one without) on Classic and Dracula, at the default text
    /// size and at AX XXXL, plus the panel raised as a sheet; kept for review.
    func testPinnedLooksOnPresets() {
        let sizes: [(String, [String])] = [
            ("default", []),
            ("xxxl", ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]),
        ]
        for (preset, presetArgs) in Self.presets {
            for (size, sizeArgs) in sizes {
                let app = launch(["--start-tab", "library", "--reset-pins", "--screenshots"] + presetArgs + sizeArgs)
                openPanel(app, "Sudoku")
                tapChoice(app, "Free")
                pin(app, "Sudoku · Free · Easy")
                closePanel(app, "Sudoku")
                openPanel(app, "Nonogram")
                pinWholeGame(app, "Nonogram")
                closePanel(app, "Nonogram")
                openPanel(app, "Minesweeper")
                pinWholeGame(app, "Minesweeper")
                pin(app, "Minesweeper · Hard")
                showHome(app)
                XCTAssertTrue(app.buttons["Choose a mode for Nonogram"].waitForExistence(timeout: 10), preset)
                keep(app, "home-pinned-\(preset)-\(size)")
                app.swipeUp()
                keep(app, "home-pinned-\(preset)-\(size)-scrolled")
                let nonogram = app.buttons["Choose a mode for Nonogram"]
                // Home scrolls since 20-10 added Discover; a pin under the
                // translucent bar still reads as hittable, so scroll until it clears.
                let bar = app.navigationBars["Home"]
                for _ in 0..<4 where !nonogram.isHittable || nonogram.frame.minY < bar.frame.maxY { app.swipeDown() }
                nonogram.tap()
                XCTAssertTrue(wholeGameToggle(app, "Nonogram").waitForExistence(timeout: 5), preset)
                keep(app, "home-sheet-\(preset)-\(size)")
                app.terminate()
            }
        }
    }
}
