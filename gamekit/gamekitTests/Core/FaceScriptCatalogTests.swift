//
//  FaceScriptCatalogTests.swift
//  gamekitTests
//
//  Every registered face script (Phase 19.2, D-03): well formed, every move
//  visible, and the arcade scripts legal by their game's rules. The form
//  tests walk GameKind.allCases, so a game is covered the moment its line
//  is added to the registry. The legality tests read the frames; they hold
//  no second copy of the data.
//

import Testing
import Foundation
@testable import gamekit

@Suite("FaceScriptCatalog")
@MainActor
struct FaceScriptCatalogTests {

    private var registered: [(GameKind, FaceScript)] {
        GameKind.allCases.compactMap { kind in kind.faceScript.map { (kind, $0) } }
    }

    @Test("every registered script is well formed with a drawn opening")
    func everyScriptIsWellFormed() {
        #expect(registered.count >= 3)
        for (kind, script) in registered {
            #expect(script.isWellFormed, "\(kind)")
            #expect((3...5).contains(script.steps.count), "\(kind)")
            #expect(script.steps.allSatisfy { !$0.isEmpty }, "\(kind)")
            #expect(script.opening.cells.contains { $0.tone != .none }, "\(kind): opening draws something")
        }
    }

    @Test("every step of every registered script changes at least one cell")
    func everyStepIsVisible() {
        for (kind, script) in registered {
            for played in 1...script.steps.count {
                #expect(script.frame(after: played) != script.frame(after: played - 1), "\(kind) step \(played)")
            }
        }
    }

    @Test("faceScript is registered for sudoku, stack and snake")
    func arcadeAndSudokuAreRegistered() {
        #expect(GameKind.sudoku.faceScript != nil)
        #expect(GameKind.stack.faceScript != nil)
        #expect(GameKind.snake.faceScript != nil)
    }

    @Test("Stack: each new row is contiguous and sits on the row beneath it")
    func stackDropsAreLegal() throws {
        let script = try #require(GameKind.stack.faceScript)
        let columns = script.opening.columns
        for played in 1...script.steps.count {
            let before = strong(script.frame(after: played - 1))
            let after = strong(script.frame(after: played))
            #expect(before.isSubset(of: after), "step \(played) removes no block")
            let added = after.subtracting(before)
            let rows = Set(added.map { $0 / columns })
            #expect(rows.count == 1, "step \(played) fills one row")
            let row = try #require(rows.first)
            let topBefore = try #require(before.map { $0 / columns }.min())
            #expect(row == topBefore - 1, "step \(played) lands on the top row")
            let newColumns = added.map { $0 % columns }.sorted()
            let beneath = Set(before.filter { $0 / columns == row + 1 }.map { $0 % columns })
            #expect(newColumns == Array((newColumns.first ?? 0)...(newColumns.last ?? 0)), "step \(played) contiguous")
            #expect(Set(newColumns).isSubset(of: beneath), "step \(played) no overhang")
        }
    }

    @Test("Snake: the head moves one orthogonal cell off the body; the tail clears unless it ate")
    func snakeMovesAreLegal() throws {
        let script = try #require(GameKind.snake.faceScript)
        let columns = script.opening.columns
        let rows = script.opening.rows
        func neighbors(_ index: Int) -> Set<Int> {
            let row = index / columns, column = index % columns
            var result: Set<Int> = []
            if row > 0 { result.insert(index - columns) }
            if row < rows - 1 { result.insert(index + columns) }
            if column > 0 { result.insert(index - 1) }
            if column < columns - 1 { result.insert(index + 1) }
            return result
        }
        func isEnd(_ index: Int, of body: Set<Int>) -> Bool {
            neighbors(index).intersection(body).count == 1
        }

        var head: Int?
        for played in 1...script.steps.count {
            let previous = script.frame(after: played - 1)
            let current = script.frame(after: played)
            let bodyBefore = strong(previous), bodyAfter = strong(current)
            let grown = bodyAfter.subtracting(bodyBefore)
            #expect(grown.count == 1, "step \(played): one new head")
            let newHead = try #require(grown.first)
            #expect(!bodyBefore.contains(newHead), "step \(played): head not on the body")
            let previousHead = try head ?? #require(
                bodyBefore.first { isEnd($0, of: bodyBefore) && neighbors($0).contains(newHead) }
            )
            #expect(neighbors(previousHead).contains(newHead), "step \(played): head moves one orthogonal cell")

            let ate = previous.cells[newHead].tone == .soft
            let cleared = bodyBefore.subtracting(bodyAfter)
            if ate {
                #expect(cleared.isEmpty, "step \(played): the tail stays when it eats")
                #expect(soft(current).count == 1, "step \(played): new food appears")
                #expect(soft(current).isDisjoint(with: bodyAfter), "step \(played): food not on the body")
            } else {
                #expect(cleared.count == 1, "step \(played): the tail clears")
                let tail = try #require(cleared.first)
                #expect(tail != previousHead && isEnd(tail, of: bodyBefore), "step \(played): it is the tail")
                #expect(current.cells[tail].tone == .plain, "step \(played): the tail cell returns to plain")
                #expect(soft(current) == soft(previous), "step \(played): food unchanged")
            }
            head = newHead
        }
    }

    private func strong(_ face: BoardFace) -> Set<Int> {
        Set(face.cells.indices.filter { face.cells[$0].tone == .strong })
    }

    private func soft(_ face: BoardFace) -> Set<Int> {
        Set(face.cells.indices.filter { face.cells[$0].tone == .soft })
    }
}
