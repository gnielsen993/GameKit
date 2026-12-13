//
//  MinesweeperCellView.swift
//  gamekit
//
//  Single Minesweeper tile. Three responsibilities:
//    1. Render the cell's current visual (background fill + glyph) per
//       (cell.state x cell.isMine x gameState).
//    2. Compose the long-press-vs-tap gesture
//       (LongPressGesture(0.25).exclusively(before: TapGesture()))
//       — load-bearing for SC1; the 0.25s constant is locked by ROADMAP and
//       zero-misfire-tested on iPhone SE-class hardware.
//    3. Bake `accessibilityLabel` at view creation (D-19), 1-indexed row/col.
//
//  Phase 3 invariants (per D-17, D-18, D-19, RESEARCH §Pattern 1 + §Pattern 5):
//    - .exclusively(before:) — NEVER .simultaneously(with:) (Pitfall 7 fires both)
//    - 0.25s long-press threshold — locked by ROADMAP SC1; do not change
//    - Loss-state mine reveal is INSTANT in P3 (no animation) — D-18 explicitly
//      defers the cascade to P5. P3 lays out switch arms so P5 can layer
//      `phase: MinesweeperPhase` enum changes without touching V/VM contracts.
//    - Adjacency text color reads `theme.gameNumber(n)` — semantic token
//      (THEME-02); Plan 01 added the token, this view consumes it.
//    - Zero Color(...) literals — FOUND-07 pre-commit hook rejects (RESEARCH
//      Pitfall 7).
//

import SwiftUI
import DesignKit

struct MinesweeperCellView: View {
    let cell: MinesweeperCell
    let index: MinesweeperIndex
    let cellSize: CGFloat
    let theme: Theme
    let gameState: MinesweeperGameState

    // P5 (D-04/D-07) — animation/haptic orchestration props (props-only).
    // Gating-at-source: when `hapticsEnabled` is false, the trigger value
    // is constant 0 so `.sensoryFeedback` never fires (the modifier is
    // value-driven, not event-driven). When `reduceMotion` is true the
    // `.symbolEffect(.bounce)` value is 0 so the symbol does not animate
    // (defensive belt-and-suspenders to system-level handling per D-04).
    let hapticsEnabled: Bool
    let reduceMotion: Bool
    /// The ordered engine result is decorative only: state already lands in
    /// its final destination before this bounded cap-opening emphasis runs.
    let revealMotionEnabled: Bool
    let revealDelay: TimeInterval
    let revealEmphasisActive: Bool
    let revealCount: Int
    let flagToggleCount: Int

    // Loss-cascade orchestration. Both flags flip true together when
    // animations are off (or Reduce Motion is on); when animations are on,
    // the GameView Tasks them in sequence: mines wave first, then wrong
    // flags pop ~0.6s later.
    let lossMinesRevealed: Bool
    let lossWrongFlagsPopped: Bool
    /// Trip-mine index — wave origin for the per-cell stagger. nil while
    /// not in a loss state.
    let lossTripIdx: MinesweeperIndex?

    let onTap: (MinesweeperIndex) -> Void
    let onLongPress: (MinesweeperIndex) -> Void
    /// This square is the one the hint recommends opening.
    var isHintSafe: Bool = false
    /// This revealed number is part of the hint's argument.
    var isHintEvidence: Bool = false
    /// A solver-inferred mine, rendered as a temporary marker rather than a
    /// player flag.
    var isHintInferredMine: Bool = false

    @State private var isRevealEmphasisVisible = false

    /// Solid ring on the recommended square, softer ring on the numbers that
    /// prove it — so the sentence has something to point at and the argument
    /// is checkable rather than a claim to trust.
    @ViewBuilder
    private var hintOverlay: some View {
        if isHintSafe {
            RoundedRectangle(cornerRadius: theme.radii.button, style: .continuous)
                .stroke(theme.colors.accentPrimary, lineWidth: 3)
                .allowsHitTesting(false)
        } else if isHintEvidence {
            RoundedRectangle(cornerRadius: theme.radii.button, style: .continuous)
                .stroke(theme.colors.accentPrimary.opacity(0.65), lineWidth: 2)
                .allowsHitTesting(false)
        } else if isHintInferredMine {
            ZStack {
                RoundedRectangle(cornerRadius: theme.radii.button, style: .continuous)
                    .stroke(theme.colors.danger, lineWidth: 2)
                Image(systemName: "burst.fill")
                    .font(.system(size: max(10, cellSize * 0.36), weight: .semibold))
                    .foregroundStyle(theme.colors.danger)
            }
            .allowsHitTesting(false)
        }
    }

