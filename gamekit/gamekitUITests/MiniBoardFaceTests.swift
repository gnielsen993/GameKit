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

    /// Classic light, Dracula dark, and Classic at the largest text size: the
    /// drawer closed (78 pt tiles) and with Sudoku expanded (96 pt selected,
    /// 44 pt strip), each with the seeded Sudoku save. Every game tile must be
    /// reachable, hittable and inside the window in the closed grid.
    func testDrawerFaceMatrix() {
        let xxxl = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        let runs: [(String, [String])] = [
            ("classic", ["-designkit.theme.preset", "classicMuted", "-designkit.theme.mode", "light"]),
            ("dracula", ["-designkit.theme.preset", "dracula", "-designkit.theme.mode", "dark"]),
            ("classic-xxxl", ["-designkit.theme.preset", "classicMuted", "-designkit.theme.mode", "light"] + xxxl),
        ]
        for (name, args) in runs {
            let app = launch(["--screenshots"] + args)
            let sudoku = app.buttons["Sudoku"]
            XCTAssertTrue(sudoku.waitForExistence(timeout: 10), name)
            let inProgress = expectation(for: NSPredicate(format: "value == %@", "In progress"), evaluatedWith: sudoku)
            wait(for: [inProgress], timeout: 5)
            keep(app, "face-matrix-\(name)-closed")

            let window = app.windows.firstMatch.frame
            for title in Self.gameTitles {
                let tile = app.buttons[title]
                XCTAssertTrue(tile.exists, "\(name): \(title) exists")
                var swipes = 0
                while !(tile.isHittable && window.contains(tile.frame)) && swipes < 4 {
                    app.swipeUp()
                    swipes += 1
                }
                XCTAssertTrue(tile.isHittable, "\(name): \(title) is hittable")
                XCTAssertTrue(window.contains(tile.frame), "\(name): \(title) lies inside the window")
            }
            if name == "classic-xxxl" { keep(app, "face-matrix-\(name)-closed-scrolled") }

            sudoku.tap()
            let free = app.buttons.matching(
                NSPredicate(format: "label == %@ OR label BEGINSWITH %@", "Free", "Free,")
            ).firstMatch
            XCTAssertTrue(free.waitForExistence(timeout: 3), "\(name): Sudoku expands")
            app.swipeDown()
            keep(app, "face-matrix-\(name)-open")

            // Expand another game so Sudoku's face sits in the 44 pt strip.
            app.buttons["Nonogram"].tap()
            XCTAssertTrue(app.buttons["Sudoku"].waitForExistence(timeout: 3), "\(name): Sudoku in the strip")
            keep(app, "face-matrix-\(name)-strip")
            app.terminate()
        }
    }

    /// The DEBUG probe GridFaces adds: the playing game's raw value, or none.
    func playingProbe(_ app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any)["gridFaces.playing"]
    }

    func waitForLabel(_ element: XCUIElement, timeout: TimeInterval, _ accept: (String) -> Bool) -> String? {
        let deadline = Date().addingTimeInterval(timeout)
        repeat {
            if element.exists, accept(element.label) { return element.label }
            Thread.sleep(forTimeInterval: 0.25)
        } while Date() < deadline
        return nil
    }

    func testOpeningFacesTakeTurns() {
        let app = launch([])
        XCTAssertTrue(app.buttons["Sudoku"].waitForExistence(timeout: 10))
        keep(app, "drawer-openings")
        let probe = playingProbe(app)
        XCTAssertTrue(probe.waitForExistence(timeout: 5), "the playing probe exists")

        let first = waitForLabel(probe, timeout: 6) { !$0.isEmpty && $0 != "none" }
        XCTAssertNotNil(first, "a face starts playing within 6 seconds")
        guard let first else { return }
        keep(app, "drawer-playing-\(first)")

        let next = waitForLabel(probe, timeout: 12) { $0 != first && $0 != "none" && !$0.isEmpty }
        XCTAssertNotNil(next, "the turn passes from \(first) to another game within 12 seconds")
    }

    func testFacesHoldStillWithAnimationsOff() {
        let app = launch(["-gamekit.animationsEnabled", "<false/>"])
        XCTAssertTrue(app.buttons["Sudoku"].waitForExistence(timeout: 10))
        let probe = playingProbe(app)
        XCTAssertTrue(probe.waitForExistence(timeout: 5), "the playing probe exists")
        for second in 1...4 {
            Thread.sleep(forTimeInterval: 1)
            XCTAssertEqual(probe.label, "none", "nothing plays at second \(second)")
        }
    }

    func testEveryGameTileIsAButtonNamedByItsTitle() {
        let app = launch([])
        XCTAssertTrue(app.buttons["Sudoku"].waitForExistence(timeout: 10))
        for title in Self.gameTitles + ["Upcoming games"] {
            XCTAssertTrue(app.buttons[title].exists, "a button labelled \(title)")
        }
    }
}
