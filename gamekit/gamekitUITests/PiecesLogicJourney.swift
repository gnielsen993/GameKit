import XCTest

@MainActor
extension XCTestCase {
    func openLogicGame(_ game: String, choices: [String], args: [String] = [], fixture: Bool = true) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = [
            "--returning-launch", "--clear-saves", "--reset-pins",
            "-gamekit.debug.didDeployCloudKitSchemaOnce.v1", "YES",
            "-gamekit.cloudSyncEnabled", "NO"
        ] + (fixture ? ["--logic-board"] : []) + args
        app.launch()
        let tabs = RootTabs(app)
        XCTAssertTrue(tabs.bar.waitForExistence(timeout: 10))
        XCTAssertTrue(tabs.isSelected("Home"))
        tabs.button("Library").tap()
        XCTAssertTrue(app.buttons[game].waitForExistence(timeout: 5))
        app.buttons[game].tap()
        for choice in choices {
            let button = app.buttons.matching(NSPredicate(
                format: "label == %@ OR label BEGINSWITH %@", choice, choice + ","
            )).firstMatch
            if !button.waitForExistence(timeout: 2) || !button.isHittable {
                app.swipeUp()
            }
            XCTAssertTrue(button.waitForExistence(timeout: 5), choice)
            button.tap()
        }
        return app
    }

    func logicHome(_ app: XCUIApplication, game: String, resume: Bool = false) {
        app.buttons["Back"].tap()
        let tabs = RootTabs(app)
        XCTAssertTrue(tabs.bar.waitForExistence(timeout: 5))
        tabs.button("Home").tap()
        XCTAssertTrue(tabs.isSelected("Home"))
        let saved = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Resume " + game)).firstMatch
        if resume {
            XCTAssertTrue(saved.waitForExistence(timeout: 6))
            saved.tap()
        } else {
            XCTAssertFalse(saved.waitForExistence(timeout: 1))
        }
    }

    func logicCapture(_ app: XCUIApplication, name: String) {
        let image = XCTAttachment(screenshot: app.screenshot())
        image.name = name
        image.lifetime = .keepAlways
        add(image)
    }

    func logicMatrix(game: String, choices: [String], control: String,
                     inspect: ((XCUIApplication, String, [String]) -> Void)? = nil) {
        let presets = [("classicMuted", "light"), ("voltage", "dark"), ("dracula", "dark"), ("lavender", "light")]
        let variants = [[], ["-gamekit.videoModeEnabled", "YES", "-gamekit.videoModeLocation", "largeTop"],
                        ["-gamekit.videoModeEnabled", "YES", "-gamekit.videoModeLocation", "smallBottomRight"],
                        ["-gamekit.animationsEnabled", "<false/>", "-gamekit.hapticsEnabled", "<false/>",
                         "-gamekit.sfxEnabled", "NO", "-UIPreferredContentSizeCategoryName",
                         "UICTContentSizeCategoryAccessibilityXXXL"]]
        for ((preset, mode), variant) in zip(presets, variants) {
            let app = openLogicGame(game, choices: choices, args: [
                "-designkit.theme.preset", preset, "-designkit.theme.mode", mode
            ] + variant)
            let button = app.buttons[control].firstMatch
            XCTAssertTrue(button.waitForExistence(timeout: 5), preset)
            logicCapture(app, name: game + "-" + preset)
            XCTAssertTrue(button.isHittable && app.windows.firstMatch.frame.contains(button.frame), preset)
            inspect?(app, preset, variant)
            app.terminate()
        }
    }
}
