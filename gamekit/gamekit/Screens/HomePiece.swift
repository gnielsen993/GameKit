//
//  HomePiece.swift
//  gamekit
//
//  One piece on Home (Phase 20): a game's mini-board on a filled piece
//  (DESIGN.md §3.8, §3.9), with its title and a caption below. Props only
//  (CLAUDE.md §8.2): Home decides the face, the words and what a tap does.
//
//  The piece is one accessibility element named by `accessibilityText`; a
//  saved face adds the value "In progress", as on a Library tile.
//
//  Actions (20-09, D-09): one list becomes both the long-press context menu
//  on the piece and the element's VoiceOver actions. A disabled action is
//  shown in the menu with its reason and left out for VoiceOver. No
//  actions, no menu (Home passes none while Pinned is in Edit). Every
//  action edits pins only; none reaches a saved game.
//

import SwiftUI
import DesignKit

/// One long-press menu item and VoiceOver action on a game piece.
struct PieceAction: Identifiable {
    let id: String
    let title: String
    let subtitle: String?
    let systemImage: String
    let isEnabled: Bool
    let perform: () -> Void
}

extension PieceAction {
    /// Pin or unpin `pin`. Unpin when it is pinned; otherwise Pin, shown
    /// disabled with the reason when six pins are already set (D-09). Edits
    /// the pin list only.
    static func pinToggle(_ pin: PinID, pinTitle: String, unpinTitle: String, store: PinStore) -> PieceAction {
        if store.contains(pin) {
            return PieceAction(
                id: "unpin", title: unpinTitle, subtitle: nil,
                systemImage: "pin.slash", isEnabled: true
            ) { store.unpin(pin) }
        }
        let full = store.isFull
        return PieceAction(
            id: "pin", title: pinTitle,
            subtitle: full ? String(localized: "Six pins is the most") : nil,
            systemImage: "pin", isEnabled: !full
        ) { store.pin(pin) }
    }
}

extension View {
    /// The piece's context menu, lifted in the piece's own shape, and the
    /// enabled actions for VoiceOver. Nothing when `actions` is empty.
    func pieceActions(_ actions: [PieceAction], radius: CGFloat) -> some View {
        modifier(PieceActionsModifier(actions: actions, radius: radius))
    }
}

/// Attaches to the piece `Button`, after its `.buttonStyle(.piece(...))`.
private struct PieceActionsModifier: ViewModifier {
    let actions: [PieceAction]
    let radius: CGFloat

    func body(content: Content) -> some View {
        content
            .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: radius, style: .continuous))
            .contextMenu {
                ForEach(actions) { item in
                    Button(action: item.perform) {
                        Label(item.title, systemImage: item.systemImage)
                        if let subtitle = item.subtitle { Text(subtitle) }
                    }
                    .disabled(!item.isEnabled)
                }
            }
    }
}

/// How a Home section draws its pieces and its heading. `.standard` is the
/// Stacked arrangement built through 20-10; the DEBUG arrangements (20-11)
/// pass their own, and 20-12 settles which one ships.
struct HomeSectionStyle: Equatable {
    enum Header: Equatable {
        /// A headline above the section.
        case section
        /// A small label, for a row inside a larger block.
        case sublabel
        /// No heading: the arrangement labels the row.
        case hidden
    }

    var pieceSize: CGFloat = 88
    /// Columns at standard text sizes (two at accessibility sizes). Nil
    /// keeps the section's own layout: three across, or one row for Continue.
    var columns: Int?
    var header: Header = .section
    /// Footnote-size titles, for pieces narrower than a headline title.
    var compactTitles = false

    static let standard = HomeSectionStyle()
}

struct HomePiece: View {
    let face: TileFace
    let kind: GameKind
    let title: String
    let caption: String
    let accessibilityText: String
    let size: CGFloat
    let theme: Theme
    /// Long-press menu and VoiceOver actions; none by default.
    var actions: [PieceAction] = []
    /// Footnote-size words, for a compact piece (`HomeSectionStyle`).
    var compactTitle = false
    let action: () -> Void

    private var tint: Color { kind.accentColor(theme: theme) }

    var body: some View {
        VStack(spacing: theme.spacing.s) {
            Button(action: action) {
                MiniBoardView(
                    face: face.face.drawn(onTile: size),
                    theme: theme,
                    tint: tint,
                    onTint: kind.inkOnAccent
                )
                .padding(size * HomeGameTile.faceInsetFraction)
                .frame(width: size, height: size)
            }
            .buttonStyle(.piece(
                theme: theme,
                role: .filled(tint),
                shape: .rounded(theme.radii.card),
                size: .large
            ))
            .pieceActions(actions, radius: theme.radii.card)

            VStack(spacing: theme.spacing.xs) {
                Text(caption)
                    .font(RoundedType.font(compactTitle ? .caption2 : .caption, weight: .semibold))
                    .foregroundStyle(theme.colors.textSecondary)
                Text(title)
                    .font(RoundedType.font(compactTitle ? .footnote : .headline, weight: .semibold))
                    .foregroundStyle(theme.colors.textPrimary)
            }
            .multilineTextAlignment(.center)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .onTapGesture(perform: action)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: accessibilityText))
        .accessibilityValue(face.isSaved ? Text("In progress") : Text(verbatim: ""))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { action() }
        .accessibilityActions {
            ForEach(actions.filter(\.isEnabled)) { item in
                Button(item.title, action: item.perform)
            }
        }
    }
}
