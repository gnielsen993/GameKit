//
//  GameStats.swift
//  gamekit
//
//  Single write-side boundary between gameplay and SwiftData (D-11).
//  Public API: `record(...)` + `resetAll()`. Both methods call
//  `try modelContext.save()` internally — explicit save satisfies
//  SC1's literal mandate (RESEARCH Pitfall 10 forbids autosave reliance:
//  on a force-quit immediately after a win the autosave debounce window
//  has not yet fired, so the GameRecord is lost). PERSIST-02's force-
//  quit survival rests on the synchronous save call returning before
//  the user can swipe-up.
//
//  Phase 4 invariants (per D-11 / D-12 / D-13 / D-14; RESEARCH Pitfalls 3+9+10):
//    - @MainActor — `ModelContext` is not Sendable (RESEARCH Pattern 6);
//      same actor-isolation pattern as `MinesweeperViewModel`. Locked
//      as the standard for ALL P4 services.
//    - `record(...)` order: insert `GameRecord` FIRST, evaluate
//      `BestTime` SECOND, save THIRD. The win-path BestTime evaluation
//      is wrapped in do/catch (Discretion lock from CONTEXT) so a flaky
//      predicate cannot block GameRecord persistence — the worst case
//      is a missed BestTime update, never a missed game record.
//    - `resetAll()` uses `try modelContext.transaction { delete(model:) × 2 }`
//      (iOS 17.3+ batch-delete API per D-13) — atomic; partial reset
//      is impossible.
//    - This file is the firewall (D-14): the Minesweeper VM holds an
//      optional `GameStats?` reference, never imports SwiftData
//      directly. Plan 05 wires the injection from
//      `@Environment(\.modelContext)` at the App scene root.
//    - Strictly-less-than guard on BestTime mutation — equal-seconds is
//      a no-op (avoids unnecessary writes; matches PROJECT.md "calm,
//      fewer writes" tone).
//

import Foundation
import SwiftData
import os

/// `GameStats` — single write-side boundary between gameplay and
/// SwiftData (D-11). Owns the `record(...)` and `resetAll()` API.
/// All write paths explicitly call `try modelContext.save()` per
/// RESEARCH Pitfall 10 (autosave reliance is unsafe under force-quit).
@MainActor
final class GameStats {

    private let modelContext: ModelContext
    private let logger = Logger(
        subsystem: "com.lauterstar.gamekit",
        category: "persistence"
    )

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Public API

    /// Record one terminal-state outcome. Inserts a `GameRecord`
    /// unconditionally; if `outcome == .win`, evaluates `BestTime`
    /// (insert-or-mutate, faster-only). Calls `try modelContext.save()`
    /// synchronously before returning (PERSIST-02 / SC1). Returns whether
    /// this result set a best time and what stood before (`RecordResult`);
    /// the Void `record(...)` forwarder in RecordResult.swift keeps the
    /// original call shape for games that do not need the answer.
    @discardableResult
    func recordReportingBest(
        gameKind: GameKind,
        difficulty: String,
        outcome: Outcome,
        durationSeconds: Double,
        puzzleId: String? = nil,
        assistCount: Int? = nil,
        countsTowardRecords: Bool = true
    ) throws -> RecordResult {
        // 1. Insert GameRecord unconditionally (D-12 step 1).
        //    Done BEFORE BestTime evaluation so a flaky predicate cannot
        //    block GameRecord persistence (Discretion lock from CONTEXT).
        let record = GameRecord(
            gameKind: gameKind,
            difficulty: difficulty,
            outcome: outcome,
            durationSeconds: durationSeconds,
            playedAt: .now,
            puzzleId: puzzleId,
            assistCount: assistCount
        )
        modelContext.insert(record)

        // 2. Win path: evaluate BestTime (insert-or-mutate, faster-only).
        //    Wrap in do/catch — best-effort. The outer save() still flushes
        //    the GameRecord even if this throws.
        // An assisted win is still a win — it is inserted above and counts
        // toward games played, win rate, and streaks — but it does not set a
        // record. A best time is a claim about unaided play (v1.6 ruling).
        //
        // `countsTowardRecords` is the same rule for a different reason:
        // replaying a board you already lost is not comparable to a first
        // solve. Kept separate from `assistCount` deliberately — the player
        // used no hint, and reporting one would be a lie in the disclosure.
        var result = RecordResult.noRecord
        if outcome == .win && !record.wasAssisted && countsTowardRecords {
            do {
                result = try evaluateBestTime(
                    gameKind: gameKind,
                    difficulty: difficulty,
                    seconds: durationSeconds
                )
            } catch {
                logger.error(
                    "BestTime evaluation failed: \(error.localizedDescription, privacy: .public)"
                )
                // GameRecord still persists via the explicit save below.
            }
        }

        // 3. Synchronous save — RESEARCH Pitfall 10 forbids autosave reliance.
        //    PERSIST-02 force-quit survival rests on this call returning
        //    before the user can swipe-up.
        try modelContext.save()
        return result
    }

