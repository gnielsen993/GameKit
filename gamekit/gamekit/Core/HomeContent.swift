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
//  Pinned (20-08, D-06, D-12): the player's pins in their own order, each a
//  piece with its own words: the game's name as the title, on one line, and
//  the mode or "All modes" above it (20-13). A mode pin launches its mode with entry
//  `.ask` (D-08). A whole-game pin of a game with modes opens that game's
//  panel. Stack and Snake have no modes, so their whole-game pin launches
//  the game. A pin the app no longer knows is skipped.
//
//  Pins hide while in progress (20-13, Gabe; supersedes 20-08's "In
//  progress" pin, call 3): a pin is hidden from Home while a save it would
//  open is offered, a mode pin for its mode's save, a whole-game pin for any
//  of its game's saves, so an unfinished game shows once, through the lead,
//  Continue or See all. `pinned` keeps every pin for Edit; `visiblePinned`
//  is what Home draws. Hiding never changes the pins.
//
//  Discover (20-10, D-21): below the player's own pieces, up to three
//  suggestions and up to four games that fit beside a video. Both come only
//  from the catalog's fixed order and its fixed `watchFriendly` mark, never
//  from play history, so the same snapshot and pins always give the same
//  sections (vision §4.4). A game with a save or a pin is never offered, and
//  no game is offered twice: suggestions skip the watch-friendly games and,
//  while it leads, the Featured game. Either section is empty, and Home
//  leaves it out, when nothing is left to offer.
//
//  Daily stays on its day (20-13, Gabe): a daily save is offered only on
//  its own day (`isOffered`). The snapshot applies the rule as it reads, so
//  an earlier day's Five Letter Daily never leads, never sits in Continue
//  or See all, and is never resumed from Home. Library still shows it, and
//  the game itself handles it as before.
//
//  Foundation-only — no SwiftUI imports.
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
    /// The pin's full name ("Sudoku · Free · Medium"), for VoiceOver and Edit.
    let title: String
    /// What the piece shows as its title: the game ("Sudoku"), one line
    /// (20-13, Gabe's fix 6). The mode goes in the caption.
    let name: String
    /// The line above the name: the mode ("Free · Medium") for a mode pin,
    /// "All modes" for a whole game with modes, nothing for Stack and Snake.
    let caption: String
    let accessibilityText: String
    let savedFace: BoardFace?
    let tap: PinTap
    /// A save this pin would open is in progress, so Home hides the pin
    /// outside Edit (20-13); the save shows through the lead, Continue or
    /// See all instead.
    var isHidden: Bool = false

    var id: PinID { pin }
}

struct HomeContent: Equatable {
    let lead: HomeLead
    /// The saves after the lead, newest first, at most `continueShown - 1`.
    let continueRest: [SavedFace]
    /// A save exists beyond the lead and Continue.
    let showsSeeAll: Bool
    /// The player's pins, in their order, unknown ones skipped, hidden ones
    /// included: what Edit lists.
    let pinned: [PinnedPiece]
    /// Games to try, in Library order: no save, no pin, not watch-friendly
    /// and not the Featured lead. At most `suggestionLimit`.
    let suggestions: [GameKind]
    /// Best While Watching, in Library order: the watch-friendly games with
    /// no save and no pin. At most `watchingLimit`.
    let watching: [GameKind]

    /// The pins Home shows outside Edit: those not hidden while in progress.
    /// Empty means Home draws no Pinned section.
    var visiblePinned: [PinnedPiece] { pinned.filter { !$0.isHidden } }

    /// The lead plus Continue's pieces: the newest three saves.
    static let continueShown = 3
    /// How many of the newest saves a rescan reads in full: one more than
    /// Home shows, which is what tells Home to offer "See all".
    static let continueReadLimit = 4
    /// How many games "Try something new" offers.
    static let suggestionLimit = 3
    /// How many games "Best while watching" offers.
    static let watchingLimit = 4

    /// The first game offered when nothing is saved (`GameDescriptor.featured`).
    static var featuredRoute: GameRoute { GameDescriptor.featured }

