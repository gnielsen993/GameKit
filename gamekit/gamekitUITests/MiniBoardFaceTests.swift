import XCTest

/// Phase 19.2: the mini-board face on the real drawer tile. A seeded Sudoku
/// save shows on Sudoku's tile (VoiceOver value "In progress") and the tile
/// still opens its game; every game tile is still a button named by its
/// title. Screenshots are kept for human review.
@MainActor
final class MiniBoardFaceTests: XCTestCase {

    static let gameTitles = [
        "Math Crossword", "Minesweeper", "Merge", "Nonogram", "Sudoku", "Solitaire",
        "FreeCell", "Five Letter", "Word Grid", "Stack", "Snake",
    ]

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func launch(_ args: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--returning-launch", "-gamekit.cloudSyncEnabled", "NO"] + args
        app.launch()
        return app
    }

    func keep(_ app: XCUIApplication, _ name: String) {
        Thread.sleep(forTimeInterval: 0.5)
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    func testSavedSudokuShowsInProgressOnItsTile() {
        // The seeder writes a Sudoku easy and free save.
        let app = launch(["--screenshots"])
        let tile = app.buttons["Sudoku"]
        XCTAssertTrue(tile.waitForExistence(timeout: 10))

        let inProgress = expectation(for: NSPredicate(format: "value == %@", "In progress"), evaluatedWith: tile)
        wait(for: [inProgress], timeout: 5)
        keep(app, "drawer-saved-sudoku")

        tile.tap()
        let free = app.buttons.matching(
            NSPredicate(format: "label == %@ OR label BEGINSWITH %@", "Free", "Free,")
        ).firstMatch
        XCTAssertTrue(free.waitForExistence(timeout: 3), "Sudoku's mode panel opens from its tile")
    }

    func testEveryGameTileIsAButtonNamedByItsTitle() {
        let app = launch([])
        XCTAssertTrue(app.buttons["Sudoku"].waitForExistence(timeout: 10))
        for title in Self.gameTitles + ["Upcoming games"] {
            XCTAssertTrue(app.buttons[title].exists, "a button labelled \(title)")
        }
    }
}
