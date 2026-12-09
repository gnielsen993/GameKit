//
//  LibraryView.swift
//  gamekit
//
//  The Library tab (Phase 20): the 1.6 drawer, moved. Every game, always in
//  the same order, with no ranking (D-16). The root owns the navigation
//  stack and its path; this view hands launches up through `launch`. A chip
//  launches with entry `.ask`, so a mode with a save still shows the game's
//  Resume or New prompt (D-08).
//
//  Closed state: 3-column grid of game tiles (HomeGameTile), then the quiet
//  Upcoming row (LibraryUpcoming, D-17) whose list opens in place below it
//  and scrolls into view, its last row clear of the tab bar (20-13).
//  Saved faces come from the root's snapshot (`SavedGames`); this view never
//  reads a save slot itself.
//  Open state: selected tile at 96pt; all others shrink to 44pt in a
//  horizontal ScrollView strip; HomeDetailPanel appears below, wearing the
//  tile's face and the pin controls (20-08, D-09); pins go straight to the
//  environment's `PinStore`. Tapping the background collapses either.
//  Every tile's long-press menu (and VoiceOver) offers Pin game or Unpin
//  game (20-09); it is the only way to pin Stack and Snake, which have no
//  panel (D-06).
//
//  The top chrome is the shared `appChrome`. This view owns no sheet: Stats
//  (focused on the panel's game), Settings and Video Mode go up through
//  `present` to the root, which presents each once (20-03).
//

import SwiftUI
import DesignKit

struct LibraryView: View {
    /// Pushes a game onto the Library tab's stack.
    let launch: (GameLaunch) -> Void
    /// The Library stack shows this view, not a game.
    let isAtRoot: Bool
    /// The Library tab is the selected tab.
    let isSelected: Bool
    /// The root is presenting a sheet over the tabs.
    let sheetUp: Bool
    /// Asks the root to present a sheet; the root is its one owner.
    let present: (RootSheet) -> Void
    /// The root's saved games; their snapshot feeds the tiles' saved faces.
    let savedGames: SavedGames

