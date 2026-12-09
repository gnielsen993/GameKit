//
//  RootTabView.swift
//  gamekit
//
//  Root scene wrapper. Phase 20 (D-14, D-15): a system tab bar with exactly
//  two tabs, Home and Library, each with its own NavigationStack and path.
//  Both stacks register the one destination switch (`gameDestinations()`),
//  which hides the tab bar while a game is open; Back pops the stack the
//  game was pushed on, so it lands on the tab it was launched from. A cold
//  launch always opens on Home: the selection is plain view state, never
//  persisted.
//
//  Sheets (20-03): both tabs carry the same chrome (`appChrome`, Video Mode
//  and the profile menu) and hand every request up through `present`. The
//  root is the one owner: a single `.sheet(item:)` on the TabView presents
//  Settings, Video Mode or Stats. No tab content declares a sheet, because
//  both tabs stay alive and would each present it.
//
//  DEBUG launch argument (UI tests only, read once for the initial tab):
//  `--start-tab library` opens on the Library tab, so tests that enter a
//  game through the grid start where the grid is. Like `--returning-launch`
//  and `--fresh-launch` in GameKitApp, it is parsed inside `#if DEBUG` only;
//  a Release build always opens on Home (D-15).
//
//  Saved games (20-06): the root owns the one `SavedGames` both tabs read
//  and is the only place that rescans it: on first appearance of the tabs,
//  when either stack returns to its root, when the app becomes active and
//  when a sheet closes (Reset all stats and account deletion clear saves
//  from Settings). Home's path is a `NavigationPath`, since it carries both
//  game launches and the See all list.
//
//  Pins (20-08): every rescan also reads the saved boards of pinned modes,
//  and the root rescans when the pins change. A whole-game pin on Home asks
//  for `RootSheet.modePanel`, the same panel Library expands in place
//  (D-13), raised as a sheet; choosing a chip closes it and pushes the game
//  on Home's stack, so Back returns to Home.
//
//  Fixture states (20-11, DEBUG only): when `HomeFixtures.current` is not
//  Real, Home reads saves and pins from that state's own suite, its launches
//  do nothing and it cannot raise a mode panel, so no tap reaches a real save.
//  Library keeps the real store and launches. The state is read once at
//  launch, from the launch-argument domain (a UI test passes
//  `-gamekit.debug.homeFixtureState`). In Release the branch does not exist
//  and Home receives the real objects.
//
//  RootTabView retains the IntroFlow + scenePhase + AuthStore wiring on its
//  outer Group so those side effects keep firing exactly once at the scene
//  root; no tab content carries a scenePhase side effect.
//
//  P5 (D-23, SHELL-04): routes directly to the 3-step IntroFlowView when
//  settingsStore.hasSeenIntro is false. IntroFlowView writes the flag on
//  Skip / Done, then the root crossfades to the tabs. Returning launches
//  construct the tabs directly, so neither path flashes the other.
//
//  P6 (D-13/D-14): observes scenePhase to call
//  AuthStore.validateOnSceneActive() on every .active transition (D-14
//  silent revocation catch). On authStore.isSignedIn transition from true
//  to false (revocation) flips settingsStore.cloudSyncEnabled = false and
//  reconfigures the container to .none in the same session; same-store-path
//  lock (D-08) preserves local data and cloud rows.
//
//  The root-level "quit and reopen" Restart prompt (D-03/D-04/D-05) was
//  removed 2026-07-27. It existed only because the container's sync mode was
//  fixed at launch; AppStartupController.reconfigure(cloudSyncEnabled:) now
//  swaps it live, so there is nothing left for the user to do by hand.
//

import SwiftUI
import DesignKit

enum AppTab: Hashable {
    case home
    case library
}

/// Every sheet the root presents. `stats` carries the game to focus, or nil
/// for all games.
enum RootSheet: Identifiable, Hashable {
    case settings
    case videoMode
    case stats(GameKind?)
    /// A game's mode panel, raised from a whole-game pin on Home (D-13).
    case modePanel(GameKind)

    var id: Self { self }
}

