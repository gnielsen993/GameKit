//
//  HomePieceTitleTests.swift
//  gamekitTests
//
//  A Home piece's title breaks only between its " · " parts (20-13), so no
//  line starts or ends with the dot.
//

import Testing
import Foundation
@testable import gamekit

@Suite("HomePieceTitle") @MainActor
struct HomePieceTitleTests {

    @Test("one part: one layout")
    func onePart() {
        #expect(HomePieceTitle.layouts(["Stack"]) == [["Stack"]])
    }

    @Test("two parts: one line, then the game over its mode")
    func twoParts() {
        #expect(HomePieceTitle.layouts(["Solitaire", "Easy"]) == [["Solitaire · Easy"], ["Solitaire", "Easy"]])
    }

    @Test("three parts: one line, the game alone first, then one part per line")
    func threeParts() {
        #expect(HomePieceTitle.layouts(["Sudoku", "Free", "Easy"]) == [
            ["Sudoku · Free · Easy"],
            ["Sudoku", "Free · Easy"],
            ["Sudoku · Free", "Easy"],
            ["Sudoku", "Free", "Easy"],
        ])
    }

    @Test("no line in any layout starts or ends with the dot")
    func noDotAtALineEdge() {
        let titles = GameDescriptor.all.flatMap { descriptor in
            descriptor.modes.flatMap { [$0] + $0.subModes }
                .compactMap { $0.route.flatMap(GameDescriptor.modeLabel(for:)) }
        }
        #expect(!titles.isEmpty)
        for title in titles {
            for lines in HomePieceTitle.layouts(title.components(separatedBy: HomePieceTitle.separator)) {
                for line in lines {
                    #expect(!line.hasPrefix("·") && !line.hasSuffix("·"), "\(title): \(line)")
                }
            }
        }
    }

    @Test("a pin's caption is its route's mode without the game's name")
    func pinModeName() {
        #expect(HomeContent.modeName(for: .sudoku(.easy, .free)) == "Free · Easy")
        #expect(HomeContent.modeName(for: .minesweeper(.hard)) == "Hard")
        #expect(HomeContent.modeName(for: .mathCrossword("Medium")) == "Medium")
        #expect(HomeContent.modeName(for: .stack) == nil)
    }
}