    @EnvironmentObject private var themeManager: ThemeManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.settingsStore) private var settingsStore
    @Environment(\.pinStore) private var pinStore

    @State private var expandedKind: GameKind?
    @State private var upcomingOpen = false
    /// Bumped each time the Upcoming list finishes opening; Library scrolls
    /// to its end on the change.
    @State private var upcomingOpened = 0
    @State private var showingComingSoon: GameCard?
    @State private var faces = GridFaces()

    private var theme: Theme { themeManager.theme(using: colorScheme) }
    private var isExpanded: Bool { expandedKind != nil }
    /// The grid's faces are on screen: the tab selected, at the root,
    /// nothing expanded, no sheet.
    private var facesVisible: Bool {
        isSelected && isAtRoot && !isExpanded && !sheetUp
    }

    /// Expansion spring, hard-cut to instant under Reduce Motion or when
    /// animations are disabled in Settings (DESIGN.md §10.2).
    private var expansionSpring: Animation? {
        settingsStore.animationsEnabled && !reduceMotion
            ? .spring(response: 0.42, dampingFraction: 0.78)
            : nil
    }

    /// The end of the open Upcoming list, where opening it scrolls to.
    private static let upcomingEnd = "library.upcoming.end"

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                ZStack(alignment: .top) {
                    theme.colors.background
                        .contentShape(Rectangle())
                        .onTapGesture { collapse() }

                    VStack(spacing: theme.spacing.m) {
                        if !isExpanded {
                            closedGrid
                        } else {
                            openStrip

                            if let kind = expandedKind,
                               let descriptor = GameDescriptor.all.first(where: { $0.kind == kind }) {
                                HomeDetailPanel(
                                    descriptor: descriptor,
                                    theme: theme,
                                    headerFace: faces.tileFace(for: kind),
                                    isPinned: pinStore.contains,
                                    canPinMore: !pinStore.isFull,
                                    onTogglePin: togglePin,
                                    onSelect: { route in
                                        collapse()
                                        launch(GameLaunch(route: route))
                                    },
                                    onStats: {
                                        present(.stats(kind))
                                    }
                                )
                                // A fresh panel per game, so a mode chosen in one
                                // game is not carried into another.
                                .id(kind)
                                .transition(.opacity.combined(with: .move(edge: .bottom)))
                            }
                        }
                    }
                    .padding(.horizontal, theme.spacing.m)
                    .padding(.top, theme.spacing.s)
                    .frame(maxWidth: .infinity, alignment: .top)
                    .animation(expansionSpring, value: expandedKind)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .onChange(of: upcomingOpened) { _, _ in
                // Opening Upcoming scrolls its last row clear of the tab bar
                // (20-13), once the list has finished opening (20-14).
                withAnimation(expansionSpring) { proxy.scrollTo(Self.upcomingEnd, anchor: .bottom) }
            }
        }
        .gridFaces(faces, isVisible: facesVisible)
        .onChange(of: savedGames.snapshot, initial: true) { _, snapshot in
            faces.apply(saved: snapshot.newestByGame.mapValues(\.face))
        }
        .background(theme.colors.background.ignoresSafeArea())
        .navigationTitle(String(localized: "Library"))
        .appChrome(
            theme: theme,
            onVideoMode: { present(.videoMode) },
            onStats: { present(.stats(nil)) },
            onSettings: { present(.settings) }
        )
        .overlay(alignment: .bottom) {
            if let card = showingComingSoon {
                ComingSoonOverlay(
                    title: String(localized: "\(card.title) coming soon"),
                    theme: theme
                )
            }
        }
    }

    // MARK: - Pins (D-09)

    /// Pin or unpin from the panel. `PinStore` refuses a seventh pin; the
    /// panel has already disabled the control that would ask for it.
    private func togglePin(_ pin: PinID) {
        if pinStore.contains(pin) {
            pinStore.unpin(pin)
        } else {
            pinStore.pin(pin)
        }
    }

    // MARK: - Collapse helper

    private func collapse() {
        withAnimation(expansionSpring) {
            expandedKind = nil
            upcomingOpen = false
        }
    }

    // MARK: - Closed grid (no selection)

    private var closedGrid: some View {
        let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
        return VStack(spacing: theme.spacing.xl) {
            LazyVGrid(columns: columns, spacing: 26) {
                ForEach(GameDescriptor.all) { descriptor in
                    gameTile(descriptor, tileSize: 78, showLabel: true)
                }
            }
            LibraryUpcoming(
                theme: theme,
                animation: expansionSpring,
                isOpen: $upcomingOpen,
                onSelect: showComingSoon,
                onOpened: { upcomingOpened += 1 }
            )
            Color.clear.frame(height: 0).id(Self.upcomingEnd)
        }
        .padding(.top, theme.spacing.s)
        .padding(.bottom, theme.spacing.l)
    }

    // MARK: - Open strip (one tile selected)

    private var openStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: theme.spacing.m) {
                ForEach(GameDescriptor.all) { descriptor in
                    let isSelected = expandedKind == descriptor.kind
                    gameTile(descriptor, tileSize: isSelected ? 96 : 44, showLabel: isSelected)
                        .opacity(isSelected ? 1 : 0.45)
                        .blur(radius: isSelected ? 0 : 0.5)
                }
            }
            .padding(.horizontal, theme.spacing.m)
            .padding(.vertical, theme.spacing.s)
        }
        .padding(.horizontal, -theme.spacing.m)
    }

    // MARK: - Tile builders

    private func gameTile(_ descriptor: GameDescriptor, tileSize: CGFloat, showLabel: Bool) -> some View {
        HomeGameTile(
            descriptor: descriptor,
            tileFace: faces.tileFace(for: descriptor.kind),
            tileSize: tileSize,
            showLabel: showLabel,
            theme: theme,
            actions: [PieceAction.pinToggle(
                PinID(kind: descriptor.kind),
                pinTitle: String(localized: "Pin game"),
                unpinTitle: String(localized: "Unpin game"),
                store: pinStore
            )]
        ) {
            // Modeless games (endless arcade — Stack / Snake, captioned "Tap to play")
            // have no mode/difficulty picker, so a tap navigates straight to the game
            // instead of expanding an empty HomeDetailPanel (ARCADE-09).
            if descriptor.modes.isEmpty {
                collapse()
                launch(GameLaunch(route: descriptor.route))
                return
            }
            withAnimation(expansionSpring) {
                upcomingOpen = false
                expandedKind = expandedKind == descriptor.kind ? nil : descriptor.kind
            }
        }
    }

    // MARK: - Coming soon

    /// Shows the "coming soon" overlay for a planned game for 1.8 s.
    private func showComingSoon(_ card: GameCard) {
        showingComingSoon = card
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            if showingComingSoon?.id == card.id { showingComingSoon = nil }
        }
    }
}
