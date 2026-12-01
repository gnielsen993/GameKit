import XCTest

/// Phase 19.2-06: the DEBUG face look switch on the real drawer. Captures
/// the drawer in Color, Paper and Ink on Classic light and Dracula dark for
/// Gabe's look pick (plan 08), and drives the switch through Settings once
/// to show that closing Settings repaints the drawer. Debug builds only: the
/// switch does not exist in Release.
@MainActor
final class FaceLookCaptureTests: XCTestCase {

    static let looks = ["color", "paper", "ink"]
    static let presets: [(String, [String])] = [
        ("classic", ["-designkit.theme.preset", "classicMuted", "-designkit.theme.mode", "light"]),
        ("dracula", ["-designkit.theme.preset", "dracula", "-designkit.theme.mode", "dark"]),
    ]

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func launch(_ args: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--returning-launch", "-gamekit.cloudSyncEnabled", "NO", "--screenshots"] + args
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

    /// Six drawers: three looks on two presets, with the seeded saves. The
    /// look is passed in the argument domain, so nothing is stored.
    func testFaceLookMatrix() {
        for (preset, presetArgs) in Self.presets {
            for look in Self.looks {
                let app = launch(presetArgs + ["-gamekit.debug.faceLook", look])
                XCTAssertTrue(app.buttons["Sudoku"].waitForExistence(timeout: 10), "\(look) \(preset)")
                keep(app, "face-look-\(look)-\(preset)")
                app.terminate()
            }
        }
    }

    /// The switch as Gabe uses it: Profile, Settings, pick Paper, close, and
    /// the drawer is drawn in Paper. Ends back on Color so later runs start
    /// from the approved look.
    func testSettingsSwitchRepaintsTheDrawer() {
        let app = launch(Self.presets[0].1)
        XCTAssertTrue(app.buttons["Sudoku"].waitForExistence(timeout: 10))
        keep(app, "face-look-flow-before")

        pick("Paper", in: app)
        keep(app, "face-look-flow-settings-paper")
        closeSettings(app)
        XCTAssertTrue(app.buttons["Sudoku"].waitForExistence(timeout: 5))
        keep(app, "face-look-flow-drawer-paper")

        pick("Color", in: app)
        closeSettings(app)
        XCTAssertTrue(app.buttons["Sudoku"].waitForExistence(timeout: 5))
    }

    private func pick(_ title: String, in app: XCUIApplication) {
        app.buttons["Profile"].tap()
        let settings = app.buttons["Settings"]
        XCTAssertTrue(settings.waitForExistence(timeout: 3))
        settings.tap()
        let segment = app.buttons[title]
        var swipes = 0
        while !(segment.exists && segment.isHittable) && swipes < 6 {
            app.swipeUp()
            swipes += 1
        }
        XCTAssertTrue(segment.isHittable, "the \(title) segment is reachable in Settings")
        segment.tap()
        XCTAssertTrue(segment.isSelected, "\(title) is selected")
    }

    private func closeSettings(_ app: XCUIApplication) {
        let bar = app.navigationBars["Settings"]
        XCTAssertTrue(bar.waitForExistence(timeout: 3))
        // Drag the sheet down by its bar; a swipe on the bar alone does not
        // dismiss it.
        let grab = bar.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        grab.press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.98)))
        XCTAssertTrue(bar.waitForNonExistence(timeout: 5), "Settings closes")
    }
}