struct RootTabView: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.settingsStore) private var settingsStore
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.authStore) private var authStore
    @Environment(\.appStartupController) private var startupController
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.pinStore) private var pinStore

    /// Always Home on a cold launch (D-15); never persisted. DEBUG builds
    /// honor `--start-tab library` for UI tests.
    @State private var selection: AppTab = RootTabView.initialTab
    @State private var homePath = NavigationPath()
    @State private var libraryPath: [GameLaunch] = []
    @State private var sheet: RootSheet?
    @State private var savedGames = SavedGames()
    #if DEBUG
    @State private var fixture = HomeFixtures.source(for: HomeFixtures.current)
    #endif

    private static var initialTab: AppTab {
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        if let index = arguments.firstIndex(of: "--start-tab"),
           arguments.indices.contains(index + 1),
           arguments[index + 1] == "library" {
            return .library
        }
        #endif
        return .home
    }

    private var theme: Theme { themeManager.theme(using: colorScheme) }
    private var destinationAnimation: Animation? {
        settingsStore.animationsEnabled && !reduceMotion
            ? .easeOut(duration: theme.motion.normal)
            : nil
    }

    var body: some View {
        Group {
            if settingsStore.hasSeenIntro {
                tabs
                    .transition(.opacity)
            } else {
                IntroFlowView()
                    .transition(.opacity)
            }
        }
        .tint(theme.colors.accentPrimary)
        .animation(destinationAnimation, value: settingsStore.hasSeenIntro)
        .onChange(of: scenePhase) { _, newPhase in
            // D-14: validate stored Apple credential on every .active transition.
            // AuthStore.validateOnSceneActive early-returns when not signed in
            // (Pitfall G mitigation — no network call without stored userID).
            if newPhase == .active {
                rescan()
                Task {
                    await authStore.validateOnSceneActive()
                }
            }
        }
        .onChange(of: authStore.isSignedIn) { wasSignedIn, isNowSignedIn in
            // T-06-08 + D-13: when revocation clears the Keychain (isSignedIn
            // flips true→false), turn the cloud-sync flag off and drop the
            // container to .none in the same session. Same-store-path (D-08)
            // preserves all local rows. Cloud rows remain on iCloud server
            // (Pitfall 4).
            if wasSignedIn && !isNowSignedIn {
                settingsStore.cloudSyncEnabled = false
                Task { await startupController?.reconfigure(cloudSyncEnabled: false) }
            }
        }
    }

    private var tabs: some View {
        TabView(selection: $selection) {
            NavigationStack(path: $homePath) {
                HomeView(
                    launch: { if !isFixture { homePath.append($0) } },
                    isAtRoot: homePath.isEmpty,
                    present: presentFromHome,
                    savedGames: homeSavedGames,
                    openSavedGames: { homePath.append(SavedGamesRoute()) },
                    pinStore: homePinStore,
                    isSelected: selection == .home,
                    sheetUp: sheet != nil
                )
                #if DEBUG
                .environment(\.homeFixtureState, fixture?.state ?? .real)
                #endif
                .gameDestinations()
            }
            .tabItem { Label(String(localized: "Home"), systemImage: "house") }
            .tag(AppTab.home)

            NavigationStack(path: $libraryPath) {
                LibraryView(
                    launch: { libraryPath.append($0) },
                    isAtRoot: libraryPath.isEmpty,
                    isSelected: selection == .library,
                    sheetUp: sheet != nil,
                    present: { sheet = $0 },
                    savedGames: savedGames
                )
                .gameDestinations()
            }
            .tabItem { Label(String(localized: "Library"), systemImage: "square.grid.2x2") }
            .tag(AppTab.library)
        }
        .task { rescan() }
        // A Daily belongs to its day (20-13): when the day turns while the
        // app is open, rescan so yesterday's Daily stops being offered.
        .task {
            for await _ in NotificationCenter.default.notifications(named: .NSCalendarDayChanged) {
                rescan()
            }
        }
        .onChange(of: homePath.isEmpty) { _, atRoot in
            if atRoot { rescan() }
        }
        .onChange(of: libraryPath.isEmpty) { _, atRoot in
            if atRoot { rescan() }
        }
        .onChange(of: sheet) { _, presented in
            guard presented == nil else { return }
            rescan()
        }
        .onChange(of: pinStore.pins) { _, _ in rescan() }
        #if DEBUG
        .onChange(of: fixture?.pinStore.pins) { _, _ in fixture?.rescan() }
        #endif
        .sheet(item: $sheet) { item in
            switch item {
            case .settings:
                SettingsView()
            case .videoMode:
                HomeVideoModeSheet()
            case .stats(let kind):
                StatsView(focusedKind: kind)
            case .modePanel(let kind):
                modePanelSheet(kind)
            }
        }
    }

    /// Rescan the saves, including the slots of pinned modes.
    private func rescan() {
        savedGames.rescan(pinned: pinStore.pins.filter { !$0.isWholeGame }.compactMap(\.route))
        #if DEBUG
        fixture?.rescan()
        #endif
    }

    // MARK: - What Home reads (real, or a DEBUG fixture state)

    private var isFixture: Bool {
        #if DEBUG
        return fixture != nil
        #else
        return false
        #endif
    }

    private var homeSavedGames: SavedGames {
        #if DEBUG
        if let fixture { return fixture.savedGames }
        #endif
        return savedGames
    }

    private var homePinStore: PinStore {
        #if DEBUG
        if let fixture { return fixture.pinStore }
        #endif
        return pinStore
    }

    /// Home's sheet requests; in a fixture state a mode panel is not raised,
    /// since choosing a mode there would launch against the real slots.
    private func presentFromHome(_ request: RootSheet) {
        if isFixture, case .modePanel = request { return }
        sheet = request
    }

    // MARK: - Mode panel sheet (D-13)

    @ViewBuilder
    private func modePanelSheet(_ kind: GameKind) -> some View {
        if let descriptor = GameDescriptor.all.first(where: { $0.kind == kind }) {
            ScrollView {
                HomeDetailPanel(
                    descriptor: descriptor,
                    theme: theme,
                    headerFace: modePanelFace(kind),
                    isPinned: pinStore.contains,
                    canPinMore: !pinStore.isFull,
                    onTogglePin: togglePin,
                    onSelect: { route in
                        // Close and push in one action: the game lands on
                        // Home's stack, and Back returns to Home.
                        sheet = nil
                        homePath.append(GameLaunch(route: route))
                    },
                    onStats: { sheet = .stats(kind) }
                )
                .padding(theme.spacing.m)
            }
            .scrollBounceBehavior(.basedOnSize)
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
            .presentationBackground(theme.colors.surface)
        }
    }

    /// The game's newest saved board, still, else its opening.
    private func modePanelFace(_ kind: GameKind) -> TileFace {
        if let saved = savedGames.snapshot.newestByGame[kind] {
            return TileFace(face: saved.face, isSaved: true)
        }
        return TileFace(face: kind.faceScript.opening, isSaved: false)
    }

    private func togglePin(_ pin: PinID) {
        if pinStore.contains(pin) {
            pinStore.unpin(pin)
        } else {
            pinStore.pin(pin)
        }
    }
}
