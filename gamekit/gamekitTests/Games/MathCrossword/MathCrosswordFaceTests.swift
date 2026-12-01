//
//  MathCrosswordFaceTests.swift
//  gamekitTests
//
//  Math Crossword's mini-board mapper (Phase 19.2): a true window of the
//  real puzzle with its givens, operators and the player's placements
//  (D-01), never an unfilled answer (D-08), nil and no trap for a malformed
//  puzzle (D-07), one resumable rule shared by the game and the catalog
//  (D-09), and an authored block whose equations hold (D-03).
//
//  A save whose puzzle is edited does not decode: the session's decoder
//  validates its puzzle. Malformed and leak fixtures are therefore puzzles
//  decoded from edited JSON, fed to `face(puzzle:placements:)`, the mapper
//  `face(from:)` delegates to.
//

import Testing
import Foundation
import MathCrosswordCore
@testable import gamekit

@Suite("MathCrosswordFace")
@MainActor
struct MathCrosswordFaceTests {

    /// What the game draws at `position`, computed here from the rule in
    /// `MathCrosswordBoardView.numberCell`, independently of the mapper.
    private func expectedCell(_ position: GridPos, puzzle: TallyPuzzle, placements: [GridPos: Int]) -> FaceCell {
        for equation in puzzle.equations {
            if equation.opCell == position { return FaceCell(glyph: equation.op.rawValue, tone: .muted) }
            if equation.eqCell == position { return FaceCell(glyph: "=", tone: .muted) }
        }
        guard puzzle.equations.contains(where: { $0.numberCells.contains(position) }) else { return .blank }
        if puzzle.givens.contains(position), let value = puzzle.solution[position] {
            return FaceCell(glyph: String(value), tone: .given)
        }
        if let value = placements[position] { return FaceCell(glyph: String(value), tone: .entered) }
        return FaceCell(glyph: "", tone: .plain)
    }

    private func origin(of face: BoardFace, in puzzle: TallyPuzzle, placements: [GridPos: Int]) -> (row: Int, col: Int)? {
        for top in 0...max(0, puzzle.rowCount - face.rows) {
            for left in 0...max(0, puzzle.colCount - face.columns) {
                let matches = (0..<face.rows).allSatisfy { row in
                    (0..<face.columns).allSatisfy { col in
                        face.cells[row * face.columns + col]
                            == expectedCell(GridPos(row: top + row, col: left + col), puzzle: puzzle, placements: placements)
                    }
                }
                if matches { return (top, left) }
            }
        }
        return nil
    }

    @Test("the face is min(5, cols) by min(5, rows), cropped only when the puzzle is larger than 5")
    func faceShape() throws {
        let small = SaveFixtures.mathCrosswordBlock(placements: [GridPos(row: 0, col: 2): 4])
        let smallFace = try #require(MathCrosswordFace.face(from: small))
        #expect(smallFace.columns == 5 && smallFace.rows == 5)
        #expect(!smallFace.isCropped)

        let save = SaveFixtures.mathCrosswordValid()
        let puzzle = save.session.puzzle
        let face = try #require(MathCrosswordFace.face(from: save))
        #expect(face.columns == min(5, puzzle.colCount))
        #expect(face.rows == min(5, puzzle.rowCount))
        #expect(face.isCropped == (puzzle.rowCount > 5 || puzzle.colCount > 5))

        let wide = SaveFixtures.mathCrosswordWide(placements: [:])
        let wideFace = try #require(MathCrosswordFace.face(from: wide))
        #expect(wideFace.columns == 5 && wideFace.rows == 5 && wideFace.isCropped)
    }