    /// Score-record overload (Merge). Inserts a `GameRecord` carrying both
    /// the outcome and the integer `score`; if `score > 0`, evaluates
    /// `BestScore` (insert-or-mutate, higher-only). Mirrors the time-based
    /// path's invariants: insert FIRST, evaluate SECOND (best-effort), save
    /// THIRD. `mode` is the per-game mode key (e.g. MergeMode.rawValue) and
    /// is stored in `difficultyRaw` so a single SwiftData column carries
    /// both per-difficulty and per-mode discriminators.
    func record(
        gameKind: GameKind,
        mode: String,
        outcome: Outcome,
        score: Int,
        assistCount: Int? = nil
    ) throws {
        let record = GameRecord(
            gameKind: gameKind,
            difficulty: mode,
            outcome: outcome,
            durationSeconds: 0,
            playedAt: .now,
            score: score,
            assistCount: assistCount
        )
        modelContext.insert(record)

        if score > 0 && !record.wasAssisted {
            do {
                try evaluateBestScore(
                    gameKind: gameKind,
                    mode: mode,
                    score: score
                )
            } catch {
                logger.error(
                    "BestScore evaluation failed: \(error.localizedDescription, privacy: .public)"
                )
            }
        }

        try modelContext.save()
    }

    // MARK: - Read API (Phase 16 — first read path on GameStats)

