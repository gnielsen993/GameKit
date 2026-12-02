import XCTest

/// 20-10: a Home with no saves and no pins leads with the Featured game,
/// then "Try something new" and "Best while watching". Saves are cleared
/// through Settings' Reset stats first, the one path that removes save slots,
/// so whatever earlier tests left behind does not change what Home offers.
extension PersonalHomeTests {

    /// Opens Settings from Home's profile menu, resets stats and closes the
    /// sheet, with the steps `MiniBoardFaceMatrixTests` uses.
    func resetStats(_ app: XCUIApplication) {
        let homeBar = app.navigationBars["Home"]
        XCTAssertTrue(homeBar.waitForExistence(timeout: 30), "Home is showing")
        homeBar.buttons["Profile"].tap()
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
        // Drag the sheet down by its top edge; a swipe on the bar scrolls the form.
        let top = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.09))
        top.press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.98)))
        let closed = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: settingsBar)
        wait(for: [closed], timeout: 5)
    }

    func discoverPiece(_ app: XCUIApplication, _ title: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Choose a mode for \(title)")).firstMatch
    }

    func testFirstVisitShowsFeaturedSuggestionsAndWatching() {
        let app = launch(["--reset-pins"])
        resetStats(app)

        // The caption "A good place to start" sits inside the lead's one
        // accessibility element; the label names the Featured game.
        let lead = app.buttons["Play Minesweeper · Easy"]
        XCTAssertTrue(lead.waitForExistence(timeout: 5), "the Featured game leads")
        XCTAssertFalse(app.staticTexts["Pinned"].exists, "no Pinned section")
        XCTAssertFalse(app.staticTexts["Continue"].exists, "no Continue section")

        let tryNew = app.staticTexts["Try something new"]
        let watching = app.staticTexts["Best while watching"]
        XCTAssertTrue(tryNew.exists, "the suggestions section")
        XCTAssertTrue(watching.exists, "the Best While Watching section")
        XCTAssertGreaterThan(tryNew.frame.minY, lead.frame.maxY, "suggestions sit below the lead")
        keep(app, "home-first-visit")

        for title in ["Math Crossword", "Solitaire", "Five Letter"] {
            let piece = app.buttons["Choose a mode for \(title)"]
            XCTAssertTrue(piece.exists, "suggested: \(title)")
            XCTAssertGreaterThan(piece.frame.minY, tryNew.frame.maxY, "\(title) is under Try something new")
            XCTAssertLessThan(piece.frame.minY, watching.frame.minY, "\(title) is above Best while watching")
        }
        for title in ["Merge", "Nonogram", "Sudoku", "FreeCell"] {
            let piece = app.buttons["Choose a mode for \(title), fits beside a video"]
            XCTAssertTrue(piece.exists, "watch-friendly: \(title)")
            XCTAssertGreaterThan(piece.frame.minY, watching.frame.maxY, "\(title) is under Best while watching")
        }
        XCTAssertFalse(discoverPiece(app, "Minesweeper").exists, "the Featured game is not offered twice")

        let nonogram = discoverPiece(app, "Nonogram")
        for _ in 0..<3 where !nonogram.isHittable { app.swipeUp() }
        nonogram.tap()
        let free = app.buttons.matching(NSPredicate(format: "label == 'Free' OR label BEGINSWITH 'Free,'")).firstMatch
        XCTAssertTrue(free.waitForExistence(timeout: 5), "Nonogram's panel opens as a sheet")
        keep(app, "home-first-visit-nonogram-panel")
    }

    // MARK: - Playback (20-10, D-04, D-05)

    /// The DEBUG probe HomeView adds: "<piece>|<ticks>", or "none|<ticks>".
    func homeProbe(_ app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any)["homeFaces.playing"]
    }

    func probeParts(_ label: String) -> (id: String, ticks: Int) {
        let parts = label.split(separator: "|", omittingEmptySubsequences: false)
        guard parts.count == 2, let ticks = Int(parts[1]) else { return ("", -1) }
        return (String(parts[0]), ticks)
    }

    func waitForProbe(_ probe: XCUIElement, timeout: TimeInterval, _ accept: (String, Int) -> Bool) -> (id: String, ticks: Int)? {
        let deadline = Date().addingTimeInterval(timeout)
        repeat {
            if probe.exists {
                let parts = probeParts(probe.label)
                if parts.ticks >= 0, accept(parts.id, parts.ticks) { return parts }
            }
            Thread.sleep(forTimeInterval: 0.25)
        } while Date() < deadline
        return nil
    }

    func testHomeFacesTakeTurnsAndStop() {
        let app = launch(["--reset-pins"])
        resetStats(app)
        let probe = homeProbe(app)
        XCTAssertTrue(probe.waitForExistence(timeout: 5), "the Home probe exists")

        let first = waitForProbe(probe, timeout: 6) { id, _ in id != "none" && !id.isEmpty }
        XCTAssertNotNil(first, "a Home face starts playing")
        guard let first else { return }
        keep(app, "home-playing-\(first.id)")
        let next = waitForProbe(probe, timeout: 8) { id, _ in id != first.id && id != "none" && !id.isEmpty }
        XCTAssertNotNil(next, "the turn passes from \(first.id) within 8 seconds")

        // Behind the Library tab, Home's faces stop. A tap here takes about
        // 2 s to return, so ticks can land while each tap is in flight; the
        // bound allows those and none in the `away` window. A loop that kept
        // running would show about `away / tick` more.
        let tabBar = app.tabBars.firstMatch
        let beforeTab = probeParts(probe.label).ticks
        let tabStart = Date()
        tabBar.buttons["Library"].tap()
        Thread.sleep(forTimeInterval: Self.away)
        tabBar.buttons["Home"].tap()
        XCTAssertTrue(probe.waitForExistence(timeout: 3))
        let afterTab = probeParts(probe.label).ticks
        let tabBound = Self.allowedTicks(since: tabStart)
        XCTAssertLessThanOrEqual(afterTab - beforeTab, tabBound, "no ticks while Library was selected (\(beforeTab) to \(afterTab))")

        // Behind a sheet, they stop too.
        let nonogram = discoverPiece(app, "Nonogram")
        for _ in 0..<3 where !nonogram.isHittable { app.swipeUp() }
        let beforeSheet = probeParts(probe.label).ticks
        let sheetStart = Date()
        nonogram.tap()
        let free = app.buttons.matching(NSPredicate(format: "label == 'Free' OR label BEGINSWITH 'Free,'")).firstMatch
        XCTAssertTrue(free.waitForExistence(timeout: 5), "Nonogram's panel is up")
        Thread.sleep(forTimeInterval: Self.away)
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.15)).tap()
        if !free.waitForNonExistence(timeout: 2) {
            let grabber = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.49))
            grabber.press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.98)))
        }
        XCTAssertTrue(free.waitForNonExistence(timeout: 5), "the panel closes")
        let afterSheet = probeParts(probe.label).ticks
        let sheetBound = Self.allowedTicks(since: sheetStart)
        XCTAssertLessThanOrEqual(afterSheet - beforeSheet, sheetBound, "no ticks behind the sheet (\(beforeSheet) to \(afterSheet))")
    }

    /// How long a test keeps Home hidden.
    static let away: TimeInterval = 6
    /// `FacePlaybackTiming.tick`, in seconds.
    static let tick: TimeInterval = 0.9

    /// Ticks that may land in the time since `start` outside the `away`
    /// window, plus one for a tick already due when Home was hidden.
    static func allowedTicks(since start: Date) -> Int {
        let outside = max(0, Date().timeIntervalSince(start) - away)
        return Int((outside / tick).rounded(.up)) + 1
    }

    func testHomeFacesHoldStillWithAnimationsOff() {
        let app = launch(["--reset-pins", "-gamekit.animationsEnabled", "<false/>"])
        resetStats(app)
        let probe = homeProbe(app)
        XCTAssertTrue(probe.waitForExistence(timeout: 5), "the Home probe exists")
        Thread.sleep(forTimeInterval: 4)
        XCTAssertEqual(probe.label, "none|0", "nothing plays with animations off")
    }

    /// The first-visit Home on Classic and Dracula, top and scrolled, kept
    /// for review (CLAUDE.md §8.12).
    func testFirstVisitLooksOnPresets() {
        for (preset, args) in Self.presets {
            let app = launch(["--reset-pins"] + args)
            resetStats(app)
            XCTAssertTrue(app.buttons["Play Minesweeper · Easy"].waitForExistence(timeout: 5), preset)
            keep(app, "home-first-visit-\(preset)")
            app.swipeUp()
            keep(app, "home-first-visit-\(preset)-scrolled")
            app.terminate()
        }
    }
}
