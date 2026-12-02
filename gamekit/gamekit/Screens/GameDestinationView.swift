//
//  GameDestinationView.swift
//  gamekit
//
//  The one place a launch resolves to its game view (Phase 20). Both tabs'
//  stacks register it through `gameDestinations()`, so the switch exists
//  once. Moved verbatim from the 1.6 drawer, with the ADR notes kept.
//
//  The tab bar is hidden while a game is open (D-14): every game layout and
//  every Video Mode zone assumes the full height. Applied once, outside the
//  switch, so no game file changes for it.
//
//  `launch.entry` reaches each saving game, so a Home Continue piece resumes
//  without the prompt (D-07). All nine saving games take it (20-01, 20-04,
//  20-05); Stack and Snake keep no save and take none.
//

import SwiftUI

struct GameDestinationView: View {
    let launch: GameLaunch

    var body: some View {
        destination
            .toolbar(.hidden, for: .tabBar)
    }

    @ViewBuilder
    private var destination: some View {
        switch launch.route {
        case .mathCrossword(let difficulty):
            MathCrosswordGameView(initialDifficulty: difficulty, entry: launch.entry)
                .videoModeAware(minBoardHeight: 480)
                .disableInteractivePop()
        case .minesweeper(let difficulty):
            MinesweeperGameView(initialDifficulty: difficulty, entry: launch.entry)
                .videoModeAware(minBoardHeight: 480)
                .disableInteractivePop()
        case .merge(let mode):
            MergeGameView(initialMode: mode, entry: launch.entry)
                .videoModeAware(minBoardHeight: 480)
                .disableInteractivePop()
        case .nonogram(let difficulty, let mode):
            NonogramGameView(initialDifficulty: difficulty, initialMode: mode, entry: launch.entry)
                .videoModeAware(minBoardHeight: 480)
                .disableInteractivePop()
        case .sudoku(let difficulty, let mode):
            SudokuGameView(initialDifficulty: difficulty, initialMode: mode, entry: launch.entry)
                .videoModeAware(minBoardHeight: 480)
                .disableInteractivePop()
        case .klondike(let difficulty):
            // Adopted 2026-07-09: SolitaireGameView has always branched on the
            // env store (its +VideoMode file predates this), but without the
            // modifier the large-zone band was never reserved — the PiP sat on
            // the tableau. Drag math is view-local (geo-derived card sizes +
            // the "solitaire-tableau" named space), so a band rescale is safe.
            SolitaireGameView(initialDifficulty: difficulty ?? .easy, entry: launch.entry)
                .videoModeAware(minBoardHeight: 480)
                .disableInteractivePop()
        case .freeCell(let mode):
            FreeCellGameView(initialMode: mode ?? .random(.easy), entry: launch.entry)
                .videoModeAware(minBoardHeight: 480)
                .disableInteractivePop()
        case .fiveLetter(let mode):
            FiveLetterGameView(initialMode: mode, entry: launch.entry)
                .videoModeAware(minBoardHeight: 480)
                .disableInteractivePop()
        case .wordGrid(let mode):
            WordGridGameView(initialMode: mode, entry: launch.entry)
                .videoModeAware(minBoardHeight: 480)
                .disableInteractivePop()
        // ADR ARCADE-08 amendments (15-VIDEO-MODE-ADR.md): Stack adopted 2026-07-02 —
        // its engine is pure normalized-coordinate and the canvas rescales per frame, so a
        // PiP reflow cannot desync state. Snake adopted 2026-07-09 — the old "pixel-derived
        // grid" rationale was stale (SnakeConfig fixes a logical 20×32 grid; the canvas
        // rescales per frame the same way). Klondike adopted 2026-07-09 (see .klondike case).
        case .stack:
            StackGameView()
                .videoModeAware(minBoardHeight: 480)
                .disableInteractivePop()
        case .snake:
            SnakeGameView()
                .videoModeAware(minBoardHeight: 480)
                .disableInteractivePop()
        }
    }
}

extension View {
    /// The one game-destination registration both tabs' stacks use.
    func gameDestinations() -> some View {
        navigationDestination(for: GameLaunch.self) { launch in
            GameDestinationView(launch: launch)
        }
    }
}
