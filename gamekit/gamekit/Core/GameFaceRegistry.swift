//
//  GameFaceRegistry.swift
//  gamekit
//
//  Where each game's mini-board face is registered (Phase 19.2): its
//  authored opening script, and its save slots for the catalog. The script
//  lookup is an exhaustive switch with no default branch, so a new game
//  cannot be added to `GameKind` without a face (D-02, D-06).
//

import Foundation

extension GameKind {
    /// The game's authored opening and the moves that play it forward.
    var faceScript: FaceScript {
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
    /// Every registered save slot across the games: 32 keys from the nine
    /// games that save. Stack and Snake keep no save and have no slot.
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
