//
//  MiniBoardView.swift
//  gamekit
//
//  The one shared view that draws every mini-board face (Phase 19.2, D-02).
//  One Canvas fills whatever frame its parent gives it; cell geometry is
//  proportional to the cell side (`FaceMetrics`), as `GameIconView` scales to
//  its canvas, so the corner radius here is not a UI radius token. Colors
//  come from `FacePalette` only. Hidden from accessibility: the tile's label
//  carries the meaning.
//

import SwiftUI
import DesignKit

struct MiniBoardView: View {
    let face: BoardFace
    let theme: Theme
    let tint: Color
    let onTint: Color
    var palette: FacePalette = .current

    var body: some View {
        let ink = FaceInk(theme: theme, tint: tint, onTint: onTint)
        let styles = face.cells.map { palette.style(for: $0, ink: ink) }
        let cells = face.cells
        let columns = face.columns
        let rows = face.rows
        return Canvas { ctx, size in
            for index in cells.indices {
                let rect = FaceMetrics.cellRect(index: index, columns: columns, rows: rows, in: size)
                drawFaceCell(&ctx, cell: cells[index], style: styles[index], rect: rect)
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Drawing (private free functions, same-file access)

/// Corner radius of a cell as a fraction of its side.
private let cellCornerFraction: CGFloat = 0.16

private func drawFaceCell(_ ctx: inout GraphicsContext, cell: FaceCell, style: FaceCellStyle, rect: CGRect) {
    guard cell.tone != .none, rect.width > 0 else { return }
    let path = Path(roundedRect: rect, cornerRadius: rect.width * cellCornerFraction, style: .continuous)
    if let fill = style.fill {
        ctx.fill(path, with: .color(fill))
    }
    if let stroke = style.stroke {
        ctx.stroke(path, with: .color(stroke), lineWidth: max(0.5, rect.width * 0.06))
    }
    drawFaceGlyph(&ctx, glyph: cell.glyph, color: style.glyph, rect: rect)
}

private func drawFaceGlyph(_ ctx: inout GraphicsContext, glyph: String, color: Color, rect: CGRect) {
    guard let pointSize = FaceMetrics.glyphPointSize(cellSide: rect.width, glyphLength: glyph.count) else {
        return
    }
    let text = Text(glyph)
        .font(.system(size: pointSize, weight: .bold, design: .rounded))
        .foregroundStyle(color)
    ctx.draw(text, at: CGPoint(x: rect.midX, y: rect.midY))
}

#Preview("Sudoku opening at 44, 78, 96 pt") {
    // Drawn on its real tile so the preview shows the face on its piece.
    let theme = Theme.resolve(preset: .classicMuted, scheme: .light)
    let sudoku = GameDescriptor.all.first { $0.kind == .sudoku }!
    let opening = TileFace(face: SudokuFace.script.opening, isSaved: false)
    return HStack(alignment: .bottom, spacing: theme.spacing.l) {
        ForEach([CGFloat(44), 78, 96], id: \.self) { side in
            HomeGameTile(
                descriptor: sudoku, tileFace: opening, tileSize: side,
                showLabel: false, theme: theme, palette: .current, action: {}
            )
        }
    }
    .padding(theme.spacing.l)
    .background(theme.colors.background)
}
