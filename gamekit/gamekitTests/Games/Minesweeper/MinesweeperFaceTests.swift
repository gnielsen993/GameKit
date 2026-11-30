//
//  MinesweeperFaceTests.swift
//  gamekitTests
//
//  Minesweeper's mini-board mapper (Phase 19.2): a true 5x5 window of the
//  real board (D-01) that never leaves it, never shows a mine the player
//  has not found (D-08), nil and no trap for a malformed save (D-07), the
//  one resumable rule (D-09), and an authored script whose counts are true
//  for a real mine layout (D-03).
//

import Testing
import Foundation
@testable import gamekit

@Suite("MinesweeperFace")
@MainActor
struct MinesweeperFaceTests {

    // MARK: - Truth and mapping

    @Test("the face is 5 by 5, cropped, and every cell maps its source cell in the window")
    func faceIsTheRealWindow() throws {
        let save = SaveFixtures.minesweeperValid()
        let board = save.board
        let face = try #require(MinesweeperFace.face(from: save))
        #expect(face.columns == 5 && face.rows == 5)
        #expect(face.isCropped)

        let origin = MinesweeperFace.windowOrigin(rows: board.rows, cols: board.cols, cells: board.cells)
        #expect((0...(board.rows - 5)).contains(origin.row))
        #expect((0...(board.cols - 5)).contains(origin.col))
        for row in 0..<5 {
            for col in 0..<5 {
                let source = board.cells[(origin.row + row) * board.cols + origin.col + col]
                #expect(face.cells[row * 5 + col] == Self.expected(source))
            }
        }
        // The fixture is mid-game: the window shows open ground and caps.
        #expect(face.cells.contains { $0.tone == .open || $0.tone == .numbered })
        #expect(face.cells.contains { $0.tone == .raised || $0.tone == .flagged })
    }

    @Test("hidden is raised, flagged is flagged, an empty reveal is open, a count is numbered with its digit")
    func mappingFollowsState() throws {
        var cells = Array(repeating: MinesweeperCell(isMine: false, adjacentMineCount: 0), count: 25)
        cells[1] = MinesweeperCell(isMine: true, adjacentMineCount: 0, state: .flagged)
        cells[2] = MinesweeperCell(isMine: false, adjacentMineCount: 0, state: .revealed)
        for count in 1...8 {
            cells[2 + count] = MinesweeperCell(isMine: false, adjacentMineCount: count, state: .revealed)
        }
        let save = SaveFixtures.minesweeper(board: Self.board(rows: 5, cols: 5, cells: cells))
        let face = try #require(MinesweeperFace.face(from: save))
        #expect(face.cells[0] == FaceCell(glyph: "", tone: .raised))
        #expect(face.cells[1] == FaceCell(glyph: "", tone: .flagged))
        #expect(face.cells[2] == FaceCell(glyph: "", tone: .open))
        for count in 1...8 {
            #expect(face.cells[2 + count] == FaceCell(glyph: String(count), tone: .numbered))
        }
    }

    // MARK: - Window rule

    @Test("a revealed area in the bottom-right of a 9 by 9 board puts the window at (4, 4)")
    func windowFollowsTheWorkedEdge() {
        let cells = Self.cells(rows: 9, cols: 9, revealed: Self.square(rows: 6...8, cols: 6...8, width: 9))
        let origin = MinesweeperFace.windowOrigin(rows: 9, cols: 9, cells: cells)
        #expect(origin == (4, 4))
    }

    @Test("a board with nothing revealed puts the window at (0, 0)")
    func nothingRevealedIsTopLeft() {
        let cells = Self.cells(rows: 9, cols: 9, revealed: [])
        #expect(MinesweeperFace.windowOrigin(rows: 9, cols: 9, cells: cells) == (0, 0))
    }

    @Test("equal scores resolve to the first window in row-major order")
    func tieGoesToRowMajorFirst() {
        // Two identical islands, one revealed cell each, at (2, 6) and
        // (2, 12) on a 5 by 15 board. Windows starting at columns 3, 4, 5,
        // 9 and 10 all hold eight frontier cells and one revealed cell.
        let cells = Self.cells(rows: 5, cols: 15, revealed: [2 * 15 + 6, 2 * 15 + 12])
        #expect(MinesweeperFace.windowOrigin(rows: 5, cols: 15, cells: cells) == (0, 3))
    }

    @Test("on a 24 by 16 board the window never passes row 19 or column 11")
    func windowStaysOnTheHardBoard() {
        let corner = Self.cells(rows: 24, cols: 16, revealed: Self.square(rows: 21...23, cols: 13...15, width: 16))
        let origin = MinesweeperFace.windowOrigin(rows: 24, cols: 16, cells: corner)
        #expect(origin == (19, 11))
        for revealed in [0, 15, 23 * 16, 24 * 16 - 1, 12 * 16 + 8] {
            let cells = Self.cells(rows: 24, cols: 16, revealed: [revealed])
            let origin = MinesweeperFace.windowOrigin(rows: 24, cols: 16, cells: cells)
            #expect((0...19).contains(origin.row) && (0...11).contains(origin.col))
        }
    }