    var body: some View {
        tileSurface
            .frame(width: cellSize, height: cellSize)
            .overlay(hintOverlay)
            .overlay(
                glyph
                    // Loss cascade: per-cell delay based on chebyshev distance
                    // from the trip cell so mines reveal as a wave radiating
                    // outward. Wrong-flag pop uses the same timing curve but
                    // starts after the mines wave finishes (orchestrated in
                    // GameView).
                    .animation(
                        reduceMotion
                            ? nil
                            : .easeOut(duration: 0.28).delay(lossWaveDelay),
                        value: lossMinesRevealed
                    )
                    .animation(
                        reduceMotion
                            ? nil
                            : .spring(response: 0.32, dampingFraction: 0.55).delay(lossWaveDelay * 0.5),
                        value: lossWrongFlagsPopped
                    )
            )
            .overlay(revealEmphasis)
            .task(id: revealEmphasisID) {
                // A new reveal or flag event changes the task identity and
                // cancels this cell's pending emphasis before it can appear.
                isRevealEmphasisVisible = false
                guard revealEmphasisActive, revealMotionEnabled else { return }
                if revealDelay > 0 {
                    try? await Task.sleep(for: .seconds(revealDelay))
                }
                guard !Task.isCancelled else { return }
                isRevealEmphasisVisible = true
                try? await Task.sleep(for: .milliseconds(120))
                guard !Task.isCancelled else { return }
                isRevealEmphasisVisible = false
            }
            .overlay(
                Rectangle()
                    .stroke(theme.colors.textPrimary.opacity(0.18), lineWidth: 0.5)
            )
            .contentShape(Rectangle())
            .gesture(
                LongPressGesture(minimumDuration: 0.25)
                    .exclusively(before: TapGesture())
                    .onEnded { result in
                        switch result {
                        case .first:
                            onLongPress(index)        // long-press won
                        case .second:
                            onTap(index)              // tap won
                        }
                    }
            )
            .accessibilityElement(children: .ignore)  // RESEARCH Pitfall 5
            .accessibilityLabel(accessibilityLabelKey)
            .accessibilityValue(isHintSafe ? Text("Hint: safe to open") : isHintEvidence ? Text("Hint evidence") : isHintInferredMine ? Text("Hint: inferred mine") : Text(""))
            .accessibilityAddTraits(.isButton)
    }

    // MARK: - Tile background
    //
    // revealed = surface (touched / been-here tone)
    // hidden / flagged = surfaceElevated (unrevealed affordance)
    // mineHit = danger (the "you stepped here" highlight per D-17 step 1)

    @ViewBuilder
    private var tileSurface: some View {
        if needsHiddenTint {
            hiddenPieceCap
        } else {
            tileBackground
        }
    }

    /// Hidden and flagged cells wear the approved Medium piece depth without
    /// becoming Buttons. The unchanged outer frame remains the stationary
    /// owner of the exclusive 0.25-second hold/tap gesture below.
    private var hiddenPieceCap: some View {
        let depth = PieceSpec.current.depth(for: .regular)
        let faceHeight = max(0, cellSize - depth)
        return ZStack(alignment: .top) {
            ZStack {
                Rectangle().fill(theme.colors.surface)
                Rectangle().fill(theme.colors.textPrimary.opacity(SurfaceDepth.pieceNeutralEdgeInkOpacity))
            }
            .frame(height: faceHeight)
            .offset(y: depth)

            tileBackground
                .frame(height: faceHeight, alignment: .top)
        }
        .clipShape(Rectangle())
        .chipShadow()
    }

    @ViewBuilder
    private var revealEmphasis: some View {
        RoundedRectangle(cornerRadius: theme.radii.button, style: .continuous)
            .stroke(theme.colors.accentPrimary.opacity(0.3), lineWidth: 1)
            .opacity(isRevealEmphasisVisible ? 1 : 0)
            .allowsHitTesting(false)
            .feedbackAnimation(theme.motion.ease, value: isRevealEmphasisVisible)
    }

    private var revealEmphasisID: RevealEmphasisID {
        RevealEmphasisID(
            revealCount: revealCount,
            flagToggleCount: flagToggleCount,
            active: revealEmphasisActive,
            delay: revealDelay,
            motionEnabled: revealMotionEnabled
        )
    }

    private struct RevealEmphasisID: Equatable {
        let revealCount: Int
        let flagToggleCount: Int
        let active: Bool
        let delay: TimeInterval
        let motionEnabled: Bool
    }

    @ViewBuilder
    private var tileBackground: some View {
        ZStack {
            Rectangle().fill(backgroundFill)
            // Hidden/flagged cells get a strong textPrimary tint so they
            // stand out against the surface across every preset (tested
            // on Paper / Cream / Classic where surface ≈ background).
            // The raised sheen on top makes unrevealed cells read as
            // pressable caps against the flat revealed floor (DESIGN.md §3
            // depth rules).
            if needsHiddenTint {
                Rectangle().fill(theme.colors.textPrimary.opacity(0.16))
                Rectangle().fill(SurfaceDepth.raisedSheen)
            }
        }
    }

    private var needsHiddenTint: Bool {
        switch cell.state {
        case .hidden, .flagged: return true
        default: return false
        }
    }

