import XCTest

/// Phase 19.2 plan 07: the face look Gabe picked (Color) in front of every
/// condition the roadmap names. Classic light, Dracula dark and Voltage
/// light; the open strip; the largest text size; animations off and the
/// system Reduce Motion switch; and the DEBUG face gallery. Screenshots are
/// kept (`matrix-*`) for human review. Debug builds only: the gallery and
/// the playing probe do not exist in Release.
@MainActor
final class MiniBoardFaceMatrixTests: XCTestCase {

    static let gameTitles = MiniBoardFaceTests.gameTitles
    static let presets: [(String, [String])] = [
        ("classic", ["-designkit.theme.preset", "classicMuted", "-designkit.theme.mode", "light"]),
        ("dracula", ["-designkit.theme.preset", "dracula", "-designkit.theme.mode", "dark"]),
        ("voltage", ["-designkit.theme.preset", "voltage", "-designkit.theme.mode", "light"]),
    ]
    /// The five games `--screenshots` seeds a save for.
    static let seededTitles = ["Sudoku", "Minesweeper", "Merge", "Solitaire", "FreeCell"]
    static let openingKinds = [
        "mathCrossword", "minesweeper", "merge", "nonogram", "sudoku", "klondike",
        "freeCell", "fiveLetter", "wordGrid", "stack", "snake",
    ]

    private let xxxl = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
    private let animationsOff = ["-gamekit.animationsEnabled", "<false/>"]

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    // MARK: - Helpers

    func launch(_ args: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--returning-launch", "-gamekit.cloudSyncEnabled", "NO", "--start-tab", "library"] + args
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

    /// Every game tile exists, is hittable, lies inside the window and is a
    /// button named by its title. Scrolls up to four times to reach a tile.
    func assertEveryTileOnScreen(_ app: XCUIApplication, _ note: String) {
        let window = app.windows.firstMatch.frame
        for title in Self.gameTitles {
            let tile = app.buttons[title]
            XCTAssertTrue(tile.waitForExistence(timeout: 3), "\(note): \(title) exists")
            var swipes = 0
            while !(tile.isHittable && window.contains(tile.frame)) && swipes < 4 {
                app.swipeUp()
                swipes += 1
            }
            XCTAssertTrue(tile.isHittable, "\(note): \(title) is hittable")
            XCTAssertTrue(window.contains(tile.frame), "\(note): \(title) lies inside the window")
            XCTAssertEqual(tile.label, title, "\(note): \(title) is titled")
        }
    }

    func assertInProgress(_ app: XCUIApplication, _ note: String) {
        for title in Self.seededTitles {
            let tile = app.buttons[title]
            XCTAssertTrue(tile.waitForExistence(timeout: 5), "\(note): \(title)")
            let inProgress = expectation(for: NSPredicate(format: "value == %@", "In progress"), evaluatedWith: tile)
            wait(for: [inProgress], timeout: 5)
        }
    }

    func playingProbe(_ app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any)["gridFaces.playing"]
    }

    /// Four one-second samples of the playing probe, each "none".
    func assertNothingPlays(_ app: XCUIApplication, _ note: String) {
        let probe = playingProbe(app)
        XCTAssertTrue(probe.waitForExistence(timeout: 5), "\(note): the playing probe exists")
        for second in 1...4 {
            Thread.sleep(forTimeInterval: 1)
            XCTAssertEqual(probe.label, "none", "\(note): nothing plays at second \(second)")
        }
    }

