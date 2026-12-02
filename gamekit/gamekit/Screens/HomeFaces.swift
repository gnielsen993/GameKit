//
//  HomeFaces.swift
//  gamekit
//
//  Home's pieces by identity (Phase 20). One game can sit on Home in more
//  than one place (pinned whole and by mode, or pinned and suggested on
//  another day), so a piece is named by where it sits, not by its game.
//

import SwiftUI

/// One piece on Home: the Featured lead, a pin, a suggestion or a Best While
/// Watching game.
enum HomePieceID: Hashable, Sendable {
    case featured(GameKind)
    case pin(PinID)
    case suggestion(GameKind)
    case watching(GameKind)
}
