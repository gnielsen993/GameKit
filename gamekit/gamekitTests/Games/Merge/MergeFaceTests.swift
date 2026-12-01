//
//  MergeFaceTests.swift
//  gamekitTests
//
//  Merge's mini-board mapper (Phase 19.2): the whole real 4x4 board (D-01),
//  nil and no trap for a malformed save (D-07), the one resumable rule
//  shared with the view model (D-09), and an authored script whose every
//  swipe is what the real engine does (D-03).
//

import Testing
import Foundation
@testable import gamekit

@Suite("MergeFace")
@MainActor
struct MergeFaceTests {

    @Test("the face is 4 by 4, not cropped, and cell i maps board cell i")
    func faceIsTheWholeBoard() throws {
        let save = SaveFixtures.mergeValid()
        let face = try #require(MergeFace.face(from: save))
        #expect(face.columns == 4 && face.rows == 4)
        #expect(!face.isCropped)
        for (index, tile) in save.board.cells.enumerated() {
            #expect(face.cells[index] == Self.expected(tile?.value))
        }
    }

    @Test("empty is open, 2 and 4 are soft, 8 and up strong, and the glyph is the full value")
    func mappingFollowsValue() throws {
        var cells: [MergeTile?] = Array(repeating: nil, count: 16)
        let values = [2, 4, 8, 16, 128, 1024, 2048, 65536]
        for (offset, value) in values.enumerated() {
            cells[offset + 1] = MergeTile(value: value)
        }
        let face = try #require(MergeFace.face(from: SaveFixtures.merge(cells: cells)))
        #expect(face.cells[0] == FaceCell(glyph: "", tone: .open))
        #expect(face.cells[1] == FaceCell(glyph: "2", tone: .soft))
        #expect(face.cells[2] == FaceCell(glyph: "4", tone: .soft))
        #expect(face.cells[3] == FaceCell(glyph: "8", tone: .strong))
        #expect(face.cells[4] == FaceCell(glyph: "16", tone: .strong))
        #expect(face.cells[7] == FaceCell(glyph: "2048", tone: .strong))
        #expect(face.cells[8] == FaceCell(glyph: "65536", tone: .strong))
    }

    @Test("15 cells, 17 cells, a value of 3 and a value of 0 each give no face")
    func malformedSavesGiveNil() {
        #expect(MergeFace.face(from: SaveFixtures.mergeMalformed()) == nil)
        let seventeen = SaveFixtures.reencoded(SaveFixtures.mergeValid()) { object in
            Self.editCells(&object) { $0.append(NSNull()) }
        }
        #expect(MergeFace.face(from: seventeen) == nil)
        for bad in [3, 0, -2, 6, Int.min] {
            let save = SaveFixtures.reencoded(SaveFixtures.mergeValid()) { object in
                Self.editCells(&object) { cells in
                    var tile = cells[0] as! [String: Any]
                    tile["value"] = bad
                    cells[0] = tile
                }
            }
            #expect(MergeFace.face(from: save) == nil, "value \(bad)")
        }
    }

    @Test("a value above 2^17 gives no face and never traps, even two 2^62 tiles in one window")
    func hugeValuesGiveNilWithoutTrapping() throws {
        var top: [MergeTile?] = Array(repeating: nil, count: 16)
        top[0] = MergeTile(value: MergeFace.maximumValue)
        #expect(MergeFace.face(from: SaveFixtures.merge(cells: top)) != nil, "2^17 is a real tile")
        top[0] = MergeTile(value: MergeFace.maximumValue << 1)
        #expect(MergeFace.face(from: SaveFixtures.merge(cells: top)) == nil, "2^18")

        // Before the bound, this save trapped on overflow summing a 3x3
        // window during the launch rescan.
        var huge: [MergeTile?] = Array(repeating: nil, count: 16)
        huge[5] = MergeTile(value: 1 << 62)
        huge[6] = MergeTile(value: 1 << 62)
        #expect(MergeFace.face(from: SaveFixtures.merge(cells: huge)) == nil)
        // The scorer itself is total for any values.
        let values = huge.map { $0?.value ?? 0 }
        #expect(MergeFace.compactOrigin(values: values) == (0, 0))
        // The catalog path the drawer reads goes through the same mapper.
        let reading = MergeFace.slots[0].read(
            try JSONEncoder().encode(SaveFixtures.merge(cells: huge))
        )
        if case .face = reading { Issue.record("a 2^62 save read as a face") }
    }

    @Test("isResumable is true for win and infinite and false for an unknown mode")
    func resumableRule() {
        #expect(SaveFixtures.merge(cells: SaveFixtures.mergeCells, mode: "win").isResumable)
        #expect(SaveFixtures.merge(cells: SaveFixtures.mergeCells, mode: "infinite").isResumable)
        #expect(!SaveFixtures.merge(cells: SaveFixtures.mergeCells, mode: "bogus").isResumable)
    }