    /// All puzzle IDs for a (gameKind, difficulty) the player has WON.
    /// Source of truth = `GameRecord` rows (puzzle-based games store the
    /// pool entry's UUID in `puzzleIdRaw`). Used by `SudokuViewModel` to
    /// skip already-solved puzzles when the pool serves the next entry.
    ///
    /// Capture-let per RESEARCH §Pattern 4 — `#Predicate` cannot capture
    /// `self` in a KeyPath, so `gameKind.rawValue` is captured into
    /// `kindRaw` before the predicate closure.
    func wonPuzzleIDs(gameKind: GameKind, difficulty: String) -> Set<String> {
        let kindRaw = gameKind.rawValue
        let winRaw = Outcome.win.rawValue
        let descriptor = FetchDescriptor<GameRecord>(
            predicate: #Predicate { record in
                record.gameKindRaw == kindRaw
                    && record.difficultyRaw == difficulty
                    && record.outcomeRaw == winRaw
            }
        )
        let records = (try? modelContext.fetch(descriptor)) ?? []
        return Set(records.filter { !$0.wasAssisted }.compactMap { $0.puzzleIdRaw })
    }

    /// Returns the persisted best score for a (gameKind, mode) pair.
    /// Returns 0 if no record exists. Used by SnakeViewModel to snapshot
    /// the once-per-run high-score crossing at game start (D-09: mid-run
    /// high-score haptic). Best-effort — returns 0 on any fetch error.
    ///
    /// Capture-let per RESEARCH §Pattern 4 — `#Predicate` cannot capture
    /// `self` in a KeyPath.
    func bestScore(gameKind: GameKind, mode: String) -> Int {
        let kindRaw = gameKind.rawValue
        let descriptor = FetchDescriptor<BestScore>(
            predicate: #Predicate {
                $0.gameKindRaw == kindRaw && $0.difficultyRaw == mode
            }
        )
        return (try? modelContext.fetch(descriptor).first)?.score ?? 0
    }

    /// Atomic reset of all stats — deletes every `GameRecord`, every
    /// `BestTime`, and every `BestScore` inside one
    /// `modelContext.transaction { ... }` block (D-13). Partial reset is
    /// impossible by construction. Calls `try modelContext.save()` after
    /// the transaction.
    func resetAll() throws {
        // D-13: atomic via transaction. iOS 17.3+ batch-delete API.
        try modelContext.transaction {
            try modelContext.delete(model: GameRecord.self)
            try modelContext.delete(model: BestTime.self)
            try modelContext.delete(model: BestScore.self)
        }
        try modelContext.save()

        // Per-game progress trackers that live outside SwiftData. Outside the
        // transaction since UserDefaults isn't part of the modelContext.
        NonogramPicker.resetSeen()
        Self.clearSaveStates()
    }

    /// Removes every game's in-progress save. Part of Reset Stats, and the
    /// DEBUG `--clear-saves` launch argument UI tests start from.
    static func clearSaveStates() {
        SudokuSaveState.clearAll()
        MinesweeperSaveState.clearAll()
        NonogramSaveState.clearAll()
        FreeCellSaveState.clearAll()
        SolitaireSaveState.clearAll()
        MergeSaveState.clearAll()
        FiveLetterSaveState.clearAll()
        WordGridSaveState.clearAll()
        MathCrosswordSaveState.clearAll()
    }

    func record(
        gameKind: GameKind,
        difficulty: String,
        outcome: Outcome,
        durationSeconds: Double,
        puzzleId: String?,
        score: Int,
        assistCount: Int? = nil
    ) throws {
        // This overload writes no BestTime or BestScore, so there is nothing
        // to suppress — the assist count is carried for disclosure only.
        let record = GameRecord(
            gameKind: gameKind,
            difficulty: difficulty,
            outcome: outcome,
            durationSeconds: durationSeconds,
            playedAt: .now,
            score: score,
            puzzleId: puzzleId,
            assistCount: assistCount
        )
        modelContext.insert(record)
        try modelContext.save()
    }

    // MARK: - Private

    /// BestTime insert-or-mutate (faster-only). Strictly-less-than guard:
    /// equal-seconds is a no-op (no `seconds` rewrite, no `achievedAt`
    /// churn) — matches PROJECT.md "calmer, fewer writes" tone.
    ///
    /// Capture-let pattern (RESEARCH §Pattern 4 footnote): `#Predicate`
    /// cannot capture `self` in a KeyPath, so `gameKind.rawValue` is
    /// captured into a local `let kindRaw` before the predicate closure.
    private func evaluateBestTime(
        gameKind: GameKind,
        difficulty: String,
        seconds: Double
    ) throws -> RecordResult {
        let kindRaw = gameKind.rawValue
        let descriptor = FetchDescriptor<BestTime>(
            predicate: #Predicate {
                $0.gameKindRaw == kindRaw && $0.difficultyRaw == difficulty
            }
        )

        let existing = try modelContext.fetch(descriptor)
        if let current = existing.first {
            let previous = current.seconds
            // Faster-only — equal-seconds is a no-op.
            if seconds < previous {
                current.seconds = seconds
                current.achievedAt = .now
                return RecordResult(setBestTime: true, previousBest: previous)
            }
            return RecordResult(setBestTime: false, previousBest: previous)
        } else {
            let best = BestTime(
                gameKind: gameKind,
                difficulty: difficulty,
                seconds: seconds,
                achievedAt: .now
            )
            modelContext.insert(best)
            return RecordResult(setBestTime: true, previousBest: nil)
        }
    }

    /// BestScore insert-or-mutate (higher-only). Mirrors `evaluateBestTime`
    /// with the comparison inverted — score-chase games reward larger
    /// numbers. Equal-score is a no-op (matches the BestTime "calmer fewer
    /// writes" precedent).
    private func evaluateBestScore(
        gameKind: GameKind,
        mode: String,
        score: Int
    ) throws {
        let kindRaw = gameKind.rawValue
        let descriptor = FetchDescriptor<BestScore>(
            predicate: #Predicate {
                $0.gameKindRaw == kindRaw && $0.difficultyRaw == mode
            }
        )

        let existing = try modelContext.fetch(descriptor)
        if let current = existing.first {
            // Higher-only — equal-score is a no-op.
            if score > current.score {
                current.score = score
                current.achievedAt = .now
            }
        } else {
            let best = BestScore(
                gameKind: gameKind,
                difficulty: mode,
                score: score,
                achievedAt: .now
            )
            modelContext.insert(best)
        }
    }
}

