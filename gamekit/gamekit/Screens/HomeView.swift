//
//  HomeView.swift
//  gamekit
//
//  The Home tab (Phase 20). Home leads with one thing (DESIGN.md §0 rule 1,
//  D-19): the newest unfinished game, resumed in one tap with no prompt
//  (D-07), or a first game when nothing is saved. There is no empty section
//  and no placeholder (D-21).
//
//  Home only reads saves, from the root's snapshot (`SavedGames`), which
//  the root rescans; nothing here reads a slot itself or stores or removes
//  one. Until the first rescan finishes Home draws only its background, so
//  a returning player never sees the first-game lead flash before their
//  save. The root owns the stack and its path; this view hands launches up
//  through `launch`, and sheet requests from the shared chrome
//  (`appChrome`) up through `present`.
//
//  Continue (20-06, D-20): below the lead, the next two saves as pieces
//  captioned "Resume", and "See all" when a fourth save exists. See all is
//  a list pushed on Home's stack; the root's `SavedGames` loads the full
//  list only while it is showing. With no saves there is no Continue at all.
//
//  Pinned (20-08, D-06, D-12): below the lead, the player's pins in their
//  order, only when one exists. A mode pin launches its mode with entry
//  `.ask` (D-08); a whole-game pin of a game with modes asks the root for
//  the game's panel as a sheet (D-13). Home takes the `PinStore` as a prop
//  from the root, so 20-11's fixture states can hand it a separate store.
//  Edit (20-09, D-10): Home owns whether Pinned is being edited; a drop or
//  a VoiceOver move calls `PinStore.move`, a remove calls `unpin`, and
//  removing the last pin leaves Edit with the section.
//  Long-press menus (20-09, D-09): the resumed lead and each Continue piece
//  offer Pin or Unpin for their mode, a pin offers Unpin, the first-game
//  lead offers Pin game or Unpin game; the same items are VoiceOver
//  actions. None while Pinned is in Edit. They edit pins only.
//
//  Discover (20-10, D-21): below Pinned and Continue, "Try something new"
//  and "Best while watching", from `HomeContent`'s catalog-only lists. A
//  game with modes raises its panel as a sheet; Stack and Snake launch
//  directly (D-13). Each piece offers Pin game or Unpin game (D-09).
//
//  Faces (20-10, D-04, D-05): every unsaved face on Home (the Featured lead,
//  unsaved pins, suggestions, Best While Watching) takes its turn, one at a
//  time, in on-screen order (`HomeFaces`); saved faces stay still. The loop
//  runs only while Home is selected, at its root, not in Edit, with no sheet
//  up, the app active and motion on.
//
//  The first time Home draws content after the first rescan it emits the
//  signpost event `home.firstContent` (AppLog.signposter), so 20-14 can time
//  the scan against the first frame.
//
//  The lead's size is a working value; the arrangement and sizes are chosen
//  with Gabe on device in 20-12. Arrangements (20-11): Release draws
//  Stacked; a Debug build draws the one chosen in Settings
//  (`HomeArrangement`, reread when a sheet closes), each composed from the
//  same section builders below, and its playback follows that order. In a
//  DEBUG fixture state a one-line banner says taps do nothing.
//

import SwiftUI
import DesignKit
import os

struct HomeView: View {
    /// Pushes a game onto the Home tab's stack.
    let launch: (GameLaunch) -> Void
    /// The Home stack shows this view, not a game.
    let isAtRoot: Bool
    /// Asks the root to present a sheet; the root is its one owner.
    let present: (RootSheet) -> Void
    /// The root's saved games, rescanned by the root.
    let savedGames: SavedGames
    /// Pushes the See all list onto the Home tab's stack.
    let openSavedGames: () -> Void
    /// The player's pins, handed down by the root.
    let pinStore: PinStore
    /// The Home tab is the selected tab.
    let isSelected: Bool
    /// The root is presenting a sheet over the tabs.
    let sheetUp: Bool

    @EnvironmentObject private var themeManager: ThemeManager
    @Environment(\.colorScheme) private var colorScheme
    #if DEBUG
    @Environment(\.homeFixtureState) private var fixtureState
    #endif

    @State private var markedFirstContent = false
    @State private var isEditingPins = false
    @State private var faces = HomeFaces()
    #if DEBUG
    /// The DEBUG arrangement (20-11), reread when a sheet closes.
    @State private var debugArrangement = HomeArrangement.current
    #endif

    /// Whether Pinned is in its Edit state; playback stops while it is.
    var isEditing: Bool { isEditingPins }

    /// Working size of the lead piece, settled in 20-12.
    private static let leadSize: CGFloat = 120

    private var theme: Theme { themeManager.theme(using: colorScheme) }

    /// What Home shows, once the first rescan has finished.
    private var content: HomeContent? {
        savedGames.hasScanned ? HomeContent.make(snapshot: savedGames.snapshot, pins: pinStore.pins) : nil
    }

