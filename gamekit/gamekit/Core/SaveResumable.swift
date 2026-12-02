//
//  SaveResumable.swift
//  gamekit
//
//  Resume without asking (Phase 20, D-07). Every saving game reads its slot
//  into `pendingSaveState` and shows a Resume or New prompt while it is set;
//  the prompt's Continue action is `if let saved = pendingSaveState {
//  restoreState(saved) }` in all nine games.
//
//  `consumePendingSave(.resume)` runs exactly that action, called right after
//  the game's read in the same main-actor turn, so the prompt is never drawn.
//  `.ask` does nothing and the prompt shows as before (D-08). Discarding a
//  save stays the prompt's New action only: nothing here removes a slot.
//
//  A game conforms with a one-line extension in its own folder; both members
//  already exist with these names.
//

import Foundation

@MainActor
protocol SaveResumable: AnyObject {
    associatedtype Save
    var pendingSaveState: Save? { get }
    func restoreState(_ saved: Save)
}

extension SaveResumable {
    /// The resume prompt's Continue action when `entry` is `.resume`;
    /// nothing for `.ask`.
    func consumePendingSave(_ entry: SaveEntry) {
        guard entry == .resume else { return }
        if let saved = pendingSaveState {
            restoreState(saved)
        }
    }
}
