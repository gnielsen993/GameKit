// The board and result overlay are shared by ordinary play and large-bottom
// Video Mode. Other zones move controls around the picture-in-picture window.

import SwiftUI
import DesignKit

extension NonogramGameView {

    @ViewBuilder
    var existingLayout: some View {
        ZStack {
            theme.colors.background.ignoresSafeArea()

            VStack(spacing: theme.spacing.m) {
                if videoModeStore.isEnabled {
                    NonogramHeaderBar(
                        theme: theme,
                        sizeLabel: "\(viewModel.difficulty.size) × \(viewModel.difficulty.size)",
                        timerAnchor: viewModel.timerAnchor,
                        pausedElapsed: viewModel.pausedElapsed,
                        livesRemaining: viewModel.gameMode == .lives ? viewModel.livesRemaining : nil,
                        isPractice: isPractice
                    )
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                } else {
                    playHeader
                }

                if viewModel.currentPuzzle != nil {
                    nonogramBoard
                } else {
                    Spacer()
                    Text(String(localized: "No puzzles bundled yet"))
                        .font(.callout)
                        .foregroundStyle(theme.colors.textSecondary)
                    Spacer()
                }

                if videoModeStore.isEnabled {
                    NonogramModePill(
                        theme: theme,
                        mode: viewModel.interactionMode,
                        isInteractive: isInteractive,
                        onSelect: { viewModel.setInteractionMode($0) }
                    )
                    .padding(.top, theme.spacing.s)
                    .playOutcome(PlayOutcome.nonogram(viewModel.state), theme: theme, covered: endCardVisible && !bannerDismissed)
                } else {
                    playControls
                }
            }
            .padding(.bottom, videoModeStore.isEnabled ? theme.spacing.l : theme.spacing.m)

            confettiOverlay

            if isTerminal && endCardVisible {
                endStateOverlay
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
    }

    // MARK: - Small-zone layout (Phase 12.1, Plan 12.1-04)

    // Phase 12.1 small-zone layout views moved to
    // `NonogramGameView+SmallZone.swift` (Plan 12.1-06 redesign — split per
    // CLAUDE.md §8.5 ≤500-line cap):
    //   - `smallTopZoneLayout`   — Top L/R Small zones (compact row at bottom)
    //   - `smallBottomZoneLayout` — Bot L/R Small zones (HeaderBar + overlay)
    //   - `smallZonePuzzleBlock` / `smallZoneHeaderBar` — shared sub-views
    //   - `Self.pickerOverlayAlignment(for:)` — anchor → SwiftUI Alignment

    // MARK: - Toolbar items (shared button bodies)

    /// Back chevron — dismiss the NavigationStack push. Body byte-identical
    /// to the v1.1 chevron at the top-leading nav-bar slot.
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

    /// Restart icon — body byte-identical to the v1.1 restart button at the
    /// top-leading nav-bar slot.
    @ViewBuilder
    var restartButton: some View {
        Button {
            requestChange(.restart)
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

    // MARK: - Toolbar contents (off-path + Small-zone)

    /// v1.1 toolbar shape: Back + Restart at top-leading, NonogramToolbarMenu
    /// at top-trailing for the large bottom zone.
    @ToolbarContentBuilder
    var existingToolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) { backButton }
        ToolbarItem(placement: .topBarLeading) { restartButton }
        if settingsStore.assistsEnabled && isInteractive {
            ToolbarItem(placement: .topBarTrailing) {
                GameAssistToolbarButton(
                    theme: theme,
                    label: String(localized: "Show a Nonogram hint"),
                    action: { viewModel.requestTalkthrough() }
                )
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            NonogramToolbarMenu(
                theme: theme,
                currentDifficulty: viewModel.difficulty,
                currentGameMode: viewModel.gameMode,
                onSelectDifficulty: { requestChange(.size($0)) },
                onSelectGameMode: { requestChange(.mode($0)) },
                onTalkthrough: settingsStore.assistsEnabled && isInteractive
                    ? { viewModel.requestTalkthrough() }
                    : nil
            )
        }
    }

    /// D-02 Small-zone toolbar: same items, placements derived from
    /// VideoModeSlotRouter.anchors(for: videoModeStore.location).
    @ToolbarContentBuilder
    var smallZoneToolbarContent: some ToolbarContent {
        let anchors = VideoModeSlotRouter.anchors(for: videoModeStore.location)
        ToolbarItem(placement: Self.toolbarPlacement(for: anchors.back)) { backButton }
        ToolbarItem(placement: Self.toolbarPlacement(for: anchors.back)) { restartButton }
        if settingsStore.assistsEnabled && isInteractive {
            ToolbarItem(placement: Self.toolbarPlacement(for: anchors.settings)) {
                GameAssistToolbarButton(
                    theme: theme,
                    label: String(localized: "Show a Nonogram hint"),
                    action: { viewModel.requestTalkthrough() }
                )
            }
        }
        ToolbarItem(placement: Self.toolbarPlacement(for: anchors.settings)) {
            NonogramToolbarMenu(
                theme: theme,
                currentDifficulty: viewModel.difficulty,
                currentGameMode: viewModel.gameMode,
                onSelectDifficulty: { requestChange(.size($0)) },
                onSelectGameMode: { requestChange(.mode($0)) },
                onTalkthrough: settingsStore.assistsEnabled && isInteractive
                    ? { viewModel.requestTalkthrough() }
                    : nil
            )
        }
    }

    // MARK: - Anchor → ToolbarItemPlacement mapping

    /// Maps a VideoModeSlotRouter SlotAnchor to a SwiftUI ToolbarItemPlacement.
    /// Copied verbatim from MinesweeperGameView+VideoMode.toolbarPlacement(for:).
    static func toolbarPlacement(for anchor: SlotAnchor) -> ToolbarItemPlacement {
        switch anchor {
        case .topLeading:        return .topBarLeading
        case .topTrailing:       return .topBarTrailing
        case .bottomLeading,
             .bottomTrailing:    return .bottomBar
        case .inCompactRow,
             .hidden:            return .topBarLeading      // defensive
        }
    }

    // MARK: - Shared sub-views (consumed by existingLayout + largeZoneLayout)

    /// The board with all 4 sensoryFeedback modifiers preserved verbatim.
    /// Extracted so existingLayout + largeZoneLayout consume the same
    /// construction — D-NG-17 untouched-call-site contract.
    @ViewBuilder
    var nonogramBoard: some View {
        NonogramPlayfield(viewModel: viewModel, theme: theme, isInteractive: isInteractive)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, theme.spacing.m)
        .layoutPriority(1)
        .sensoryFeedback(
            .error,
            trigger: settingsStore.hapticsEnabled ? viewModel.wrongAttemptCount : 0
        )
        .sensoryFeedback(
            .impact(weight: .light, intensity: 0.7),
            trigger: settingsStore.hapticsEnabled ? viewModel.placeCount : 0
        )
        .sensoryFeedback(
            .selection,
            trigger: settingsStore.hapticsEnabled ? viewModel.markCount : 0
        )
        .sensoryFeedback(
            .impact(weight: .medium, intensity: 1.0),
            trigger: settingsStore.hapticsEnabled ? viewModel.lineCompletionCount : 0
        )
    }

    /// Confetti overlay — gated on `state == .won && animationsEnabled && !reduceMotion`.
    /// Preserved verbatim from v1.1; consumed by both existingLayout +
    /// largeZoneLayout so the win celebration plays in either path.
    @ViewBuilder
    var confettiOverlay: some View {
        if viewModel.state == .won && !endCardVisible
           && settingsStore.animationsEnabled
           && !reduceMotion {
            ConfettiView(theme: theme)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .transition(.opacity)
        }
    }

    // MARK: - Large-zone layout (D-NG-01)

    /// Large-zone branch view tree. HeaderBar + ModePill are NOT rendered
    /// (their roles migrated into the compact row); NonogramBoardView
    /// rendered between the reserved video band and the compact row. The
    /// compact row sits at the edge OPPOSITE the reserved video band:
    /// `.largeTop` → row at bottom; `.largeBottom` → row at top.
    @ViewBuilder
    var largeZoneLayout: some View {
        ZStack {
            theme.colors.background.ignoresSafeArea()

            VStack(spacing: theme.spacing.m) {
                if videoModeStore.location == .largeBottom {
                    compactRowComposed
                }

                if viewModel.currentPuzzle != nil {
                    nonogramBoard
                } else {
                    Spacer()
                    Text(String(localized: "No puzzles bundled yet"))
                        .font(.callout)
                        .foregroundStyle(theme.colors.textSecondary)
                    Spacer()
                }

                if videoModeStore.location == .largeTop {
                    compactRowComposed
                }
            }
            .padding(.bottom, theme.spacing.l)

            confettiOverlay

            if isTerminal && endCardVisible {
                endStateOverlay
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
    }

    // MARK: - Compact-row composition (D-NG-01 slot order)

    /// D-NG-01 single-slot Size↔Lives swap: in Free mode, slot 2 renders
    /// NonogramSizeChip(compact:true); in Lives mode, slot 2 renders
    /// NonogramLivesChip(compact:true). NOT a stacked composite (D-06
    /// stays superseded per CONTEXT line 54-55).
    ///
    /// `onSettings: nil` (D-NG-01) — no gear; Fill/Mark picker covers
    /// settings. Change-difficulty + Change-mode menus fold into the
    /// Restart button's overflow Menu unconditionally per the always-
    /// collapsed pattern from P11-04 round 1 polish.
    @ViewBuilder
    var compactRowComposed: some View {
        VideoCompactControlRow(
            theme: theme,
            onBack: { dismiss() },
            onSettings: nil      // D-NG-01 — Fill/Mark picker covers settings role
        ) {
            // Slot 2 — Size↔Lives single-slot swap per D-NG-01
            if viewModel.gameMode == .lives {
                NonogramLivesChip(
                    theme: theme,
                    remaining: viewModel.livesRemaining, isPractice: isPractice,
                    compact: true
                )
            } else {
                NonogramSizeChip(
                    theme: theme,
                    sizeLabel: "\(viewModel.difficulty.size) × \(viewModel.difficulty.size)",
                    compact: true
                )
            }
        } picker: {
            // Slot 3 — Fill/Mark mode pill (center-anchored via Spacer flanking
            // in VideoCompactControlRow)
            NonogramModePill(
                theme: theme,
                mode: viewModel.interactionMode,
                isInteractive: isInteractive,
                onSelect: { viewModel.setInteractionMode($0) },
                compact: true
            )
            .playOutcome(PlayOutcome.nonogram(viewModel.state), theme: theme, covered: endCardVisible && !bannerDismissed)
        } secondaryInfo: {
            // Slot 4+5 composite — VideoModeTimerChip + Restart-with-overflow-Menu.
            // TimerChip half gated on videoModeCompactness != .reducedTime
            // (mirror P11-04 D-18 reaction).
            HStack(spacing: theme.spacing.s) {
                if settingsStore.assistsEnabled && isInteractive {
                    GameAssistToolbarButton(
                        theme: theme,
                        label: String(localized: "Show a Nonogram hint"),
                        compact: true,
                        action: { viewModel.requestTalkthrough() }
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

    /// Restart button with primary-action Menu folding both Change-size
    /// (NonogramDifficulty.allCases) AND Change-mode (NonogramGameMode.allCases)
    /// per D-NG-01. Tap = restart; long-press / chevron = surface both menus.
    @ViewBuilder
    var restartWithOverflowMenu: some View {
        Menu {
            Section(String(localized: "Change size")) {
                ForEach(NonogramDifficulty.allCases, id: \.self) { d in
                    Button {
                        requestChange(.size(d))
                    } label: {
                        if d == viewModel.difficulty {
                            Label(difficultyLabel(d), systemImage: "checkmark")
                        } else {
                            Text(difficultyLabel(d))
                        }
                    }
                }
            }
            Section(String(localized: "Change mode")) {
                ForEach(NonogramGameMode.allCases, id: \.self) { m in
                    Button {
                        requestChange(.mode(m))
                    } label: {
                        if m == viewModel.gameMode {
                            Label(gameModeLabel(m), systemImage: "checkmark")
                        } else {
                            Text(gameModeLabel(m))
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
            requestChange(.restart)
        }
        .accessibilityLabel(Text(String(localized: "Restart game")))
    }

    /// Difficulty display name. Strings already in `Resources/Localizable.xcstrings`
    /// (consumed by NonogramGameView.difficultyDisplayName + NonogramToolbarMenu);
    /// duplicated here because those helpers are `private` to their host.
    private func difficultyLabel(_ d: NonogramDifficulty) -> String {
        switch d {
        case .tiny:   return String(localized: "Tiny  -  5 × 5")
        case .small:  return String(localized: "Small  -  10 × 10")
        case .medium: return String(localized: "Medium  -  15 × 15")
        case .large:  return String(localized: "Large  -  20 × 20")
        }
    }

    /// Game-mode display name. Matches the strings NonogramToolbarMenu uses
    /// (`"Free"` + `"Lives  -  3 strikes"` already in xcstrings) — no new
    /// localization keys introduced by this plan.
    private func gameModeLabel(_ m: NonogramGameMode) -> String {
        switch m {
        case .free:   return String(localized: "Free")
        case .lives:  return String(localized: "Lives  -  3 strikes")
        }
    }
}

// Keep the gesture state and board inputs out of the enclosing conditional
// toolbar layouts. Copying the fully expanded layout crashed on arm64 devices.
private struct NonogramPlayfield: View {
    let viewModel: NonogramViewModel
    let theme: Theme
    let isInteractive: Bool

    var body: some View {
        NonogramBoardView(
            board: viewModel.board,
            rowHints: viewModel.rowHints,
            columnHints: viewModel.columnHints,
            rowsCrossOff: viewModel.rowsCrossOff,
            columnsCrossOff: viewModel.columnsCrossOff,
            unsatisfiableRows: viewModel.unsatisfiableRows,
            unsatisfiableColumns: viewModel.unsatisfiableColumns,
            talkthroughFillHighlight: viewModel.talkthroughFillHighlight,
            talkthroughCrossHighlight: viewModel.talkthroughCrossHighlight,
            talkthroughRow: viewModel.talkthroughRow,
            talkthroughColumn: viewModel.talkthroughColumn,
            theme: theme,
            isInteractive: isInteractive,
            interactionMode: viewModel.interactionMode,
            wrongFlashIdx: viewModel.lastWrongAttemptIdx,
            feedback: viewModel.lineFeedback,
            completionCount: viewModel.lineCompletionCount,
            onTap: { row, col in viewModel.handleTap(at: row, col: col) },
            onSlide: { row, col, next in viewModel.setCell(at: row, col: col, to: next) }
        )
    }
}
