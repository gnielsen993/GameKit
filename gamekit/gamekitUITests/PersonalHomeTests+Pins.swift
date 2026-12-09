import XCTest

/// Phase 20 (20-08): pins. A mode or a whole game is pinned from the mode
/// panel; the seventh pin is refused in place, with no alert or sheet. Kept
/// beside `PersonalHomeTests.swift` so neither file passes the size cap.
extension PersonalHomeTests {

    /// Opens a game's mode panel in Library and waits for its header.
    func openPanel(_ app: XCUIApplication, _ game: String) {
        let tile = app.buttons[game]
        XCTAssertTrue(tile.waitForExistence(timeout: 30), "Library holds \(game)")
        tile.tap()
        XCTAssertTrue(wholeGameToggle(app, game).waitForExistence(timeout: 5), "\(game)'s panel is open")
    }

    /// Closes the open panel by tapping its tile again.
    func closePanel(_ app: XCUIApplication, _ game: String) {
        app.buttons[game].tap()
        XCTAssertTrue(wholeGameToggle(app, game).waitForNonExistence(timeout: 5), "\(game)'s panel closed")
    }

    /// The panel header's Pin game control, pinned or not.
    func wholeGameToggle(_ app: XCUIApplication, _ game: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(
            format: "label == %@ OR label == %@",
            "Pin the whole game, \(game)", "Unpin the whole game, \(game)"
        )).firstMatch
    }

    /// Taps a chip or mode pill found by its mode name, as the 1.6 tests do.
    func tapChoice(_ app: XCUIApplication, _ choice: String) {
        let button = app.buttons.matching(
            NSPredicate(format: "label == %@ OR label BEGINSWITH %@", choice, choice + ",")
        ).firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 3), choice)
        button.tap()
    }

    /// Taps a pin toggle by its label and waits for it to read Unpin.
    func pin(_ app: XCUIApplication, _ modeLabel: String) {
        let toggle = app.buttons["Pin \(modeLabel)"]
        // At large text sizes a chip can sit below the fold, where the lazy
        // grid has not built it yet.
        _ = toggle.waitForExistence(timeout: 3)
        for _ in 0..<4 where !(toggle.exists && toggle.isHittable) { app.swipeUp() }
        XCTAssertTrue(toggle.waitForExistence(timeout: 5), "Pin \(modeLabel)")
        XCTAssertTrue(toggle.isEnabled, "Pin \(modeLabel) is enabled")
        toggle.tap()
        XCTAssertTrue(app.buttons["Unpin \(modeLabel)"].waitForExistence(timeout: 3), "Unpin \(modeLabel)")
    }

    func testPanelPinTogglePersists() {
        let app = launch(["--start-tab", "library", "--reset-pins", "--clear-saves"])
        openPanel(app, "Sudoku")
        tapChoice(app, "Free")
        pin(app, "Sudoku · Free · Medium")
        XCTAssertFalse(app.buttons["Pin Sudoku · Free · Medium"].exists, "the toggle now reads Unpin")
        keep(app, "panel-pinned-sudoku-free-medium")
        // Idempotent: twice returns to the start, then pin again to persist.
        app.buttons["Unpin Sudoku · Free · Medium"].tap()
        XCTAssertTrue(app.buttons["Pin Sudoku · Free · Medium"].waitForExistence(timeout: 3), "unpinned again")
        pin(app, "Sudoku · Free · Medium")
        // Let the defaults write reach cfprefsd before the process is killed.
        Thread.sleep(forTimeInterval: 1)
        app.terminate()

        let relaunched = launch(["--start-tab", "library"])
        openPanel(relaunched, "Sudoku")
        tapChoice(relaunched, "Free")
        XCTAssertTrue(
            relaunched.buttons["Unpin Sudoku · Free · Medium"].waitForExistence(timeout: 5),
            "the pin survived relaunch"
        )
    }

    func testSeventhPinIsRefusedInPlace() {
        let app = launch(["--start-tab", "library", "--reset-pins", "--clear-saves"])
        openPanel(app, "Minesweeper")
        for mode in ["Easy", "Medium", "Hard"] { pin(app, "Minesweeper · \(mode)") }
        closePanel(app, "Minesweeper")
        openPanel(app, "Merge")
        for mode in ["2048", "Infinite"] { pin(app, "Merge · \(mode)") }
        closePanel(app, "Merge")
        openPanel(app, "Math Crossword")
        pin(app, "Math Crossword · Easy")
        closePanel(app, "Math Crossword")

        openPanel(app, "Solitaire")
        let seventh = app.buttons["Pin Solitaire · Easy"]
        XCTAssertTrue(seventh.waitForExistence(timeout: 5), "the toggle is there")
        XCTAssertFalse(seventh.isEnabled, "a seventh mode pin is refused")
        XCTAssertFalse(wholeGameToggle(app, "Solitaire").isEnabled, "a seventh whole-game pin is refused")
        let line = app.staticTexts["Six pins is the most. Remove one on Home to pin another."]
        XCTAssertTrue(line.exists, "the limit is stated in the panel")
        XCTAssertEqual(app.alerts.count, 0, "no alert")
        XCTAssertEqual(app.sheets.count, 0, "no sheet")
        keep(app, "panel-six-pins")
    }

    /// The mode panel with pin controls on Classic and Dracula, at the
    /// default text size and at AX XXXL, kept for review (CLAUDE.md §8.12,
    /// the 19.2 deferred truncation item). Run on iPhone 17 and iPhone SE.
    func testPanelLooksOnPresetsAndSizes() {
        let sizes: [(String, [String])] = [
            ("default", []),
            ("xxxl", ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]),
        ]
        for (preset, presetArgs) in Self.presets {
            for (size, sizeArgs) in sizes {
                let app = launch(["--start-tab", "library", "--reset-pins", "--screenshots"] + presetArgs + sizeArgs)
                for game in ["Sudoku", "Nonogram", "Math Crossword"] {
                    let tile = app.buttons[game]
                    XCTAssertTrue(tile.waitForExistence(timeout: 30), "\(preset) \(size): \(game)")
                    tile.tap()
                    XCTAssertTrue(wholeGameToggle(app, game).waitForExistence(timeout: 5), "\(preset) \(size): \(game) panel")
                    keep(app, "panel-\(game)-\(preset)-\(size)")
                    app.swipeUp()
                    keep(app, "panel-\(game)-\(preset)-\(size)-scrolled")
                    app.swipeDown()
                    app.swipeDown()
                    tile.tap()
                    XCTAssertTrue(wholeGameToggle(app, game).waitForNonExistence(timeout: 5))
                }
                app.terminate()
            }
        }
    }
}