    #if DEBUG
    @Test("the gallery caption names the window the face shows, from the mapper's own layout")
    func captionMatchesFace() throws {
        let placements = [GridPos(row: 8, col: 9): 5]
        let wide = SaveFixtures.mathCrosswordWide(placements: placements)
        let puzzle = wide.session.puzzle
        let face = try #require(MathCrosswordFace.face(from: wide))
        let layout = try #require(MathCrosswordFace.layout(puzzle: puzzle, placements: wide.session.placements))
        let shown = try #require(origin(of: face, in: puzzle, placements: wide.session.placements))
        #expect(layout.origin == shown)
        #expect(shown != (0, 0), "the placement pulls the window to the bottom equation")
        let caption = FaceCropCaption.text(kind: .mathCrossword, data: try JSONEncoder().encode(wide))
        #expect(caption == FaceCropCaption.window(
            height: face.rows, width: face.columns, origin: shown, rows: layout.rowCount, cols: layout.colCount
        ))
        let block = SaveFixtures.mathCrosswordBlock(placements: [:])
        #expect(FaceCropCaption.text(kind: .mathCrossword, data: try JSONEncoder().encode(block)) == FaceCropCaption.wholeBoard)
    }
    #endif

    @Test("givens show their value, placements are entered, unplaced blanks are plain and empty, operators and = are muted")
    func cellMapping() throws {
        let placements = [GridPos(row: 0, col: 2): 4]
        let block = SaveFixtures.mathCrosswordBlock(placements: placements)
        let blockFace = try #require(MathCrosswordFace.face(from: block))
        #expect(blockFace.cells[0] == FaceCell(glyph: "3", tone: .given))
        #expect(blockFace.cells[1] == FaceCell(glyph: "+", tone: .muted))
        #expect(blockFace.cells[2] == FaceCell(glyph: "4", tone: .entered))
        #expect(blockFace.cells[3] == FaceCell(glyph: "=", tone: .muted))
        #expect(blockFace.cells[12] == FaceCell(glyph: "", tone: .plain))
        #expect(blockFace.cells[24] == FaceCell(glyph: "", tone: .plain))
        #expect(blockFace.cells[6] == .blank)
        #expect(blockFace.cells[20 + 1] == FaceCell(glyph: Op.div.rawValue, tone: .muted))

        let save = SaveFixtures.mathCrosswordValid()
        let puzzle = save.session.puzzle
        let face = try #require(MathCrosswordFace.face(from: save))
        let found = origin(of: face, in: puzzle, placements: save.session.placements)
        #expect(found != nil, "every drawn cell equals its source in some window of the puzzle")
        #expect(face.cells.contains { $0.tone == .entered }, "the window shows the player's placement")
    }

    @Test("window: (0, 0) up to 5 by 5; most placed, then most equation cells, then row-major; never past the edge")
    func windowRule() throws {
        #expect(MathCrosswordFace.windowOrigin(rowCount: 5, colCount: 5, placed: [], equationCells: []) == (0, 0))
        #expect(MathCrosswordFace.windowOrigin(rowCount: 3, colCount: 4, placed: [GridPos(row: 2, col: 3)], equationCells: []) == (0, 0))
        #expect(MathCrosswordFace.windowOrigin(rowCount: 10, colCount: 12, placed: [], equationCells: []) == (0, 0))

        let corner = Set((7...9).flatMap { row in (9...11).map { GridPos(row: row, col: $0) } })
        #expect(MathCrosswordFace.windowOrigin(rowCount: 10, colCount: 12, placed: [], equationCells: corner) == (5, 7))
        #expect(MathCrosswordFace.windowOrigin(
            rowCount: 10, colCount: 12, placed: [GridPos(row: 0, col: 0)], equationCells: corner
        ) == (0, 0))

        let wide = SaveFixtures.mathCrosswordWide(placements: [GridPos(row: 8, col: 9): 5])
        let face = try #require(MathCrosswordFace.face(from: wide))
        let wideOrigin = try #require(origin(of: face, in: wide.session.puzzle, placements: wide.session.placements))
        #expect(wideOrigin == (4, 5))
        #expect(face.cells[4 * 5 + 4] == FaceCell(glyph: "5", tone: .entered))

        for rows in [5, 6, 9, 15, 64] {
            for cols in [5, 7, 9, 64] {
                let far = Set([GridPos(row: rows - 1, col: cols - 1), GridPos(row: 70, col: 70), GridPos(row: -1, col: 2)])
                let origin = MathCrosswordFace.windowOrigin(rowCount: rows, colCount: cols, placed: far, equationCells: far)
                #expect((0...(rows - 5)).contains(origin.row) && (0...(cols - 5)).contains(origin.col), "\(rows)x\(cols)")
            }
        }
    }

    @Test("no leak: the face ignores the solution at every non-given position")
    func noLeak() throws {
        let save = SaveFixtures.mathCrosswordValid()
        let puzzle = save.session.puzzle
        let placements = save.session.placements
        let unplaced = try #require(puzzle.blanks.first { placements[$0] == nil })
        let sentinel = 987_654
        let edited = SaveFixtures.mathCrosswordPuzzle(puzzle) { object in
            var pairs = object["solution"] as! [Any]
            for index in stride(from: 0, to: pairs.count, by: 2) {
                let position = SaveFixtures.gridPos(pairs[index])
                guard !puzzle.givens.contains(position) else { continue }
                pairs[index + 1] = position == unplaced ? sentinel : sentinel + index
            }
            object["solution"] = pairs
        }
        #expect(edited.solution[unplaced] == sentinel)
        #expect(edited.givens == puzzle.givens)

        let face = try #require(MathCrosswordFace.face(puzzle: puzzle, placements: placements))
        #expect(MathCrosswordFace.face(puzzle: edited, placements: placements) == face)
        #expect(MathCrosswordFace.face(from: save) == face)

        let editedFace = try #require(MathCrosswordFace.face(puzzle: edited, placements: [:]))
        #expect(!editedFace.cells.contains { $0.glyph.contains(String(sentinel)) })
    }

    @Test("no equations, a row of 64, a column of -1 and a given with no value each give nil")
    func malformedPuzzlesGiveNil() throws {
        let save = SaveFixtures.mathCrosswordValid()
        let puzzle = save.session.puzzle
        let placements = save.session.placements

        let empty = SaveFixtures.mathCrosswordPuzzle(puzzle) { $0["equations"] = [Any]() }
        #expect(MathCrosswordFace.face(puzzle: empty, placements: placements) == nil)

        let outOfRange = SaveFixtures.mathCrosswordMalformed()
        #expect(outOfRange.equations[0].r.row == 64)
        #expect(MathCrosswordFace.face(puzzle: outOfRange, placements: placements) == nil)

        let negative = SaveFixtures.mathCrosswordPuzzle(puzzle) { object in
            var equations = object["equations"] as! [[String: Any]]
            equations[0]["opCell"] = ["row": 0, "col": -1]
            object["equations"] = equations
        }
        #expect(MathCrosswordFace.face(puzzle: negative, placements: placements) == nil)

        let given = try #require(puzzle.givens.first)
        let missing = SaveFixtures.mathCrosswordPuzzle(puzzle) { object in
            let pairs = object["solution"] as! [Any]
            var kept: [Any] = []
            for index in stride(from: 0, to: pairs.count, by: 2) where SaveFixtures.gridPos(pairs[index]) != given {
                kept += [pairs[index], pairs[index + 1]]
            }
            object["solution"] = kept
        }
        #expect(missing.solution[given] == nil)
        #expect(MathCrosswordFace.face(puzzle: missing, placements: placements) == nil)

        // The same edit inside a save never decodes, so the catalog reports
        // the slot unreadable before any mapper runs.
        let data = try JSONEncoder().encode(save)
        var object = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        var session = try #require(object["session"] as? [String: Any])
        session["puzzle"] = try JSONSerialization.jsonObject(with: JSONEncoder().encode(outOfRange))
        object["session"] = session
        let edited = try JSONSerialization.data(withJSONObject: object)
        #expect(throws: (any Error).self) { try JSONDecoder().decode(MathCrosswordSaveState.self, from: edited) }
    }

    @Test("isResumable is true for the current schema version and false for any other")
    func resumableRule() {
        let save = SaveFixtures.mathCrosswordValid()
        #expect(save.isResumable)
        #expect(!SaveFixtures.mathCrossword(session: save.session, schemaVersion: 0).isResumable)
        #expect(!SaveFixtures.mathCrossword(session: save.session, schemaVersion: MathCrosswordSaveState.schemaVersion + 1).isResumable)
    }

    @Test("the view model offers a current save and keeps another version's save unread, as isResumable says")
    func viewModelAgrees() {
        let save = SaveFixtures.mathCrosswordValid()
        let key = MathCrosswordSaveState.key(difficulty: .easy)
        let defaults = SaveFixtures.isolatedDefaults()
        SaveFixtures.store(save, key: key, in: defaults)
        let model = MathCrosswordViewModel(initialDifficulty: "easy", userDefaults: defaults)
        #expect(model.pendingSaveState != nil)
        #expect(!model.hasUnreadableSave)

        let newer = SaveFixtures.mathCrossword(session: save.session, schemaVersion: MathCrosswordSaveState.schemaVersion + 1)
        let newerDefaults = SaveFixtures.isolatedDefaults()
        SaveFixtures.store(newer, key: key, in: newerDefaults)
        let newerModel = MathCrosswordViewModel(initialDifficulty: "easy", userDefaults: newerDefaults)
        #expect(newerModel.pendingSaveState == nil)
        #expect(newerModel.hasUnreadableSave)
        #expect(newerDefaults.data(forKey: key) != nil, "kept, never removed")
        #expect(!newer.isResumable)
    }

    @Test("the script is well formed and every equation of the block holds in its last frame")
    func scriptIsLegal() throws {
        let script = MathCrosswordFace.script
        #expect(script.isWellFormed)
        #expect(GameKind.mathCrossword.faceScript == script)
        #expect(script.steps.count == 3)

        let blanks = Set(MathCrosswordFace.openingBlanks)
        let puzzle = try TallyPuzzle(
            seed: 0, difficulty: .easy,
            equations: MathCrosswordFace.openingEquations,
            solution: MathCrosswordFace.openingValues,
            givens: Set(MathCrosswordFace.openingValues.keys).subtracting(blanks),
            bank: MathCrosswordFace.openingBlanks.compactMap { MathCrosswordFace.openingValues[$0] }
        )

        let opening = script.frame(after: 0)
        for position in blanks {
            #expect(opening.cells[position.row * 5 + position.col] == FaceCell(glyph: "", tone: .plain))
        }
        #expect(MathCrosswordFace.face(puzzle: puzzle, placements: [:]) == opening)

        let last = script.frame(after: script.steps.count)
        func value(_ position: GridPos) -> Int? { Int(last.cells[position.row * 5 + position.col].glyph) }
        for equation in puzzle.equations {
            let a = try #require(value(equation.a))
            let b = try #require(value(equation.b))
            let r = try #require(value(equation.r))
            let op = try #require(Op(rawValue: last.cells[equation.opCell.row * 5 + equation.opCell.col].glyph))
            #expect(op.apply(a, b) == r, "\(a) \(op.rawValue) \(b) = \(r)")
            #expect(last.cells[equation.eqCell.row * 5 + equation.eqCell.col].glyph == "=")
        }
        for position in blanks {
            #expect(last.cells[position.row * 5 + position.col].tone == .entered)
        }
    }

    @Test("three slots, one per difficulty, keyed by MathCrosswordSaveState.key")
    func slotsCoverEveryKey() {
        let keys = Set(MathCrosswordFace.slots.map(\.key))
        #expect(keys == Set(MathCrosswordDifficulty.allCases.map { MathCrosswordSaveState.key(difficulty: $0) }))
        #expect(MathCrosswordFace.slots.count == 3)
        #expect(MathCrosswordFace.slots.allSatisfy { $0.kind == .mathCrossword })
    }
}

