//
//  HomeDetailPanel.swift
//  gamekit
//
//  The mode panel (D-13): one component, shown two ways. Library expands it
//  in place under the selected tile; Home raises it as a sheet for a
//  whole-game pin (RootSheet.modePanel). Props only (CLAUDE.md §8.2): the
//  presenter supplies the face, the pin state and what each tap does.
//
//  Phase 20 (D-09): every mode chip carries its own pin toggle
//  (`HomeModeChip`), and the header has a "Pin game" control for the whole
//  game. The two are labelled apart (D-06). At six pins every control that
//  would add a pin is disabled and one line of text under the header says
//  why; nothing pops up.
//
//  The header wears the game's own face (DESIGN.md §0 rule 4): the newest
//  saved board when the presenter has one, else the opening. It sits on a
//  flat tile in the game's color, because it is not pressable (§0 rule 2).
//
//  Words in the panel are in the theme's text color; the game's color marks
//  only the Pin game and Stats glyphs. A game color as text was unreadable
//  on dark presets (Math Crossword's purple on Dracula, 20-13).
//
//  At accessibility text sizes the header stacks and both chip grids become
//  one column, so the title does not truncate and no mode name hyphenates
//  (19.2 deferred item, research Pitfall 9).
//

import SwiftUI
import DesignKit

struct HomeDetailPanel: View {
    let descriptor: GameDescriptor
    let theme: Theme
    /// What the header tile wears: a saved board or the game's opening.
    let headerFace: TileFace
    let isPinned: (PinID) -> Bool
    /// False at six pins: controls that would add a pin are disabled.
    let canPinMore: Bool
    let onTogglePin: (PinID) -> Void
    var onSelect: (GameRoute) -> Void
    var onStats: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var selectedModeId: String

    /// Size of the header's face tile (the 1.6 icon tile's size).
    private static let headerFaceSize: CGFloat = 64
    /// Narrowest chip column before the grid drops a column.
    private static let chipMinWidth: CGFloat = 140
    /// HIG minimum touch target for the Pin game control.
    private static let minTarget: CGFloat = 44

    init(descriptor: GameDescriptor, theme: Theme, headerFace: TileFace,
         isPinned: @escaping (PinID) -> Bool, canPinMore: Bool,
         onTogglePin: @escaping (PinID) -> Void,
         onSelect: @escaping (GameRoute) -> Void,
         onStats: @escaping () -> Void) {
        self.descriptor = descriptor
        self.theme = theme
        self.headerFace = headerFace
        self.isPinned = isPinned
        self.canPinMore = canPinMore
        self.onTogglePin = onTogglePin
        self.onSelect = onSelect
        self.onStats = onStats
        _selectedModeId = State(initialValue: descriptor.modes.first?.id ?? "")
    }

    private var hasParentChips: Bool { descriptor.modes.first?.route == nil }
    private var isLargeText: Bool { dynamicTypeSize.isAccessibilitySize }
    private var title: String { String(localized: "\(descriptor.titleKey)") }
    private var wholeGame: PinID { PinID(kind: descriptor.kind) }

