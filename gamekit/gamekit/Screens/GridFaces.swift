//
//  GridFaces.swift
//  gamekit
//
//  What each tile in the drawer grid wears (Phase 19.2). The drawer owns one
//  of these; the tiles take its answers as props (CLAUDE.md §8.2).
//
//  A tile shows its game's newest resumable save when there is one, and the
//  game's authored opening otherwise. That is this phase's reading of D-06
//  with D-01, and it lives in `tileFace(for:)` alone so it changes in one
//  place.
//
//  The saves come from the root's one snapshot (`SavedGames`, Phase 20):
//  Library hands each game's newest face to `apply(saved:)` whenever the
//  snapshot changes. Nothing here reads the save slots itself.
//
//  Unsaved faces take turns playing their script, one at a time (D-04,
//  D-05): `playback` holds whose turn it is, `facePlaybackLoop` ticks it.
//  Everything here runs on the main actor and `apply`, `tick` and `stop`
//  are synchronous, so a tick can never land between an apply's writes.
//

import SwiftUI

@Observable
@MainActor
final class GridFaces {
    private(set) var saved: [GameKind: BoardFace] = [:]
    private(set) var playback = FacePlayback<GameKind>()
    /// True while the loop is ticking; false once it stops.
    private(set) var isPlaying = false

    /// Take every game's newest saved face, and drop any game that now has
    /// a save from the playback rotation in the same call. Writes only what
    /// changed, so the same map twice leaves playback where it was.
    func apply(saved next: [GameKind: BoardFace]) {
        if next != saved { saved = next }
        let entries = FacePlayback<GameKind>.entries(
            order: GameDescriptor.all.map(\.kind),
            saved: Set(saved.keys),
            stepCounts: Self.stepCounts
        )
        if entries != playback.entries { playback.setEntries(entries) }
    }

    /// One move on the face whose turn it is.
    func tick() {
        playback.advance()
        if !isPlaying { isPlaying = true }
    }

    /// Every face back on its opening.
    func stop() {
        var next = playback
        next.reset()
        if next != playback { playback = next }
        if isPlaying { isPlaying = false }
    }

    /// The saved face when the game has one, else its opening at the
    /// playback's frame. Every game has a face, so every tile wears one.
    func tileFace(for kind: GameKind) -> TileFace {
        if let face = saved[kind] {
            return TileFace(face: face, isSaved: true)
        }
        let script = kind.faceScript
        return TileFace(face: script.frame(after: playback.frameIndex(for: kind)), isSaved: false)
    }

    /// The game playing now, for the DEBUG accessibility probe.
    var playingLabel: String {
        guard isPlaying, let kind = playback.activeID else { return "none" }
        return kind.rawValue
    }

    private static let stepCounts: [GameKind: Int] = Dictionary(
        uniqueKeysWithValues: GameKind.allCases.map { kind in
            (kind, kind.faceScript.steps.count)
        }
    )
}

private struct GridFacesPlayback: ViewModifier {
    let faces: GridFaces
    /// True only when the grid is on screen; playback runs only then.
    let isVisible: Bool

    func body(content: Content) -> some View {
        content
            .facePlaybackLoop(
                isVisible: isVisible,
                onTick: { faces.tick() },
                onStop: { faces.stop() }
            )
            #if DEBUG
            .overlay(alignment: .topLeading) { playingProbe }
            #endif
    }

    #if DEBUG
    /// A one-point, non-interactive element UI tests read to see which game
    /// is playing (its raw value) or `none`.
    private var playingProbe: some View {
        Color.clear
            .frame(width: 1, height: 1)
            .allowsHitTesting(false)
            .accessibilityElement()
            .accessibilityIdentifier("gridFaces.playing")
            .accessibilityLabel(Text(verbatim: faces.playingLabel))
    }
    #endif
}

extension View {
    /// Runs the drawer's one-at-a-time face playback while the grid is
    /// visible. The saved faces come from the root's rescans, not from here.
    func gridFaces(_ faces: GridFaces, isVisible: Bool) -> some View {
        modifier(GridFacesPlayback(faces: faces, isVisible: isVisible))
    }
}
