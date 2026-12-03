import XCTest

/// Phase 20 plan 11: Home's DEBUG fixture states and arrangements. A
/// fixture state draws Home from its own suite and opens nothing; Library
/// keeps the real saves. Every arrangement is captured in every fixture
/// state on Classic and Dracula (`home-<arrangement>-<state>-<preset>-<page>`)
/// and at the largest text size, and every piece must be reachable and
/// inside the window. Screenshots are kept for human review; faces are held
/// still (animations off) so each page shows the layout, not a move.
/// Debug builds only: the fixture states and the arrangement switch do not
/// exist in Release.
@MainActor
final class HomeMatrixTests: XCTestCase {

    static let arrangements = ["stacked", "shelf", "pinsFirst"]
    static let states = ["firstVisit", "returning", "heavy"]
    static let presets = MiniBoardFaceMatrixTests.presets.prefix(2)
    private let xxxl = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]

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

    /// Launches one arrangement in one fixture state, faces held still.
    func launchHome(_ arrangement: String, _ state: String, _ extra: [String]) -> XCUIApplication {
        let app = launch(["-gamekit.debug.homeArrangement", arrangement,
                          "-gamekit.debug.homeFixtureState", state,
                          "-gamekit.animationsEnabled", "<false/>"] + extra)
        XCTAssertTrue(banner(app).waitForExistence(timeout: 30), "\(arrangement) \(state): Home in its fixture state")
        return app
    }

    /// Pages down Home in short, slow drags, keeping a screenshot of each
    /// page, and checks every piece (a button whose label begins Resume,
    /// Play or Choose a mode) is hittable once scrolled to and lies inside the
    /// window horizontally. A piece off the side of a sideways shelf is
    /// brought in by swiping along its row first; its hittability is asked
    /// only once some of it is on screen (iOS 18 fails the query for an
    /// element with no visible point).
    func sweep(_ app: XCUIApplication, _ name: String) {
        let window = app.windows.firstMatch.frame
        let pieces = app.buttons.matching(NSPredicate(
            format: "label BEGINSWITH 'Resume ' OR label BEGINSWITH 'Play ' OR label BEGINSWITH 'Choose a mode'"))
        var reached = Set<String>()
        var waiting = Set<String>()
        var previous = Data()
        for page in 1...24 {
            keep(app, page == 1 ? name : "\(name)-\(page)")
            for piece in pieces.allElementsBoundByIndex where piece.exists {
                let label = piece.label
                guard !reached.contains(label) else { continue }
                var frame = piece.frame
                guard frame.minY >= window.minY, frame.maxY <= window.maxY else {
                    waiting.insert(label)
                    continue
                }
                var rowSwipes = 0
                while (frame.minX < window.minX - 1 || frame.maxX > window.maxX + 1) && rowSwipes < 3 {
                    swipeRow(app, at: frame.midY, left: frame.maxX > window.maxX, window: window)
                    frame = piece.frame
                    rowSwipes += 1
                }
                if rowSwipes > 0 { keep(app, "\(name)-\(page)-shelf") }
                guard frame.intersects(window), piece.isHittable else {
                    waiting.insert(label)
                    continue
                }
                XCTAssertGreaterThanOrEqual(frame.minX, window.minX - 1, "\(name): \(label) inside the window")
                XCTAssertLessThanOrEqual(frame.maxX, window.maxX + 1, "\(name): \(label) inside the window")
                reached.insert(label)
            }
            let shot = app.screenshot().pngRepresentation
            if shot == previous { break }
            previous = shot
            let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.04, dy: 0.72))
            let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.04, dy: 0.36))
            start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.2)
            Thread.sleep(forTimeInterval: 0.4)
        }
        XCTAssertFalse(reached.isEmpty, "\(name): pieces were found")
        XCTAssertEqual(waiting.subtracting(reached), [], "\(name): every piece was reached")
    }

    /// One swipe along a sideways shelf at height `y`.
    func swipeRow(_ app: XCUIApplication, at y: CGFloat, left: Bool, window: CGRect) {
        let origin = app.coordinate(withNormalizedOffset: .zero)
        let from = origin.withOffset(CGVector(dx: window.width * (left ? 0.8 : 0.2), dy: y))
        let to = origin.withOffset(CGVector(dx: window.width * (left ? 0.2 : 0.8), dy: y))
        from.press(forDuration: 0.05, thenDragTo: to)
        Thread.sleep(forTimeInterval: 0.6)
    }

    // MARK: - Arrangements

    /// Each arrangement in each fixture state on Classic and Dracula.
    func testArrangementsAcrossStates() {
        for (preset, presetArgs) in Self.presets {
            for arrangement in Self.arrangements {
                for state in Self.states {
                    let app = launchHome(arrangement, state, presetArgs)
                    sweep(app, "home-\(arrangement)-\(state)-\(preset)")
                    app.terminate()
                }
            }
        }
    }

    /// Heavy, the fullest Home, in each arrangement at AX XXXL.
    func testLargestText() {
        let classic = MiniBoardFaceMatrixTests.presets[0].1
        for arrangement in Self.arrangements {
            let app = launchHome(arrangement, "heavy", classic + xxxl)
            sweep(app, "home-\(arrangement)-heavy-xxxl")
            app.terminate()
        }
    }

    // MARK: - The Settings switch

    /// Opens Settings, picks an arrangement and a data state, and closes it.
    func choose(_ app: XCUIApplication, arrangement: String, data: String) {
        app.navigationBars["Home"].buttons["Profile"].tap()
        let settings = app.buttons["Settings"]
        XCTAssertTrue(settings.waitForExistence(timeout: 3), "the profile menu offers Settings")
        settings.tap()
        let settingsBar = app.navigationBars["Settings"]
        XCTAssertTrue(settingsBar.waitForExistence(timeout: 5), "Settings opens")
        let arrangements = app.segmentedControls["settings.debug.homeArrangement"]
        for _ in 0..<10 where !(arrangements.exists && arrangements.isHittable) { app.swipeUp() }
        arrangements.buttons[arrangement].tap()
        let states = app.segmentedControls["settings.debug.homeFixtureState"]
        for _ in 0..<3 where !(states.exists && states.isHittable) { app.swipeUp() }
        states.buttons[data].tap()
        keep(app, "settings-home-\(arrangement)-\(data)")
        let top = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.09))
        top.press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.98)))
        let closed = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: settingsBar)
        wait(for: [closed], timeout: 5)
    }

    /// The DEBUG section switches Home when Settings closes, and switching
    /// back gives the real Home. Restores Stacked and Real, which it stores
    /// in the simulator's defaults.
    func testSettingsSwitchesHome() {
        let app = launch(["--reset-pins"])
        XCTAssertTrue(app.navigationBars["Home"].waitForExistence(timeout: 30), "Home is showing")
        choose(app, arrangement: "Shelf", data: "Heavy")
        XCTAssertTrue(banner(app).waitForExistence(timeout: 5), "the fixture banner after Settings closes")
        XCTAssertEqual(banner(app).label, "Fixture: Heavy. Taps do nothing.")
        XCTAssertTrue(app.staticTexts["Jump back in"].waitForExistence(timeout: 5), "the Shelf arrangement")
        keep(app, "settings-switched-shelf-heavy")

        choose(app, arrangement: "Stacked", data: "Real")
        let gone = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: banner(app))
        wait(for: [gone], timeout: 5)
        XCTAssertFalse(app.staticTexts["Jump back in"].exists, "back to Stacked")
        keep(app, "settings-switched-back")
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