    private var selectedParent: GameModeChip? {
        descriptor.modes.first(where: { $0.id == selectedModeId })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            if !canPinMore {
                Text(String(localized: "Six pins is the most. Remove one on Home to pin another."))
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.colors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, theme.spacing.s)
            }
            Divider().padding(.vertical, theme.spacing.m)
            modeSection
            statsLink
        }
        .padding(theme.spacing.m)
        .background(
            RoundedRectangle(cornerRadius: theme.radii.card, style: .continuous)
                .fill(theme.colors.surface)
                .shadow(color: theme.colors.textPrimary.opacity(0.10), radius: 16, x: 0, y: 8)
        )
    }

    // MARK: - Header

    @ViewBuilder
    private var header: some View {
        if isLargeText {
            VStack(alignment: .leading, spacing: theme.spacing.s) {
                HStack(alignment: .center, spacing: theme.spacing.m) {
                    faceTile
                    Spacer(minLength: 0)
                    pinGameControl
                }
                titleBlock
            }
        } else {
            HStack(spacing: theme.spacing.m) {
                faceTile
                titleBlock
                Spacer(minLength: 0)
                pinGameControl
            }
        }
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            Text(title)
                .font(theme.typography.headline)
                .foregroundStyle(theme.colors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Text(descriptor.shortMeta)
                .font(theme.typography.caption)
                .foregroundStyle(theme.colors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// The game's face on a flat tile in its color: not a piece, because it
    /// is not pressable (DESIGN.md §0 rule 2).
    private var faceTile: some View {
        let size = Self.headerFaceSize
        let tint = descriptor.kind.accentColor(theme: theme)
        return MiniBoardView(
            face: headerFace.face.drawn(onTile: size),
            theme: theme,
            tint: tint,
            onTint: descriptor.kind.inkOnAccent
        )
        .padding(size * HomeGameTile.faceInsetFraction)
        .frame(width: size, height: size)
        .background(
            RoundedRectangle(cornerRadius: theme.radii.card, style: .continuous)
                .fill(tint)
        )
        .accessibilityHidden(true)
    }

    private var pinGameControl: some View {
        let pinned = isPinned(wholeGame)
        let enabled = pinned || canPinMore
        return Button { onTogglePin(wholeGame) } label: {
            Label {
                Text(pinned ? String(localized: "Unpin game") : String(localized: "Pin game"))
                    .foregroundStyle(enabled ? theme.colors.textPrimary : theme.colors.textTertiary)
            } icon: {
                Image(systemName: pinned ? "pin.fill" : "pin")
                    .foregroundStyle(enabled ? descriptor.kind.accentColor(theme: theme) : theme.colors.textTertiary)
            }
            .font(theme.typography.caption.weight(.semibold))
            .frame(minHeight: Self.minTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .accessibilityLabel(
            pinned ? Text("Unpin the whole game, \(title)") : Text("Pin the whole game, \(title)")
        )
        .accessibilityHint(enabled ? Text(verbatim: "") : Text("Six pins is the most. Remove one on Home first."))
    }

    // MARK: - Mode section

    @ViewBuilder
    private var modeSection: some View {
        if hasParentChips {
            VStack(alignment: .leading, spacing: theme.spacing.s) {
                sectionLabel("MODE")
                modePillRow
                sectionLabel("DIFFICULTY")
                    .padding(.top, theme.spacing.xs)
                if let parent = selectedParent {
                    chipGrid(parent.subModes)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: theme.spacing.s) {
                sectionLabel("MODE / DIFFICULTY")
                chipGrid(descriptor.modes)
            }
        }
    }

    // MARK: - Mode pill row

    private var modePillRow: some View {
        HStack(spacing: theme.spacing.s) {
            ForEach(descriptor.modes) { chip in modePill(chip) }
        }
    }

    private func modePill(_ chip: GameModeChip) -> some View {
        let selected = chip.id == selectedModeId
        return Button { selectedModeId = chip.id } label: {
            Text(String(localized: "\(chip.labelKey)"))
                .font(theme.typography.body.weight(.semibold))
                .foregroundStyle(selected ? .white : theme.colors.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, theme.spacing.s)
                .background(
                    RoundedRectangle(cornerRadius: theme.radii.chip, style: .continuous)
                        .fill(selected ? descriptor.kind.accentColor(theme: theme) : theme.colors.background)
                        .overlay(
                            RoundedRectangle(cornerRadius: theme.radii.chip, style: .continuous)
                                .stroke(
                                    selected ? descriptor.kind.accentColor(theme: theme) : theme.colors.border.opacity(0.6),
                                    lineWidth: 1
                                )
                        )
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Chip grid

    /// Leaf and difficulty chips alike: as many columns as fit at
    /// `chipMinWidth`, one column at accessibility text sizes.
    private func chipGrid(_ chips: [GameModeChip]) -> some View {
        let columns = isLargeText
            ? [GridItem(.flexible())]
            : [GridItem(.adaptive(minimum: Self.chipMinWidth), spacing: theme.spacing.s)]
        return LazyVGrid(columns: columns, spacing: theme.spacing.s) {
            ForEach(chips) { chip in
                if let route = chip.route {
                    modeChip(chip, route: route)
                }
            }
        }
    }

    private func modeChip(_ chip: GameModeChip, route: GameRoute) -> some View {
        let pin = PinID(route: route)
        let label = GameDescriptor.modeLabel(for: route) ?? title
        return HomeModeChip(
            chip: chip,
            route: route,
            modeLabel: label,
            isPinned: pin.map(isPinned) ?? false,
            canPin: pin != nil && canPinMore,
            theme: theme,
            onSelect: { onSelect(route) },
            onTogglePin: { if let pin { onTogglePin(pin) } }
        )
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(theme.typography.caption.monospaced().weight(.semibold))
            .foregroundStyle(theme.colors.textSecondary)
            .kerning(1.4)
    }

    private var statsLink: some View {
        Button(action: onStats) {
            HStack(spacing: theme.spacing.xs) {
                Text(String(localized: "Stats"))
                    .font(theme.typography.caption.weight(.semibold))
                    .foregroundStyle(theme.colors.textPrimary)
                Image(systemName: "chevron.right")
                    .font(theme.typography.caption.weight(.semibold))
                    .foregroundStyle(descriptor.kind.accentColor(theme: theme).opacity(0.7))
            }
        }
        .buttonStyle(.plain)
        .padding(.top, theme.spacing.m)
    }
}
