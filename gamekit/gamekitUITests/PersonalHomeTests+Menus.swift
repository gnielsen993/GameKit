import XCTest

/// Phase 20 (20-09): long-press menus. A Library tile pins its whole game
/// (the only way to pin Stack and Snake); a Continue piece pins its mode and
/// the pin unpins from its own menu; in Edit no piece carries a menu.
extension PersonalHomeTests {

    /// Long-presses a piece on its board, above the title and caption.
    func longPress(_ element: XCUIElement) {
        element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3)).press(forDuration: 1.0)
    }

    func menuItem(_ app: XCUIApplication, _ title: String) -> XCUIElement {
        let item = app.buttons[title]
        XCTAssertTrue(item.waitForExistence(timeout: 5), "the menu offers \(title)")
        return item
    }

    func testLibraryTileMenuPinsStack() {
        let app = launch(["--start-tab", "library", "--reset-pins"])
        let stack = app.buttons["Stack"]
        XCTAssertTrue(stack.waitForExistence(timeout: 30), "Library holds Stack")
        stack.press(forDuration: 1.0)
        keep(app, "library-tile-menu")
        menuItem(app, "Pin game").tap()
        showHome(app)

        let piece = app.buttons["Play Stack"]
        XCTAssertTrue(piece.waitForExistence(timeout: 10), "Stack is pinned on Home")
        piece.tap()
        XCTAssertTrue(app.tabBars.firstMatch.waitForNonExistence(timeout: 10), "the pin opens Stack directly")
    }

    func testContinuePieceMenuPinsItsMode() {
        let app = launch(["--screenshots", "--reset-pins"])
        let lead = resumePiece(app)
        XCTAssertTrue(lead.waitForExistence(timeout: 30), "Home leads with the saved Sudoku")
        longPress(lead)
        keep(app, "home-lead-menu")
        menuItem(app, "Pin Sudoku · Free · Easy").tap()

        let pin = app.buttons["Play Sudoku · Free · Easy"]
        XCTAssertTrue(pin.waitForExistence(timeout: 5), "the mode is pinned")
        let inProgress = expectation(for: NSPredicate(format: "value == %@", "In progress"), evaluatedWith: pin)
        wait(for: [inProgress], timeout: 5)

        longPress(pin)
        keep(app, "home-pin-menu")
        menuItem(app, "Unpin").tap()
        XCTAssertTrue(pin.waitForNonExistence(timeout: 5), "the pin is gone")
        XCTAssertTrue(resumePiece(app).exists, "the save still leads; nothing but the pin changed")
    }

    func testNoMenusInEdit() {
        let app = launch(["--start-tab", "library", "--reset-pins"])
        openPanel(app, "Minesweeper")
        pin(app, "Minesweeper · Hard")
        showHome(app)

        let piece = app.buttons["Play Minesweeper · Hard"]
        XCTAssertTrue(piece.waitForExistence(timeout: 10), "the pin is on Home")
        tapEdit(app)
        longPress(piece)
        Thread.sleep(forTimeInterval: 2)
        keep(app, "home-edit-long-press")
        XCTAssertFalse(app.buttons["Unpin"].exists, "no menu in Edit")
        XCTAssertTrue(app.buttons["Done"].exists, "still in Edit")
    }

    /// The lifted menu preview on a Home piece and a Library tile, on
    /// Classic and Dracula, kept to check it keeps the piece's shape.
    func testMenuPreviewLooksOnPresets() {
        for (preset, args) in Self.presets {
            let app = launch(["--screenshots", "--reset-pins"] + args)
            let lead = resumePiece(app)
            XCTAssertTrue(lead.waitForExistence(timeout: 30), preset)
            longPress(lead)
            _ = menuItem(app, "Pin Sudoku · Free · Easy")
            keep(app, "menu-home-lead-\(preset)")
            app.terminate()

            let library = launch(["--start-tab", "library", "--screenshots", "--reset-pins"] + args)
            let sudoku = library.buttons["Sudoku"]
            XCTAssertTrue(sudoku.waitForExistence(timeout: 30), preset)
            sudoku.press(forDuration: 1.0)
            _ = menuItem(library, "Pin game")
            keep(library, "menu-library-tile-\(preset)")
            library.terminate()
        }
    }
}
