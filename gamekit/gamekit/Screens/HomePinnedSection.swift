//
//  HomePinnedSection.swift
//  gamekit
//
//  Pinned on Home (Phase 20, D-06, D-12): the player's pins as pieces, in
//  the order they set, three to a row (two at accessibility text sizes).
//  Home draws this section only when a pin exists (D-21). Props only
//  (CLAUDE.md §8.2): Home decides each piece's face and what a tap does.
//
//  A mode pin is titled with its mode ("Sudoku · Free · Medium") and a
//  whole-game pin with its game; a whole-game pin of a game with modes is
//  captioned "All modes" unless it shows a save, so the two kinds read
//  apart (D-06). A pin showing a save is captioned "In progress" (D-11).
//  The app never reorders, adds or removes a pin on its own (vision §4.2).
//
//  Edit (20-09, D-10): the header's Edit and Done switch the section into a
//  state where a pin does not launch, a remove control sits on its corner,
//  and dragging a pin moves it. The drag is a custom `DragGesture` that
//  needs no long press (research Q6); `PinReorder` turns the finger's
//  travel into the drop index, and only a completed drop reports a move.
//  A cancelled drag (the system took the touch, the app left the
//  foreground) settles back and changes nothing. Removing a pin removes a
//  shortcut only; no save is touched (D-20).
//
//  VoiceOver: every pin, in Edit or not, offers Move earlier, Move later and
//  Remove pin, and a move announces the pin's new position.
//
//  Faces (20-10): Home's `face` closure gives a saved pin its still board
//  and an unsaved pin its turn in Home's one-at-a-time playback (D-04, D-05).
//
//  The piece size is a working value, settled with Gabe in 20-12.
//

import SwiftUI
import DesignKit