    func openSettings(_ app: XCUIApplication) {
        app.buttons["Profile"].tap()
        let settings = app.buttons["Settings"]
        XCTAssertTrue(settings.waitForExistence(timeout: 3))
        settings.tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 3))
    }

    /// Swipes up until `element` is hittable, at most `limit` times.
    func scroll(_ app: XCUIApplication, to element: XCUIElement, limit: Int = 8) {
        var swipes = 0
        while !(element.exists && element.isHittable) && swipes < limit {
            app.swipeUp()
            swipes += 1
        }
    }

    // MARK: - Drawer

    /// Three launches: the locked look on three presets, with the seeded
    /// saves.
    func testLooksOnPresets() {
        for (preset, presetArgs) in Self.presets {
            let app = launch(["--screenshots"] + presetArgs)
            XCTAssertTrue(app.buttons["Sudoku"].waitForExistence(timeout: 10), preset)
            assertInProgress(app, preset)
            keep(app, "matrix-\(preset)")
            assertEveryTileOnScreen(app, preset)
            app.terminate()
        }
    }

    /// Sudoku expanded: the other tiles sit in the 44 pt strip.
    func testOpenStrip() {
        for (preset, presetArgs) in Self.presets.prefix(2) {
            let app = launch(["--screenshots"] + presetArgs)
            let sudoku = app.buttons["Sudoku"]
            XCTAssertTrue(sudoku.waitForExistence(timeout: 10), preset)
            sudoku.tap()
            let free = app.buttons.matching(
                NSPredicate(format: "label == %@ OR label BEGINSWITH %@", "Free", "Free,")
            ).firstMatch
            XCTAssertTrue(free.waitForExistence(timeout: 3), "\(preset): Sudoku expands")
            keep(app, "matrix-strip-\(preset)")
            XCTAssertTrue(app.buttons["Sudoku"].isHittable, "\(preset): Sudoku stays hittable")
            // Only ask an on-screen tile whether it is hittable: asking one
            // the strip has scrolled out of view raises instead of answering.
            let window = app.windows.firstMatch.frame
            let others = Self.gameTitles.filter { title in
                let tile = app.buttons[title]
                guard title != "Sudoku", tile.exists, !tile.frame.isEmpty, window.contains(tile.frame) else {
                    return false
                }
                return tile.isHittable
            }
            XCTAssertFalse(others.isEmpty, "\(preset): another game is hittable in the strip")
            app.terminate()
        }
    }

    /// Review WR-02: Merge selected, its seeded save on the 96 pt tile. The
    /// kept screenshot is for a human to confirm 16, 32 and 64 still read.
    func testMergeSelectedTile() {
        let app = launch(["--screenshots"] + Self.presets[0].1)
        let merge = app.buttons["Merge"]
        XCTAssertTrue(merge.waitForExistence(timeout: 10))
        merge.tap()
        Thread.sleep(forTimeInterval: 1)
        XCTAssertGreaterThanOrEqual(merge.frame.width, 95, "Merge sits on the 96 pt selected tile")
        keep(app, "matrix-merge-96")
    }

    func testLargestText() {
        let app = launch(["--screenshots"] + Self.presets[0].1 + xxxl)
        XCTAssertTrue(app.buttons["Sudoku"].waitForExistence(timeout: 10))
        keep(app, "matrix-xxxl")
        assertEveryTileOnScreen(app, "xxxl")
        keep(app, "matrix-xxxl-scrolled")
    }

    func testMotionOff() {
        let app = launch(["--screenshots"] + animationsOff)
        XCTAssertTrue(app.buttons["Sudoku"].waitForExistence(timeout: 10))
        assertNothingPlays(app, "animations off")
        keep(app, "matrix-motion-off")
    }

    /// Needs the system Reduce Motion switch on (set from outside with
    /// `simctl spawn <udid> defaults write com.apple.Accessibility
    /// ReduceMotionEnabled -bool true`); otherwise skipped.
    func testReduceMotion() throws {
        try XCTSkipUnless(UIAccessibility.isReduceMotionEnabled,
                          "Reduce Motion is off on this device; enable it to run this test")
        let app = launch(["--screenshots"])
        XCTAssertTrue(app.buttons["Sudoku"].waitForExistence(timeout: 10))
        assertNothingPlays(app, "Reduce Motion")
        keep(app, "matrix-reduce-motion")
    }

    /// Review WR-01: Reset all stats clears every save from inside the
    /// Settings sheet. Closing the sheet must reread the saves, so no tile
    /// still reads "In progress" from a save that no longer exists.
    func testResetStatsClearsSavedFaces() {
        let app = launch(["--screenshots"])
        XCTAssertTrue(app.buttons["Sudoku"].waitForExistence(timeout: 10))
        assertInProgress(app, "before reset")

        openSettings(app)
        let reset = app.buttons["Reset stats"]
        scroll(app, to: reset)
        XCTAssertTrue(reset.isHittable, "Reset stats is reachable in Settings")
        reset.tap()
        let confirm = app.buttons["Reset all stats"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 3))
        confirm.tap()

        // Drag the sheet down by its top edge. A swipe on the bar scrolls
        // the form instead, and the drawer's buttons stay in the hierarchy
        // under the sheet, so wait for the Settings bar itself to go.
        let settingsBar = app.navigationBars["Settings"]
        let top = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.09))
        top.press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.98)))
        let closed = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: settingsBar)
        wait(for: [closed], timeout: 5)

        for title in Self.seededTitles {
            let tile = app.buttons[title]
            let cleared = expectation(for: NSPredicate(format: "value != %@", "In progress"), evaluatedWith: tile)
            wait(for: [cleared], timeout: 5)
        }
        keep(app, "matrix-after-reset")
    }

    // MARK: - Settings and the gallery

    /// Profile, Settings, Face gallery: every opening and at least nine
    /// fixture saves have a row. Pages are kept as the test scrolls.
    func testGalleryShowsEveryGame() {
        walkGallery(Self.presets[0].1, prefix: "")
    }

    /// The same walk on Dracula dark, for the 78 pt faces on a dark preset
    /// (plan 09: suits, Merge values, Minesweeper counts, foundations).
    func testGalleryOnDracula() {
        walkGallery(Self.presets[1].1, prefix: "dracula-")
    }

    private func walkGallery(_ presetArgs: [String], prefix: String) {
        let app = launch(presetArgs)
        XCTAssertTrue(app.buttons["Sudoku"].waitForExistence(timeout: 10))
        openSettings(app)
        let link = app.buttons["Face gallery"]
        scroll(app, to: link)
        XCTAssertTrue(link.isHittable, "the Face gallery link is reachable in Settings")
        link.tap()
        XCTAssertTrue(app.navigationBars["Face gallery"].waitForExistence(timeout: 5))
        keep(app, "\(prefix)matrix-gallery-1")
        if app.descendants(matching: .any)["faceGallery.saves.empty"].exists {
            keep(app, "\(prefix)matrix-gallery-empty-saves")
        }

        var fixtures = Set<String>()
        var openings = Set<String>()
        var keptFixtures = false
        var keptOpenings = false
        let rows = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH 'faceGallery.'"))
        let window = app.windows.firstMatch.frame
        var page = 0
        while openings.count < Self.openingKinds.count && page < 100 {
            var onScreen = Set<String>()
            for element in rows.allElementsBoundByIndex {
                let id = element.identifier
                if id.hasPrefix("faceGallery.fixtures.") { fixtures.insert(id) }
                if id.hasPrefix("faceGallery.openings.") { openings.insert(id) }
                if element.frame.intersects(window) { onScreen.insert(id) }
            }
            // The page where each section's first row is on screen.
            if !keptFixtures && onScreen.contains(where: { $0.hasPrefix("faceGallery.fixtures.") }) {
                keep(app, "\(prefix)matrix-gallery-2")
                keptFixtures = true
            }
            if !keptOpenings && onScreen.contains(where: { $0.hasPrefix("faceGallery.openings.") }) {
                keep(app, "\(prefix)matrix-gallery-3")
                keptOpenings = true
            }
            keep(app, prefix + String(format: "gallery-page-%02d", page))
            app.swipeUp()
            page += 1
        }
        XCTAssertGreaterThanOrEqual(fixtures.count, 9, "at least nine fixture rows: \(fixtures.sorted())")
        for kind in Self.openingKinds {
            XCTAssertTrue(openings.contains("faceGallery.openings.\(kind)"), "an opening row for \(kind)")
        }
    }
}
