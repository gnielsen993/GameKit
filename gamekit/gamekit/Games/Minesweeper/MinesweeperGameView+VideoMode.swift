// Normal play uses the board's own header and controls. Video Mode keeps
// the compact and repositioned controls needed around the reserved zone.

import SwiftUI
import DesignKit

extension MinesweeperGameView {

    // Normal play and large-bottom video share the board and end choreography.
    @ViewBuilder
    var existingLayout: some View {
        ZStack {
            LinearGradient(
                colors: [theme.colors.accentPrimary.opacity(0.12), theme.colors.background],
                startPoint: .top, endPoint: .bottom
            )
            .background(theme.colors.background)
            .ignoresSafeArea()

            VStack(spacing: theme.spacing.m) {
                if videoModeStore.isEnabled {
                    MinesweeperHeaderBar(
                        theme: theme,
                        minesRemaining: viewModel.minesRemaining,
                        timerAnchor: viewModel.timerAnchor,
                        pausedElapsed: viewModel.pausedElapsed
                    )
                } else {
                    playHeader
                    Spacer(minLength: 0)
                }
                MinesweeperBoardView(
                    theme: theme,
                    board: viewModel.board,
                    gameState: viewModel.gameState,
                    hintSafeIndex: viewModel.hintSafeIndex,
                    hintEvidence: viewModel.hintEvidence,
                    hintInferredMines: viewModel.hintInferredMines,
                    phase: viewModel.phase,
                    hapticsEnabled: settingsStore.hapticsEnabled,
                    reduceMotion: reduceMotion || !settingsStore.animationsEnabled,
                    revealCount: viewModel.revealCount,
                    flagToggleCount: viewModel.flagToggleCount,
                    lossMinesRevealed: lossMinesRevealed,
                    lossWrongFlagsPopped: lossWrongFlagsPopped,
                    lossTripIdx: tripCellIndex,
                    onTap: { viewModel.handleTap(at: $0) },
                    onLongPress: { viewModel.handleLongPress(at: $0) }
                )
                .aspectRatio(CGFloat(viewModel.board.cols) / CGFloat(viewModel.board.rows), contentMode: .fit)
                .layoutPriority(1)
                // DESIGN.md §5 — board never bleeds to the screen edges.
                .padding(.horizontal, theme.spacing.m)
                // P5 D-03: 4-keyframe horizontal loss shake. Magnitude 8pt
                // locked by CONTEXT D-03 (animation amplitude, not layout
                // — exempt from FOUND-07 spacing-token rule). Reduce Motion
                // → trigger `false` so keyframes never fire.
                .keyframeAnimator(
                    initialValue: 0.0,
                    trigger: (reduceMotion || !settingsStore.animationsEnabled) ? false : viewModel.phase.isLossShake
                ) { content, value in
                    content.offset(x: value)
                } keyframes: { _ in
                    LinearKeyframe(8.0, duration: 0.1)
                    LinearKeyframe(-8.0, duration: 0.1)
                    LinearKeyframe(4.0, duration: 0.1)
                    LinearKeyframe(0.0, duration: 0.1)
                }

                if videoModeStore.isEnabled {
                    modeSelector(compact: false)
                        .playOutcome(boardOutcome, theme: theme, covered: endCardVisible && !bannerDismissed)
                } else {
                    Spacer(minLength: 0)
                    playControls
                        .playOutcome(boardOutcome, theme: theme, covered: endCardVisible && !bannerDismissed)
                }
            }

            // P5 D-02: full-board win sweep — success-tint wash via
            // .phaseAnimator. Sits ABOVE the board cells but BELOW the
            // end-state DKCard so the user can interact with Restart
            // without the wash blocking taps (.allowsHitTesting(false)
            // also enforces this). Reduce Motion → single phase [0.0]
            // emits no fade.
            Rectangle()
                .fill(theme.colors.success)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .phaseAnimator(
                    (reduceMotion || !settingsStore.animationsEnabled) ? [0.0] : [0.0, 0.25, 0.0],
                    trigger: viewModel.phase == .winSweep
                ) { content, alpha in
                    content.opacity(alpha)
                } animation: { _ in
                    .easeInOut(duration: theme.motion.slow)
                }

            // Confetti — fires on win for a beat before the end card lands.
            // Always rendered above the win-sweep wash and below the end card.
            // Driven by `showConfetti` which the win-orchestration Task flips.
            if showConfetti {
                ConfettiView(theme: theme)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .transition(.opacity)
            }

            // End-state overlay — gated on `endCardVisible` so the loss
            // cascade / win confetti finish their pre-roll first.
            if let outcome = terminalPresentationOutcome, endCardVisible {
                endStateOverlay(outcome: outcome)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
    }

    // MARK: - Toolbar items (shared button bodies)

    /// Back chevron — dismiss the NavigationStack push. Body byte-identical
    /// to the v1.0 chevron at the top-leading nav-bar slot.
    @ViewBuilder
    var backButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "chevron.backward")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(theme.colors.textPrimary)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Back"))
    }

