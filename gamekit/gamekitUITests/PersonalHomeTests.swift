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

        let back = app.buttons["Back to The Drawer"]
        XCTAssertTrue(back.waitForExistence(timeout: 3), "the back control")
        back.tap()
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 5), "the tab bar returns")
        XCTAssertTrue(tabBar.buttons["Home"].isSelected, "Back lands on Home")
        XCTAssertTrue(resumePiece(app).waitForExistence(timeout: 5), "the lead piece is there again")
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
}