    @Test("the view model discards a save whose mode is unknown, and that save is not resumable")
    func viewModelAgrees() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let key = MergeSaveState.key(mode: .winMode)
        let bogus = SaveFixtures.merge(cells: SaveFixtures.mergeCells, mode: "bogus")
        SaveFixtures.store(bogus, key: key, in: defaults)
        let vm = MergeViewModel(mode: .winMode, userDefaults: defaults, rng: SeededGenerator(seed: 1))
        vm.checkAndLoadOrRestoreState()
        let pending = try #require(vm.pendingSaveState)
        vm.restoreState(pending)
        #expect(defaults.data(forKey: key) == nil)
        #expect(vm.pendingSaveState == nil)
        #expect(!bogus.isResumable)
    }

    /// The swipe the script makes at each step, in order.
    private static let swipes: [SwipeDirection] = [.left, .down, .down]

    @Test("every scripted step is the real engine's slide plus one new 2 or 4 in a cell it left empty")
    func scriptIsLegal() throws {
        let script = MergeFace.script
        #expect(script.isWellFormed)
        #expect(GameKind.merge.faceScript == script)
        #expect(script.steps.count == Self.swipes.count)
        #expect((4...5).contains(Self.values(script.opening).filter { $0 != 0 }.count))

        for (step, direction) in Self.swipes.enumerated() {
            let before = Self.values(script.frame(after: step))
            let after = Self.values(script.frame(after: step + 1))
            let board = MergeBoard(cells: before.map { $0 == 0 ? nil : MergeTile(value: $0) })
            let slid = MergeEngine.slide(board, direction: direction)
            #expect(slid.didChange, "step \(step + 1) moves")
            let expected = slid.board.cells.map { $0?.value ?? 0 }
            let differing = (0..<16).filter { expected[$0] != after[$0] }
            #expect(differing.count == 1, "step \(step + 1): one spawned tile")
            if let spawn = differing.first {
                #expect(expected[spawn] == 0, "step \(step + 1): spawn lands on an empty cell")
                #expect([2, 4].contains(after[spawn]), "step \(step + 1): spawn is 2 or 4")
            }
            // The face of every frame is what the mapper draws for that board.
            let frameFace = MergeFace.face(from: SaveFixtures.merge(
                cells: after.map { $0 == 0 ? nil : MergeTile(value: $0) }
            ))
            #expect(frameFace?.cells == script.frame(after: step + 1).cells)
        }
    }

    @Test("two slots, one per mode, keyed by MergeSaveState.key")
    func slotsCoverEveryKey() {
        let keys = Set(MergeFace.slots.map(\.key))
        #expect(keys == Set(MergeMode.allCases.map { MergeSaveState.key(mode: $0) }))
        #expect(MergeFace.slots.count == 2)
        #expect(MergeFace.slots.allSatisfy { $0.kind == .merge })
    }

    // MARK: - Helpers

    private static func expected(_ value: Int?) -> FaceCell {
        guard let value else { return FaceCell(glyph: "", tone: .open) }
        return FaceCell(glyph: String(value), tone: value <= 4 ? .soft : .strong)
    }

    private static func values(_ face: BoardFace) -> [Int] {
        face.cells.map { Int($0.glyph) ?? 0 }
    }

    private static func editCells(_ object: inout [String: Any], _ edit: (inout [Any]) -> Void) {
        var board = object["board"] as! [String: Any]
        var cells = board["cells"] as! [Any]
        edit(&cells)
        board["cells"] = cells
        object["board"] = board
    }
}

// MARK: - Fixtures

extension SaveFixtures {

    /// A mid-game board after the screenshot seeder's, with a 4 and a 2 in
    /// the last row so the fixture holds both soft and strong tiles.
    static var mergeCells: [MergeTile?] {
        var cells: [MergeTile?] = Array(repeating: nil, count: 16)
        cells[0] = MergeTile(value: 256)
        cells[2] = MergeTile(value: 128)
        cells[5] = MergeTile(value: 512)
        cells[7] = MergeTile(value: 64)
        cells[8] = MergeTile(value: 32)
        cells[11] = MergeTile(value: 16)
        cells[13] = MergeTile(value: 64)
        cells[14] = MergeTile(value: 4)
        cells[15] = MergeTile(value: 2)
        return cells
    }

    static func merge(cells: [MergeTile?], mode: String = MergeMode.winMode.rawValue, savedAt: Date = .now) -> MergeSaveState {
        MergeSaveState(board: MergeBoard(cells: cells), score: 3200, mode: mode,
                       hasContinuedPastWin: false, savedAt: savedAt)
    }

    static func mergeValid(savedAt: Date = .now) -> MergeSaveState {
        merge(cells: mergeCells, savedAt: savedAt)
    }

    /// The valid save with one cell removed from its encoded board.
    static func mergeMalformed() -> MergeSaveState {
        reencoded(mergeValid()) { object in
            var board = object["board"] as! [String: Any]
            var cells = board["cells"] as! [Any]
            cells.removeLast()
            board["cells"] = cells
            object["board"] = board
        }
    }
}