extension SaveFixtures {

    static func mathCrossword(
        session: MathCrosswordSession,
        schemaVersion: Int = MathCrosswordSaveState.schemaVersion
    ) -> MathCrosswordSaveState {
        MathCrosswordSaveState(
            schemaVersion: schemaVersion,
            session: session,
            elapsedSeconds: 30,
            assistsUsed: 0,
            activeHint: nil,
            countsTowardRecords: true,
            savedAt: .now
        )
    }

    static func mathCrosswordSession(_ puzzle: TallyPuzzle, placements: [GridPos: Int]) -> MathCrosswordSession {
        var session = try! MathCrosswordSession(puzzle: puzzle)
        for (position, value) in placements.sorted(by: { $0.key < $1.key }) {
            try! session.place(value, at: position)
        }
        return session
    }

    /// A generated Easy puzzle (seed 1) with its first blank placed.
    static func mathCrosswordValid() -> MathCrosswordSaveState {
        let puzzle = try! PuzzleFactory.generate(difficulty: .easy, seed: 1)
        let first = puzzle.blanks[0]
        return mathCrossword(session: mathCrosswordSession(puzzle, placements: [first: puzzle.solution[first]!]))
    }

    /// The face's authored 5x5 block as a real puzzle.
    static func mathCrosswordBlock(placements: [GridPos: Int]) -> MathCrosswordSaveState {
        let blanks = Set(MathCrosswordFace.openingBlanks)
        let puzzle = try! TallyPuzzle(
            seed: 0, difficulty: .easy,
            equations: MathCrosswordFace.openingEquations,
            solution: MathCrosswordFace.openingValues,
            givens: Set(MathCrosswordFace.openingValues.keys).subtracting(blanks),
            bank: MathCrosswordFace.openingBlanks.compactMap { MathCrosswordFace.openingValues[$0] }
        )
        return mathCrossword(session: mathCrosswordSession(puzzle, placements: placements))
    }

