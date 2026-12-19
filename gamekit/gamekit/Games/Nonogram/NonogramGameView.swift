// Ordinary play uses the integrated header and controls. Video Mode keeps
// navigation and actions clear of the selected picture-in-picture zone.

import SwiftUI
import SwiftData
import DesignKit

struct NonogramGameView: View {
    @State var viewModel: NonogramViewModel
    @EnvironmentObject private var themeManager: ThemeManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.modelContext) private var modelContext
    @Environment(\.settingsStore) var settingsStore
    @Environment(\.dismiss) var dismiss
    @State private var didInjectStats = false
    @State var showGameSettings = false
    @State var showDifficultyPicker = false               // internal so banner extension can write
    @State var bannerDismissed = false                    // P13 "View board" toggle

    /// `.resume` when Home's Continue piece opened this board (D-07).
    private let entry: SaveEntry

    init(initialDifficulty: NonogramDifficulty? = nil, initialMode: NonogramGameMode? = nil, entry: SaveEntry = .ask) {
        _viewModel = State(initialValue: NonogramViewModel(difficulty: initialDifficulty, mode: initialMode))
        self.entry = entry
    }
    /// Gates the end-state card so the player gets a beat to admire the
    /// completed picture before the overlay covers it. Flipped true by a
    /// Task that runs on `state == .won`.
    @State var pendingChange: PuzzleChange?
    @State var endCardVisible = false
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    // P12 D-NG-01 (Plan 12-04) + P12.1 D-04 (Plan 12.1-04): three-way layout
    // branch on Video Mode state.
    // Ordinary play uses an integrated header and footer.
    // - .isEnabled true + location.isLarge → compactRowComposed swap (D-NG-01).
    // - .isEnabled true + small zone → `smallZoneLayout` (Phase 12.1, Plan
    //   12.1-04) — chips/picker reposition away from PiP overlay corners +
    //   repositioned toolbar (D-NG-02 + CONTEXT D-04).
    @Environment(\.videoModeStore) var videoModeStore
    @Environment(\.videoModeCompactness) var videoModeCompactness

    var theme: Theme { themeManager.theme(using: colorScheme) }

    private var playPaused: Bool {
        showGameSettings || viewModel.isTalkthroughCardVisible || viewModel.pendingSaveState != nil || pendingChange != nil
    }

    var isInteractive: Bool {
        viewModel.state == .idle || viewModel.state == .playing || viewModel.state == .practiceAfterLoss
    }

    var isPractice: Bool {
        viewModel.state == .practiceAfterLoss || viewModel.state == .practiceComplete
    }

    var isTerminal: Bool {
        viewModel.state == .won || viewModel.state == .gameOver || viewModel.state == .practiceComplete
    }

    var body: some View {
        Group {
            if !videoModeStore.isEnabled {
                existingLayout
                    .toolbar(.hidden, for: .navigationBar)
            } else if videoModeStore.location == .largeTop {
                largeZoneLayout
                    .toolbar(.hidden, for: .navigationBar)
            } else if videoModeStore.location == .largeBottom {
                // Only the bottom band is occupied, leaving the toolbar available.
                existingLayout
                    .toolbar { existingToolbarContent }
            } else if videoModeStore.location.isTopSmall {
                // Phase 12.1, Plan 12.1-06 round 2 — Top L/R Small zones use
                // v1.1 existingLayout shape (compact). Toolbar reposition
                // applies — back + difficulty menu live there.
                smallTopZoneLayout
                    .toolbar { smallZoneToolbarContent }
            } else {
                // Phase 12.1, Plan 12.1-06 round 2 — Bot L/R Small zones use
                // HeaderBar (compact) top → Board → HStack picker row at the
                // bottom, ModePill slid to the side opposite covered PiP.
                smallBottomZoneLayout
                    .toolbar { smallZoneToolbarContent }
            }
        }
        .disabled(showGameSettings || pendingChange != nil)
        .overlay {
            if viewModel.isGeneratingPuzzle && viewModel.currentPuzzle == nil {
                puzzleGeneratingOverlay
            }
        }
        .gameAssistInset(theme: theme) {
            talkthroughBanner
                .transition(.opacity.combined(with: .scale(scale: 0.98)))
        }
        .animation(
            settingsStore.animationsEnabled && !reduceMotion ? theme.motion.ease : nil,
            value: viewModel.isTalkthroughCardVisible
        )
        .gameDrawerDialog(
            usePieces: true,
            isPresented: showGameSettings,
            theme: theme,
            title: String(localized: "Game settings"),
            systemImage: "slider.horizontal.3",
            actions: settingsActions
        )
        .gameDrawerDialog(
            usePieces: true,
            isPresented: pendingChange != nil,
            theme: theme,
            title: pendingChange == .restart ? String(localized: "Restart this puzzle?") : String(localized: "Start a new puzzle?"),
            message: String(localized: "Your marks on this puzzle will be cleared."),
            systemImage: "arrow.counterclockwise",
            actions: changeActions
        )
        .onChange(of: playPaused) { _, paused in
            if paused { viewModel.pause() }
            else if scenePhase == .active { viewModel.resume() }
        }
        .onChange(of: viewModel.state) { _, _ in
            if !isTerminal {
                endCardVisible = false
                bannerDismissed = false
            }
        }
        .task(id: viewModel.state) {
            guard isTerminal else { return }
            guard settingsStore.animationsEnabled && !reduceMotion else {
                endCardVisible = true
                return
            }
            // Keep the last heart or completed picture visible alongside its outcome.
            let delay = viewModel.state == .gameOver ? 1050 : 1500
            do { try await Task.sleep(for: .milliseconds(delay)) } catch { return }
            guard !Task.isCancelled, isTerminal else { return }
            withAnimation(theme.motion.ease) { endCardVisible = true }
        }
        .navigationTitle(String(localized: "Nonogram"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .gameDrawerDialog(
            usePieces: true,
            isPresented: showDifficultyPicker,
            theme: theme,
            title: String(localized: "Choose size"),
            systemImage: "square.grid.3x3",
            actions: NonogramDifficulty.allCases.map { difficulty in
                GameDrawerDialogAction(
                    title: difficultyDisplayName(difficulty),
                    style: difficulty == viewModel.difficulty ? .primary : .secondary
                ) {
                    showDifficultyPicker = false
                    if difficulty == viewModel.difficulty {
                        viewModel.newPuzzle()
                    } else {
                        viewModel.setDifficulty(difficulty)
                    }
                }
            } + [
                GameDrawerDialogAction(title: String(localized: "Cancel"), style: .quiet) {
                    showDifficultyPicker = false
                }
            ]
        )
        .gameDrawerDialog(
            usePieces: true,
            isPresented: viewModel.pendingSaveState != nil,
            theme: theme,
            title: String(localized: "Resume puzzle?"),
            message: nonogramResumeMessage,
            systemImage: "arrow.counterclockwise",
            actions: [
                GameDrawerDialogAction(title: String(localized: "Continue"), style: .primary) {
                    if let saved = viewModel.pendingSaveState { viewModel.restoreState(saved) }
                },
                GameDrawerDialogAction(title: String(localized: "New Puzzle"), style: .destructive) {
                    viewModel.discardSaveAndLoadNew()
                }
            ]
        )
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .background:
                viewModel.saveCurrentState()
                viewModel.pause()
            case .active:     if !playPaused { viewModel.resume() }
            case .inactive:   viewModel.pause()
            @unknown default: break
            }
        }
        .task {
            guard !didInjectStats else { return }
            didInjectStats = true
            let stats = GameStats(modelContext: modelContext)
            viewModel.attachGameStats(stats)
            viewModel.consumePendingSave(entry)
        }
    }

    /// Shown while a procedural puzzle generates off the main thread
    /// (curated pool exhausted, no prefetch cached). Scrim blocks board
    /// taps; the empty board stays visible behind so layout doesn't jump.
    private var puzzleGeneratingOverlay: some View {
        ZStack {
            Rectangle()
                .fill(theme.colors.background.opacity(0.6))
                .ignoresSafeArea()
            VStack(spacing: theme.spacing.m) {
                ProgressView()
                    .tint(theme.colors.accentPrimary)
                Text(String(localized: "Building a fresh puzzle…"))
                    .font(theme.typography.body)
                    .foregroundStyle(theme.colors.textSecondary)
            }
            .padding(theme.spacing.l)
            .background(
                RoundedRectangle(cornerRadius: theme.radii.card, style: .continuous)
                    .fill(theme.colors.surface)
            )
        }
        .transition(.opacity)
    }

    func difficultyDisplayName(_ d: NonogramDifficulty) -> String {
        switch d {
        case .tiny:   return String(localized: "Tiny  -  5 × 5")
        case .small:  return String(localized: "Small  -  10 × 10")
        case .medium: return String(localized: "Medium  -  15 × 15")
        case .large:  return String(localized: "Large  -  20 × 20")
        }
    }

    private var nonogramResumeMessage: String {
        guard let saved = viewModel.pendingSaveState else { return "" }
        let mode = saved.gameMode == "lives"
            ? String(localized: "Lives")
            : String(localized: "Free")
        return String(
            format: String(localized: "You have an unfinished %@ puzzle in %@ mode."),
            saved.difficulty,
            mode
        )
    }
}