    /// Home's content from the snapshot's newest saves, in the snapshot's
    /// order (newest first, ties by ascending key). Routeless saves are
    /// skipped everywhere.
    static func make(snapshot: SavedGamesSnapshot, pins: [PinID] = []) -> HomeContent {
        let routed = snapshot.newest.filter { $0.route != nil }
        let lead = lead(from: routed, pins: pins)
        let rest = Array(routed.dropFirst().prefix(continueShown - 1))
        let found = discover(snapshot: snapshot, pins: pins, lead: lead)
        return HomeContent(
            lead: lead,
            continueRest: rest,
            showsSeeAll: routed.count > continueShown,
            pinned: pins.compactMap { piece(for: $0, snapshot: snapshot) },
            suggestions: found.suggestions,
            watching: found.watching
        )
    }

    /// Suggestions and Best While Watching, from the catalog order alone.
    static func discover(
        snapshot: SavedGamesSnapshot,
        pins: [PinID],
        lead: HomeLead
    ) -> (suggestions: [GameKind], watching: [GameKind]) {
        var taken = Set(snapshot.offeredByGame.keys).union(pins.compactMap(\.kind))
        if case .featured(let route) = lead { taken.insert(route.kind) }
        let open = GameDescriptor.all.filter { !taken.contains($0.kind) }
        let watching = open.filter(\.watchFriendly).prefix(watchingLimit).map(\.kind)
        let suggestions = open.filter { !$0.watchFriendly }.prefix(suggestionLimit).map(\.kind)
        return (Array(suggestions), Array(watching))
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
                pin: pin, kind: kind, title: title, name: gameTitle(kind),
                caption: modeName(for: route) ?? "",
                accessibilityText: String(localized: "Play \(title)"),
                savedFace: saved,
                tap: .launch(GameLaunch(route: route)),
                isHidden: saved != nil
            )
        }
        let title = gameTitle(kind)
        let saved = snapshot.offeredByGame[kind]?.face
        return PinnedPiece(
            pin: pin, kind: kind, title: title, name: title,
            caption: route == nil ? String(localized: "All modes") : "",
            accessibilityText: route == nil
                ? String(localized: "Choose a mode for \(title)")
                : String(localized: "Play \(title)"),
            savedFace: saved,
            tap: route.map { .launch(GameLaunch(route: $0)) } ?? .openPanel(kind),
            isHidden: saved != nil
        )
    }

    /// The game's display title ("Sudoku").
    static func gameTitle(_ kind: GameKind) -> String {
        let titleKey = GameDescriptor.all.first(where: { $0.kind == kind })?.titleKey ?? ""
        return String(localized: String.LocalizationValue(titleKey))
    }

    /// "Free · Easy" for `.sudoku(.easy, .free)`: the route's label without
    /// the game's title; nil when the route names no mode.
    static func modeName(for route: GameRoute) -> String? {
        guard let label = GameDescriptor.modeLabel(for: route) else { return nil }
        let parts = label.components(separatedBy: " · ").dropFirst()
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    /// "Sudoku · Free · Easy"; the game's title when the route names no mode.
    static func title(for route: GameRoute) -> String {
        if let label = GameDescriptor.modeLabel(for: route) { return label }
        return gameTitle(route.kind)
    }

    // MARK: - Daily stays on its day (20-13)

    /// Today as a daily puzzle's day, the way Five Letter names it
    /// ("yyyy-MM-dd" in the device's time zone).
    static func today(now: Date) -> String {
        FiveLetterViewModel.dailyPuzzleId(now: now)
    }

    /// Whether Home offers `saved`: a save tied to a day only on that day,
    /// every other save always. Gabe, 2026-12-06: an unfinished Daily from
    /// an earlier day is not carried over, because the product is moving
    /// toward streaks, a reward for playing that day. Home only leaves it
    /// out; the save stays exactly as it was (CLAUDE.md §1).
    static func isOffered(_ saved: SavedFace, today: String) -> Bool {
        saved.day.map { $0 == today } ?? true
    }

    /// The first save with a route, in the order given (newest first from
    /// the catalog). With no save, even a mode pin rules out its game.
    static func lead(from saves: [SavedFace], pins: [PinID] = []) -> HomeLead {
        if let saved = saves.first(where: { $0.route != nil }) {
            return .resume(saved)
        }
        let pinned = Set(pins.filter(\.isKnown).compactMap(\.kind))
        guard pinned.contains(featuredRoute.kind) else { return .featured(featuredRoute) }
        // Parents with modes have no direct route. Six pins leave a choice.
        let replacement = PinID.catalog.lazy.compactMap(\.route).first { !pinned.contains($0.kind) }
        return .featured(replacement ?? featuredRoute)
    }
}
