import XCTest

/// The Phase 20.1 tracer: a real Home-to-board move and return path. It uses
/// the existing first-tap-safe board generation rather than a hidden fixture.
@MainActor
final class PiecesMinesweeperTests: XCTestCase {

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func testSafeRevealPieceAndReturnHome() {
        let app = launchMinesweeperFromHome()

        let revealed = revealFirstSafeCell(in: app)
        XCTAssertTrue(revealed.waitForExistence(timeout: 3),
                      "the first-tap-safe reveal lands on its destination immediately")
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "minesweeper-safe-reveal-and-return"
        attachment.lifetime = .keepAlways
        add(attachment)

        app.buttons["Back"].tap()
        let tabs = RootTabs(app)
        XCTAssertTrue(tabs.bar.waitForExistence(timeout: 5), "Back returns to the tab root")
        XCTAssertTrue(tabs.isSelected("Home"), "Home remains selected after the game journey")
    }

    /// CLAUDE.md §8.12: the hidden-cap treatment stays legible on the
    /// Classic baseline and three contrasting user-selectable presets.
    func testSafeRevealAcrossContrastingPresets() {
        for (preset, mode) in [
            ("classicMuted", "light"),
            ("dracula", "dark"),
            ("voltage", "dark"),
            ("lavender", "light")
        ] {
            let app = launchMinesweeperFromHome(arguments: [
                "-designkit.theme.preset", preset,
                "-designkit.theme.mode", mode
            ])
            XCTAssertTrue(revealFirstSafeCell(in: app).waitForExistence(timeout: 3), preset)

            let attachment = XCTAttachment(screenshot: app.screenshot())
            attachment.name = "minesweeper-safe-reveal-\(preset)"
            attachment.lifetime = .keepAlways
            add(attachment)
            app.terminate()
        }
    }

    /// The deterministic DEBUG seam exercises the terminal composition without
    /// teaching a production game how to fake a win. The primary and secondary
    /// pieces must stay inside the small-phone viewport and "View board" must
    /// be the only quiet, non-piece affordance.
    func testTerminalPiecesStayVisibleAndReturnHome() {
        let app = launchMinesweeperFromHome(arguments: ["--minesweeper-test-win"])
        let primary = app.buttons["minesweeper.endCard.primary"]
        let secondary = app.buttons["minesweeper.endCard.secondary"]
        let viewBoard = app.buttons["minesweeper.endCard.viewBoard"]

        XCTAssertTrue(primary.waitForExistence(timeout: 3), "win primary appears without a pre-roll")
        XCTAssertTrue(secondary.exists, "win has a Back piece")
        XCTAssertTrue(viewBoard.exists, "board inspection stays a quiet action")
        let window = app.windows.firstMatch.frame
        XCTAssertTrue(window.contains(primary.frame), "primary is not clipped")
        XCTAssertTrue(window.contains(secondary.frame), "secondary is not clipped")
        XCTAssertTrue(window.contains(viewBoard.frame), "View board is not clipped")

        viewBoard.tap()
        XCTAssertFalse(primary.exists, "View board dismisses only the terminal card")
        XCTAssertTrue(app.buttons["Back"].exists, "the ordinary game back action remains available")
        app.buttons["Back"].tap()
        XCTAssertTrue(RootTabs(app).bar.waitForExistence(timeout: 5), "Back returns to Home")
    }

    /// Flagging must remain neutral: a flag is a player commitment, never a
    /// correctness hint. The same cap is used before and after a first reveal.
    func testFlagPieceDoesNotRevealCorrectness() {
        let app = launchMinesweeperFromHome()
        _ = revealFirstSafeCell(in: app)

        let target = app.buttons.matching(NSPredicate(
            format: "label BEGINSWITH %@", "Unrevealed, row"
        )).firstMatch
        XCTAssertTrue(target.waitForExistence(timeout: 3))
        app.buttons["Toggle mode"].tap()
        XCTAssertEqual(app.buttons["Toggle mode"].value as? String, "Flag")
        target.tap()

        let flagged = app.buttons.matching(NSPredicate(
            format: "label BEGINSWITH %@", "Flagged, row"
        )).firstMatch
        XCTAssertTrue(flagged.waitForExistence(timeout: 2))
        XCTAssertFalse(flagged.label.localizedCaseInsensitiveContains("correct"))
        XCTAssertFalse(flagged.label.localizedCaseInsensitiveContains("mine"))
    }

    /// Compact Video Mode is the tightest pill placement on an iPhone SE.
    func testCompactModePillFitsInsideSmallPhoneViewport() {
        let app = launchMinesweeperFromHome(arguments: [
            "-gamekit.videoModeEnabled", "YES",
            "-gamekit.videoModeLocation", "smallBottomLeft"
        ])
        let pill = app.buttons["Toggle mode"]
        XCTAssertTrue(pill.waitForExistence(timeout: 5))
        let window = app.windows.firstMatch.frame
        XCTAssertTrue(window.contains(pill.frame), "compact mode pill stays fully inside the viewport")
        XCTAssertGreaterThan(pill.frame.minY, window.minY, "pill does not collide with top chrome")
        XCTAssertLessThan(pill.frame.maxY, window.maxY, "pill does not sit flush with or beyond the bottom edge")
    }

    private func launchMinesweeperFromHome(arguments: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [
            "--returning-launch",
            "--clear-saves",
            "--reset-pins",
            "-gamekit.cloudSyncEnabled", "NO"
        ] + arguments
        app.launch()

        let lead = app.buttons["Play Minesweeper · Easy"]
        XCTAssertTrue(lead.waitForExistence(timeout: 10), "Home leads with Easy Minesweeper")
        lead.tap()
        return app
    }

    private func revealFirstSafeCell(in app: XCUIApplication) -> XCUIElement {
        let unrevealed = app.buttons.matching(NSPredicate(
            format: "label BEGINSWITH %@", "Unrevealed, row"
        )).firstMatch
        XCTAssertTrue(unrevealed.waitForExistence(timeout: 5), "an untouched cell is available")
        unrevealed.tap()

        return app.buttons.matching(NSPredicate(
            format: "label BEGINSWITH %@", "Revealed,"
        )).firstMatch
    }
}
