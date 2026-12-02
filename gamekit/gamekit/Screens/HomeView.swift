//
//  HomeView.swift
//  gamekit
//
//  The Home tab (Phase 20). Home leads with one thing (DESIGN.md §0 rule 1,
//  D-19): the newest unfinished game, resumed in one tap with no prompt
//  (D-07), or a first game when nothing is saved. There is no empty section
//  and no placeholder (D-21).
//
//  Home only reads saves. It asks the catalog for the resumable ones on
//  first appearance, on returning from a game and when the app becomes
//  active; nothing here stores or removes a slot. The root owns the stack
//  and its path; this view hands launches up through `launch`, and sheet
//  requests from the shared chrome (`appChrome`) up through `present`.
//
//  The lead's size is a working value; the arrangement and sizes are chosen
//  with Gabe on device in 20-12.
//

import SwiftUI
import DesignKit

struct HomeView: View {
    /// Pushes a game onto the Home tab's stack.
    let launch: (GameLaunch) -> Void
    /// The Home stack shows this view, not a game.
    let isAtRoot: Bool
    /// Asks the root to present a sheet; the root is its one owner.
    let present: (RootSheet) -> Void

    @EnvironmentObject private var themeManager: ThemeManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase

    @State private var saves: [SavedFace] = []

    /// Working size of the lead piece, settled in 20-12.
    private static let leadSize: CGFloat = 120

    private var theme: Theme { themeManager.theme(using: colorScheme) }

    var body: some View {
        ScrollView {
            VStack(spacing: theme.spacing.m) {
                leadPiece
            }
            .padding(.horizontal, theme.spacing.m)
            .padding(.top, theme.spacing.l)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(theme.colors.background.ignoresSafeArea())
        .navigationTitle(String(localized: "Home"))
        .appChrome(
            theme: theme,
            onVideoMode: { present(.videoMode) },
            onStats: { present(.stats(nil)) },
            onSettings: { present(.settings) }
        )
        .task { rescan() }
        .onChange(of: isAtRoot) { _, atRoot in
            if atRoot { rescan() }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { rescan() }
        }
    }

    // MARK: - Lead

    @ViewBuilder
    private var leadPiece: some View {
        switch HomeContent.lead(from: saves) {
        case .resume(let saved):
            if let route = saved.route {
                let label = Self.title(for: route)
                HomePiece(
                    face: TileFace(face: saved.face, isSaved: true),
                    kind: saved.slot.kind,
                    title: label,
                    caption: String(localized: "Resume"),
                    accessibilityText: String(localized: "Resume \(label)"),
                    size: Self.leadSize,
                    theme: theme
                ) {
                    launch(GameLaunch(route: route, entry: .resume))
                }
            }
        case .featured(let route):
            let label = Self.title(for: route)
            HomePiece(
                face: TileFace(face: route.kind.faceScript.opening, isSaved: false),
                kind: route.kind,
                title: label,
                caption: String(localized: "A good place to start"),
                accessibilityText: String(localized: "Play \(label)"),
                size: Self.leadSize,
                theme: theme
            ) {
                launch(GameLaunch(route: route))
            }
        }
    }

    /// "Sudoku · Free · Easy"; the game's title when the route names no mode.
    private static func title(for route: GameRoute) -> String {
        if let label = GameDescriptor.modeLabel(for: route) { return label }
        let titleKey = GameDescriptor.all.first(where: { $0.kind == route.kind })?.titleKey ?? ""
        return String(localized: String.LocalizationValue(titleKey))
    }

    /// Reread the resumable saves; keep only those whose slot knows its
    /// route, so every piece can open its board. A full read: 20-06
    /// replaces it with the shared snapshot and its read budget.
    private func rescan() {
        let next = SaveSlotCatalog().resumable().filter { $0.route != nil }
        if next != saves { saves = next }
    }
}
