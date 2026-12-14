//
//  MinesweeperGameView+EndBanner.swift
//  gamekit
//
//  The terminal presentation shared by every layout. The old Video Mode
//  banner made end-state actions look unrelated to the in-game piece system;
//  this keeps the centered card consistent whether Video Mode is on or off.
//

import SwiftUI
import DesignKit

extension MinesweeperGameView {

    private var presentedLossContext: LossContext? {
        #if DEBUG
        if viewModel.testTerminalOutcome == .loss {
            return LossContext(minesHit: 1, safeCellsRemaining: 3)
        }
        #endif
        return viewModel.lossContext
    }

    @ViewBuilder
    func terminalPieceOverlay(outcome: GameOutcome) -> some View {
        if !bannerDismissed {
            ZStack {
                Rectangle()
                    .fill(theme.colors.background.opacity(0.85))
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                MinesweeperEndStateCard(
                    theme: theme,
                    outcome: outcome,
                    elapsed: viewModel.frozenElapsed,
                    lossContext: presentedLossContext,
                    record: viewModel.terminalRecord,
                    onPrimary: {
                        // Production transitions reset this through `.idle`.
                        // Dismiss explicitly too so the DEBUG-only presentation
                        // seam exercises the same immediate destination state.
                        endCardVisible = false
                        bannerDismissed = false
                        if outcome == .win {
                            viewModel.restart()
                        } else {
                            viewModel.retryCurrentBoard()
                        }
                    },
                    onBack: { dismiss() },
                    onChangeDifficulty: { showDifficultyPicker = true },
                    onDismiss: { bannerDismissed = true }
                )
            }
        }
    }
}