struct HomePinnedSection: View {
    let pieces: [PinnedPiece]
    let theme: Theme
    let face: (PinnedPiece) -> TileFace
    let onTap: (PinnedPiece) -> Void
    let isEditing: Bool
    let onToggleEdit: () -> Void
    let onRemove: (PinID) -> Void
    /// Moves the pin at the first index so it ends at the second
    /// (`PinStore.move(from:to:)`).
    let onMove: (Int, Int) -> Void
    /// Each pin's long-press menu and VoiceOver actions (Unpin); Home passes
    /// none in Edit, where a pin carries no menu.
    var actions: (PinnedPiece) -> [PieceAction] = { _ in [] }
    /// Piece size, columns and heading (20-11 arrangements).
    var style: HomeSectionStyle = .standard

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.settingsStore) private var settingsStore

    /// The pin under the finger and how far it has travelled.
    @State private var dragIndex: Int?
    @State private var dragTranslation: CGSize = .zero
    /// True while a drag gesture is live; resets on its own when the system
    /// cancels the gesture, which is how a cancelled drag is noticed.
    @GestureState private var isDragging = false
    @State private var gridSize: CGSize = .zero
    /// Counts completed drops that moved a pin; drives the drop haptic.
    @State private var drops = 0

    /// Working size of a pinned piece, settled in 20-12. Three fit across
    /// a 375 pt screen with Home's margins.
    static let pieceSize: CGFloat = 88
    /// HIG minimum touch target, for Edit, Done and the remove control.
    static let minTarget: CGFloat = 44

    /// Three to a row; two at accessibility text sizes, where a third
    /// column would break a game's name across lines.
    private var columnCount: Int { dynamicTypeSize.isAccessibilitySize ? 2 : (style.columns ?? 3) }

    private var motion: Bool { settingsStore.animationsEnabled && !reduceMotion }

    /// The settle after a drop, instant when motion is off (DESIGN.md §10.2).
    private var settle: Animation? {
        motion ? .spring(response: theme.motion.normal, dampingFraction: 0.82) : nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.m) {
            if style.header != .hidden { header }

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: theme.spacing.m, alignment: .top), count: columnCount),
                alignment: .center,
                spacing: theme.spacing.l
            ) {
                ForEach(Array(pieces.enumerated()), id: \.element.id) { index, piece in
                    cell(piece, at: index)
                }
            }
            .onGeometryChange(for: CGSize.self) { $0.size } action: { gridSize = $0 }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onChange(of: isDragging) { _, active in
            // The gesture ended without `onEnded`: put the pin back.
            guard !active, dragIndex != nil else { return }
            withAnimation(settle) {
                dragIndex = nil
                dragTranslation = .zero
            }
        }
        .sensoryFeedback(.selection, trigger: drops) { _, _ in settingsStore.hapticsEnabled }
    }

    private var header: some View {
        HStack {
            Text(String(localized: "Pinned"))
                .font(style.header == .sublabel ? theme.typography.caption.weight(.semibold) : theme.typography.headline)
                .foregroundStyle(style.header == .sublabel ? theme.colors.textSecondary : theme.colors.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: theme.spacing.m)
            Button(action: onToggleEdit) {
                Text(isEditing ? String(localized: "Done") : String(localized: "Edit"))
                    .font((style.header == .sublabel ? theme.typography.caption : theme.typography.body)
                        .weight(isEditing ? .semibold : .regular))
                    .foregroundStyle(theme.colors.accentPrimary)
                    .frame(minWidth: Self.minTarget, minHeight: Self.minTarget, alignment: .trailing)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(isEditing ? Text("Stops editing pins") : Text("Reorder or remove pins"))
        }
    }

    // MARK: - One pin

    @ViewBuilder
    private func cell(_ piece: PinnedPiece, at index: Int) -> some View {
        let dragged = dragIndex == index
        HomePiece(
            face: face(piece),
            kind: piece.kind,
            title: Self.wrappable(piece.title),
            caption: piece.caption,
            accessibilityText: piece.accessibilityText,
            size: style.pieceSize,
            theme: theme,
            actions: actions(piece),
            compactTitle: style.compactTitles
        ) {
            // In Edit a pin does not launch (D-10).
            if !isEditing { onTap(piece) }
        }
        .accessibilityActions { moveActions(piece, at: index) }
        // In Edit the piece only drags. The drag sits beneath the remove
        // control, so a tap on the control still reaches it.
        .highPriorityGesture(drag(index), including: isEditing ? .all : .subviews)
        .overlay(alignment: .top) {
            if isEditing { removeControl(piece) }
        }
        .frame(maxWidth: .infinity, alignment: .top)
        .offset(dragged ? dragTranslation : .zero)
        .zIndex(dragged ? 1 : 0)
    }

    /// Move earlier, Move later and Remove pin for VoiceOver, in Edit or not.
    /// The first pin has no Move earlier and the last no Move later.
    @ViewBuilder
    private func moveActions(_ piece: PinnedPiece, at index: Int) -> some View {
        if index > 0 {
            Button(String(localized: "Move earlier")) { move(index, to: index - 1) }
        }
        if index < pieces.count - 1 {
            Button(String(localized: "Move later")) { move(index, to: index + 1) }
        }
        Button(String(localized: "Remove pin")) { onRemove(piece.pin) }
    }

    private func removeControl(_ piece: PinnedPiece) -> some View {
        HStack(spacing: 0) {
            Button {
                onRemove(piece.pin)
            } label: {
                Image(systemName: "minus.circle.fill")
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(theme.colors.textPrimary, theme.colors.surfaceElevated)
                    .font(theme.typography.title)
                    .background(Circle().stroke(theme.colors.border))
                    .frame(width: Self.minTarget, height: Self.minTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(verbatim: String(localized: "Remove pin, \(piece.title)")))
            // The control's center sits on the piece's top-leading corner.
            .offset(x: -Self.minTarget / 2, y: -Self.minTarget / 2)
            Spacer(minLength: 0)
        }
        .frame(width: style.pieceSize)
    }

    // MARK: - Drag

    /// One cell's pitch: the item plus the spacing after it.
    private var cellSize: CGSize {
        let rows = (pieces.count + columnCount - 1) / columnCount
        guard rows > 0, gridSize.width > 0 else { return .zero }
        return CGSize(
            width: (gridSize.width + theme.spacing.m) / CGFloat(columnCount),
            height: (gridSize.height + theme.spacing.l) / CGFloat(rows)
        )
    }

    /// Follows the finger from the first touch (no long press, D-10). The
    /// global space keeps the translation steady while the pin moves.
    private func drag(_ index: Int) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .updating($isDragging) { _, state, _ in state = true }
            .onChanged { value in
                guard dragIndex == nil || dragIndex == index else { return }
                dragIndex = index
                dragTranslation = value.translation
            }
            .onEnded { value in
                guard dragIndex == nil || dragIndex == index else { return }
                let target = PinReorder.targetIndex(
                    from: index,
                    translation: value.translation,
                    cellSize: cellSize,
                    columns: columnCount,
                    count: pieces.count
                )
                withAnimation(settle) {
                    if target != index { onMove(index, target) }
                    dragIndex = nil
                    dragTranslation = .zero
                }
                if target != index {
                    drops += 1
                    announce(target)
                }
            }
    }

    private func move(_ index: Int, to target: Int) {
        guard pieces.indices.contains(target) else { return }
        withAnimation(settle) { onMove(index, target) }
        announce(target)
    }

    private func announce(_ target: Int) {
        let text = String(localized: "Moved to position \(target + 1) of \(pieces.count)")
        UIAccessibility.post(notification: .announcement, argument: text)
    }

    /// Binds each " · " to the word before it, so a title that wraps ends a
    /// line with the dot ("Sudoku · Free ·" / "Easy") instead of starting
    /// one with it. Display only; VoiceOver reads `accessibilityText`.
    static func wrappable(_ title: String) -> String {
        title.replacingOccurrences(of: " · ", with: "\u{00A0}· ")
    }
}