    @Test("a board exactly five wide has one possible column, 0")
    func fiveWideUsesColumnZero() {
        let cells = Self.cells(rows: 9, cols: 5, revealed: [8 * 5 + 4])
        let origin = MinesweeperFace.windowOrigin(rows: 9, cols: 5, cells: cells)
        #expect(origin.col == 0)
        #expect(origin.row == 4)
    }

    // MARK: - No leak (D-08)

    @Test("changing every hidden and flagged cell's mine data leaves the face identical")
    func faceNeverReadsHiddenMineData() throws {
        let save = SaveFixtures.minesweeperValid()
        let board = save.board
        let flipped = board.cells.map { cell -> MinesweeperCell in
            guard cell.state == .hidden || cell.state == .flagged else { return cell }
            return MinesweeperCell(
                isMine: !cell.isMine,
                adjacentMineCount: (cell.adjacentMineCount + 3) % 9,
                state: cell.state
            )
        }
        #expect(flipped != board.cells)
        let other = SaveFixtures.minesweeper(board: Self.board(rows: board.rows, cols: board.cols, cells: flipped))
        let face = try #require(MinesweeperFace.face(from: save))
        #expect(MinesweeperFace.face(from: other) == face)
    }

    // MARK: - Malformed (D-07)

    @Test("80 cells for 9 by 9, rows of 3, a tripped mine and a count of 9 each give no face")
    func malformedSavesGiveNil() {
        #expect(MinesweeperFace.face(from: SaveFixtures.minesweeperMalformed()) == nil)

        let threeRows = SaveFixtures.reencoded(SaveFixtures.minesweeperValid()) { object in
            var board = object["board"] as! [String: Any]
            board["rows"] = 3
            object["board"] = board
        }
        #expect(MinesweeperFace.face(from: threeRows) == nil)

        let huge = SaveFixtures.reencoded(SaveFixtures.minesweeperValid()) { object in
            var board = object["board"] as! [String: Any]
            board["rows"] = Int.max
            board["cols"] = Int.max
            object["board"] = board
        }
        #expect(MinesweeperFace.face(from: huge) == nil)

        let valid = SaveFixtures.minesweeperValid().board
        var tripped = valid.cells
        tripped[40] = MinesweeperCell(isMine: true, adjacentMineCount: 0, state: .mineHit)
        let trippedSave = SaveFixtures.minesweeper(board: Self.board(rows: 9, cols: 9, cells: tripped))
        #expect(MinesweeperFace.face(from: trippedSave) == nil)

        var nine = valid.cells
        nine[40] = MinesweeperCell(isMine: false, adjacentMineCount: 9, state: .revealed)
        let nineSave = SaveFixtures.minesweeper(board: Self.board(rows: 9, cols: 9, cells: nine))
        #expect(MinesweeperFace.face(from: nineSave) == nil)
    }

    // MARK: - Resumable rule (D-09)

    @Test("isResumable is true for the valid fixture")
    func resumableRule() {
        #expect(SaveFixtures.minesweeperValid().isResumable)
    }

    // MARK: - Script (D-03)

    /// The mine layout behind the authored script, row-major on 5 by 5:
    /// (0,0), (0,1), (1,4), (3,0), (4,3), (4,4).
    private static let scriptMines: Set<Int> = [0, 1, 9, 15, 23, 24]

    @Test("the script is well formed and every frame is true for the test's mine layout")
    func scriptIsLegal() throws {
        let script = MinesweeperFace.script
        #expect(script.isWellFormed)
        #expect(GameKind.minesweeper.faceScript == script)
        #expect(script.opening.columns == 5 && script.opening.rows == 5)
        #expect(script.opening.cells.allSatisfy { $0 == FaceCell(glyph: "", tone: .raised) })

        var flags = 0
        for played in 0...script.steps.count {
            let frame = script.frame(after: played)
            for (index, cell) in frame.cells.enumerated() {
                switch cell.tone {
                case .numbered:
                    #expect(!Self.scriptMines.contains(index), "frame \(played): \(index) revealed on a mine")
                    #expect(cell.glyph == String(Self.mineCount(around: index)), "frame \(played): count at \(index)")
                case .open:
                    #expect(!Self.scriptMines.contains(index), "frame \(played): \(index) revealed on a mine")
                    #expect(Self.mineCount(around: index) == 0, "frame \(played): open \(index) has mines around it")
                    // An empty reveal opens its neighbours, as the game does.
                    for neighbour in Self.neighbours(of: index) {
                        #expect([FaceTone.open, .numbered].contains(frame.cells[neighbour].tone), "frame \(played): \(neighbour) left shut")
                    }
                case .flagged:
                    #expect(Self.scriptMines.contains(index), "frame \(played): flag at \(index) is not a mine")
                case .raised:
                    break
                default:
                    Issue.record("frame \(played): unexpected tone \(cell.tone) at \(index)")
                }
            }
            if played == script.steps.count {
                flags = frame.cells.filter { $0.tone == .flagged }.count
            }
        }
        #expect(flags == 1)
    }

