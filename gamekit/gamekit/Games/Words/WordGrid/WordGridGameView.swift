import SwiftUI
import SwiftData
import DesignKit

struct WordGridGameView: View {
    @State var viewModel: WordGridViewModel
    @EnvironmentObject private var themeManager: ThemeManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.modelContext) private var modelContext
    @Environment(\.settingsStore) var settingsStore

    /// Names the revealed word and says plainly that it scored nothing —
    /// the disclosure and the pricing in one line.
    @ViewBuilder
    private var hintBanner: some View {
        if viewModel.isHintCardVisible, let word = viewModel.hintWord {
            GameAssistCard(
                theme: theme,
                title: String(format: String(localized: "Found %@"), word),
                message: String(localized: "Follow the highlighted letters. Revealed words score 0."),
                onDismiss: { viewModel.dismissHint() }
            )
        } else if viewModel.isHintCardVisible, viewModel.hintExhausted {
            GameAssistCard(
                theme: theme,
                title: String(localized: "No word left to reveal"),
                message: String(localized: "No more words were found on this board."),
                tone: .neutral,
                onDismiss: { viewModel.dismissHint() }
            )
        }
    }
    @Environment(\.videoModeStore) var videoModeStore
    @Environment(\.dismiss) var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var didInjectStats = false
    @State private var showModes = false
    @State private var bannerDismissed = false

    init(initialMode: WordGridMode? = nil, entry: SaveEntry = .ask) {
        _viewModel = State(initialValue: WordGridViewModel(mode: initialMode, entry: entry))
    }

    var theme: Theme { themeManager.theme(using: colorScheme) }

    var body: some View {
        Group {
            if videoModeStore.isEnabled {
                videoModeLayout
            } else {
                normalLayout()
                    .toolbar { gameToolbar() }
            }
        }
        .navigationTitle(String(localized: "Word Grid"))
        .gameAssistInset(theme: theme) { hintBanner }
        .onChange(of: viewModel.isHintCardVisible) { _, showing in
            if showing { viewModel.pauseForAssist() }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .disabled(showModes)
        .gameDrawerDialog(
            usePieces: true,
            isPresented: showModes,
            theme: theme,
            title: String(localized: "Game settings"),
            systemImage: "slider.horizontal.3",
            actions: modeActions
        )
        .gameDrawerDialog(
            usePieces: true,
            isPresented: viewModel.pendingSaveState != nil,
            theme: theme,
            title: String(localized: "Resume game?"),
            message: String(localized: "You have an unfinished Word Grid game."),
            systemImage: "arrow.counterclockwise",
            actions: [
                GameDrawerDialogAction(title: String(localized: "Continue"), style: .primary) {
                    if let saved = viewModel.pendingSaveState { viewModel.restoreState(saved) }
                },
                GameDrawerDialogAction(title: String(localized: "New Grid"), style: .destructive) {
                    viewModel.discardSaveAndLoadNew()
                }
            ]
        )
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { viewModel.saveCurrentState() }
        }
        .onChange(of: scenePhase == .active && !showModes && viewModel.pendingSaveState == nil, initial: true) { _, active in
            viewModel.setSceneActive(active)
        }
        .onChange(of: viewModel.state) { _, state in
            if state == .playing { bannerDismissed = false }
        }
        .task {
            guard !didInjectStats else { return }
            didInjectStats = true
            viewModel.attachGameStats(GameStats(modelContext: modelContext))
        }
    }

    /// Chip packing for Video Mode small-top zones — chips slide away from
    /// the covered corner; `.spread` is the off-path arrangement.
    enum InfoPack { case spread, leading, trailing }

    // VideoModeAware owns the PiP reservation for all six positions.

    /// Necessity principle (2026-07-09, DESIGN §7.7): chrome changes from its
    /// off-path form only where the selected PiP zone actually covers it.
    @ViewBuilder
    private var videoModeLayout: some View {
        switch videoModeStore.location {
        case .largeTop:
            // Band covers the nav bar — compact row at the bottom edge.
            largeZoneLayout
                .toolbar(.hidden, for: .navigationBar)
        case .largeBottom:
            // Band covers only the bottom; the videoModeAware inset lifts the
            // control row above it — nav bar + full info row stay off-path.
            normalLayout()
                .toolbar { gameToolbar() }
        case .smallTopLeft:
            // PiP covers the leading nav corner + score chip: back/restart
            // join the (uncovered) menu at trailing; info chips pack trailing.
            normalLayout(infoPack: .trailing)
                .toolbar { gameToolbar(itemsAtLeading: false) }
        case .smallTopRight:
            // PiP covers the trailing nav corner + timer/mode chip: the menu
            // joins back/restart at leading; info chips pack leading.
            normalLayout(infoPack: .leading)
                .toolbar { gameToolbar(menuAtTrailing: false) }
        case .smallBottomLeft, .smallBottomRight:
            // PiP sits on the control row's bottom corner — the only
            // genuinely covered element. Lift the stack above the PiP
            // footprint; top chrome stays byte-identical to off-path.
            normalLayout()
                .toolbar { gameToolbar() }
        }
    }

    /// Off-path layout. Video Mode zones whose PiP leaves the chrome
    /// unobstructed reuse it verbatim; parameters adjust only the covered
    /// element (defaults reproduce off-path exactly).
    @ViewBuilder
    private func normalLayout(infoPack: InfoPack = .spread) -> some View {
        ZStack {
            theme.colors.background.ignoresSafeArea()
            VStack(spacing: theme.spacing.s) {
                infoRow(compact: false, pack: infoPack)
                    .padding(.vertical, theme.spacing.xs)
                playArea
                currentWordRow
                controlRow
            }
            .padding(.bottom, theme.spacing.l)

            if viewModel.state == .finished && !bannerDismissed {
                endBanner
            }
        }
        .sensoryFeedback(.impact(weight: .light, intensity: 0.7), trigger: settingsStore.hapticsEnabled ? viewModel.submitCount : 0)
        .sensoryFeedback(.selection, trigger: settingsStore.hapticsEnabled ? viewModel.selectionCount : 0)
        .sensoryFeedback(.error, trigger: settingsStore.hapticsEnabled ? viewModel.invalidCount : 0)
        .sensoryFeedback(.success, trigger: settingsStore.hapticsEnabled ? viewModel.finishCount : 0)
    }

    /// Large-top only — the band genuinely displaces the nav bar, so the
    /// compact row (at the bottom edge, opposite the band) hosts its roles.
    /// `.largeBottom` renders `normalLayout()` instead (necessity principle).
    @ViewBuilder
    private var largeZoneLayout: some View {
        ZStack {
            theme.colors.background.ignoresSafeArea()
            VStack(spacing: theme.spacing.s) {
                infoRow(compact: true)
                playArea
                currentWordRow
                controlRow
                compactControlRow
            }
            .padding(.bottom, theme.spacing.l)

            if viewModel.state == .finished && !bannerDismissed {
                endBanner
            }
        }
    }

    private func infoRow(compact: Bool, pack: InfoPack = .spread) -> some View {
        HStack(spacing: theme.spacing.s) {
            if pack == .trailing { Spacer() }
            chip(systemName: "number", text: "\(viewModel.score)", compact: compact, numericValue: Double(viewModel.score))
            if pack == .spread { Spacer() }
            if viewModel.mode == .timed {
                chip(systemName: "clock", text: formatTime(viewModel.remainingSeconds), compact: compact)
            } else {
                chip(systemName: "infinity", text: viewModel.mode.displayName, compact: compact)
            }
            if pack == .leading { Spacer() }
        }
            .padding(.horizontal, theme.spacing.m)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    @ViewBuilder
    private var playArea: some View {
        if horizontalSizeClass == .regular {
            HStack(alignment: .center, spacing: theme.spacing.s) {
                boardView
                WordGridFoundWordsPanel(
                    theme: theme,
                    words: viewModel.sortedFoundWords,
                    revealedWords: viewModel.revealedWords,
                    layout: .rail
                )
                .frame(width: theme.spacing.xxl * 5)
                .frame(maxHeight: .infinity)
            }
            .padding(.trailing, theme.spacing.m)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .layoutPriority(1)
        } else {
            VStack(spacing: theme.spacing.s) {
                boardView
                WordGridFoundWordsPanel(
                    theme: theme,
                    words: viewModel.sortedFoundWords,
                    revealedWords: viewModel.revealedWords,
                    layout: .compact
                )
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .frame(height: theme.spacing.xxl * 3)
                .padding(.horizontal, theme.spacing.m)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .layoutPriority(1)
        }
    }

    private var boardView: some View {
        WordGridBoardView(
            theme: theme,
            board: viewModel.board,
            selectedPath: viewModel.selectedPath,
            settledPath: viewModel.settledPath,
            rejectedPath: viewModel.rejectedPath,
            hintPath: viewModel.hintPath,
            onSelect: { viewModel.select($0) }
        )
    }

    private var currentWordRow: some View {
        Text(viewModel.currentWord.isEmpty ? (viewModel.message ?? viewModel.mode.displayName) : viewModel.currentWord)
            .font(theme.typography.headline)
            .foregroundStyle(viewModel.currentWord.isEmpty ? theme.colors.textSecondary : theme.colors.accentPrimary)
            .contentTransition(.interpolate)
            .feedbackAnimation(
                .spring(response: 0.22, dampingFraction: 0.72),
                value: viewModel.currentWord
            )
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .frame(minHeight: theme.spacing.xl)
            .frame(maxWidth: .infinity)
    }

    private var controlRow: some View {
        HStack(spacing: theme.spacing.s) {
            controlButton(String(localized: "Clear"), identifier: "wordGrid.clear") { viewModel.clearSelection() }
            controlButton(String(localized: "Submit"), primary: true, identifier: "wordGrid.submit") { viewModel.submitSelection() }
            controlButton(String(localized: "Finish"), identifier: "wordGrid.finish") { viewModel.finish() }
        }
        .padding(.horizontal, theme.spacing.m)
        .opacity(viewModel.state == .finished ? 0.45 : 1)
        .allowsHitTesting(viewModel.state == .playing)
    }

    private func controlButton(_ title: String, primary: Bool = false, identifier: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(theme.typography.body.weight(.semibold))
                .foregroundStyle(primary ? theme.colors.background : theme.colors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.piece(
            theme: theme,
            role: primary ? .filled(theme.colors.accentPrimary) : .neutral,
            shape: .rounded(theme.radii.button)
        ))
        .accessibilityIdentifier(identifier)
    }

    private var compactControlRow: some View {
        VideoCompactControlRow(theme: theme, onBack: { dismiss() }, onSettings: nil) {
            Text("\(viewModel.score)")
                .font(theme.typography.caption)
                .foregroundStyle(theme.colors.textPrimary)
        } picker: {
            EmptyView()
        } secondaryInfo: {
            HStack(spacing: theme.spacing.s) {
                if settingsStore.assistsEnabled && viewModel.state == .playing {
                    GameAssistToolbarButton(
                        theme: theme,
                        label: String(localized: "Reveal a word"),
                        compact: true,
                        action: { viewModel.requestHint() }
                    )
                }
                Button { viewModel.restart() } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .foregroundStyle(theme.colors.textPrimary)
                }
                .accessibilityLabel(Text("New grid"))
            }
        }
    }

    private func chip(systemName: String, text: String, compact: Bool, numericValue: Double? = nil) -> some View {
        HStack(spacing: theme.spacing.xs) {
            Image(systemName: systemName)
            Text(text)
                .contentTransition(numericValue != nil ? .numericText(value: numericValue ?? 0) : .identity)
                .feedbackAnimation(theme.motion.ease, value: numericValue)
        }
        .font(compact ? theme.typography.caption : theme.typography.body)
        .foregroundStyle(theme.colors.textPrimary)
        .gameInfoReadout(theme: theme, compact: compact)
    }

    /// Off-path toolbar shape with per-side parameters — Video Mode small-top
    /// zones move only the items whose corner the PiP covers (defaults
    /// reproduce off-path exactly).
    @ToolbarContentBuilder
    private func gameToolbar(itemsAtLeading: Bool = true,
                             menuAtTrailing: Bool = true) -> some ToolbarContent {
        ToolbarItemGroup(placement: itemsAtLeading ? .topBarLeading : .topBarTrailing) {
            Button { dismiss() } label: { Image(systemName: "chevron.left") }
                .accessibilityLabel(Text("Back"))
            Button { viewModel.restart() } label: { Image(systemName: "arrow.counterclockwise") }
                .accessibilityLabel(Text("New grid"))
        }
        if settingsStore.assistsEnabled && viewModel.state == .playing {
            ToolbarItem(placement: menuAtTrailing ? .topBarTrailing : .topBarLeading) {
                GameAssistToolbarButton(
                    theme: theme,
                    label: String(localized: "Reveal a word"),
                    action: { viewModel.requestHint() }
                )
            }
        }
        ToolbarItem(placement: menuAtTrailing ? .topBarTrailing : .topBarLeading) {
            Button { showModes = true } label: {
                Image(systemName: "ellipsis.circle")
            }
            .accessibilityLabel(Text("Mode"))
        }
    }

    private var modeActions: [GameDrawerDialogAction] {
        var actions = WordGridMode.allCases.map { mode in
            let selected = mode == viewModel.mode
            return GameDrawerDialogAction(title: mode.displayName, style: selected ? .primary : .secondary,
                                          isSelected: selected) {
                showModes = false
                guard !selected else { return }
                bannerDismissed = false
                viewModel.setMode(mode)
            }
        }
        actions.append(GameDrawerDialogAction(title: String(localized: "Cancel"), style: .quiet) {
            showModes = false
        })
        return actions
    }

    private var endBanner: some View {
        PieceResultCard(
            theme: theme,
            identifier: "wordGrid.endCard",
            outcome: viewModel.mode == .timed && viewModel.remainingSeconds <= 0 ? .timeUp : .gridComplete,
            elapsed: nil,
            detail: wordGridResultSubtitle,
            primary: String(localized: "New grid"),
            onPrimary: {
                bannerDismissed = false
                viewModel.restart()
            },
            secondary: String(localized: "Change mode"),
            onSecondary: { showModes = true },
            onInspect: { bannerDismissed = true }
        )
    }

    private var wordGridResultSubtitle: String {
        let count = viewModel.foundWords.count
        let base = count == 1 ? String(localized: "Score \(viewModel.score) · 1 word")
            : String(localized: "Score \(viewModel.score) · \(count) words")
        guard viewModel.assistsUsed > 0 else { return base }
        let disclosure = viewModel.assistsUsed == 1
            ? String(localized: "Used 1 hint")
            : String(format: String(localized: "Used %d hints"), viewModel.assistsUsed)
        return "\(base) · \(disclosure)"
    }

    private func formatTime(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded(.down)))
        return "\(total / 60):\(String(format: "%02d", total % 60))"
    }
}