    /// A puzzle 9 rows by 10 columns: 1 + 2 = 3 across row 0 from column 0, and
    /// 2 + 3 = 5 across row 8 from column 5. The results are the blanks.
    static func mathCrosswordWide(placements: [GridPos: Int]) -> MathCrosswordSaveState {
        func across(_ row: Int, _ col: Int) -> Equation {
            Equation(
                a: GridPos(row: row, col: col), opCell: GridPos(row: row, col: col + 1),
                b: GridPos(row: row, col: col + 2), eqCell: GridPos(row: row, col: col + 3),
                r: GridPos(row: row, col: col + 4), op: .add
            )
        }
        let top = across(0, 0)
        let bottom = across(8, 5)
        let puzzle = try! TallyPuzzle(
            seed: 0, difficulty: .easy, equations: [top, bottom],
            solution: [top.a: 1, top.b: 2, top.r: 3, bottom.a: 2, bottom.b: 3, bottom.r: 5],
            givens: [top.a, top.b, bottom.a, bottom.b],
            bank: [3, 5]
        )
        return mathCrossword(session: mathCrosswordSession(puzzle, placements: placements))
    }

    /// `puzzle` encoded, edited and decoded again. A decoded puzzle skips
    /// its initializer's validation, so this reaches shapes it would reject.
    static func mathCrosswordPuzzle(_ puzzle: TallyPuzzle, _ edit: (inout [String: Any]) -> Void) -> TallyPuzzle {
        reencoded(puzzle, edit)
    }

    /// The valid save's puzzle with its first equation's result moved to
    /// row 64, one past the largest position.
    static func mathCrosswordMalformed() -> TallyPuzzle {
        mathCrosswordPuzzle(mathCrosswordValid().session.puzzle) { object in
            var equations = object["equations"] as! [[String: Any]]
            var result = equations[0]["r"] as! [String: Any]
            result["row"] = 64
            equations[0]["r"] = result
            object["equations"] = equations
        }
    }

    /// A `GridPos` read back from its JSON object.
    static func gridPos(_ value: Any) -> GridPos {
        let object = value as! [String: Any]
        return GridPos(row: object["row"] as! Int, col: object["col"] as! Int)
    }
}