    private var backgroundFill: Color {
        switch cell.state {
        case .revealed:
            return theme.colors.surface
        case .hidden, .flagged:
            return theme.colors.surface
        case .mineHit:
            return theme.colors.danger
        }
    }

    // MARK: - Glyph (state x isMine x gameState switch — D-17 + RESEARCH §Pattern 5)

    @ViewBuilder
    private var glyph: some View {
        switch (cell.state, cell.isMine, lossMinesRevealed, lossWrongFlagsPopped) {

        // 1. Trip mine — circle.fill on the danger background (background already
        //    supplies danger fill).
        case (.mineHit, _, _, _):
            Image(systemName: "circle.fill")
                .resizable().scaledToFit()
                .frame(width: cellSize * 0.45, height: cellSize * 0.45)
                .foregroundStyle(theme.colors.textPrimary)
                .transition(.scale(scale: 0.55).combined(with: .opacity))

        // 2. On loss, flip every other still-hidden mine to a visible mine
        //    glyph (D-17 step 2). Gated on `lossMinesRevealed` so the
        //    GameView's wave Task can stagger this across the board.
        case (.hidden, true, true, _):
            Image(systemName: "circle.fill")
                .resizable().scaledToFit()
                .frame(width: cellSize * 0.45, height: cellSize * 0.45)
                .foregroundStyle(theme.colors.textPrimary)
                .transition(.scale(scale: 0.4).combined(with: .opacity))

        // 3. On loss, mark wrongly-flagged cells with X overlay on the flag
        //    (D-17 step 3). Gated on `lossWrongFlagsPopped`.
        case (.flagged, false, _, true):
            ZStack {
                Image(systemName: "flag.fill")
                    .resizable().scaledToFit()
                    .frame(width: cellSize * 0.55, height: cellSize * 0.55)
                    .foregroundStyle(theme.colors.danger)
                Image(systemName: "xmark")
                    .resizable().scaledToFit()
                    .frame(width: cellSize * 0.7, height: cellSize * 0.7)
                    .foregroundStyle(theme.colors.danger)
            }
            .transition(.scale(scale: 1.4).combined(with: .opacity))

        // 4. Normal flag (in-progress; correctly-placed flag-on-mine after loss).
        case (.flagged, _, _, _):
            Image(systemName: "flag.fill")
                .resizable().scaledToFit()
                .frame(width: cellSize * 0.55, height: cellSize * 0.55)
                .foregroundStyle(theme.colors.danger)
                // P5 D-04 + D-07: flag spring on commitment. Reduce Motion
                // belt-and-suspenders — value=0 prevents replay even though
                // .symbolEffect honors the system flag automatically.
                .symbolEffect(.bounce, value: reduceMotion ? 0 : flagToggleCount)
                .transition(.scale(scale: 0.55).combined(with: .opacity))

        // 5. Revealed numbered cell — adjacency 1...8 from theme.gameNumber(_:).
        case (.revealed, _, _, _) where cell.adjacentMineCount > 0:
            Text("\(cell.adjacentMineCount)")
                .font(.system(size: cellSize * 0.55, weight: .bold, design: .rounded))
                .foregroundStyle(theme.gameNumber(cell.adjacentMineCount))
                .transition(.scale(scale: 0.55).combined(with: .opacity))
                .animation(
                    reduceMotion
                        ? nil
                        : .spring(response: 0.25, dampingFraction: 0.78),
                    value: cell.state
                )

        // 6. Revealed empty cell (zero adjacency) — no glyph.
        case (.revealed, _, _, _):
            EmptyView()

        // 7. Hidden non-mine pre-loss — no glyph.
        default:
            EmptyView()
        }
    }

    /// Per-cell delay for the loss reveal wave. Distance from the trip cell
    /// (chebyshev — diagonals count as one step) × stagger; clamped so the
    /// far corner doesn't keep animating past 1.2s.
    private var lossWaveDelay: Double {
        guard let trip = lossTripIdx else { return 0 }
        let chebyshev = max(abs(index.row - trip.row), abs(index.col - trip.col))
        return min(Double(chebyshev) * 0.045, 1.2)
    }

    // MARK: - Accessibility (D-19 — baked at view creation; 1-indexed row/col;
    //                        LocalizedStringKey form auto-extracts to xcstrings
    //                        via SWIFT_EMIT_LOC_STRINGS=YES per RESEARCH §Pattern 7)

    private var accessibilityLabelKey: LocalizedStringKey {
        switch cell.state {
        case .hidden:
            return "Unrevealed, row \(index.row + 1) column \(index.col + 1)"
        case .revealed where cell.adjacentMineCount == 0:
            return "Revealed, 0 mines adjacent, row \(index.row + 1) column \(index.col + 1)"
        case .revealed:
            return "Revealed, \(cell.adjacentMineCount) mines adjacent, row \(index.row + 1) column \(index.col + 1)"
        case .flagged:
            return "Flagged, row \(index.row + 1) column \(index.col + 1)"
        case .mineHit:
            return "Mine, row \(index.row + 1) column \(index.col + 1)"
        }
    }
}
