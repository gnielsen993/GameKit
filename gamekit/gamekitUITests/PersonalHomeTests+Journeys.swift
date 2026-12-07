import XCTest

/// 20-14: the journeys roadmap success criterion 6 names that no earlier
/// test covers: a fresh install, an upgrade from 1.6 with saves, a completed
/// board and a replaced board. Plus Home's faces under the system Reduce
/// Motion switch. The upgrade and Reduce Motion tests only run when the
/// device is set up for them; otherwise they skip.
extension PersonalHomeTests {

    /// The solution of the seeded `--screenshots` Sudoku (ScreenshotSeeder),
    /// row-major, so a test can finish the saved board for real.
    static let seededSudokuSolution =
        "534678912672195348198342567859761423426853791713924856961537284287419635345286179"

    /// A fresh install: the intro first, finished as a player would, then a
    /// first-visit Home on the Home tab with no Pinned and no Continue. The
    /// runner cannot uninstall the app between tests, so the first launch
    /// clears what earlier tests left (pins, stats and saves) and the second
    /// launch is the intro.
    func testFreshInstallOpensOnAFirstVisitHome() {
        let setup = launch(["--reset-pins"])
        resetStats(setup)
        setup.terminate()

        let app = XCUIApplication()
        app.launchArguments = ["--fresh-launch", "-gamekit.cloudSyncEnabled", "NO"]
        app.launch()
        XCTAssertTrue(app.staticTexts["Make it yours"].waitForExistence(timeout: 30), "the intro opens first")
        keep(app, "fresh-install-intro")
        let next = app.buttons["Continue to next step"]
        for _ in 0..<2 {
            XCTAssertTrue(next.waitForExistence(timeout: 5), "the intro's Continue")
            next.tap()
        }
        let done = app.buttons["Finish intro"]
        XCTAssertTrue(done.waitForExistence(timeout: 5), "the intro's last step")
        done.tap()

        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 10), "the tab bar after the intro")
        XCTAssertTrue(tabBar.buttons["Home"].isSelected, "the intro leaves on Home")
        // The caption "A good place to start" sits inside the lead's one
        // accessibility element; its label names the Featured game.
        XCTAssertTrue(app.buttons["Play Minesweeper · Easy"].waitForExistence(timeout: 5), "the Featured lead")
        XCTAssertFalse(app.staticTexts["Pinned"].exists, "no Pinned section")
        XCTAssertFalse(app.staticTexts["Continue"].exists, "no Continue section")
        XCTAssertTrue(app.staticTexts["Try something new"].exists, "the suggestions")
        XCTAssertTrue(app.staticTexts["Best while watching"].exists, "Best while watching")
        keep(app, "fresh-install-home")
    }

    /// A finished board leaves Continue. The seeded Sudoku is resumed from
    /// Home and completed cell by cell from its known solution, so the win
    /// goes through the real save path (the near-win fixture never touches
    /// saves, by design).
    func testCompletedBoardLeavesContinue() {
        let app = launch(["--screenshots"])
        let lead = resumePiece(app)
        XCTAssertTrue(lead.waitForExistence(timeout: 30), "Home leads with the seeded Sudoku")
        lead.tap()

        let solution = Array(Self.seededSudokuSolution)
        let empty = firstEmptyCell(app)
        XCTAssertTrue(empty.waitForExistence(timeout: 10), "the saved board has empty cells")
        var placed = 0
        while empty.exists, placed < 81 {
            guard let (row, column) = Self.rowAndColumn(empty.label) else {
                XCTFail("unreadable cell label: \(empty.label)")
                return
            }
            empty.tap()
            let digit = solution[(row - 1) * 9 + (column - 1)]
            let key = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Place \(digit),")).firstMatch
            XCTAssertTrue(key.waitForExistence(timeout: 3), "the pad key for \(digit)")
            key.tap()
            placed += 1
        }
        XCTAssertGreaterThan(placed, 0, "cells were placed")

        let back = app.buttons["sudoku.endCard.secondary"]
        XCTAssertTrue(back.waitForExistence(timeout: 10), "the win card after the last cell")
        keep(app, "completed-board-win-card")
        back.tap()

        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 5), "back at the tab root")
        tabBar.buttons["Home"].tap()
        XCTAssertTrue(resumeButton(app, "Solitaire").waitForExistence(timeout: 5), "Home shows the next save")
        let sudoku = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Resume Sudoku · Free · Easy"))
        XCTAssertEqual(sudoku.count, 0, "the finished Sudoku is not offered")
        keep(app, "completed-board-home")
    }

    /// A board replaced from the in-game prompt is never offered in its old
    /// position: Merge's seeded score of 3200 is gone.
    func testReplacedBoardIsNotOffered() {
        let app = launch(["--screenshots", "--start-tab", "library"])
        let merge = app.buttons["Merge"]
        XCTAssertTrue(merge.waitForExistence(timeout: 30), "Library holds Merge")
        merge.tap()
        let chip = app.buttons.matching(NSPredicate(format: "label == '2048' OR label BEGINSWITH '2048,'")).firstMatch
        XCTAssertTrue(chip.waitForExistence(timeout: 5), "the 2048 chip")
        chip.tap()
        XCTAssertTrue(app.descendants(matching: .any)["Resume game?"].waitForExistence(timeout: 5), "the saved board asks")
        let newGame = app.buttons["New Game"]
        XCTAssertTrue(newGame.exists, "the prompt offers a new game")
        newGame.tap()
        XCTAssertTrue(app.descendants(matching: .any)["Resume game?"].waitForNonExistence(timeout: 5))
        // One move, so the new board is a save of its own that Home can offer.
        let board = app.descendants(matching: .any)["Merge board"]
        XCTAssertTrue(board.waitForExistence(timeout: 5), "the new Merge board")
        board.swipeLeft()
        board.swipeDown()
        Thread.sleep(forTimeInterval: 1)

        app.buttons["Back"].tap()
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 5), "back at the tab root")
        tabBar.buttons["Home"].tap()
        XCTAssertTrue(app.navigationBars["Home"].waitForExistence(timeout: 5), "Home is showing")
        keep(app, "replaced-board-home")

        let piece = resumeButton(app, "Merge")
        // Merge may sit past Continue's first places; See all lists every save.
        if !piece.waitForExistence(timeout: 3), app.buttons["See all unfinished games"].exists {
            app.buttons["See all unfinished games"].tap()
            XCTAssertTrue(app.navigationBars["Unfinished games"].waitForExistence(timeout: 5), "the list is pushed")
            keep(app, "replaced-board-see-all")
        }
        if piece.waitForExistence(timeout: 3) {
            piece.tap()
            Thread.sleep(forTimeInterval: 2)
            XCTAssertFalse(app.descendants(matching: .any)["Resume game?"].exists, "no prompt")
            let score = app.descendants(matching: .any)
                .matching(NSPredicate(format: "label BEGINSWITH 'Score '")).firstMatch
            XCTAssertTrue(score.waitForExistence(timeout: 5), "the score readout")
            XCTAssertNotEqual(score.label, "Score 3200", "the seeded board is gone")
            keep(app, "replaced-board-resumed")
        }
    }

    /// Run after installing this build over a v1.6 build that was seeded
    /// with `--screenshots`. Skipped unless `GAMEKIT_UPGRADE_CHECK=1`
    /// (`TEST_RUNNER_GAMEKIT_UPGRADE_CHECK=1` on the xcodebuild line).
    func testUpgradeFrom16KeepsSaves() throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["GAMEKIT_UPGRADE_CHECK"] == "1",
                          "set GAMEKIT_UPGRADE_CHECK=1 after installing over a seeded v1.6 build")
        let app = launch()
        let lead = resumePiece(app)
        XCTAssertTrue(lead.waitForExistence(timeout: 30), "the 1.6 Sudoku save leads Home")
        XCTAssertTrue(resumeButton(app, "Solitaire").exists, "Continue shows the 1.6 Solitaire save")
        XCTAssertTrue(resumeButton(app, "FreeCell").exists, "Continue shows the 1.6 FreeCell save")
        XCTAssertFalse(app.staticTexts["Pinned"].exists, "an upgrade has no pins")
        keep(app, "upgrade-home")

        app.tabBars.firstMatch.buttons["Library"].tap()
        let tile = app.buttons["Sudoku"]
        XCTAssertTrue(tile.waitForExistence(timeout: 10), "Library holds Sudoku")
        XCTAssertEqual(tile.value as? String, "In progress", "the Sudoku tile shows the saved board")
        keep(app, "upgrade-library")
    }

    /// Needs the system Reduce Motion switch on (see
    /// `MiniBoardFaceMatrixTests.testReduceMotion`); otherwise skipped.
    func testHomeFacesHoldStillWithReduceMotion() throws {
        try XCTSkipUnless(UIAccessibility.isReduceMotionEnabled,
                          "Reduce Motion is off on this device; enable it to run this test")
        let app = launch(["--reset-pins"])
        resetStats(app)
        let probe = homeProbe(app)
        XCTAssertTrue(probe.waitForExistence(timeout: 5), "the Home probe exists")
        Thread.sleep(forTimeInterval: 4)
        XCTAssertEqual(probe.label, "none|0", "nothing plays with Reduce Motion on")
        keep(app, "home-reduce-motion")
    }

    /// "Empty, row 3, column 7" gives (3, 7), one-based.
    static func rowAndColumn(_ label: String) -> (Int, Int)? {
        let parts = label.components(separatedBy: ", ")
        guard let rowPart = parts.first(where: { $0.hasPrefix("row ") }),
              let columnPart = parts.first(where: { $0.hasPrefix("column ") }),
              let row = Int(rowPart.dropFirst(4)), let column = Int(columnPart.dropFirst(7)),
              (1...9).contains(row), (1...9).contains(column) else { return nil }
        return (row, column)
    }
}
