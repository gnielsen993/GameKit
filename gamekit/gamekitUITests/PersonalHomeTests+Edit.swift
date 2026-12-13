import XCTest

/// Phase 20 (20-09): Pinned's Edit state. Dragging a pin moves it with no
/// long press and the order survives a relaunch; the remove control takes a
/// pin away and the last one takes the section and Edit with it; a pin does
/// not launch while editing. The drag test is the touch spike research Q6
/// asked for: run it on iPhone 17 (iOS 27.2) and iPhone SE (iOS 18.5).
extension PersonalHomeTests {

    func tapEdit(_ app: XCUIApplication) {
        let edit = app.buttons["Edit"]
        XCTAssertTrue(edit.waitForExistence(timeout: 10), "Pinned offers Edit")
        edit.tap()
        XCTAssertTrue(app.buttons["Done"].waitForExistence(timeout: 3), "Edit turns into Done")
    }

    func testEditReordersPinsByDragging() {
        let app = launch(["--start-tab", "library", "--reset-pins", "--clear-saves"])
        openPanel(app, "Minesweeper")
        pin(app, "Minesweeper · Hard")
        closePanel(app, "Minesweeper")
        openPanel(app, "Merge")
        pin(app, "Merge · 2048")
        closePanel(app, "Merge")
        openPanel(app, "Sudoku")
        tapChoice(app, "Free")
        pin(app, "Sudoku · Free · Easy")
        showHome(app)

        let labels = ["Play Minesweeper · Hard", "Play Merge · 2048", "Play Sudoku · Free · Easy"]
        let pieces = labels.map { app.buttons[$0] }
        for (label, piece) in zip(labels, pieces) {
            XCTAssertTrue(piece.waitForExistence(timeout: 10), label)
        }
        tapEdit(app)
        keep(app, "home-pinned-edit")

        let start = pieces[0].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let end = pieces[2].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: end)
        Thread.sleep(forTimeInterval: 1)
        keep(app, "home-pinned-after-drag")
        app.buttons["Done"].tap()
        XCTAssertTrue(app.buttons["Edit"].waitForExistence(timeout: 3), "Done leaves Edit")
        // Let the defaults write reach cfprefsd before the process is killed.
        Thread.sleep(forTimeInterval: 1)
        app.terminate()

        let relaunched = launch()
        let expected = ["Play Merge · 2048", "Play Sudoku · Free · Easy", "Play Minesweeper · Hard"]
        let after = expected.map { relaunched.buttons[$0] }
        for (label, piece) in zip(expected, after) {
            XCTAssertTrue(piece.waitForExistence(timeout: 30), label)
        }
        let frames = after.map(\.frame)
        XCTAssertEqual(frames[0].minY, frames[1].minY, accuracy: 1, "same row")
        XCTAssertEqual(frames[1].minY, frames[2].minY, accuracy: 1, "same row")
        XCTAssertLessThan(frames[0].minX, frames[1].minX, "Merge before Sudoku")
        XCTAssertLessThan(frames[1].minX, frames[2].minX, "Sudoku before Minesweeper")
        keep(relaunched, "home-pins-after-drag-relaunch")
    }

    func testEditRemovesPinsAndLeavesWhenEmpty() {
        let app = launch(["--start-tab", "library", "--reset-pins", "--clear-saves"])
        openPanel(app, "Sudoku")
        tapChoice(app, "Free")
        pin(app, "Sudoku · Free · Easy")
        showHome(app)

        XCTAssertTrue(app.buttons["Play Sudoku · Free · Easy"].waitForExistence(timeout: 10), "the pin is on Home")
        tapEdit(app)
        let remove = app.buttons["Remove pin, Sudoku · Free · Easy"]
        XCTAssertTrue(remove.waitForExistence(timeout: 3), "the remove control")
        remove.tap()

        XCTAssertTrue(app.buttons["Play Sudoku · Free · Easy"].waitForNonExistence(timeout: 3), "the pin is gone")
        XCTAssertFalse(app.staticTexts["Pinned"].exists, "no Pinned header")
        XCTAssertFalse(app.buttons["Done"].exists, "Edit ended with the section")
        XCTAssertFalse(app.buttons["Edit"].exists, "no Edit either")
        keep(app, "home-after-last-pin-removed")
    }

    /// Pinned in Edit on Classic and Dracula, kept for review (CLAUDE.md §8.12).
    func testPinnedEditLooksOnPresets() {
        for (preset, args) in Self.presets {
            let app = launch(["--start-tab", "library", "--reset-pins", "--screenshots"] + args)
            openPanel(app, "Minesweeper")
            pin(app, "Minesweeper · Hard")
            closePanel(app, "Minesweeper")
            openPanel(app, "Nonogram")
            pinWholeGame(app, "Nonogram")
            showHome(app)
            tapEdit(app)
            XCTAssertTrue(app.buttons["Remove pin, Nonogram"].exists, preset)
            keep(app, "home-pinned-edit-\(preset)")
            app.terminate()
        }
    }

    func testPinsDoNotLaunchInEdit() {
        let app = launch(["--start-tab", "library", "--reset-pins", "--clear-saves"])
        openPanel(app, "Minesweeper")
        pin(app, "Minesweeper · Hard")
        showHome(app)

        let piece = app.buttons["Play Minesweeper · Hard"]
        XCTAssertTrue(piece.waitForExistence(timeout: 10), "the pin is on Home")
        tapEdit(app)
        piece.tap()
        Thread.sleep(forTimeInterval: 2)
        XCTAssertTrue(RootTabs(app).bar.exists, "no game opened")
        XCTAssertTrue(piece.exists, "still on Home")
    }
}
