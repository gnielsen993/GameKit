//
//  GameFaceRegistry.swift
//  gamekit
//
//  Where each game's mini-board face is registered (Phase 19.2): its
//  authored opening script, and its save slots for the catalog. Each game
//  task adds its line to both. The script lookup stays optional until every
//  game has one, then becomes exhaustive.
//

import Foundation

extension GameKind {
    /// The game's authored opening and the moves that play it forward, or
    /// nil while the game has no face yet (its tile shows the icon).
    var faceScript: FaceScript? {
        switch self {
        case .sudoku:
            return SudokuFace.script
        case .stack:
            return StackFace.script
        case .snake:
            return SnakeFace.script
        case .minesweeper:
            return MinesweeperFace.script
        case .merge:
            return MergeFace.script
        case .nonogram:
            return NonogramFace.script
        case .klondike:
            return SolitaireFace.script
        case .freeCell:
            return FreeCellFace.script
        case .fiveLetter:
            return FiveLetterFace.script
        case .wordGrid:
            return WordGridFace.script
        case .mathCrossword:
            return MathCrosswordFace.script
        }
    }
}

extension SaveSlotCatalog {
    /// Every registered save slot across the games.
    static var allDescriptors: [SaveSlotDescriptor] {
        SudokuFace.slots
            + MinesweeperFace.slots
            + MergeFace.slots
            + NonogramFace.slots
            + SolitaireFace.slots
            + FreeCellFace.slots
            + FiveLetterFace.slots
            + WordGridFace.slots
            + MathCrosswordFace.slots
    }
}
