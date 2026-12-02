//
//  FacePlaybackTests.swift
//  gamekitTests
//
//  One-at-a-time face playback (Phase 19.2, D-04, D-05): the turn order,
//  the rest on the last frame, at most one face off its opening, a saved
//  face never in the rotation, and the key that stops the loop.
//

import Testing
import Foundation
@testable import gamekit

@Suite("FacePlayback")
nonisolated struct FacePlaybackTests {

    private typealias Playback = FacePlayback<String>
    private typealias Entry = Playback.Entry

    private let three: [Entry] = [
        Entry(id: "a", stepCount: 2),
        Entry(id: "b", stepCount: 3),
        Entry(id: "c", stepCount: 4),
    ]

    private func aboveZero(_ playback: Playback, _ ids: [String]) -> [String] {
        ids.filter { playback.frameIndex(for: $0) > 0 }
    }

    @Test("entries keep the order and drop saved ids and ids with no step count")
    func entriesFilter() {
        let entries = Playback.entries(
            order: ["a", "b", "c", "d", "e"],
            saved: ["b"],
            stepCounts: ["a": 4, "b": 3, "d": 5, "e": 2]
        )
        #expect(entries == [Entry(id: "a", stepCount: 4), Entry(id: "d", stepCount: 5), Entry(id: "e", stepCount: 2)])
    }

    @Test("with no entries: no active id, frame 0 for any id, advance changes nothing")
    func emptyPlayback() {
        var playback = Playback()
        #expect(playback.activeID == nil)
        #expect(playback.frameIndex(for: "a") == 0)
        let before = playback
        playback.advance()
        #expect(playback == before)
    }

    @Test("a fresh playback starts on the first entry at frame 0")
    func freshStartsFirst() {
        let playback = Playback(entries: three)
        #expect(playback.activeID == "a")
        #expect(playback.frameIndex(for: "a") == 0)
    }

    @Test("one frame per advance, one rest on the last frame, then the turn passes at frame 0")
    func turnSequence() {
        var playback = Playback(entries: three)
        var frames: [Int] = []
        for _ in 0..<3 {
            playback.advance()
            frames.append(playback.frameIndex(for: "a"))
            #expect(playback.activeID == "a")
        }
        #expect(frames == [1, 2, 2])
        playback.advance()
        #expect(playback.activeID == "b")
        #expect(playback.frameIndex(for: "b") == 0)
        #expect(playback.frameIndex(for: "a") == 0)
    }

    @Test("after the last entry the turn wraps to the first")
    func wraps() {
        var playback = Playback(entries: three)
        // Each turn lasts stepCount + 2 advances.
        let full = three.map { $0.stepCount + 2 }.reduce(0, +)
        for _ in 0..<(full - 1) { playback.advance() }
        #expect(playback.activeID == "c")
        playback.advance()
        #expect(playback.activeID == "a")
        #expect(playback.frameIndex(for: "a") == 0)
    }

    @Test("frameIndex is 0 for every id that is not the active one")
    func othersAtZero() {
        var playback = Playback(entries: three)
        for _ in 0..<40 {
            playback.advance()
            for entry in three where entry.id != playback.activeID {
                #expect(playback.frameIndex(for: entry.id) == 0)
            }
            #expect(playback.frameIndex(for: "absent") == 0)
        }
    }

    @Test("across 300 advances over three entries, at most one id is above frame 0")
    func atMostOneActive() {
        var playback = Playback(entries: three)
        var sawEach: Set<String> = []
        for _ in 0..<300 {
            playback.advance()
            let moving = aboveZero(playback, three.map(\.id))
            #expect(moving.count <= 1)
            sawEach.formUnion(moving)
        }
        #expect(sawEach == ["a", "b", "c"])
    }

    @Test("setEntries keeps the active id and frame while listed, else restarts on the first at frame 0")
    func setEntriesKeepsOrRestarts() {
        var playback = Playback(entries: three)
        for _ in 0..<(2 + 2 + 1) { playback.advance() }
        #expect(playback.activeID == "b")
        #expect(playback.frameIndex(for: "b") == 1)

        playback.setEntries([Entry(id: "c", stepCount: 4), Entry(id: "b", stepCount: 3)])
        #expect(playback.activeID == "b")
        #expect(playback.frameIndex(for: "b") == 1)

        playback.setEntries([Entry(id: "a", stepCount: 2), Entry(id: "c", stepCount: 4)])
        #expect(playback.activeID == "a")
        #expect(playback.frameIndex(for: "a") == 0)
        #expect(playback.frameIndex(for: "c") == 0)
    }

    @Test("setEntries with equal entries changes nothing")
    func setEntriesSameIsNoOp() {
        var playback = Playback(entries: three)
        for _ in 0..<7 { playback.advance() }
        let before = playback
        playback.setEntries(three)
        #expect(playback == before)
    }

    @Test("reset puts every id at frame 0")
    func resetToOpenings() {
        var playback = Playback(entries: three)
        for _ in 0..<6 { playback.advance() }
        #expect(aboveZero(playback, three.map(\.id)).count == 1)
        playback.reset()
        #expect(aboveZero(playback, three.map(\.id)).isEmpty)
    }

    @Test("allowsPlayback only when motion, sceneActive and visible are all true")
    func keyTruthTable() {
        for motion in [false, true] {
            for sceneActive in [false, true] {
                for visible in [false, true] {
                    let key = FacePlaybackKey(motion: motion, sceneActive: sceneActive, visible: visible)
                    #expect(key.allowsPlayback == (motion && sceneActive && visible), "\(motion) \(sceneActive) \(visible)")
                }
            }
        }
        #expect(FacePlaybackTiming.tick == .milliseconds(900))
    }

    @Test("the gate from raw inputs plays only with animations on, Reduce Motion off, the scene active and the grid visible")
    func gateTruthTable() {
        for animations in [false, true] {
            for reduceMotion in [false, true] {
                for sceneActive in [false, true] {
                    for visible in [false, true] {
                        let key = FacePlaybackKey(
                            animationsEnabled: animations, reduceMotion: reduceMotion,
                            sceneActive: sceneActive, visible: visible
                        )
                        let expected = animations && !reduceMotion && sceneActive && visible
                        #expect(key.allowsPlayback == expected, "\(animations) \(reduceMotion) \(sceneActive) \(visible)")
                    }
                }
            }
        }
    }

    @Test("Reduce Motion alone stops playback, and changes the key so the running loop is cancelled")
    func reduceMotionStopsPlayback() {
        let playing = FacePlaybackKey(animationsEnabled: true, reduceMotion: false, sceneActive: true, visible: true)
        let reduced = FacePlaybackKey(animationsEnabled: true, reduceMotion: true, sceneActive: true, visible: true)
        #expect(playing.allowsPlayback)
        #expect(!reduced.allowsPlayback)
        #expect(!reduced.motion)
        #expect(reduced != playing)
    }

    @Test("GridFaces: applying saves between ticks keeps Sudoku mid-script, then drops it once it has a save")
    @MainActor
    func rescanInterleavedWithTicks() throws {
        let defaults = SaveFixtures.isolatedDefaults()
        let catalog = SaveSlotCatalog(userDefaults: defaults)
        let faces = GridFaces()
        faces.apply(saved: catalog.newestFaceByGame().mapValues(\.face))

        var waited = 0
        while faces.playback.activeID != .sudoku {
            try #require(waited < 200, "Sudoku's turn within 200 ticks")
            faces.tick()
            waited += 1
        }
        faces.tick()
        #expect(faces.playback.frameIndex(for: .sudoku) == 1)

        faces.apply(saved: catalog.newestFaceByGame().mapValues(\.face))
        #expect(faces.playback.activeID == .sudoku)
        #expect(faces.playback.frameIndex(for: .sudoku) == 1)

        let descriptor = try #require(SaveSlotCatalog.allDescriptors.first { $0.kind == .sudoku })
        SaveFixtures.store(SaveFixtures.sudokuValid(), key: descriptor.key, in: defaults)
        faces.apply(saved: catalog.newestFaceByGame().mapValues(\.face))
        #expect(faces.saved[.sudoku] != nil)
        #expect(faces.playback.activeID != .sudoku)
        #expect(faces.playback.frameIndex(for: .sudoku) == 0)

        for _ in 0..<60 {
            faces.tick()
            #expect(faces.playback.activeID != .sudoku)
            let moving = GameKind.allCases.filter { faces.playback.frameIndex(for: $0) > 0 }
            #expect(moving.count <= 1)
        }
    }
}
