#if DEBUG
//
//  FaceGalleryView.swift
//  gamekit
//
//  DEBUG-only face gallery (Phase 19.2, plan 07). Before Home exists, this
//  is where saved faces are judged: the player's own saves read from their
//  real slots, a fixture save for each of the nine saving games (worst cases
//  included), and all eleven openings. Every face is drawn at 44, 78, 96
//  and 160 pt in the one face palette, with the mapper's crop stated in
//  words. Kept, DEBUG-only, for Phase 20's review of Home.
//
//  Safety (D-09): the player's slots are read only, through the catalog,
//  which cannot write. The fixtures are written to their own suite and read
//  from there. Nothing here stores or removes a value in the player's
//  defaults. Openings play one at a time through the same loop as the
//  drawer, so the gallery shows what a player sees, and holds still with
//  animations off or Reduce Motion on. Compiled out of Release.
//

import SwiftUI
import DesignKit

struct FaceGalleryView: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @Environment(\.colorScheme) private var colorScheme

    @State private var saves: [FaceGalleryEntry] = []
    @State private var fixtures: [FaceGalleryEntry] = []
    @State private var hasLoaded = false
    @State private var isVisible = false
    @State private var playback = FacePlayback<GameKind>(
        entries: FacePlayback<GameKind>.entries(
            order: GameDescriptor.all.map(\.kind),
            saved: [],
            stepCounts: FaceGalleryView.stepCounts
        )
    )

    private var theme: Theme { themeManager.theme(using: colorScheme) }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: theme.spacing.l) {
                sectionHeader("Your saves", note: "Read from this device's real save slots. Never written.")
                if hasLoaded && saves.isEmpty {
                    Text(verbatim: "No saved games on this device.")
                        .font(theme.typography.body)
                        .foregroundStyle(theme.colors.textSecondary)
                        .accessibilityIdentifier("faceGallery.saves.empty")
                }
                ForEach(saves) { FaceGalleryRow(entry: $0, theme: theme) }

                sectionHeader("Fixtures", note: "Example saves kept in their own store, \(FaceGalleryFixtures.suiteName).")
                ForEach(fixtures) { FaceGalleryRow(entry: $0, theme: theme) }

                sectionHeader("Openings", note: "Each game with no save. One plays at a time, as on the drawer.")
                ForEach(GameDescriptor.all.map(\.kind), id: \.self) { kind in
                    FaceGalleryRow(entry: opening(kind), theme: theme)
                }
            }
            .padding(theme.spacing.l)
        }
        .background(theme.colors.background.ignoresSafeArea())
        .navigationTitle(Text(verbatim: "Face gallery"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            load()
            isVisible = true
        }
        .onDisappear { isVisible = false }
        .facePlaybackLoop(
            isVisible: isVisible,
            onTick: { playback.advance() },
            onStop: { playback.reset() }
        )
    }

    private func sectionHeader(_ title: String, note: String) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            Text(verbatim: title)
                .font(theme.typography.title)
                .foregroundStyle(theme.colors.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text(verbatim: note)
                .font(theme.typography.caption)
                .foregroundStyle(theme.colors.textSecondary)
        }
        .padding(.top, theme.spacing.m)
    }

    /// Seeds the fixtures suite (a no-op once seeded), then reads both
    /// catalogs. Only the fixtures suite is ever written.
    private func load() {
        let fixtureDefaults = FaceGalleryFixtures.defaults()
        FaceGalleryFixtures.seed(into: fixtureDefaults)
        saves = SaveSlotCatalog().resumable(limit: nil).map { saved in
            entry(saved, prefix: "faceGallery.saves", caption: FaceCropCaption.text(for: saved.slot))
        }
        fixtures = SaveSlotCatalog(userDefaults: fixtureDefaults).resumable(limit: nil).map { saved in
            entry(saved, prefix: "faceGallery.fixtures", caption: FaceCropCaption.text(for: saved.slot, in: fixtureDefaults))
        }
        hasLoaded = true
    }

    private func entry(_ saved: SavedFace, prefix: String, caption: String) -> FaceGalleryEntry {
        FaceGalleryEntry(
            id: "\(prefix).\(saved.slot.key)",
            kind: saved.slot.kind,
            detail: saved.slot.key,
            caption: caption,
            tileFace: TileFace(face: saved.face, isSaved: true)
        )
    }

    private func opening(_ kind: GameKind) -> FaceGalleryEntry {
        let script = kind.faceScript
        return FaceGalleryEntry(
            id: "faceGallery.openings.\(kind.rawValue)",
            kind: kind,
            detail: "opening, \(script.steps.count) moves",
            caption: FaceCropCaption.opening(kind),
            tileFace: TileFace(face: script.frame(after: playback.frameIndex(for: kind)), isSaved: false)
        )
    }

    private static let stepCounts: [GameKind: Int] = Dictionary(
        uniqueKeysWithValues: GameKind.allCases.map { ($0, $0.faceScript.steps.count) }
    )
}

#endif
