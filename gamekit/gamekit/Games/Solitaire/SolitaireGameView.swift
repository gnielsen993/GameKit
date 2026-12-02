import SwiftUI
import SwiftData
import DesignKit

struct SolitaireGameView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.videoModeStore) var videoModeStore
    @Environment(\.settingsStore) var settingsStore
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    @State var vm: SolitaireViewModel
    @State var showingNewGame = false
    @State private var didInjectStats = false

    // Drag state
    @State var isDragging      = false
    @State var dragIsFromWaste = false
    @State var dragIsFromFoundation = false
    @State var dragFoundationSuit: CardSuit? = nil
    @State var dragSourceCol   = 0
    @State var dragFromIdx     = 0
    @State var dragCards: [PlayingCard] = []
    @State var dragOffset      = CGSize.zero
    @State var dropTargetCol: Int? = nil

    // Haptic counter-triggers (DESIGN.md §8)
    @State var pickUpTick = 0
    @State var dropTick   = 0
    @State var rejectTick = 0
    @State private var showWinFlash = false

    var theme:     Theme { themeManager.theme(using: colorScheme) }
    var isClassic: Bool  { themeManager.preset == .classicMuted }
    var fxEnabled: Bool  { settingsStore.animationsEnabled && !reduceMotion }

    var boardColor: Color {
        SolitaireFelt.boardColor(theme: theme, isClassic: isClassic)
    }

    /// `.resume` when Home's Continue piece opened this deal (D-07).
    private let entry: SaveEntry

    init(initialDifficulty: SolitaireDifficulty = .easy, entry: SaveEntry = .ask) {
        _vm = State(initialValue: SolitaireViewModel(difficulty: initialDifficulty))
        self.entry = entry
    }

    var body: some View {
        Group {
            if !videoModeStore.isEnabled {
                normalLayout
                    .toolbar { toolbarContent }
            } else {
                videoModeLayout
            }
        }
        .background(theme.colors.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("Solitaire")
        .navigationBarBackButtonHidden(true)
        .gameDrawerDialog(
            isPresented: vm.pendingSaveState != nil,
            theme: theme,
            title: String(localized: "Resume game?"),
            message: vm.pendingSaveState.map {
                String(
                    format: String(localized: "You have an in-progress %@ Solitaire game."),
                    $0.difficulty.label
                )
            },
            systemImage: "arrow.counterclockwise",
            actions: [
                GameDrawerDialogAction(title: String(localized: "Continue"), style: .primary) {
                    if let saved = vm.pendingSaveState { vm.restoreState(saved) }
                },
                GameDrawerDialogAction(title: String(localized: "New Game"), style: .destructive) {
                    vm.discardSaveAndLoadNew()
                }
            ]
        )
        .task {
            guard !didInjectStats else { return }
            didInjectStats = true
            vm.wire(stats: GameStats(modelContext: modelContext))
            vm.checkAndLoadOrRestoreState()
            vm.consumePendingSave(entry)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { vm.saveCurrentState(); vm.pause() }
            else if phase == .active { vm.resume() }
        }
        // Leaving the screen with an unresolved dead end accepts it: the
        // held loss is written here rather than at the moment it was
        // detected, so undo can revive the deal in between.
        .onDisappear { vm.flushPendingLoss() }
        .gameDrawerDialog(
            isPresented: showingNewGame,
            theme: theme,
            title: String(localized: "New Game"),
            systemImage: "suit.spade.fill",
            actions: SolitaireDifficulty.allCases.map { difficulty in
                GameDrawerDialogAction(
                    title: "\(difficulty.label) — \(difficulty.detail)",
                    style: difficulty == vm.difficulty ? .primary : .secondary
                ) {
                    showingNewGame = false
                    vm.startNewGame(difficulty: difficulty)
                }
            } + [
                GameDrawerDialogAction(title: String(localized: "Cancel"), style: .quiet) {
                    showingNewGame = false
                }
            ]
        )
        .sensoryFeedback(.impact(weight: .medium),
                         trigger: settingsStore.hapticsEnabled ? pickUpTick : 0)
        .sensoryFeedback(.success,
                         trigger: settingsStore.hapticsEnabled ? dropTick : 0)
        .sensoryFeedback(.error,
                         trigger: settingsStore.hapticsEnabled ? rejectTick : 0)
        .sensoryFeedback(.success,
                         trigger: settingsStore.hapticsEnabled ? vm.winTick : 0)
        .onChange(of: vm.board.canAutoComplete) { _, canAC in
            if canAC { vm.beginAutoCompleteAnimation() }
        }
        .onChange(of: vm.winTick) { _, _ in
            guard fxEnabled else { return }
            withAnimation(.easeIn(duration: 0.05)) { showWinFlash = true }
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(350))
                withAnimation(.easeOut(duration: 0.5)) { showWinFlash = false }
            }
        }
        .overlay {
            if showWinFlash {
                theme.colors.success.opacity(0.30)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
        }
    }

    var normalLayout: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                VStack(spacing: 0) {
                    headerBar
                        .background(theme.colors.background)
                    boardArea(geo: geo)
                        .layoutPriority(1)
                }
                if vm.gameState == .won {
                    winBanner
                } else if vm.gameState == .stuck {
                    stuckBanner
                }
            }
        }
    }

    // MARK: - Header

    var headerBar: some View {
        HStack(spacing: theme.spacing.s) {
            VideoModeTimerChip(theme: theme,
                               timerAnchor: vm.timerAnchor,
                               pausedElapsed: vm.pausedElapsed)
            Spacer()
            HStack(spacing: theme.spacing.xs) {
                Text("Deal #\(vm.dealNumber)")
                    .foregroundStyle(theme.colors.textPrimary)
                Text(vm.difficulty.label)
                    .foregroundStyle(theme.colors.textSecondary)
            }
            .font(theme.typography.caption.weight(.semibold))
            .lineLimit(1)
        }
        .padding(.horizontal, theme.spacing.m)
        .padding(.vertical, theme.spacing.s)
    }

    // MARK: - Board
    //
    // The outer ZStack covers both the top row and the tableau so the drag
    // overlay can float above either area regardless of where the drag started.

    func boardArea(geo: GeometryProxy) -> some View {
        let pad:    CGFloat = 8
        let gap:    CGFloat = 6
        let cardW   = (geo.size.width - 2 * pad - 6 * gap) / 7
        let cardH   = cardW * 1.4
        let topRowH = theme.spacing.s * 2 + cardH    // vertical padding + one card height

        return ZStack(alignment: .topLeading) {
            VStack(spacing: 0) {
                SolitaireTopRowView(
                    foundations: vm.board.foundations,
                    stock:       vm.board.stock,
                    waste:       vm.board.waste,
                    theme:       theme,
                    isClassic:   isClassic,
                    cardWidth:   cardW,
                    selectedIsWaste: vm.selection == .waste,
                    selectedFoundationSuit: { if case .foundation(let s) = vm.selection { return s } else { return nil } }(),
                    draggingFoundationSuit: dragIsFromFoundation ? dragFoundationSuit : nil,
                    onStockTap:       { vm.drawFromStock() },
                    onWasteTap:       { vm.tapWaste() },
                    onWasteDoubleTap: { vm.sendWasteToFoundation() },
                    onFoundationTap:  { vm.tapFoundation(suit: $0) },
                    onWasteDragChanged: { translation in
                        if !isDragging {
                            guard let topCard = vm.board.topWaste else { return }
                            dragCards       = [topCard]
                            dragIsFromWaste = true
                            isDragging      = true
                            vm.clearSelection()
                            pickUpTick     += 1
                        }
                        dragOffset    = translation
                        // Waste top card center x in board-ZStack space.
                        // Stock is flush-right inside pad; waste is one cardW+gap to its left.
                        let wasteCX = geo.size.width - pad - 1.5 * cardW - gap
                        dropTargetCol = colAtBoardX(wasteCX + translation.width,
                                                    cardW: cardW, gap: gap, pad: pad)
                    },
                    onWasteDragEnded: { translation in
                        finalizeWasteDrop(translation: translation, cardW: cardW)
                    },
                    onFoundationDragChanged: { suit, translation in
                        if !isDragging {
                            guard let rank = vm.board.foundations[suit.foundationIndex] else { return }
                            dragCards            = [PlayingCard(rank: rank, suit: suit)]
                            dragIsFromFoundation = true
                            dragFoundationSuit   = suit
                            isDragging           = true
                            vm.clearSelection()
                            pickUpTick          += 1
                        }
                        dragOffset = translation
                        // Foundation slot center x in board-ZStack space (slots are
                        // leftmost in the top row, same pad/gap as tableau columns).
                        let fCX = pad + CGFloat(suit.foundationIndex) * (cardW + gap) + cardW / 2
                        dropTargetCol = colAtBoardX(fCX + translation.width,
                                                    cardW: cardW, gap: gap, pad: pad)
                    },
                    onFoundationDragEnded: { suit, translation in
                        finalizeFoundationDrop(suit: suit, translation: translation, cardW: cardW)
                    }
                )
                .padding(.horizontal, pad)
                .padding(.vertical, theme.spacing.s)
                .frame(maxWidth: .infinity)
                .background(theme.colors.background)

                tableauArea(cardW: cardW, gap: gap, pad: pad)
                    .padding(.top, theme.spacing.s)
                    .frame(maxHeight: .infinity, alignment: .top)
                    .background(boardColor)
            }

            if isDragging {
                dragOverlay(cardW: cardW, gap: gap, pad: pad,
                            topRowH: topRowH, geoWidth: geo.size.width)
            }
        }
    }

    // MARK: - Tableau (tap + drag gesture)

    func tableauArea(cardW: CGFloat, gap: CGFloat, pad: CGFloat) -> some View {
        HStack(alignment: .top, spacing: gap) {
            ForEach(0..<7, id: \.self) { col in
                SolitaireColumnView(
                    cards:        vm.board.tableau[col],
                    theme:        theme,
                    isClassic:    isClassic,
                    cardWidth:    cardW,
                    selectedFrom: selectedFrom(col: col),
                    ghostFromIdx: isDragging && !dragIsFromWaste && !dragIsFromFoundation
                                    && dragSourceCol == col
                                    ? dragFromIdx : nil,
                    isDragTarget: isDragging
                        && dropTargetCol == col
                        && !dragCards.isEmpty
                        && SolitaireRules.canPlaceOnTableau(dragCards, onto: vm.board.tableau[col]),
                    onTap:       { idx in vm.tap(column: col, cardIndex: idx) },
                    onDoubleTap: { _   in vm.sendToFoundation(column: col) }
                )
            }
        }
        .coordinateSpace(.named("solitaire-tableau"))
        .padding(.horizontal, pad)
        .gesture(tableauDragGesture(cardW: cardW, gap: gap))
        .padding(.bottom, theme.spacing.xl)
    }

    // MARK: - Drag overlay
    //
    // Positioned in the board-level ZStack so it can float over both the
    // top row (waste drag) and the tableau (column drag).

    func dragOverlay(cardW: CGFloat, gap: CGFloat, pad: CGFloat,
                             topRowH: CGFloat, geoWidth: CGFloat) -> some View {
        let faceUpOff = cardW * 0.46

        let x: CGFloat
        let y: CGFloat
        if dragIsFromFoundation {
            // Foundation slots are leftmost in the top row, indexed by foundationIndex.
            let i = dragFoundationSuit?.foundationIndex ?? 0
            x = pad + CGFloat(i) * (cardW + gap) + dragOffset.width
            y = theme.spacing.s + dragOffset.height
        } else if dragIsFromWaste {
            // Waste top card left edge: geoWidth - pad - stock(cardW) - gap - cardW
            x = geoWidth - pad - 2 * cardW - gap + dragOffset.width
            y = theme.spacing.s + dragOffset.height
        } else {
            let cardY = columnYOffset(col: dragSourceCol, fromIdx: dragFromIdx, cardW: cardW)
            x = pad + CGFloat(dragSourceCol) * (cardW + gap) + dragOffset.width
            y = topRowH + theme.spacing.s + cardY + dragOffset.height
        }

        return ZStack(alignment: .top) {
            ForEach(0..<dragCards.count, id: \.self) { i in
                PlayingCardView(dragCards[i], theme: theme, isClassic: isClassic, width: cardW)
                    .offset(y: CGFloat(i) * faceUpOff)
                    .zIndex(Double(i))
            }
        }
        .frame(width: cardW)
        .scaleEffect(1.04, anchor: .top)
        .shadow(color: .black.opacity(0.28), radius: 12, x: 0, y: 6)
        .offset(x: x, y: y)
        .zIndex(999)
        .allowsHitTesting(false)
        .animation(.interactiveSpring(response: 0.12, dampingFraction: 0.9), value: dragOffset)
    }

    // MARK: - Drag gesture + coordinate helpers
    //
    // tableauDragGesture, the three drop-finalizers, and the column/card
    // coordinate helpers live in SolitaireGameView+DragGesture.swift.

    // MARK: - Win banner

    var winBanner: some View {
        VStack(spacing: theme.spacing.m) {
            Text("You won!")
                .font(theme.typography.title)
                .foregroundStyle(theme.colors.textPrimary)
            Text("\(vm.moveCount) moves")
                .font(theme.typography.caption)
                .foregroundStyle(theme.colors.textSecondary)
            Button("New Game") { showingNewGame = true }
                .buttonStyle(.borderedProminent)
                .tint(theme.colors.accentPrimary)
        }
        .padding(theme.spacing.xl)
        .background(
            RoundedRectangle(cornerRadius: theme.radii.card, style: .continuous)
                .fill(theme.colors.surface)
                .shadow(color: .black.opacity(0.2), radius: 20)
        )
        .transition(.scale.combined(with: .opacity))
    }

    var stuckBanner: some View {
        VStack(spacing: theme.spacing.m) {
            Text("No moves left")
                .font(theme.typography.title)
                .foregroundStyle(theme.colors.textPrimary)
            Text("A full pass through the deck found no new moves.")
                .font(theme.typography.caption)
                .foregroundStyle(theme.colors.textSecondary)
                .multilineTextAlignment(.center)
            HStack(spacing: theme.spacing.s) {
                Button("Restart Deal") { vm.restartCurrentDeal() }
                    .buttonStyle(.bordered)
                    .tint(theme.colors.accentPrimary)
                Button("New Game") { showingNewGame = true }
                    .buttonStyle(.borderedProminent)
                    .tint(theme.colors.accentPrimary)
            }
        }
        .padding(theme.spacing.xl)
        .background(
            RoundedRectangle(cornerRadius: theme.radii.card, style: .continuous)
                .fill(theme.colors.surface)
                .shadow(color: .black.opacity(0.2), radius: 20)
        )
        .transition(.scale.combined(with: .opacity))
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button { dismiss() } label: {
                Image(systemName: "chevron.backward")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(theme.colors.accentPrimary)
            }
            .accessibilityLabel(Text("Back"))
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button { vm.undo() } label: {
                Image(systemName: "arrow.uturn.backward")
                    .font(.system(size: 17, weight: .medium))
            }
            .foregroundStyle(vm.canUndo ? theme.colors.accentPrimary : theme.colors.textSecondary)
            .disabled(!vm.canUndo)
        }
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                ForEach(SolitaireDifficulty.allCases, id: \.self) { d in
                    Button("New \(d.label) Game") { vm.startNewGame(difficulty: d) }
                }
                Divider()
                Button("Restart This Deal") {
                    vm.restartCurrentDeal()
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(theme.colors.accentPrimary)
            }
        }
    }
}