    // MARK: - Slots

    @Test("three slots, one per difficulty, keyed by MinesweeperSaveState.key")
    func slotsCoverEveryKey() {
        let keys = Set(MinesweeperFace.slots.map(\.key))
        let expected = Set(MinesweeperDifficulty.allCases.map { MinesweeperSaveState.key(difficulty: $0) })
        #expect(keys == expected)
        #expect(MinesweeperFace.slots.count == 3)
        #expect(MinesweeperFace.slots.allSatisfy { $0.kind == .minesweeper })
    }

    // MARK: - Helpers

    private static func expected(_ cell: MinesweeperCell) -> FaceCell {
        switch cell.state {
        case .hidden: return FaceCell(glyph: "", tone: .raised)
        case .flagged: return FaceCell(glyph: "", tone: .flagged)
        case .revealed:
            return cell.adjacentMineCount == 0
                ? FaceCell(glyph: "", tone: .open)
                : FaceCell(glyph: String(cell.adjacentMineCount), tone: .numbered)
        case .mineHit: return FaceCell(glyph: "?", tone: .none)
        }
    }

    private static func board(rows: Int, cols: Int, cells: [MinesweeperCell]) -> MinesweeperBoard {
        MinesweeperBoard(difficulty: .easy, rows: rows, cols: cols, mineCount: 0, cells: cells)
    }

    private static func cells(rows: Int, cols: Int, revealed: Set<Int>) -> [MinesweeperCell] {
        (0..<(rows * cols)).map { index in
            MinesweeperCell(isMine: false, adjacentMineCount: 0, state: revealed.contains(index) ? .revealed : .hidden)
        }
    }

    private static func square(rows: ClosedRange<Int>, cols: ClosedRange<Int>, width: Int) -> Set<Int> {
        Set(rows.flatMap { row in cols.map { row * width + $0 } })
    }

    private static func neighbours(of index: Int) -> [Int] {
        let row = index / 5, col = index % 5
        var result: [Int] = []
        for dRow in -1...1 {
            for dCol in -1...1 where (dRow, dCol) != (0, 0) {
                let r = row + dRow, c = col + dCol
                if (0..<5).contains(r) && (0..<5).contains(c) { result.append(r * 5 + c) }
            }
        }
        return result
    }

    private static func mineCount(around index: Int) -> Int {
        neighbours(of: index).filter { scriptMines.contains($0) }.count
    }
}

// MARK: - Fixtures

extension SaveFixtures {

    static func minesweeper(board: MinesweeperBoard, savedAt: Date = .now) -> MinesweeperSaveState {
        MinesweeperSaveState(board: board, difficulty: .easy, flaggedCount: 0, elapsedSeconds: 45, savedAt: savedAt)
    }

    /// A mid-game Easy board built with the real generator and reveal
    /// engine from a seeded generator, as the screenshot seeder does, with
    /// two flags on mines along the revealed edge.
    static func minesweeperValid(savedAt: Date = .now) -> MinesweeperSaveState {
        var rng = SeededRNG(seed: 42)
        let firstTap = MinesweeperIndex(row: 6, col: 6)
        var board = BoardGenerator.generate(difficulty: .easy, firstTap: firstTap, rng: &rng)
        (board, _) = RevealEngine.reveal(at: firstTap, on: board)
        var flags = 0
        for index in board.allIndices() where flags < 2 {
            let cell = board.cell(at: index)
            guard cell.isMine, cell.state == .hidden else { continue }
            let onEdge = index.neighbors8(rows: board.rows, cols: board.cols)
                .contains { board.cell(at: $0).state == .revealed }
            guard onEdge else { continue }
            board = board.replacingCell(
                at: index,
                with: MinesweeperCell(isMine: true, adjacentMineCount: cell.adjacentMineCount, state: .flagged)
            )
            flags += 1
        }
        return MinesweeperSaveState(board: board, difficulty: .easy, flaggedCount: flags,
                                    elapsedSeconds: 45, savedAt: savedAt)
    }

    /// The valid save with one cell removed from its encoded board.
    static func minesweeperMalformed() -> MinesweeperSaveState {
        reencoded(minesweeperValid()) { object in
            var board = object["board"] as! [String: Any]
            var cells = board["cells"] as! [Any]
            cells.removeLast()
            board["cells"] = cells
            object["board"] = board
        }
    }
}
