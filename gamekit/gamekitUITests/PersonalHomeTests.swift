import XCTest

/// Phase 20: the personal Home, end to end. A cold launch opens on Home in a
/// two-tab bar; the seeded Sudoku save leads Home and resumes in one tap
/// with no prompt and no tab bar; Back returns to Home; a Library chip on
/// the saved mode still asks. Screenshots are kept for human review.
@MainActor
final class PersonalHomeTests: XCTestCase {

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    private func launch(_ args: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--returning-launch", "-gamekit.cloudSyncEnabled", "NO"] + args
        app.launch()
        return app
    }

    private func keep(_ app: XCUIApplication, _ name: String) {
        Thread.sleep(forTimeInterval: 0.5)
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    private func resumePiece(_ app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Resume Sudoku")).firstMatch
    }

    private func resumePrompt(_ app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any)["Resume puzzle?"]
    }

    func testColdLaunchOpensOnHome() {
        let app = launch()
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 30), "a tab bar is shown")
        let home = tabBar.buttons["Home"]
        let library = tabBar.buttons["Library"]
        XCTAssertTrue(home.exists, "Home tab")
        XCTAssertTrue(library.exists, "Library tab")
        XCTAssertEqual(tabBar.buttons.count, 2, "exactly two tabs")
        XCTAssertTrue(home.isSelected, "cold launch selects Home")
        XCTAssertFalse(library.isSelected)
        keep(app, "home-cold-launch")
    }

    func testContinueResumesSudokuWithoutPrompt() {
        let app = launch(["--screenshots"])
        let piece = resumePiece(app)
        XCTAssertTrue(piece.waitForExistence(timeout: 30), "Home leads with the saved Sudoku")
        XCTAssertEqual(piece.label, "Resume Sudoku · Free · Easy")
        XCTAssertEqual(piece.value as? String, "In progress")
        keep(app, "home-resume-sudoku")

        piece.tap()
        Thread.sleep(forTimeInterval: 2)
        XCTAssertFalse(resumePrompt(app).exists, "no Resume puzzle? prompt")
        let cell = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label ENDSWITH %@", ", row 1, column 1")).firstMatch
        XCTAssertTrue(cell.waitForExistence(timeout: 5), "the Sudoku board is showing")
        XCTAssertFalse(app.tabBars.firstMatch.exists, "the tab bar is hidden in a game")
        keep(app, "sudoku-resumed-from-home")

        let back = app.buttons["Back"]
        XCTAssertTrue(back.waitForExistence(timeout: 3), "the back control")
        back.tap()
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 5), "the tab bar returns")
        XCTAssertTrue(tabBar.buttons["Home"].isSelected, "Back lands on Home")
        XCTAssertTrue(resumePiece(app).waitForExistence(timeout: 5), "the lead piece is there again")
    }

    /// 20-05: a Math Crossword left mid-puzzle leads Home and resumes in one
    /// tap, with no prompt, and the placed tile comes back.
    func testContinueResumesMathCrosswordWithoutPrompt() {
        let app = launch(["--start-tab", "library"])
        let math = app.buttons["Math Crossword"]
        XCTAssertTrue(math.waitForExistence(timeout: 30), "Library holds Math Crossword")
        math.tap()
        let easy = app.buttons.matching(NSPredicate(format: "label == 'Easy' OR label BEGINSWITH 'Easy,'")).firstMatch
        XCTAssertTrue(easy.waitForExistence(timeout: 5), "the Easy chip")
        easy.tap()
        // Start clean: a save left by another test may hold a conflicting
        // tile, and the hint then offers no "Fill it in".
        if app.buttons["New puzzle"].waitForExistence(timeout: 2) { app.buttons["New puzzle"].tap() }
        XCTAssertTrue(app.buttons["Show a Math Crossword hint"].waitForExistence(timeout: 30), "the puzzle is ready")
        app.buttons["Show a Math Crossword hint"].tap()
        if app.buttons["Show the numbers"].waitForExistence(timeout: 3) { app.buttons["Show the numbers"].tap() }
        XCTAssertTrue(app.buttons["Fill it in"].waitForExistence(timeout: 3))
        app.buttons["Fill it in"].tap()
        let undo = app.buttons["Undo last tile"]
        XCTAssertTrue(undo.isEnabled, "one tile is placed")

        app.buttons["Back"].tap()
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 5), "back at the tab root")
        tabBar.buttons["Home"].tap()
        let piece = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Resume Math Crossword")).firstMatch
        for _ in 0..<4 where !piece.waitForExistence(timeout: 5) { app.swipeUp() }
        XCTAssertTrue(piece.exists, "Home offers the Math Crossword just left")
        keep(app, "home-resume-math-crossword")

        piece.tap()
        Thread.sleep(forTimeInterval: 2)
        XCTAssertFalse(app.buttons["Continue"].exists, "no Resume puzzle? prompt")
        XCTAssertTrue(undo.waitForExistence(timeout: 5), "the Math Crossword board is showing")
        XCTAssertTrue(undo.isEnabled, "the placed tile came back")
        keep(app, "math-crossword-resumed-from-home")
    }

    func testLibraryChipWithSaveStillAsks() {
        let app = launch(["--screenshots"])
        let library = app.tabBars.firstMatch.buttons["Library"]
        XCTAssertTrue(library.waitForExistence(timeout: 30))
        library.tap()

        let sudoku = app.buttons["Sudoku"]
        XCTAssertTrue(sudoku.waitForExistence(timeout: 10), "Library holds Sudoku")
        keep(app, "library-tab")
        sudoku.tap()
        for choice in ["Free", "Easy"] {
            let button = app.buttons.matching(
                NSPredicate(format: "label == %@ OR label BEGINSWITH %@", choice, choice + ",")
            ).firstMatch
            XCTAssertTrue(button.waitForExistence(timeout: 3), choice)
            button.tap()
        }
        XCTAssertTrue(resumePrompt(app).waitForExistence(timeout: 5), "a saved mode still asks")
        keep(app, "library-chip-asks")
    }

    /// D-14: Video Mode and the profile menu sit at the top of both tabs,
    /// neither is a tab, and Settings opens from Home through the root's one
    /// sheet owner.
    func testBothTabsShowTheSameChrome() {
        let app = launch()
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 30), "a tab bar is shown")
        XCTAssertEqual(tabBar.buttons.count, 2, "exactly two tabs")
        XCTAssertFalse(tabBar.buttons["Video Mode"].exists, "Video Mode is not a tab")
        XCTAssertFalse(tabBar.buttons["Profile"].exists, "Profile is not a tab")

        for tab in ["Home", "Library"] {
            tabBar.buttons[tab].tap()
            let bar = app.navigationBars[tab]
            XCTAssertTrue(bar.waitForExistence(timeout: 10), "\(tab) is showing")
            XCTAssertTrue(bar.buttons["Profile"].exists, "Profile on \(tab)")
            XCTAssertTrue(bar.buttons["Video Mode"].exists, "Video Mode on \(tab)")
            keep(app, "chrome-\(tab.lowercased())")
        }

        tabBar.buttons["Home"].tap()
        app.navigationBars["Home"].buttons["Profile"].tap()
        let settings = app.buttons["Settings"]
        XCTAssertTrue(settings.waitForExistence(timeout: 3), "the profile menu offers Settings")
        settings.tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5), "Settings opens from Home")
        keep(app, "settings-from-home")
    }

    /// D-17: Upcoming is a quiet row below the last game tile, not a tile,
    /// and it opens the planned games in place.
    func testUpcomingIsARowAtTheBottomOfLibrary() {
        let app = launch(["--start-tab", "library"])
        let lastTile = app.buttons["Snake"]
        XCTAssertTrue(lastTile.waitForExistence(timeout: 30), "Library holds Snake, the last tile")
        XCTAssertFalse(app.buttons["Upcoming"].exists, "no game tile is labelled Upcoming")

        let row = app.buttons["Upcoming games"]
        XCTAssertTrue(row.exists, "the Upcoming row")
        XCTAssertGreaterThanOrEqual(row.frame.minY, lastTile.frame.maxY, "the row sits below the last tile")
        keep(app, "library-upcoming-closed")

        row.tap()
        XCTAssertTrue(app.buttons["Flow"].waitForExistence(timeout: 3), "the list opens in place")
        XCTAssertGreaterThan(app.buttons["Flow"].frame.minY, row.frame.minY, "the list is below the row")
        keep(app, "library-upcoming-open")

        row.tap()
        XCTAssertTrue(app.buttons["Flow"].waitForNonExistence(timeout: 3), "the list closes again")
    }
}
