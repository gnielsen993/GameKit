import XCTest

/// The root's two tabs, Home and Library, on any device. iPhone draws them
/// as a tab bar; iPad (iPadOS 18 and later) draws the floating bar at the
/// top, which XCUI shows only as two buttons with no TabBar around them, so
/// there the Library tab button stands in for the bar (20-14).
@MainActor
struct RootTabs {
    let app: XCUIApplication

    init(_ app: XCUIApplication) { self.app = app }

    private static let identifiers = ["house", "square.grid.2x2"]

    private var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }

    /// Exists while the tabs are showing (hidden in a game).
    var bar: XCUIElement {
        isPad ? app.buttons["square.grid.2x2"] : app.tabBars.firstMatch
    }

    /// A tab by its label.
    func button(_ label: String) -> XCUIElement {
        guard isPad else { return app.tabBars.firstMatch.buttons[label] }
        return app.buttons.matching(
            NSPredicate(format: "label == %@ AND identifier IN %@", label, Self.identifiers)
        ).firstMatch
    }

    /// Whether the tab is selected. iPad's floating bar reports no selected
    /// trait to XCUI (probed 2026-12-08, iPad (A16)), so there the tab whose
    /// page is showing, by its navigation title, counts as selected.
    func isSelected(_ label: String) -> Bool {
        isPad ? app.navigationBars[label].exists : button(label).isSelected
    }

    /// How many tabs show. On iPad, the distinct labels of the buttons that
    /// carry a tab's symbol: iPadOS 27 lists each tab button twice in the
    /// accessibility tree, with the same frame (probed 2026-12-08).
    var count: Int {
        guard isPad else { return app.tabBars.firstMatch.buttons.count }
        let query = app.buttons.matching(NSPredicate(format: "identifier IN %@", Self.identifiers))
        return Set(query.allElementsBoundByIndex.map(\.label)).count
    }

    /// The edge content must stay clear of: the bar's top on iPhone; on
    /// iPad the bar is at the top, so the window's bottom.
    var contentBottom: CGFloat {
        isPad ? app.windows.firstMatch.frame.maxY : app.tabBars.firstMatch.frame.minY
    }
}