// MARK: - Stack write path (Phase 16, STACK-04)

extension GameStats {

    // PERMANENT serialization keys — renaming these breaks persisted data and
    // CloudKit sync history. Do NOT rename without a migration path.
    static let stackEndlessMode = "endless"
    static let stackPerfectStreakMode = "perfectStreak"
    static let snakeEndlessMode = "endless"   // PERMANENT KEY — D-12 data-break lock

    /// Record one Stack game-over event. Inserts exactly ONE `GameRecord`
    /// (under mode `"endless"`) so runs-played stays honest; evaluates two
    /// `BestScore` rows (high score + best perfect streak) via the higher-only
    /// `evaluateBestScore`; then calls `try modelContext.save()` exactly once
    /// (force-quit survival per Pitfall 12).
    ///
    /// Additive — no new `@Model`, no migration, no `schemaVersion` bump.
    /// CloudKit-safe (D-11). `resetAll()` already deletes all `BestScore`
    /// rows (GameStats.swift:180), so Stack score + streak clear for free
    /// with no addition needed to the `resetAll` clear list (Stack persists
    /// nothing in UserDefaults this phase).
    func recordStackRun(score: Int, perfectStreak: Int) throws {
        // 1. Insert exactly ONE GameRecord (runs-played source of truth).
        let record = GameRecord(
            gameKind: .stack,
            difficulty: Self.stackEndlessMode,
            outcome: .loss,
            durationSeconds: 0,
            playedAt: .now,
            score: score
        )
        modelContext.insert(record)

        // 2. Evaluate BestScore for high score (best-effort; GameRecord still
        //    flushes even if this throws).
        if score > 0 {
            do {
                try evaluateBestScore(
                    gameKind: .stack,
                    mode: Self.stackEndlessMode,
                    score: score
                )
            } catch {
                logger.error(
                    "Stack BestScore (endless) evaluation failed: \(error.localizedDescription, privacy: .public)"
                )
            }
        }

        // 3. Evaluate BestScore for best perfect streak (higher-only, same
        //    best-effort guard — a single save() covers both evaluations).
        if perfectStreak > 0 {
            do {
                try evaluateBestScore(
                    gameKind: .stack,
                    mode: Self.stackPerfectStreakMode,
                    score: perfectStreak
                )
            } catch {
                logger.error(
                    "Stack BestScore (perfectStreak) evaluation failed: \(error.localizedDescription, privacy: .public)"
                )
            }
        }

        // 4. Single synchronous save — force-quit survival (Pitfall 12).
        try modelContext.save()
    }
}
