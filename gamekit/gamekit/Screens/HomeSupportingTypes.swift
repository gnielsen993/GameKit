//
//  HomeSupportingTypes.swift
//  gamekit
//
//  Small data shapes used by the Library's Upcoming row (LibraryUpcoming).
//  The Stats sheet request is RootSheet.stats in RootTabView.swift.
//

import Foundation

struct GameCard: Identifiable, Equatable {
    let id: String
    let title: String
    let symbol: String
    let isEnabled: Bool
}

// Upcoming games catalog. Entries here move to GameDescriptor.all when they
// graduate to playable. Order determines display order in the list.
let homeUpcomingGames: [GameCard] = [
    GameCard(id: "flow",          title: String(localized: "Flow"),           symbol: "scribble.variable",  isEnabled: false),
    GameCard(id: "patternMemory", title: String(localized: "Pattern Memory"), symbol: "rectangle.grid.2x2", isEnabled: false),
    GameCard(id: "chessPuzzles",  title: String(localized: "Chess Puzzles"),  symbol: "checkmark.shield",   isEnabled: false),
]
