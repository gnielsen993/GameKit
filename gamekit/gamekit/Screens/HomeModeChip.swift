//
//  HomeModeChip.swift
//  gamekit
//
//  One mode chip in the mode panel (Phase 20, D-09): the chip itself, which
//  launches the mode, and beside it a separate 44 by 44 pt pin toggle, drawn
//  inside the same chip outline. They are two sibling buttons, so VoiceOver
//  reads two elements and a tap on one can never fire the other.
//
//  The chip's label stays the mode's name ("Easy", "Easy, 9×9 · 10"), which
//  is how the UI tests find it. The toggle is labelled "Pin " or "Unpin "
//  plus the full mode label ("Pin Sudoku · Free · Medium"), so it never
//  begins with a mode name and is told apart from the panel's "Pin the whole
//  game" control (D-06).
//
//  At six pins (`canPin` false) a toggle that would add a pin is disabled
//  and its hint says why; the panel states the limit once in text. Nothing
//  pops up (CONTEXT discretion: the seventh pin).
//
//  Props only (CLAUDE.md §8.2): the panel decides the route, the label and
//  what each tap does.
//

import SwiftUI
import DesignKit

struct HomeModeChip: View {
    let chip: GameModeChip
    let route: GameRoute
    let modeLabel: String
    let isPinned: Bool
    let canPin: Bool
    let theme: Theme
    let onSelect: () -> Void
    let onTogglePin: () -> Void

    /// HIG minimum touch target for the pin toggle.
    private static let pinTarget: CGFloat = 44

    private var pinEnabled: Bool { isPinned || canPin }

    var body: some View {
        HStack(spacing: 0) {
            Button(action: onSelect) { label }
                .buttonStyle(.plain)
            pinToggle
        }
        .background(
            RoundedRectangle(cornerRadius: theme.radii.chip, style: .continuous)
                .fill(theme.colors.background)
                .overlay(
                    RoundedRectangle(cornerRadius: theme.radii.chip, style: .continuous)
                        .stroke(theme.colors.border.opacity(0.6), lineWidth: 1)
                )
        )
    }

    private var label: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            Text(String(localized: "\(chip.labelKey)"))
                .font(theme.typography.body.weight(.semibold))
                .foregroundStyle(theme.colors.textPrimary)
            if !chip.detailKey.isEmpty {
                Text(chip.detailKey.uppercased())
                    .font(theme.typography.caption.monospaced().weight(.medium))
                    .foregroundStyle(theme.colors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, minHeight: Self.pinTarget, alignment: .leading)
        .padding(.leading, theme.spacing.s)
        .padding(.vertical, theme.spacing.s)
        .contentShape(Rectangle())
    }

    private var pinToggle: some View {
        Button(action: onTogglePin) {
            Image(systemName: isPinned ? "pin.fill" : "pin")
                .font(theme.typography.body.weight(.semibold))
                .foregroundStyle(pinColor)
                .frame(width: Self.pinTarget, height: Self.pinTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!pinEnabled)
        .accessibilityLabel(isPinned ? Text("Unpin \(modeLabel)") : Text("Pin \(modeLabel)"))
        .accessibilityHint(pinEnabled ? Text(verbatim: "") : Text("Six pins is the most. Remove one on Home first."))
    }

    private var pinColor: Color {
        if isPinned { return route.kind.accentColor(theme: theme) }
        return pinEnabled ? theme.colors.textSecondary : theme.colors.textTertiary
    }
}
