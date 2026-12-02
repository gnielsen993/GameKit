//
//  HomeContent.swift
//  gamekit
//
//  What Home shows, as a pure function of the saves it was handed (Phase
//  20). Home leads with one thing (DESIGN.md §0 rule 1, D-19): the newest
//  unfinished game that can be resumed, or a first game when there is none.
//
//  A save is offered only when its slot knows the route that resumes it, so
//  Home never shows a piece that cannot open its board. With nothing to
//  resume, the lead is a first game; there is no empty section (D-21).
//
//  Foundation-only — no SwiftUI imports. Later plans extend this type with
//  Continue, Pinned and the suggestions.
//

import Foundation

enum HomeLead: Equatable {
    case resume(SavedFace)
    case featured(GameRoute)
}

enum HomeContent {
    /// The first game offered when nothing is saved: Minesweeper Easy, the
    /// sketch's choice (20-RESEARCH A15), shown to Gabe on device in 20-12.
    static let featuredRoute: GameRoute = .minesweeper(.easy)

    /// The first save with a route, in the order given (newest first from
    /// the catalog); otherwise the featured first game.
    static func lead(from saves: [SavedFace]) -> HomeLead {
        if let saved = saves.first(where: { $0.route != nil }) {
            return .resume(saved)
        }
        return .featured(featuredRoute)
    }
}
