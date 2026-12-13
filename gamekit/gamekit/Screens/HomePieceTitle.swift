//
//  HomePieceTitle.swift
//  gamekit
//
//  A Home piece's words, broken only between their " · " parts (20-13,
//  Gabe's fix 3). "Sudoku · Free · Easy" is drawn on one line when it fits;
//  otherwise as "Sudoku" over "Free · Easy", then one part per line. A line
//  never starts or ends with the dot: where a line breaks, the dot is
//  dropped, because the break already separates the parts. A single part
//  too wide for the piece wraps inside itself, as any text does.
//
//  Display only. VoiceOver reads the piece's own accessibility text.
//

import SwiftUI

struct HomePieceTitle: View {
    let text: String

    /// The separator between a title's parts.
    static let separator = " · "

    var body: some View {
        let parts = text.components(separatedBy: Self.separator)
        ViewThatFits(in: .horizontal) {
            ForEach(Self.layouts(parts), id: \.self) { lines in
                VStack(spacing: 0) {
                    ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                        Text(verbatim: line)
                    }
                }
            }
        }
    }

    /// Every way to set `parts` on lines in order, fewest lines first: one
    /// line, then each two-line split, down to one part per line. A title
    /// has at most three parts, so at most four layouts.
    static func layouts(_ parts: [String]) -> [[String]] {
        guard parts.count > 1 else { return [parts] }
        let gaps = parts.count - 1
        // Bit `gap` set means a break after part `gap`. Within one line
        // count, the lower mask breaks earlier, so the game's name stands
        // alone first ("Sudoku" over "Free · Easy").
        let masks = (0..<(1 << gaps)).sorted { lhs, rhs in
            lhs.nonzeroBitCount != rhs.nonzeroBitCount
                ? lhs.nonzeroBitCount < rhs.nonzeroBitCount
                : lhs < rhs
        }
        return masks.map { mask in
            var lines: [String] = []
            var current = parts[0]
            for gap in 0..<gaps {
                if mask & (1 << gap) != 0 {
                    lines.append(current)
                    current = parts[gap + 1]
                } else {
                    current += separator + parts[gap + 1]
                }
            }
            lines.append(current)
            return lines
        }
    }
}
