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

import SwiftUI

@Observable
@MainActor
final class GridFaces {
    private(set) var saved: [GameKind: BoardFace] = [:]

    var palette: FacePalette { FacePalette.current }

    /// Reread every game's newest saved face. The catalog only reads.
    func rescan(catalog: SaveSlotCatalog = SaveSlotCatalog()) {
        let next = catalog.newestFaceByGame().mapValues(\.face)
        if next != saved { saved = next }
    }

    /// The saved face when the game has one, else the opening, else nil
    /// (the game has no face yet and its tile shows the icon).
    func tileFace(for kind: GameKind) -> TileFace? {
        if let face = saved[kind] {
            return TileFace(face: face, isSaved: true)
        }
        if let script = kind.faceScript {
            return TileFace(face: script.frame(after: 0), isSaved: false)
        }
        return nil
    }
}

private struct GridFacesRefresh: ViewModifier {
    let faces: GridFaces
    let isAtRoot: Bool
    /// Accepted now; playback (one face at a time) reads it in Plan 02.
    let isVisible: Bool

    @Environment(\.scenePhase) private var scenePhase

    func body(content: Content) -> some View {
        content
            .task { faces.rescan() }
            .onChange(of: isAtRoot) { _, atRoot in
                if atRoot { faces.rescan() }
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { faces.rescan() }
            }
    }
}

extension View {
    /// Keeps the drawer's faces current: on first appearance, on returning to
    /// the root, and when the app becomes active.
    func gridFaces(_ faces: GridFaces, isAtRoot: Bool, isVisible: Bool) -> some View {
        modifier(GridFacesRefresh(faces: faces, isAtRoot: isAtRoot, isVisible: isVisible))
    }
}
