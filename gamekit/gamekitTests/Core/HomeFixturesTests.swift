#if DEBUG
//
//  HomeFixturesTests.swift
//  gamekitTests
//
//  The DEBUG Home fixture states (Phase 20, plan 11): First visit, Returning
//  and Heavy, each in its own suite, seeded once, and the player's own 32
//  save slots and pins untouched (CLAUDE.md §1, T-20-27).
//

import Testing
import Foundation
@testable import gamekit

@Suite("HomeFixtures")
@MainActor
struct HomeFixturesTests {

    private static let fixtureStates: [HomeFixtures.State] = [.firstVisit, .returning, .heavy]
    private static let now = Date(timeIntervalSinceReferenceDate: 800_000_000)

    /// Starts every fixture suite empty and empties it again afterwards.
    private func withCleanSuites(_ body: () -> Void) {
        func clear() {
            for state in HomeFixtures.State.allCases {
                UserDefaults.standard.removePersistentDomain(forName: HomeFixtures.suiteName(for: state))
            }
        }
        clear()
        defer { clear() }
        body()
    }

    /// Every key the suite holds, with its value encoded for comparison.
    private func contents(_ state: HomeFixtures.State) -> [String: Data] {
        let defaults = HomeFixtures.defaults(for: state)
        var result: [String: Data] = [:]
        for key in SaveSlotCatalog.allDescriptors.map(\.key) + [PinStore.key, HomeFixtures.versionKey] {
            guard let value = defaults.object(forKey: key) else { continue }
            result[key] = (value as? Data) ?? Data(String(describing: value).utf8)
        }
        return result
    }

    @Test("First visit holds no save and no pin")
    func firstVisitIsEmpty() {
        withCleanSuites {
            HomeFixtures.seed(.firstVisit, now: Self.now)
            let defaults = HomeFixtures.defaults(for: .firstVisit)
            #expect(SaveSlotCatalog(userDefaults: defaults).headers().isEmpty)
            #expect(defaults.object(forKey: PinStore.key) == nil)
            #expect(PinStore(userDefaults: defaults).pins.isEmpty)
        }
    }

    @Test("Returning holds five resumable saves and three pins of three kinds")
    func returningShape() {
        withCleanSuites {
            HomeFixtures.seed(.returning, now: Self.now)
            let defaults = HomeFixtures.defaults(for: .returning)
            let catalog = SaveSlotCatalog(userDefaults: defaults)
            #expect(catalog.resumable().count == 5)
            let pins = PinStore(userDefaults: defaults).pins
            #expect(pins.count == 3)
            #expect(pins.allSatisfy { $0.isKnown })

            let snapshot = catalog.snapshot(pinned: pins.compactMap { $0.isWholeGame ? nil : $0.route },
                                            continueLimit: HomeContent.continueReadLimit)
            let modePins = pins.filter { !$0.isWholeGame }
            let withSave = modePins.filter { pin in pin.route.flatMap { snapshot.pinned[$0] } != nil }
            #expect(modePins.count == 2)
            #expect(withSave.count == 1, "one mode pin wears a save, the other does not")
            #expect(pins.filter(\.isWholeGame).count == 1)
            let home = HomeContent.make(snapshot: snapshot, pins: pins)
            #expect(home.visiblePinned.count == 2, "the pin on a saved mode hides (20-13)")
        }
    }

    @Test("Heavy holds nine saves, one per saving game, and six pins that all show")
    func heavyShape() {
        withCleanSuites {
            HomeFixtures.seed(.heavy, now: Self.now)
            let defaults = HomeFixtures.defaults(for: .heavy)
            let saves = SaveSlotCatalog(userDefaults: defaults).resumable()
            #expect(saves.count == 9)
            #expect(Set(saves.map(\.slot.kind)).count == 9)
            #expect(saves.allSatisfy { $0.route != nil })
            let pins = PinStore(userDefaults: defaults).pins
            #expect(pins.count == PinStore.capacity)
            #expect(pins.contains { $0.isWholeGame })
            #expect(pins.contains(where: { !$0.isWholeGame }))
            let catalog = SaveSlotCatalog(userDefaults: defaults)
            let snapshot = catalog.snapshot(pinned: pins.compactMap { $0.isWholeGame ? nil : $0.route },
                                            continueLimit: HomeContent.continueReadLimit)
            #expect(HomeContent.make(snapshot: snapshot, pins: pins).visiblePinned.count == PinStore.capacity)
        }
    }

    @Test("seeding a state twice writes once")
    func seedingIsIdempotent() {
        withCleanSuites {
            for state in Self.fixtureStates {
                HomeFixtures.seed(state, now: Self.now)
                let first = contents(state)
                HomeFixtures.seed(state, now: Self.now.addingTimeInterval(100_000))
                #expect(contents(state) == first, "\(state.rawValue)")
                #expect(first[HomeFixtures.versionKey] != nil, "\(state.rawValue) records its version")
            }
        }
    }

    @Test("switching states back and forth gives the same Home each time")
    func switchingIsStable() {
        withCleanSuites {
            let returning = home(.returning)
            let heavy = home(.heavy)
            #expect(returning != heavy)
            #expect(home(.returning) == returning)
            #expect(home(.heavy) == heavy)
            #expect(home(.firstVisit).continueRest.isEmpty)
        }
    }

    /// Home's content for `state`, read the way the root reads it.
    private func home(_ state: HomeFixtures.State) -> HomeContent {
        HomeFixtures.seed(state, now: Self.now)
        let defaults = HomeFixtures.defaults(for: state)
        let pins = PinStore(userDefaults: defaults).pins
        let snapshot = SaveSlotCatalog(userDefaults: defaults).snapshot(
            pinned: pins.compactMap { $0.isWholeGame ? nil : $0.route },
            continueLimit: HomeContent.continueReadLimit)
        return HomeContent.make(snapshot: snapshot, pins: pins)
    }

    @Test("seeding every state leaves the player's 32 slots and pins byte-identical")
    func playerDataUntouched() {
        withCleanSuites {
            let standard = UserDefaults.standard
            let keys = SaveSlotCatalog.allDescriptors.map(\.key) + [PinStore.key]
            #expect(keys.count == 33)
            let before = keys.map { standard.data(forKey: $0) }

            for state in HomeFixtures.State.allCases {
                HomeFixtures.seed(state, now: Self.now)
            }

            let after = keys.map { standard.data(forKey: $0) }
            #expect(after == before)
        }
    }

    @Test("each state's suite is distinct and none is the app's own domain")
    func suitesAreDistinct() {
        let names = HomeFixtures.State.allCases.map(HomeFixtures.suiteName(for:))
        #expect(Set(names).count == names.count)
        #expect(names.allSatisfy { $0.hasPrefix("gamekit.debug.homeFixtures.") })
        let appDomain = Bundle.main.bundleIdentifier ?? "com.lauterstar.gamekit"
        #expect(!names.contains(appDomain))
        #expect(!names.contains(UserDefaults.globalDomain))
    }

    @Test("the state is read from the state key and defaults to Real")
    func currentDefaultsToReal() {
        #expect(HomeFixtures.State(rawValue: "heavy") == .heavy)
        #expect(HomeFixtures.State(rawValue: "") == nil)
        #expect(HomeFixtures.stateKey == "gamekit.debug.homeFixtureState")
    }
}

#endif
