//
//  GameRoute.swift
//  gamekit
//
//  Cross-game routing key. Each playable game ships a case here; both tabs
//  push it inside a `GameLaunch`, and `GameDestinationView` resolves the case
//  to its game view. Keeps per-game routing centralized so adding game #N
//  does not require new @State Bool flags or new navigationDestination
//  modifiers in either tab.
//
//  Each case carries an optional mode/difficulty (associated value) so the
//  Home drawer's mode chips can deep-link straight into a specific mode.
//  Passing `nil` falls back to the VM's last-played persistence (see each
//  VM init's `mode/difficulty ?? UserDefaults ?? sensible default` chain).
//
//  Hashable + Sendable so the case + payload can ride a `[GameLaunch]` path
//  on iOS 17+ NavigationStack. All associated value types are raw-string
//  enums that are already Hashable + Sendable.
//
//  Foundation-only — no SwiftUI imports. Routing destinations are resolved
//  in `GameDestinationView` (Screens/), the one switch both tabs register.
//

import Foundation

enum GameRoute: Hashable, Sendable {
    case minesweeper(MinesweeperDifficulty?)
    case merge(MergeMode?)
    case nonogram(NonogramDifficulty?, NonogramGameMode?)
    case sudoku(SudokuDifficulty?, SudokuGameMode?)
    case freeCell(FreeCellMode?)
    case klondike(SolitaireDifficulty?)
    case fiveLetter(FiveLetterMode?)
    case wordGrid(WordGridMode?)
    // Phase 15: plain cases — no associated value (D-09; modes: [], no mode chip deep-links here)
    case stack
    case snake
    case mathCrossword(String?)
}
