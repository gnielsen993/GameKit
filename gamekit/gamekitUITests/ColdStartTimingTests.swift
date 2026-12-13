import XCTest

/// 20-14: times a cold launch of whatever build the test plan points at, to
/// its first game element, so builds can be compared in Release with the
/// same saves (vision §7, Phase 20 success criterion 6). Skipped unless
/// `GAMEKIT_COLD_START=1` (`TEST_RUNNER_GAMEKIT_COLD_START=1` on the
/// xcodebuild line).
///
/// The first game element is the first button whose label contains
/// "Sudoku" and is not a Discover piece: the drawer tile in v1.6 and before
/// Phase 20, the "Resume Sudoku" lead in Phase 20. A Discover piece ("Choose
/// a mode for Sudoku") is excluded because it can draw before the save scan
/// has run, which would hide the scan's cost. `testLaunchPerformance` stops
/// at the branded first frame and cannot see the scan at all.
@MainActor
final class ColdStartTimingTests: XCTestCase {

    static let runs = 7

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func testTimeToFirstGameElement() throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["GAMEKIT_COLD_START"] == "1",
                          "set GAMEKIT_COLD_START=1 to time a cold launch")
        let app = XCUIApplication()
        // `--returning-launch` is DEBUG-only; Release relies on the seeded
        // `hasSeenIntro`. Sync is off in every build through the defaults domain.
        app.launchArguments = ["--returning-launch", "-gamekit.cloudSyncEnabled", "NO"]
        let element = app.buttons.matching(NSPredicate(
            format: "label CONTAINS 'Sudoku' AND NOT (label BEGINSWITH 'Choose a mode')"
        )).firstMatch

        var times: [Int] = []
        var lines: [String] = []
        for run in 1...Self.runs {
            app.terminate()
            Thread.sleep(forTimeInterval: 1)
            let start = Date()
            app.launch()
            XCTAssertTrue(element.waitForExistence(timeout: 60), "run \(run): a Sudoku element appears")
            let ms = Int((Date().timeIntervalSince(start) * 1000).rounded())
            times.append(ms)
            let line = "coldstart run=\(run) ms=\(ms) label=\(element.label)"
            NSLog("%@", line)
            lines.append(line)
        }
        app.terminate()

        let median = times.sorted()[times.count / 2]
        let summary = "coldstart median ms=\(median)"
        NSLog("%@", summary)
        lines.append(summary)
        let attachment = XCTAttachment(string: lines.joined(separator: "\n"))
        attachment.name = "coldstart"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