    /// Home's faces are on screen and may play: the tab selected, nothing
    /// pushed, Pinned not in Edit, no sheet up. The loop adds the scene and
    /// the motion settings.
    private var facesVisible: Bool {
        isSelected && isAtRoot && !isEditingPins && !sheetUp
    }

    var body: some View {
        ScrollView {
            VStack(spacing: theme.spacing.xl) {
                #if DEBUG
                fixtureBanner
                #endif
                if let content {
                    arrangement(content)
                }
            }
            .onChange(of: savedGames.hasScanned, initial: true) { _, scanned in
                guard scanned, !markedFirstContent else { return }
                markedFirstContent = true
                AppLog.signposter.emitEvent("home.firstContent")
            }
            .onChange(of: pinStore.pins.isEmpty) { _, empty in
                // The last pin removed: the section goes, and Edit with it (D-21).
                if empty { isEditingPins = false }
            }
            .padding(.horizontal, theme.spacing.m)
            .padding(.top, theme.spacing.l)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .onChange(of: content.map(playbackOrder) ?? [], initial: true) { _, order in
            faces.setOrder(order)
        }
        #if DEBUG
        .onChange(of: sheetUp) { _, up in
            if !up { debugArrangement = HomeArrangement.current }
        }
        #endif
        .facePlaybackLoop(isVisible: facesVisible, onTick: { faces.tick() }, onStop: { faces.stop() })
        #if DEBUG
        .overlay(alignment: .topLeading) { playingProbe }
        #endif
        .background(theme.colors.background.ignoresSafeArea())
        .navigationTitle(String(localized: "Home"))
        .appChrome(
            theme: theme,
            onVideoMode: { present(.videoMode) },
            onStats: { present(.stats(nil)) },
            onSettings: { present(.settings) }
        )
        .navigationDestination(for: SavedGamesRoute.self) { _ in
            SavedGamesView(saves: savedGames.all ?? [], theme: theme, onResume: resume)
                // Reread on every appearance (Back from a game, returning to
                // the tab) and let go when it leaves, so the list is current
                // and costs nothing while closed.
                .onAppear { savedGames.loadAll() }
                .onDisappear { savedGames.releaseAll() }
        }
    }

    /// Resume a save with no prompt (D-07).
    private func resume(_ saved: SavedFace) {
        guard let route = saved.route else { return }
        launch(GameLaunch(route: route, entry: .resume))
    }

    // MARK: - Pinned

    /// A pin's saved board, still (D-04), else its game's opening at its
    /// turn's frame.
    private func pinFace(_ piece: PinnedPiece) -> TileFace {
        if let saved = piece.savedFace { return TileFace(face: saved, isSaved: true) }
        return TileFace(face: faces.face(for: .pin(piece.pin), kind: piece.kind), isSaved: false)
    }

    // DEBUG only: a one-point element UI tests read, the playing piece and tick count.
    #if DEBUG
    /// One line saying Home is drawing a fixture state (20-11).
    @ViewBuilder
    private var fixtureBanner: some View {
        if fixtureState != .real {
            Text(verbatim: "Fixture: \(fixtureState.title). Taps do nothing.")
                .font(theme.typography.caption)
                .foregroundStyle(theme.colors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("home.fixtureBanner")
        }
    }

    private var playingProbe: some View {
        Color.clear.frame(width: 1, height: 1).allowsHitTesting(false).accessibilityElement()
            .accessibilityIdentifier("homeFaces.playing")
            .accessibilityLabel(Text(verbatim: faces.playingLabel))
    }
    #endif

    /// A whole game from Discover: its mode panel as a sheet, or a direct
    /// launch for a game with no modes (Stack, Snake).
    private func openGame(_ kind: GameKind) {
        guard let descriptor = GameDescriptor.all.first(where: { $0.kind == kind }) else { return }
        if descriptor.modes.isEmpty {
            launch(GameLaunch(route: descriptor.route))
        } else {
            present(.modePanel(kind))
        }
    }

    private func tapPin(_ piece: PinnedPiece) {
        switch piece.tap {
        case .launch(let gameLaunch): launch(gameLaunch)
        case .openPanel(let kind): present(.modePanel(kind))
        }
    }

    // MARK: - Menus (D-09)

    /// Pin or Unpin a saved game's mode (a game with no modes pins whole).
    private func modeActions(_ route: GameRoute) -> [PieceAction] {
        guard !isEditingPins else { return [] }
        let label = HomeContent.title(for: route)
        return [PieceAction.pinToggle(
            PinID(route: route) ?? PinID(kind: route.kind),
            pinTitle: String(localized: "Pin \(label)"),
            unpinTitle: String(localized: "Unpin \(label)"),
            store: pinStore
        )]
    }

    /// Pin game or Unpin game, for the first-game lead and Discover.
    private func gameActions(_ kind: GameKind) -> [PieceAction] {
        guard !isEditingPins else { return [] }
        return [PieceAction.pinToggle(
            PinID(kind: kind),
            pinTitle: String(localized: "Pin game"),
            unpinTitle: String(localized: "Unpin game"),
            store: pinStore
        )]
    }

    private func pinActions(_ piece: PinnedPiece) -> [PieceAction] {
        guard !isEditingPins else { return [] }
        return [PieceAction(
            id: "unpin", title: String(localized: "Unpin"), subtitle: nil,
            systemImage: "pin.slash", isEnabled: true
        ) { pinStore.unpin(piece.pin) }]
    }

    // MARK: - Arrangement

    /// Home's sections in the arrangement on screen: Stacked in Release; in
    /// DEBUG the one chosen in Settings (20-11).
    @ViewBuilder
    private func arrangement(_ content: HomeContent) -> some View {
        #if DEBUG
        switch debugArrangement {
        case .stacked: stacked(content)
        case .shelf: HomeShelfArrangement(parts: parts(content))
        case .pinsFirst: HomePinsFirstArrangement(parts: parts(content))
        }
        #else
        stacked(content)
        #endif
    }

    private func playbackOrder(_ content: HomeContent) -> [HomePieceID] {
        #if DEBUG
        return HomeFaces.order(for: content, arrangement: debugArrangement)
        #else
        return HomeFaces.order(for: content)
        #endif
    }

    /// DESIGN.md §0 rule 1 literally: the lead, Pinned, Continue with See all,
    /// Try something new, Best while watching, one column of sections.
    @ViewBuilder
    private func stacked(_ content: HomeContent) -> some View {
        leadPiece(content.lead, size: Self.leadSize)
        if !content.pinned.isEmpty { pinnedSection(content, style: .standard) }
        if !content.continueRest.isEmpty {
            continueSection(rest: content.continueRest, showsSeeAll: content.showsSeeAll, style: .standard)
        }
        discoverSections(content, style: .standard)
    }

    #if DEBUG
    private func parts(_ content: HomeContent) -> HomeParts {
        HomeParts(
            content: content,
            theme: theme,
            lead: { leadPiece(content.lead, size: $0) },
            pinned: { pinnedSection(content, style: $0) },
            continueRest: { continueSection(rest: $0, showsSeeAll: $1, style: $2) },
            discover: { discoverSections(content, style: $0, sharesGrid: $1) }
        )
    }
    #endif

    private func pinnedSection(_ content: HomeContent, style: HomeSectionStyle) -> HomePinnedSection {
        HomePinnedSection(
            pieces: content.pinned,
            theme: theme,
            face: pinFace,
            onTap: tapPin,
            isEditing: isEditingPins,
            onToggleEdit: { isEditingPins.toggle() },
            onRemove: { pinStore.unpin($0) },
            onMove: { pinStore.move(from: $0, to: $1) },
            actions: pinActions,
            style: style
        )
    }

    private func continueSection(rest: [SavedFace], showsSeeAll: Bool, style: HomeSectionStyle) -> HomeContinueSection {
        HomeContinueSection(
            rest: rest,
            showsSeeAll: showsSeeAll,
            theme: theme,
            onResume: resume,
            onSeeAll: {
                savedGames.loadAll()
                openSavedGames()
            },
            actions: { $0.route.map(modeActions) ?? [] },
            style: style
        )
    }

    private func discoverSections(_ content: HomeContent, style: HomeSectionStyle, sharesGrid: Bool = false) -> HomeDiscoverSections {
        HomeDiscoverSections(
            suggestions: content.suggestions,
            watching: content.watching,
            theme: theme,
            face: { id, kind in TileFace(face: faces.face(for: id, kind: kind), isSaved: false) },
            actions: gameActions,
            onTap: openGame,
            style: style,
            sharesGrid: sharesGrid
        )
    }

    // MARK: - Lead

    /// The lead at `size`: the newest save, resumed with no prompt, or the
    /// Featured first game. Nil only for a save with no route.
    private func leadPiece(_ lead: HomeLead, size: CGFloat) -> HomePiece? {
        switch lead {
        case .resume(let saved):
            guard let route = saved.route else { return nil }
            let label = HomeContent.title(for: route)
            return HomePiece(
                face: TileFace(face: saved.face, isSaved: true),
                kind: saved.slot.kind,
                title: HomePinnedSection.wrappable(label),
                caption: String(localized: "Resume"),
                accessibilityText: String(localized: "Resume \(label)"),
                size: size,
                theme: theme,
                actions: modeActions(route)
            ) {
                launch(GameLaunch(route: route, entry: .resume))
            }
        case .featured(let route):
            let label = HomeContent.title(for: route)
            return HomePiece(
                face: TileFace(face: faces.face(for: .featured(route.kind), kind: route.kind), isSaved: false),
                kind: route.kind,
                title: HomePinnedSection.wrappable(label),
                caption: String(localized: "A good place to start"),
                accessibilityText: String(localized: "Play \(label)"),
                size: size,
                theme: theme,
                actions: gameActions(route.kind)
            ) {
                launch(GameLaunch(route: route))
            }
        }
    }
}
