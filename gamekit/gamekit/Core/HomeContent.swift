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
//  Pinned (20-08, D-06, D-11, D-12): the player's pins in their own order,
//  each a piece with its own words. A mode pin launches its mode with entry
//  `.ask`, so a saved mode still shows the game's prompt (D-08); it wears
//  that mode's saved board when there is one, and the same save may also
//  lead or sit in Continue (D-11). A whole-game pin of a game with modes
//  opens that game's panel; it wears the game's newest saved board, else
//  its opening (the Library tile's rule). Stack and Snake have no modes, so
//  their whole-game pin launches the game. A pin the app no longer knows is
//  skipped.
//
//  Foundation-only — no SwiftUI imports. Later plans extend this type with
//  the suggestions.
//

import Foundation

enum HomeLead: Equatable {
    case resume(SavedFace)
    case featured(GameRoute)
}

/// What a tap on a pin does.
enum PinTap: Equatable {
    case launch(GameLaunch)
    case openPanel(GameKind)
}

/// One pin on Home, as words and a tap. `savedFace` is the board it wears
/// when it shows a save; Home draws the opening otherwise.
struct PinnedPiece: Equatable, Identifiable {
    let pin: PinID
    let kind: GameKind
    let title: String
    let caption: String
    let accessibilityText: String
    let savedFace: BoardFace?
    let tap: PinTap

    var id: PinID { pin }
}

struct HomeContent: Equatable {
    let lead: HomeLead
    /// The saves after the lead, newest first, at most `continueShown - 1`.
    let continueRest: [SavedFace]
    /// A save exists beyond the lead and Continue.
    let showsSeeAll: Bool
    /// The player's pins, in their order, unknown ones skipped.
    let pinned: [PinnedPiece]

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
    static func make(snapshot: SavedGamesSnapshot, pins: [PinID] = []) -> HomeContent {
        let routed = snapshot.newest.filter { $0.route != nil }
        let lead = lead(from: routed)
        let rest = Array(routed.dropFirst().prefix(continueShown - 1))
        return HomeContent(
            lead: lead,
            continueRest: rest,
            showsSeeAll: routed.count > continueShown,
            pinned: pins.compactMap { piece(for: $0, snapshot: snapshot) }
        )
    }

    /// One pin as a piece, or nil when the app does not know it.
    static func piece(for pin: PinID, snapshot: SavedGamesSnapshot) -> PinnedPiece? {
        guard pin.isKnown, let kind = pin.kind else { return nil }
        let route = pin.route
        if !pin.isWholeGame {
            // A known mode pin always resolves to its chip's route.
            guard let route else { return nil }
            let title = title(for: route)
            let saved = snapshot.pinned[route]?.face
            return PinnedPiece(
                pin: pin, kind: kind, title: title,
                caption: saved == nil ? "" : String(localized: "In progress"),
                accessibilityText: String(localized: "Play \(title)"),
                savedFace: saved,
                tap: .launch(GameLaunch(route: route))
            )
        }
        let title = gameTitle(kind)
        let saved = snapshot.newestByGame[kind]?.face
        let caption: String
        if saved != nil {
            caption = String(localized: "In progress")
        } else {
            caption = route == nil ? String(localized: "All modes") : ""
        }
        return PinnedPiece(
            pin: pin, kind: kind, title: title,
            caption: caption,
            accessibilityText: route == nil
                ? String(localized: "Choose a mode for \(title)")
                : String(localized: "Play \(title)"),
            savedFace: saved,
            tap: route.map { .launch(GameLaunch(route: $0)) } ?? .openPanel(kind)
        )
    }

    /// The game's display title ("Sudoku").
    static func gameTitle(_ kind: GameKind) -> String {
        let titleKey = GameDescriptor.all.first(where: { $0.kind == kind })?.titleKey ?? ""
        return String(localized: String.LocalizationValue(titleKey))
    }

    /// "Sudoku · Free · Easy"; the game's title when the route names no mode.
    static func title(for route: GameRoute) -> String {
        if let label = GameDescriptor.modeLabel(for: route) { return label }
        return gameTitle(route.kind)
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
