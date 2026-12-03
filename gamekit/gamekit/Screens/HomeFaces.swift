//
//  HomeFaces.swift
//  gamekit
//
//  What Home's unsaved pieces wear (Phase 20, 20-10), after `GridFaces`.
//  Home owns one of these; its sections take the answers through the face
//  closures they already have (CLAUDE.md §8.2).
//
//  One game can sit on Home in more than one place (pinned whole and by
//  mode), so a piece is named by where it sits (`HomePieceID`), not by its
//  game, and each place takes its own turn.
//
//  The rules (D-04, D-05, success criterion 4):
//  - One face at a time on this tab. `FacePlayback` holds whose turn it is,
//    and only that face is ever off its opening.
//  - A saved face is never listed: it is the player's real position and
//    never shows moves they did not make. `order(for:)` lists only the
//    Featured lead, unsaved pins, suggestions and Best While Watching, in
//    on-screen order.
//  - Home's `facePlaybackLoop` ticks it only while the Home tab is selected,
//    nothing is pushed on Home's stack, Pinned is not in Edit, no sheet is
//    up, the app is active, and animations are on with Reduce Motion off.
//    Anywhere else `stop()` puts every face back on its opening.
//
//  Everything here runs on the main actor and every call is synchronous, so
//  a tick never lands between `setOrder`'s writes.
//

import SwiftUI

/// One piece on Home: the Featured lead, a pin, a suggestion or a Best While
/// Watching game.
nonisolated enum HomePieceID: Hashable, Sendable {
    case featured(GameKind)
    case pin(PinID)
    case suggestion(GameKind)
    case watching(GameKind)

    /// The game the piece shows; nil for a pin the app does not know.
    var kind: GameKind? {
        switch self {
        case .featured(let kind), .suggestion(let kind), .watching(let kind): return kind
        case .pin(let pin): return GameKind(rawValue: pin.gameKindRaw)
        }
    }

    /// Short name for the DEBUG probe ("suggestion.klondike",
    /// "pin.sudoku.easy.free").
    var shortName: String {
        switch self {
        case .featured(let kind): return "featured.\(kind.rawValue)"
        case .suggestion(let kind): return "suggestion.\(kind.rawValue)"
        case .watching(let kind): return "watching.\(kind.rawValue)"
        case .pin(let pin):
            return (["pin", pin.gameKindRaw] + (pin.modeRaw.map { [$0] } ?? [])).joined(separator: ".")
        }
    }
}

@Observable
@MainActor
final class HomeFaces {
    private(set) var playback = FacePlayback<HomePieceID>()
    /// True while the loop is ticking; false once it stops.
    private(set) var isPlaying = false
    /// Ticks received since this Home appeared; never reset, so a UI test
    /// can see that playback stalled.
    private(set) var tickCount = 0

    /// The pieces allowed to play, in on-screen order. Writes only what
    /// changed, so the same ids twice leave playback where it was.
    func setOrder(_ ids: [HomePieceID]) {
        let entries = ids.compactMap { id -> FacePlayback<HomePieceID>.Entry? in
            guard let kind = id.kind else { return nil }
            return FacePlayback<HomePieceID>.Entry(id: id, stepCount: kind.faceScript.steps.count)
        }
        if entries != playback.entries { playback.setEntries(entries) }
    }

    /// One move on the face whose turn it is.
    func tick() {
        playback.advance()
        tickCount += 1
        if !isPlaying { isPlaying = true }
    }

    /// Every face back on its opening.
    func stop() {
        var next = playback
        next.reset()
        if next != playback { playback = next }
        if isPlaying { isPlaying = false }
    }

    /// The opening of `kind` at this piece's frame: moved only while it is
    /// the active piece.
    func face(for id: HomePieceID, kind: GameKind) -> BoardFace {
        kind.faceScript.frame(after: playback.frameIndex(for: id))
    }

    /// The playing piece and the tick count, "suggestion.klondike|12", or
    /// "none|<count>" when nothing plays. Read by the DEBUG probe.
    var playingLabel: String {
        guard isPlaying, let id = playback.activeID else { return "none|\(tickCount)" }
        return "\(id.shortName)|\(tickCount)"
    }

    /// Home's unsaved pieces in on-screen order: the Featured lead, unsaved
    /// pins, suggestions, then Best While Watching. A resumed lead, a saved
    /// pin and Continue's saves are never listed (D-04).
    static func order(for content: HomeContent) -> [HomePieceID] {
        var ids: [HomePieceID] = []
        if case .featured(let route) = content.lead { ids.append(.featured(route.kind)) }
        ids += content.pinned.filter { $0.savedFace == nil }.map { .pin($0.pin) }
        ids += content.suggestions.map { .suggestion($0) }
        ids += content.watching.map { .watching($0) }
        return ids
    }
}

#if DEBUG
extension HomeFaces {
    /// Home's unsaved pieces in the on-screen order of `arrangement` (20-11).
    /// Each case spells out its own reading order, so moving a section in one
    /// arrangement moves its turn with it.
    static func order(for content: HomeContent, arrangement: HomeArrangement) -> [HomePieceID] {
        var featured: [HomePieceID] = []
        if case .featured(let route) = content.lead { featured = [.featured(route.kind)] }
        let pins: [HomePieceID] = content.pinned.filter { $0.savedFace == nil }.map { .pin($0.pin) }
        let suggestions: [HomePieceID] = content.suggestions.map { .suggestion($0) }
        let watching: [HomePieceID] = content.watching.map { .watching($0) }
        switch arrangement {
        case .stacked:
            return order(for: content)
        case .shelf:
            // The lead; Jump back in (Continue's saves never play, then
            // Pinned); Discover's one grid, suggestions before Best While Watching.
            return featured + pins + suggestions + watching
        case .pinsFirst:
            // The lead row (Continue's saves never play); Pinned; the shelves.
            return featured + pins + suggestions + watching
        }
    }
}
#endif
