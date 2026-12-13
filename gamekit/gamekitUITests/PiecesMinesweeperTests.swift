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
