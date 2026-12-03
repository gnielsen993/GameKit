import XCTest

/// Phase 20 plan 11: Home's DEBUG fixture states and arrangements. A
/// fixture state draws Home from its own suite and opens nothing; Library
/// keeps the real saves. Screenshots are kept (`home-*`) for human review.
/// Debug builds only: the fixture states and the arrangement switch do not
/// exist in Release.
@MainActor
final class HomeMatrixTests: XCTestCase {

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    // MARK: - Helpers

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

    func banner(_ app: XCUIApplication) -> XCUIElement {
        app.staticTexts["home.fixtureBanner"]
    }

    func pieces(_ app: XCUIApplication, _ prefix: String) -> XCUIElementQuery {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", prefix))
    }

    /// Clears the player's own saves through Settings, so Library has none.
    func resetRealStats(_ app: XCUIApplication) {
        app.navigationBars["Home"].buttons["Profile"].tap()
        let settings = app.buttons["Settings"]
        XCTAssertTrue(settings.waitForExistence(timeout: 3), "the profile menu offers Settings")
        settings.tap()
        let settingsBar = app.navigationBars["Settings"]
        XCTAssertTrue(settingsBar.waitForExistence(timeout: 5), "Settings opens")
        let reset = app.buttons["Reset stats"]
        for _ in 0..<8 where !(reset.exists && reset.isHittable) { app.swipeUp() }
        reset.tap()
        let confirm = app.buttons["Reset all stats"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 3), "the reset asks to confirm")
        confirm.tap()
        let top = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.09))
        top.press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.98)))
        let closed = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: settingsBar)
        wait(for: [closed], timeout: 5)
    }

    // MARK: - Fixture states

    /// Heavy: six pins and Continue from the fixture suite, the banner says
    /// taps do nothing, a tap opens nothing, and Library shows the player's
    /// own saves (none, after a reset), not the fixture's nine.
    func testHeavyFixtureOpensNothingAndLeavesLibraryReal() {
        let app = launch(["--reset-pins", "-gamekit.debug.homeFixtureState", "heavy"])
        XCTAssertTrue(app.navigationBars["Home"].waitForExistence(timeout: 30), "Home is showing")
        resetRealStats(app)

        let banner = banner(app)
        XCTAssertTrue(banner.waitForExistence(timeout: 5), "the fixture banner")
        XCTAssertEqual(banner.label, "Fixture: Heavy. Taps do nothing.")
        let lead = pieces(app, "Resume ").firstMatch
        XCTAssertTrue(lead.waitForExistence(timeout: 5), "the fixture's newest save leads")
        XCTAssertGreaterThanOrEqual(pieces(app, "Resume ").count, 3, "the lead and Continue")
        keep(app, "fixture-heavy-home")

        lead.tap()
        Thread.sleep(forTimeInterval: 1.5)
        XCTAssertTrue(app.tabBars.firstMatch.exists, "no game opened: the tab bar is still showing")
        XCTAssertTrue(banner.exists, "still on Home")

        let wholeGame = pieces(app, "Choose a mode for Word Grid").firstMatch
        for _ in 0..<6 where !(wholeGame.exists && wholeGame.isHittable) { app.swipeUp() }
        XCTAssertTrue(wholeGame.isHittable, "the whole-game pin")
        let pinCount = pieces(app, "Play ").count + pieces(app, "Choose a mode for ").count
        XCTAssertGreaterThanOrEqual(pinCount, 6, "six pins")
        keep(app, "fixture-heavy-pins")
        wholeGame.tap()
        Thread.sleep(forTimeInterval: 1.5)
        XCTAssertFalse(app.buttons["Pin game"].exists, "no mode panel was raised")
        XCTAssertFalse(app.buttons["Unpin game"].exists, "no mode panel was raised")

        app.tabBars.firstMatch.buttons["Library"].tap()
        let sudoku = app.buttons["Sudoku"]
        XCTAssertTrue(sudoku.waitForExistence(timeout: 5), "Library is showing")
        let inProgress = app.buttons.matching(NSPredicate(format: "value == %@", "In progress"))
        XCTAssertEqual(inProgress.count, 0, "Library reads the player's saves, which the reset cleared")
        keep(app, "fixture-heavy-library-real")
    }
}