    /// Restart icon — re-deal the current difficulty. Body byte-identical to
    /// the v1.0 restart button at the top-leading nav-bar slot.
    @ViewBuilder
    var restartButton: some View {
        Button {
            viewModel.requestDifficultyChange(viewModel.difficulty, restartCurrent: true)
        } label: {
            Image(systemName: "arrow.counterclockwise")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(theme.colors.textPrimary)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Restart game"))
    }

    // MARK: - Plan 11-04 — Large-zone layout (D-01/D-05/D-06/D-08/D-18)

    /// D-01/D-05/D-06/D-08/D-18 — Large-zone branch view tree. HeaderBar +
    /// ModePill are NOT rendered (D-01); they migrate into the compact row.
    /// The compact row sits at the edge OPPOSITE the reserved video band:
    /// `.largeTop` (band reserved at top) → row at bottom; `.largeBottom`
    /// (band reserved at bottom) → row at top. The `.videoModeAware` modifier
    /// already reserves the band via `.safeAreaInset(.top/.bottom)`; this
    /// view places the compact row at the OTHER edge via VStack ordering.
    ///
    /// Animation surfaces (win-sweep wash + confetti + end-state overlay)
    /// are preserved verbatim from `existingLayout` so Phase 5 D-02 / D-03
    /// behavior carries through unchanged.
    @ViewBuilder
    var largeZoneLayout: some View {
        ZStack {
            theme.colors.background
                .ignoresSafeArea()

            // Board column — VStack hugs the compact row to one edge and
            // lets the board fill the rest. `.largeTop` (band on top) → row
            // at bottom; `.largeBottom` (band on bottom) → row at top.
            VStack(spacing: theme.spacing.m) {
                if videoModeStore.location == .largeBottom {
                    compactRowComposed
                }

                // Board ZStack with Phase 5 D-03 loss-shake surface preserved
                // verbatim. HeaderBar + ModePill are NOT rendered here per
                // D-01 — the compact row hosts those roles.
                MinesweeperBoardView(
                    theme: theme,
                    board: viewModel.board,
                    gameState: viewModel.gameState,
                    hintSafeIndex: viewModel.hintSafeIndex,
                    hintEvidence: viewModel.hintEvidence,
                    hintInferredMines: viewModel.hintInferredMines,
                    phase: viewModel.phase,
                    hapticsEnabled: settingsStore.hapticsEnabled,
                    reduceMotion: reduceMotion || !settingsStore.animationsEnabled,
                    revealCount: viewModel.revealCount,
                    flagToggleCount: viewModel.flagToggleCount,
                    lossMinesRevealed: lossMinesRevealed,
                    lossWrongFlagsPopped: lossWrongFlagsPopped,
                    lossTripIdx: tripCellIndex,
                    onTap: { viewModel.handleTap(at: $0) },
                    onLongPress: { viewModel.handleLongPress(at: $0) }
                )
                // DESIGN.md §5 — board never bleeds to the screen edges.
                .padding(.horizontal, theme.spacing.m)
                .keyframeAnimator(
                    initialValue: 0.0,
                    trigger: (reduceMotion || !settingsStore.animationsEnabled) ? false : viewModel.phase.isLossShake
                ) { content, value in
                    content.offset(x: value)
                } keyframes: { _ in
                    LinearKeyframe(8.0, duration: 0.1)
                    LinearKeyframe(-8.0, duration: 0.1)
                    LinearKeyframe(4.0, duration: 0.1)
                    LinearKeyframe(0.0, duration: 0.1)
                }

                if videoModeStore.location == .largeTop {
                    compactRowComposed
                }
            }

            // P5 D-02 win-sweep wash — preserved verbatim from existingLayout.
            // Sits ABOVE the board cells but BELOW the end-state card so the
            // wash doesn't block taps (.allowsHitTesting(false) also enforces).
            Rectangle()
                .fill(theme.colors.success)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .phaseAnimator(
                    (reduceMotion || !settingsStore.animationsEnabled) ? [0.0] : [0.0, 0.25, 0.0],
                    trigger: viewModel.phase == .winSweep
                ) { content, alpha in
                    content.opacity(alpha)
                } animation: { _ in
                    .easeInOut(duration: theme.motion.slow)
                }

            // Confetti — fires on win for a beat before the end card lands.
            // Same gate as existingLayout (showConfetti @State on the host
            // struct, flipped by runWinChoreography in MinesweeperGameView).
            if showConfetti {
                ConfettiView(theme: theme)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .transition(.opacity)
            }

            // End-state overlay — same gate as existingLayout so the loss
            // cascade / win confetti finish their pre-roll first.
            if let outcome = terminalPresentationOutcome, endCardVisible {
                endStateOverlay(outcome: outcome)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
    }

    /// D-05/D-06/D-07/D-08/D-18 — the actual compact-row composition.
    /// User feedback 2026-05-13 (round 2) — see memory: feedback-video-mode-compact-row.
    ///
    /// Symmetric two-chip layout (Mines-left / pill-center / Time+Restart-right):
    ///   Back | MinesRemainingChip | <Spacer> ModePill <Spacer> | TimerChip · restartWithOverflowMenu
    ///
    /// Diverges from Phase 8 D-06 (stacked chip in slot 2): user feedback
    /// reported that the slot-2 VStack stack carried more vertical weight
    /// than the right-side restart button, throwing off the visual balance
    /// of the Reveal/Flag picker. Slot 2 is now a single MinesRemainingChip
    /// (no stack); slot 4+5 hosts TimerChip + restartWithOverflowMenu side
    /// by side. The ModePill (slot 3) anchors to the center via the
    /// Spacer-flanked picker slot landed in Commit 1 of this polish round.
    /// D-18 `.reducedTime` continues to drop the TimerChip half (now in
    /// secondaryInfo, not slot 2).
    ///
    /// Slot 6 (settings gear) stays DROPPED via `onSettings: nil` — the
    /// ModePill picker already covers the settings role. `secondaryInfo`
    /// unconditionally folds the difficulty menu into Restart per the
    /// prior polish pass (the `.collapsedSettings` threshold didn't fire
    /// reliably at the 12pt cell floor).
    @ViewBuilder
    var compactRowComposed: some View {
        VideoCompactControlRow(
            theme: theme,
            onBack: { dismiss() },
            onSettings: nil      // User feedback 2026-05-13 — gear redundant with ModePill
        ) {
            // Slot 2 — Mines remaining chip ALONE (no stack). The stacked
            // VStack(MinesRemaining + Timer) carried more vertical weight
            // than the right-side restart button and threw off the
            // Reveal/Flag pill's perceived center. Mines is the load-bearing
            // chip during play (per CONTEXT D-18 priority) — Time moves to
            // the right side so each side hosts one chip + one button.
            // User feedback 2026-05-13 (round 2) — see memory: feedback-video-mode-compact-row.
            MinesRemainingChip(
                theme: theme,
                minesRemaining: viewModel.minesRemaining,
                compact: true
            )
        } picker: {
            // Slot 3 — Reveal/Flag mode pill (D-05 slot 3). `compact: true`
            // shrinks the pill (smaller text + tighter padding + minHeight
            // dropped from 44pt to `theme.spacing.l`) and forces
            // `.lineLimit(1) + .minimumScaleFactor(0.7)` so both "Reveal"
            // and "Flag" labels render without truncating to "I" / "F" —
            // user feedback 2026-05-13 — see memory: feedback-video-mode-compact-row.
            // Center-anchored via Spacer flanking in VideoCompactControlRow
            // (Commit 1 of this polish round).
            MinesweeperModePill(
                theme: theme,
                mode: viewModel.interactionMode,
                onSelect: { viewModel.setInteractionMode($0) },
                compact: true
            )
            .playOutcome(boardOutcome, theme: theme, covered: endCardVisible && !bannerDismissed)
        } secondaryInfo: {
            // Slots 4+5 — Time chip + Restart-with-overflow-menu, side by
            // side. TimerChip migrated here from the prior slot-2 stack so
            // the row reads symmetrically (one chip + one button on each
            // side of the centered pill). D-18 `.reducedTime` drops the
            // TimerChip half (Mines remaining stays visible on the left).
            // restartWithOverflowMenu folds the difficulty menu into the
            // Restart button per the prior polish pass.
            // User feedback 2026-05-13 (round 2) — see memory: feedback-video-mode-compact-row.
            HStack(spacing: theme.spacing.s) {
                if settingsStore.assistsEnabled
                    && (viewModel.gameState == .idle || viewModel.gameState == .playing) {
                    GameAssistToolbarButton(
                        theme: theme,
                        label: String(localized: "Show a Minesweeper hint"),
                        compact: true,
                        action: { viewModel.requestHint() }
                    )
                }
                if videoModeCompactness != .reducedTime {
                    VideoModeTimerChip(
                        theme: theme,
                        timerAnchor: viewModel.timerAnchor,
                        pausedElapsed: viewModel.pausedElapsed,
                        compact: true
                    )
                }
                restartWithOverflowMenu
            }
        }
    }

    /// D-05 slot 5 — Restart button sized to match the compact row's
    /// backButton / settingsButton chrome (`theme.spacing.xl` square +
    /// `theme.radii.button` corner + `theme.colors.surface` background).
    /// Distinct from the toolbar `restartButton` shape (44×44 chevron
    /// styling) because the compact row uses a tighter visual rhythm.
    @ViewBuilder
    var compactRestartButton: some View {
        Button {
            viewModel.requestDifficultyChange(viewModel.difficulty, restartCurrent: true)
        } label: {
            Image(systemName: "arrow.counterclockwise")
                .foregroundStyle(theme.colors.textPrimary)
                .frame(width: theme.spacing.xl, height: theme.spacing.xl)
                .background(theme.colors.surface)
                .clipShape(RoundedRectangle(cornerRadius: theme.radii.button, style: .continuous))
        }
        .accessibilityLabel(Text(String(localized: "Restart game")))
    }

    /// D-18 `.collapsedSettings` — Settings (slot 4) folds into Restart
    /// (slot 5) as a primary-action Menu. Tap = restart (common case);
    /// long-press / chevron tap surfaces Change-difficulty. The menu list
    /// shows the current difficulty with a checkmark.
    @ViewBuilder
    var restartWithOverflowMenu: some View {
        Menu {
            Section(String(localized: "Change difficulty")) {
                ForEach(MinesweeperDifficulty.allCases, id: \.self) { difficulty in
                    Button {
                        viewModel.requestDifficultyChange(difficulty)
                    } label: {
                        if difficulty == viewModel.difficulty {
                            Label(difficultyDisplayName(difficulty), systemImage: "checkmark")
                        } else {
                            Text(difficultyDisplayName(difficulty))
                        }
                    }
                }
            }
        } label: {
            Image(systemName: "arrow.counterclockwise")
                .foregroundStyle(theme.colors.textPrimary)
                .frame(width: theme.spacing.xl, height: theme.spacing.xl)
                .background(theme.colors.surface)
                .clipShape(RoundedRectangle(cornerRadius: theme.radii.button, style: .continuous))
        } primaryAction: {
            viewModel.requestDifficultyChange(viewModel.difficulty, restartCurrent: true)
        }
        .accessibilityLabel(Text(String(localized: "Restart game")))
    }

}
