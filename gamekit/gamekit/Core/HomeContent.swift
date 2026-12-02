//
//  HomeContent.swift
//  gamekit
//
//  What Home shows, as a pure function of the saved-games snapshot (Phase
//  20). Home leads with one thing (DESIGN.md §0 rule 1, D-19): the newest
//  unfinished game that can be resumed, or a first game when there is none.
//  Continue then shows the next two saves, so the lead counts as one of the
//  newest three, and "See all" appears only when a fourth save exists
//  (D-20, research A2).
//
//  A save is offered only when its slot knows the route that resumes it, so
//  Home never shows a piece that cannot open its board. With nothing to
//  resume, the lead is a first game and there is no Continue section and no
//  placeholder (D-21). Stack and Snake have no save slots, so they never
//  appear here; Math Crossword does.
//
//  Foundation-only — no SwiftUI imports. Later plans extend this type with
//  Pinned and the suggestions.
//

import Foundation

enum HomeLead: Equatable {
    case resume(SavedFace)
    case featured(GameRoute)
}

struct HomeContent: Equatable {
    let lead: HomeLead
    /// The saves after the lead, newest first, at most `continueShown - 1`.
    let continueRest: [SavedFace]
    /// A save exists beyond the lead and Continue.
    let showsSeeAll: Bool

    /// The lead plus Continue's pieces: the newest three saves.
    static let continueShown = 3
    /// How many of the newest saves a rescan reads in full: one more than
    /// Home shows, which is what tells Home to offer "See all".
    static let continueReadLimit = 4

    /// The first game offered when nothing is saved: Minesweeper Easy, the
    /// sketch's choice (20-RESEARCH A15), shown to Gabe on device in 20-12.
    static let featuredRoute: GameRoute = .minesweeper(.easy)

    /// Home's content from the snapshot's newest saves, in the snapshot's
    /// order (newest first, ties by ascending key). Routeless saves are
    /// skipped everywhere.
    static func make(snapshot: SavedGamesSnapshot) -> HomeContent {
        let routed = snapshot.newest.filter { $0.route != nil }
        let lead = lead(from: routed)
        let rest = Array(routed.dropFirst().prefix(continueShown - 1))
        return HomeContent(
            lead: lead,
            continueRest: rest,
            showsSeeAll: routed.count > continueShown
        )
    }

    /// "Sudoku · Free · Easy"; the game's title when the route names no mode.
    static func title(for route: GameRoute) -> String {
        if let label = GameDescriptor.modeLabel(for: route) { return label }
        let titleKey = GameDescriptor.all.first(where: { $0.kind == route.kind })?.titleKey ?? ""
        return String(localized: String.LocalizationValue(titleKey))
    }

    /// The first save with a route, in the order given (newest first from
    /// the catalog); otherwise the featured first game.
    static func lead(from saves: [SavedFace]) -> HomeLead {
        if let saved = saves.first(where: { $0.route != nil }) {
            return .resume(saved)
        }
        return .featured(featuredRoute)
    }
}
