---
gsd_state_version: "1.0"
milestone: v2.0
milestone_name: Personal Home
current_phase: 20.1
current_phase_name: Pieces in Every Game
status: executing
stopped_at: 20.1-06 Task 2, word games awaiting hardware review
last_updated: 2026-12-19T06:38:52.940645+00:00
last_activity: 2026-12-18
last_activity_desc: Word game automated checks passed, physical iPhone unavailable
progress:
  total_phases: 9
  completed_phases: 4
  total_plans: 48
  completed_plans: 39
  percent: 44
state_head: ea0abfc7213797290a50a631ae093626e01c656c
---

# Project State

## Project Reference

See: .planning/PROJECT.md (updated 2026-12-13)

**Core value:** Calm, premium, fully theme-customizable gameplay with zero friction — no ads, no coins, no pushy subscriptions, no required accounts.
**Current focus:** Phase 20.1 — Pieces in Every Game

## Current Position

2026-12-18 — **20.1-06 Task 2**. Five Letter and Word Grid through ea0abfc passed simulator checks. The iPhone was unavailable. TestFlight build 1 predates both games and the Nonogram fix. See [word review](phases/20.1-pieces-in-every-game-inserted/20.1-UAT.md). Wait for Gabe’s explicit word approval before 06 summary and cards. Release HOLD.

2026-12-18 — Gabe approved the logic group. Start 20.1-05 with Five Letter, then Word Grid. Internal build 1 predates the Nonogram dialog fix. Release HOLD.

2026-12-15 — Resume inline on `2.0` at **20.1-04 Task 2**. Read the “Integrated controls” entry in [20.1-UAT.md](phases/20.1-pieces-in-every-game-inserted/20.1-UAT.md). Build 24c229a is already installed on Gabe’s iPhone 14 Pro. Verify launch once unlocked and get Gabe’s verdict on Nonogram and Math Crossword alongside Minesweeper. Motion is good enough for now. Keep hints in 20.2. Wait for explicit logic approval before the 04 summary and 05 word games. Release HOLD.

2026-12-15: Gabe reviewed 8c49431. Minesweeper feels native. Review screen consistency before carrying the treatment forward. Hint feedback is recorded under KIND-20 in 20.1-UAT.md. Release HOLD.

2026-12-14: Plans 20.1-01 through 03 complete. Plan 04 preflight passed on 2.0 at 631d1c2. Awaiting Gabe’s iPhone review in 20.1-UAT.md before 20.1-05. Release HOLD.

2026-12-13: Plan 20-16 fixed G-20-8 on `feat/personal-home`. Gabe confirmed UAT 8. All nine checks and the GSD verification gate passed. Merged into `2.0` at 833bc03. Phase 20.1 starts with Minesweeper, Nonogram and Math Crossword.

2026-12-01: Phase 19 closed by Gabe without the sketch 010 walkthrough (NAV-20 waived). Navigation variant D stands on the 2026-11-26 decision. Phase 20 has nothing owed before execution.

2026-12-01: Phase 19.2 complete; UAT passed 5/5 on device.

2026-11-30: Phase 19.2 plan 01 is done (`phases/19.2-mini-board-faces/19.2-01-SUMMARY.md`). Sudoku's drawer tile is a piece wearing one real 3x3 box of the newest resumable save, or the authored opening, through the face model, a read-only save-slot catalog and one shared Canvas; the 44 pt strip tile drops glyphs under 8 pt and shows tones only. DesignKit baseline is `fdfb278` (accepted by Gabe). Not pushed by the executor. Gabe has not yet looked at the tile on device. Next: plan 02 (playback and `resumable(limit:)`). The entry below is the previous position, kept as written.

2026-11-29 (plan time): Phase 20 was researched (`phases/20-personal-home/20-RESEARCH.md`) and then split by Gabe. The mini-board half of LANG-20 is now Phase 19.2, Mini-Board Faces, which runs first on the existing drawer grid with no root change and does not wait on the walkthrough; its context is `phases/19.2-mini-board-faces/19.2-CONTEXT.md`, derived from the Phase 20 discussion, and its research is an index into the Phase 20 file. Phase 20 is HOME-20 only and depends on 19.2. Gabe also decided no UI-SPEC is generated for either (20 D-24, 19.2 D-12). No plans exist for either phase yet. Found by research and not yet acted on: Best While Watching has no source of truth, because all eleven games apply Video Mode, so the vision's "eight adopt, two exempt" and `PRODUCT.md` line 29 are stale; five view models sit exactly at their size-ratchet caps; cold start was never measured for 1.6; CLAUDE.md §0.5 says 45 UI tests and `iPhone 17` by name, but there are 68 entering through the grid and `iPhone 17` now resolves under three runtimes. Needs exploring with Gabe before Phase 20 is planned, one at a time: which games are Best While Watching; that the backup stays at schema version 3 and the pin identity format (one-way); whether yesterday's unfinished Five Letter Daily belongs in Continue; drag reorder below iOS 27; the Home tab title. Still owed before Phase 20 executes: the sketch 010 walkthrough against variant D. Next: `/gsd-plan-phase 19.2`. The entry below is the previous position, kept as written.

2026-11-29 (later): Phase 20 context is captured in `phases/20-personal-home/20-CONTEXT.md`, and the roadmap's Phase 20 success criteria are expanded from it. Decided with Gabe: a saved game's mini-board shows real data, cropped where the whole board would be illegible, from one tested mapper per game; unsaved faces play a short scripted loop, one at a time, and a saved face never moves; a Continue piece resumes directly without the in-game prompt (this amends the roadmap row), while pins and Library chips keep it; both mode pins and whole-game pins exist; pinning lives in the mode panel with a long-press menu and an Edit state for reorder; a system tab bar with two tabs; always open on Home. Gabe did not select Home's composition for discussion, so it follows `DESIGN.md` section 0 rule 1 and is brought to him on device. Still owed before execution: the sketch 010 walkthrough against variant D. The phase is large and the planner is asked to say if it should be split. Next: `/gsd-plan-phase 20`. The entry below is the previous position, kept as written.

2026-11-29: Phase 19.1 is complete. All nine plans executed, verification passed after two gap-closure plans (08 and 09), and Gabe passed all eight human verification items in `phases/19.1-design-language-pieces-inserted/19.1-UAT.md`, which covers the roadmap's "approves on device before Phase 20 starts". Carried out of the phase: item 6 (does a restarted or retried Sudoku win count as a personal best) was answered "pass" and read as accepting the built behavior, which is yes; the matching sentence in `DESIGN.md` 3.6 is not written yet, because `DESIGN.md` is inside the verification report's covered set and editing it makes the report read stale. Two warnings from the last verification still need building if wanted: the selected pad key cross-fades for about 0.4s with animations off, and the Video Mode hint lightbulb clips at the largest text size. Next: Phase 20, Personal Home, which has no context yet, so `/gsd-discuss-phase 20`. The frontmatter counters cover the 2.0 phases only (one of seven complete; 19 still owes its observed walkthrough). The entry below is the previous position, kept as written.

2026-11-26: Phase 19 decisions taken by Gabe from sketches 010 to 012. Navigation: [variant D](sketches/010-home-library-navigation/index.html), a compact Home plus a Library tab. Design language: pieces, approved from [sketch 012](sketches/012-pieces-full-loop/index.html) and written as `DESIGN.md` §0. Phase 19.1 is inserted to build the piece and mini-board primitives and prove them in Sudoku on a device before any Home work. Still open from Phase 19: the observed player walkthrough has not been run. Phase 19.1 context is captured in `phases/19.1-design-language-pieces-inserted/19.1-CONTEXT.md`: Sudoku only, three debug strengths for Gabe to pick from, rounded type local to GameDrawer. Phase 20.1 is inserted to convert the other ten games, and nothing in the new look ships until all eleven match. Phase 19.1 is planned: seven plans in `phases/19.1-design-language-pieces-inserted/`, checked and revised once, one human checkpoint (19.1-06 Task 2, Gabe picks a piece strength on his iPhone). Next: `/gsd-execute-phase 19.1`; plan 01 merges main into 2.0 itself. Production baseline is v1.6 build 4.

Everything below this paragraph is history, kept as written. Its "not yet
released", "known-remaining", "carry-over" and "pending" wording is superseded
by this entry; the sections that were left dangling are each marked closed.

2026-09-10 release preparation: Gabe authorized committing, merging, pushing,
and uploading the current 1.6 build to App Store Connect. Build 4 includes
Math Crossword arithmetic-only error feedback, valid alternate wins, and tile
returns. Engine: 23 passed; focused app/simulator run: 13 passed. Final store
copy includes the corrected behavior. Upload and App Store review status:
`Docs/releases/v1.6-upload.md`. This is not yet a public App Store release.

2026-09-09 correction verified: Math Crossword fits its board and bank and
supports direct drag/Undo; Minesweeper tools remain visible. Shared hint
viewport and PiP reservations corrected; Sudoku, Nonogram and FreeCell also
fit their available space. Corrected SE audit: all 11 games × 6 positions
passed, plus hint separation and real placement/Undo flows. Final app suite:
518 unit tests passed, 1 skipped; SE and iPad interaction checks passed.
Live PiP and actual tablet landscape remain device checks (the simulator kept
a portrait window after rotation). Evidence:
`Docs/audits/v1.6-layout-2026-09-09/README.md`.
The previous closure audit below did not catch these regressions.

Phase: 20.1 — Pieces in Every Game
Plan: 20.1-04 Task 2, 24c229a installed, device launch and logic approval pending
Status: Executing

v1.6 closure status, kept as history (its Phase/Plan/Status header lines were
replaced by the phase tracker above on 2026-11-26): hint fixes and Math
Crossword are implemented and
verified on SE/iPad simulators. Full app unit suite: 514 passed, 1 skipped;
MathCrosswordCore: 13 passed. Exporter and accessibility follow-ups passed.
Verified fixes and Math Crossword committed after Gabe's approval. Physical-device checks and release publication remain.
Evidence: `Docs/audits/v1.6-closure-2026-09-08/README.md`.
Last activity: 2026-12-15 — Integrated logic controls passed simulator checks. iPhone locked after install

### How to read the zeroed progress block

v1.6 was built straight from `v1.6-BRIEF.md` without running
`/gsd-new-milestone`, so no phase directories or PLAN.md files exist for it
and the counters above are honestly zero rather than retrofitted. The work
is real and is in git; the tracking artifacts are not. Use
`git log --oneline` for what landed.

Gabe authorized a direct closure plan on 2026-09-08. Follow
`v1.6-CLOSURE-PLAN.md` for the current fixes, Math Crossword and release checks;
the historical phase counters remain unchanged.

### Delivered in v1.6 so far

Dignity fixes: Five Letter's daily word made deterministic (it differed per
launch and per device); Sudoku and Nonogram free modes now signal a wrong
entry instead of letting a dead board run for a session; Klondike and
FreeCell undo survives both a dead end and an app relaunch, and their loss
is no longer recorded before the player accepts it; Merge shows the real
stored best rather than the session best; Stack and Snake report the run and
personal best at game over.

Assists: record semantics settled and enforced (an assisted win counts as a
win but sets no record); visible, shared coach surfaces now cover Minesweeper,
Nonogram, Sudoku, Word Grid, Five Letter, and FreeCell. Nonogram identifies
Fill and X actions and retains them until complete. Nonogram and Sudoku offer
Keep Solving practice after the final life without double-recording the run.
Minesweeper can replay the board you just lost. Video Mode keeps help visible
even when its normal settings menu is removed, and coach cards reserve space
opposite the PiP instead of covering their highlighted board targets. Stock
gameplay alerts and action sheets have been replaced by a shared themed choice
card, while completed-game New puzzle / New board actions stay immediate.
Settings support, reset, import, and account-deletion choices use the same
visual language as inline cards; no stock alert or action-sheet surfaces remain.

### Known-remaining before v1.6 can ship (historical — 1.6 shipped)

Written before the release. The build-number bullet was resolved (build 4).
The device and preset checks were never recorded as run in this repo.

- Visual pass on Classic + a Loud/Moody preset (CLAUDE §8.12). Seven commits
  carry color, banner, or highlight work verified only by construction.

- On-device check that the Nonogram hint does not cost frames on a 20×20 —
  placement enumeration was already that game's dominant swipe-lag source.

- On-device interaction pass for the shared coach card and visible lightbulb
  across the six assisted games, including Dynamic Type and VoiceOver labels.

- Release wrap-up per CLAUDE §8.15, and bump `CURRENT_PROJECT_VERSION`
  (still 2, already consumed by the 1.5.1 TestFlight upload).

## v1.0 Carry-Over (closed 2026-11-21)

Closed as moot: every item here was a pre-launch task for 1.0, and the app has
shipped six public versions since (1.0 through 1.6). Kept for the record only.

v1.0 verification is paused in `executing` status with these open items, tracked in `.planning/phases/07-release/07-CHECKLIST.md`:

- ☐ PF-05 — DNS go-live for `gamedrawer.lauterstar.com`
- ☐ PF-06 — 12+4 theme-matrix screenshots
- ☐ PF-08 — ASC metadata draft
- ☐ PF-09 — Privacy nutrition label
- ☐ SC1-SC5 — Final sweep
- ☐ TestFlight upload

These are non-code tasks. v1.2 code work proceeds on a separate phase set; resume v1.0 wrap-up via the checklist when DNS / assets / ASC are ready.

## Performance Metrics

**Velocity:**

- Total plans completed: 79
- Average duration: —
- Total execution time: 0 hours

**By Phase:**

| Phase | Plans | Total | Avg/Plan |
|-------|-------|-------|----------|
| 01 | 8 | - | - |
| 02 | 1 | 3 min | 3 min |
| 05 | 7 | - | - |
| 08 | 6 | - | - |
| 09 | 8 | - | - |
| 15 | 5 | - | - |
| 17 | 6 | - | - |
| 18 | 4 | - | - |
| 19.1 | 9 | - | - |
| 19.2 | 9 | - | - |
| 20 | 16 | - | - |

**Recent Trend:**

- Last 5 plans: —
- Trend: — (no execution history yet)

*Updated after each plan completion*
| Phase 01 P01 | 190 | 2 tasks | 2 files |
| Phase 01-foundation P02 | 4 | 2 tasks | 2 files |
| Phase 01-foundation P04 | 2 | 1 tasks | 1 files |
| Phase 01-foundation P03 | 180 | 2 tasks | 4 files |
| Phase 01-foundation P05 | 14 | 2 tasks | 1 files |
| Phase 01-foundation P06 | 2 | 1 tasks | 4 files |
| Phase 01-foundation P07 | 120 | 3 tasks | 6 files |
| Phase 01-foundation P08 | 15 | 2 tasks | 1 files |
| Phase 02-mines-engines P01 | 3 | 2 tasks | 5 files |
| Phase 02-mines-engines P02 | 144 | 1 tasks | 1 files |
| Phase 02-mines-engines P03 | 591 | 2 tasks | 7 files |
| Phase 02-mines-engines P04 | 618 | 2 tasks | 2 files |
| Phase 02-mines-engines P05 | 222 | 2 tasks | 2 files |
| Phase 02-mines-engines P06 | 428 | 1 tasks | 1 files |
| Phase 03-mines-ui P01 | 8 | 2 tasks | 9 files |
| Phase 03-mines-ui PP02 | 12 | 3 tasks | 3 files |
| Phase 03-mines-ui PP03 | 6 | 4 tasks tasks | 4 files files |
| Phase 04-stats-persistence P01 | 4 | 2 tasks | 6 files |
| Phase 04-stats-persistence P02 | 8 | 1 tasks | 2 files |
| Phase 04-stats-persistence P03 | 10 | 2 tasks | 5 files |
| Phase 04-stats-persistence P04 | 3 | 2 tasks tasks | 2 files files |
| Phase 04-stats-persistence P05 | 21 | 5 tasks tasks | 5 files files |
| Phase 05-polish P01 | 18 | 2 tasks | 3 files |
| Phase 05-polish P03 | 12 | 2 tasks | 5 files |
| Phase 05-polish PP04 | 12 | 2 tasks | 4 files |
| Phase 05-polish P05 | 12 | 2 tasks tasks | 5 files files |
| Phase 05-polish P06 | 18 | 2 tasks tasks | 5 files files |
| Phase 05-polish P07 | 5 | 2 tasks | 2 files |
| Phase 06-cloudkit-siwa P01 | 5 | 3 tasks tasks | 3 files files |
| Phase 06-cloudkit-siwa P02 | 3 | 2 tasks | 2 files |
| Phase 06-cloudkit-siwa P03 (Tasks 1+2 of 3 — Task 3 checkpoint pending) | 3 | 2 tasks | 3 files |
| Phase 06-cloudkit-siwa P04 | 5 | 1 task | 2 files |
| Phase 06-cloudkit-siwa P05 | 13 | 1 tasks | 2 files |
| Phase 06-cloudkit-siwa P06 | 6 | 3 tasks | 3 files |
| Phase 06-cloudkit-siwa P07 | 25 | 3 tasks | 3 files |
| Phase 06-cloudkit-siwa P08 | 13 | 2 tasks | 1 files |
| Phase 06.1 P03 | 25 | 4 tasks | 3 files |
| Phase 06.1 P01 | 5 | 3 tasks | 4 files |
| Phase 06.1 P02 | 12 | 4 tasks | 5 files |
| Phase 08-video-mode-design P02 | 2 | 2 tasks | 2 files |
| Phase 08-video-mode-design P03 | 2 | 2 tasks | 2 files |
| Phase 08 P04 | 8 | 2 tasks | 6 files |
| Phase 08 P05 | continuation | 3 tasks (Task 1 + 2 prior agent; Task 3 this agent) | 5 files (4 sketches + 1 ADR) |
| Phase 08 P06 | continuation | 3 tasks (1 audit + 1 checkpoint:human-verify + 1 doc author) | 2 files (08-DESIGN-LOCK.md + 08-06-SUMMARY.md) |
| Phase 09-video-mode-foundation P01 | 17 | 2 tasks tasks | 7 files files |
| Phase 09 P02 | 6 min | 2 tasks | 2 files |
| Phase 09 P03 | 14 | 1 tasks | 2 files |
| Phase 09 P04 | 3min | 1 task tasks | 2 files files |
| Phase 09-video-mode-foundation P05 | 8min | 1 task tasks | 1 file files |
| Phase 09-video-mode-foundation P06 | 2min | 1 task tasks | 1 file files |
| Phase 09 P07 | 3 | 1 tasks | 1 files |
| Phase 09-video-mode-foundation P08 | 45min | 3 tasks (SC5 contract + v1.2 release log + audit) | 2 files (SC5RegressionTests.swift + Docs/releases/v1.2.md) + 4 iter commits on 09-07 picker |
| Phase 10-layout-primitives P01 | 4 min | 2 tasks tasks | 2 files files |
| Phase 10-layout-primitives PP02 | 4 min | 1 task tasks | 1 file files |
| Phase 11 P01 | 3 | 2 tasks | 3 files |
| Phase 11-mines-adoption P02 | 3 | 2 tasks | 2 files |
| Phase 11-mines-adoption P03 | 8 | 3 tasks | 4 files |
| Phase 11-mines-adoption P04 | 11min | 1 tasks tasks | 2 files files |
| Phase 11-mines-adoption P05 | 15m | 2 tasks | 1 files |
| Phase 11 P07 | 4min | 1 tasks | 1 files |
| Phase 12 P01 | 323 | 3 tasks | 6 files |
| Phase 12 P02 | 404 | 4 tasks | 4 files |
| Phase 12 P03 | 251 | 2 tasks | 3 files |
| Phase 12 P04 | 261 | 4 tasks | 4 files |
| Phase 12 P05 | 360 | 2 tasks | 2 files |
| Phase 12-merge-nonogram-adoption P06 | 25 | 4 tasks tasks | 2 files files |
| Phase 12.1 P01 | 10m | 2 tasks | 2 files |
| Phase 15-arcade-substrate-skeleton P01 | 4 | 2 tasks | 3 files |
| Phase 15 P03 | 6 | 3 tasks | 4 files |
| Phase 15 P02 | 7 | 2 tasks | 2 files |
| Phase 15 P04 | 8 | 3 tasks | 4 files |
| Phase 16-stack P01 | 57600 | 3 tasks | 3 files |
| Phase 16 P02 | 10 | 2 tasks | 2 files |
| Phase 16-stack P03 | 291 | 2 tasks | 1 files |
| Phase 16-stack P04 | 15 | 2 tasks | 2 files |
| Phase 16-stack P05 | 29 | 2 tasks | 4 files |
| Phase 17-snake P01 | 236 | 3 tasks | 3 files |
| Phase 17-snake P02 | 180 | 2 tasks | 2 files |
| Phase 17-snake P06 | 249 | 2 tasks | 2 files |
| Phase 17-snake P03 | 1122 | 2 tasks | 4 files |
| Phase 18-stats-design-specs-adr P01 | 11 | 3 tasks | 5 files |
| Phase 18 P03 | 4 | 2 tasks | 1 files |
| Phase 18 P02 | 47 | 2 tasks | 3 files |
**Per-Plan Metrics:**

| Plan | Duration | Tasks | Files |
|------|----------|-------|-------|
| Phase 19.1 P01 | 25 min | 2 tasks | 1 files |
| Phase 19.1 P02 | 95min | 3 tasks | 15 files |
| Phase 19.1 P03 | 75 min | 2 tasks | 8 files |
| Phase 19.1 P04 | 45 min | 3 tasks | 12 files |
| Phase 19.1 P05 | 150 min | 3 tasks | 15 files |
| Phase 19.1 P06 | not recorded | 2 tasks | 6 files |
| Phase 19.1 P07 | 35 min | 2 tasks | 11 files |
| Phase 19.1 P08 | 28 min | 2 tasks | 4 files |
| Phase 19.1 P09 | 42 min | 3 tasks | 3 files |
| Phase 19.2 P01 | 27min | 2 tasks | 16 files |
| Phase 19.2 P02 | 22min | 3 tasks | 13 files |
| Phase 19.2 P03 | 71min | 3 tasks | 12 files |
| Phase 19.2 P04 | 17min | 3 tasks | 11 files |
| Phase 19.2 P05 | 19min | 2 tasks | 9 files |
| Phase 19.2 P06 | 45min | 2 tasks | 10 files |
| Phase 19.2 P07 | 67min | 2 tasks | 9 files |
| Phase 19.2 P08 | 59min | 2 tasks | 2 files |
| Phase 19.2 P09 | about 2h (two sessions) | 2 tasks | 26 files |
| Phase 20 P01 | 15 min | 1 tasks | 17 files |
| Phase 20 P02 | 87 min | 2 tasks | 10 files |
| Phase 20 P03 | 18 min | 2 tasks | 21 files |
| Phase 20 P04 | 20min | 2 tasks | 18 files |
| Phase 20 P05 | 57min | 2 tasks | 17 files |
| Phase 20 P06 | 28min | 2 tasks | 16 files |
| Phase 20 P07 | 14min | 3 tasks | 11 files |
| Phase 20 P08 | 76 min | 2 tasks | 14 files |
| Phase 20 P09 | 136min | 2 tasks | 10 files |
| Phase 20 P10 | 400min (interrupted; verification re-run) | 2 tasks | 12 files |
| Phase 20 P11 | 91min | 2 tasks | 14 files |
| Phase 20 P13 | about 4h | 2 tasks | 32 files |

## Accumulated Context

### Roadmap Evolution

- Phase 6.1 inserted after Phase 6 (2026-04-27): pre-release polish — Home cards 2-per-row grid + Mines flag-mode toggle + Hard-board horizontal-scroll fix; pre-deploy gate before P7 wave 2 (URGENT)
- **Milestone v1.2 (Video Mode) opened (2026-05-12):** Phases 8–13 appended to ROADMAP.md continuing the v1.0 phase band (no renumbering). Phase 8 is a mandatory design phase (no app code) producing the screenshot-annotated layout doc + Hard-Mines ADR consumed by Phases 9–13. v1.2 occupies phases 8 (design) → 9 (foundation: VideoModeStore + Settings + compact row) → 10 (small/large/off layout primitives) → 11 (Minesweeper adoption) → 12 (Merge + Nonogram adoption) → 13 (win/loss banner + a11y gating). 14/14 VIDEO-* requirements mapped.
- Phase 19.2 inserted after Phase 19: Mini-Board Faces: split out of Phase 20 at plan time (LANG-20 mini-board half); runs before 20 on the existing drawer grid

### Decisions

Decisions are logged in PROJECT.md Key Decisions table.
Recent decisions affecting current work:

- **Roadmap (2026-04-24):** Adopted 7-phase sequence (Foundation → Mines Engines → Mines UI → Stats & Persistence → Polish → CloudKit + SIWA → Release) directly from research convergence — both ARCHITECTURE.md and PITFALLS.md proposed identical sequencing.
- **Roadmap (2026-04-24):** Phase 5 (Polish) and Phase 6 (CloudKit) flagged for `/gsd-research-phase` before planning; Phases 1, 2, 3, 4, 7 proceed direct to planning with standard patterns.
- **Project (2026-04-24):** MVP = Minesweeper only; second-game work deferred until Mines is shipping clean.
- **Project (2026-04-24):** SwiftData with CloudKit-compatible schema from day 1 even though CloudKit only turns on at Phase 6.
- **Project (2026-04-24):** Sign in with Apple + CloudKit private DB (optional, never gates gameplay) is the only auth/sync surface — no third-party backend.
- **Roadmap (2026-05-12):** v1.2 phase numbering continues from v1.0's last integer phase (7) — Phases 8–13 are v1.2. Numbering never resets across milestones per the new Milestones policy section in ROADMAP.md.
- **Roadmap (2026-05-12):** Phase 8 is a mandatory design phase per `Docs/GameDrawer-v1.2-Video-Mode-Plan.md` §"Design phase required". No app code is written in Phase 8 (throwaway sketches OK if they accelerate the decision). Phase 8 produces the Hard-Mines strategy ADR consumed by Phase 11.
- **Roadmap (2026-05-12):** Phase 10 (Layout Primitives) flagged for `/gsd-research-phase` before planning — the SwiftUI adoption surface choice (`@Environment` injection vs. container view vs. modifier) is non-obvious. Phase 11 conditionally flagged depending on the Phase 8 Hard-Mines ADR outcome. Phases 9 / 12 / 13 proceed direct to planning with established patterns.
- **Phase 8 / Plan 05 (2026-05-12):** Hard 16x30 Video-Mode strategy = **smaller-cells (Variant 1)**, locked in `08-HARD-MINES-ADR.md` (Status: Accepted 2026-05-12). CONTEXT D-13 resolved. Reuses 06.1-03 auto-scale infrastructure (only `Self.minCellSize` becomes Video-Mode-aware, gated on `videoModeStore.isOn`); zero gesture change; `MagnifyGesture` / cell-level `.exclusively(before:)` byte-identical. Rollback target = warning-compromise (Variant 4) if Phase 11 / TestFlight surfaces a Pro Max mis-tap regression OR §8.12 Dracula legibility regression. ROADMAP §v1.2 Phase 11 research-flag does NOT fire (smaller-cells is a ROADMAP-named skip-research outcome).
- Deployment target fixed from 26.2 (template typo) to 17.0 per CLAUDE.md §1
- Bundle ID com.lauterstar.gamekit contractually frozen as of P1-01 commit 3e8c43a
- SWIFT_STRICT_CONCURRENCY = complete enabled across all 6 build configs
- CloudKit container ID iCloud.com.lauterstar.gamekit pinned in PROJECT.md; capability deferred to P6 per D-10
- Pure shell + core.hooksPath bootstrap chosen over lefthook/husky to match no-extra-dependency posture (P1-02)
- Hook scope limited to Games/ and Screens/ only; App/ and Core/ excluded for legitimate Color imports (P1-02)
- D-09: Docs/derived-data-hygiene.md ships as docs-only mitigation; escalate to script only if manual ritual becomes painful
- Colors baked into AppIcon PNGs at design time; icons are NOT theme-responsive (static bundle assets resolved at install time per CONTEXT D-06)
- D-07: DesignKit linked via Xcode UI (Add Local Package) — not hand-patched pbxproj; avoids malformed sync-root-group hooks in Xcode 16 objectVersion=77
- D-08: No version pin for DesignKit — local-path (../../DesignKit) tracks disk; breaking changes ripple immediately (accepted ecosystem risk per D-08)
- Used theme(using: colorScheme) from DesignKit public API — avoided theme(for:) shim per PATTERNS Note A
- RootTabView stub uses Rectangle().fill(theme.colors.background) — cleaner token consumption, avoids pre-commit hook edge cases
- NavigationStack owned by each tab root (HomeView/StatsView/SettingsView), not RootTabView — per ARCHITECTURE.md Anti-Pattern 3
- ComingSoonOverlay uses radii.chip + sparkles SF Symbol per D-06; 1.8s auto-dismiss via Task.sleep
- GameCard model stays local to HomeView.swift — single-use, DesignKit promotion threshold (2+ games) not met
- Localizable.xcstrings authored with 25 EN keys (extractionState:manual) to capture all P1 String(localized:) call sites; plurals deferred to P4; xcstrings in Resources/ auto-extracts future keys via SWIFT_EMIT_LOC_STRINGS=YES
- 02-01: MinesweeperDifficulty raw values lowercase 'easy'/'medium'/'hard' — locked stable serialization key for P4 (D-02); renaming = data break
- 02-01: MinesweeperDifficulty has no displayName/String(localized:)/description — engine layer carries no localized names per D-03; P3/P5 view layer owns mapping
- 02-01: MinesweeperGameState.lost carries mineIdx: MinesweeperIndex so P3 renders mineHit overlay without diffing; intentionally NOT Codable (P4 persists outcome via GameRecord, not live state)
- 02-01: MinesweeperBoard uses flat [Cell] indexed row*cols+col (Swift-idiomatic for fixed-size grids, simpler flood-fill); zero mutating funcs — engines compose replacingCell(at:with:) / replacingCells(_:) per D-10
- 02-01: MinesweeperCell.State is a single enum (hidden/revealed/flagged/mineHit); adjacency lives on Cell as `let adjacentMineCount` (precomputed at generation, read 100s of times per game)
- 02-01: Models layer ships with default internal visibility — @testable import gamekit reaches everything; no public surface needed
- 02-02: SeededGenerator (SplitMix64) test PRNG ships in test target only — production engines stay Foundation-only per D-12; nested test-folder auto-registered by Xcode 16 PBXFileSystemSynchronizedRootGroup with no pbxproj edits (CLAUDE.md §8.8 empirically validated for nested folders)
- 02-04: RevealEngine uses iterative BFS via Array<Index> queue + head pointer (Claude's Discretion per CONTEXT) — layer-by-layer reveal order maps cleanly to P3 MINES-08 cascade animation; visited set bounds work to O(rows*cols)
- 02-04: RevealEngine flag-protection (Pitfall 7) and idempotence (.revealed/.mineHit) share a single early-return path that returns (board, []) — pure no-op without entering the BFS algorithm
- 02-04: Plan 03 nonisolated lesson applied proactively — both 'nonisolated enum RevealEngine' and 'nonisolated struct RevealEngineTests' declared upfront so no Rule 3 deviation needed; this is now the standard pattern for Plan 02 engine + test pairs (Plan 05 should follow)
- 02-04: cornerClusteredHardBoard test hand-builds the 99-mine fixture inline (not via BoardGenerator) — keeps SC3 proof self-contained and reproducible regardless of BoardGenerator RNG order; 99 mines fit exactly in top-left 11x9, far-corner tap from (15,29) reveals >200 cells without stack growth
- 02-05: WinDetector finalizes ROADMAP P2 SC5 (engine purity) across all 3 engines (BoardGenerator + RevealEngine + WinDetector all Foundation-only); SC4 verbatim spec proven by 3 single-shot boundary tests + 30-seed mutualExclusionFuzz
- 02-05: isWon short-circuits via 'if isLost(board) { return false }' — mutual exclusion enforced at the function-body level, not just by test convention; D-17 invariant becomes a structural property of the implementation
- 02-05: Tests hand-craft won/lost/mixed boards via board.replacingCell / replacingCells (no RevealEngine dependency) — proves WinDetector correctness in isolation regardless of how a Board reached its state, simplifies bisection if RevealEngine ever regresses
- 02-06: Phase 2 ships — engine purity (SC5) proven by integrated grep across all 8 production files; full test suite green; Xcode template stub deleted per PATTERNS.md (D-15 finalized — Swift Testing replaces template scaffold)
- 02-06: CLAUDE.md §8.8 fully validated across all of Phase 2 — zero pbxproj hand-patching needed for new top-level folders, new test-target subfolders, same-folder file additions, OR file deletion under PBXFileSystemSynchronizedRootGroup (Xcode 16 objectVersion=77)
- 03-01: theme.gameNumber(_:) extension on Theme clamps n to 1...8 and reads gameNumberPaletteWongSafe ?? gameNumberPalette (D-13); 6 audit-set presets ship distinct length-8 palettes; 28 non-declared presets fall back to Classic via ColorDerivation.fallbackGameNumberPalette
- 03-01: Classic palette entry 5 retuned from purple #7B1FA2 to deep orange #E65100 (and entry 7 #FFC107 to #F9A825) to satisfy Wong audit ΔE2000 ≥ 10 under all three CVD simulations — purple/cyan adjacent pair collapsed under protanopia (ΔE 4.33). Classic IS the canonical safe palette per D-15 so the entries themselves were tuned rather than adding an override; threshold was NOT lowered
- 03-01: Loud presets (bubblegum, barbie, dracula, voltage) ship aesthetic gameNumberPalette defaults plus gameNumberPaletteWongSafe: classicGameNumberPalette override; resolver path always emits a Wong-safe palette via theme.colors.gameNumberPaletteWongSafe ?? theme.colors.gameNumberPalette (D-15)
- 03-01: PresetTheme.swift palette constants extracted to sibling extension PresetTheme+GameNumberPalettes.swift to keep palette-data growth scoped (CLAUDE.md §8.5); pre-existing ~791-line baseline of PresetTheme.swift kept out of scope per executor scope-boundary rule
- 03-01: DesignKitTests target uses XCTest (not Swift Testing) — PATTERNS critical correction held through implementation; ColorVisionSimulator helper is pure Foundation/SwiftUI, no third-party dep, ~240 lines including Brettel/Machado matrices + CIE ΔE2000 + sRGB↔Lab pipeline
- 03-02: MinesweeperViewModel — @Observable @MainActor final class with injection seams (clock, rng, userDefaults); first-tap firewall enforces exactly ONE BoardGenerator.generate call site (.idle branch in reveal); Foundation-only purity verified by grep + structural Swift Testing case
- 03-02: LossContext modeled as Equatable Sendable struct (not inline tuple from RESEARCH §Code Examples 1) — tuples not Equatable in Swift; struct ships at file scope alongside GameOutcome enum
- 03-02: 'var rng: any RandomNumberGenerator' stored existentially — Swift 5.7+ implicit existential opening lets &rng flow into BoardGenerator.generate's 'inout some RandomNumberGenerator' parameter cleanly (verified by build)
- 03-02: Tests use firstHiddenNonMine(on:) helper instead of hardcoded (8,8) target — seed-1 cascade reaches (8,8), making the literal coordinate brittle; helper guarantees the toggleFlag transition is exercised regardless of cascade reach
- 03-02: Wave-0 GameKit tests complete (5/5 across DesignKit + GameKit); Plan 03-03/03-04 view tier can author against locked VM contract — views never import engines directly
- 03-03: 4 leaf views ship props-only — receive theme: Theme as let parameter, never read @EnvironmentObject themeManager directly (RESEARCH Anti-Pattern 'Re-fetching theme tokens inside cell views'). MinesweeperGameView in Plan 04 hoists theme once and threads it down.
- 03-03: SC1 long-press constants locked in source — LongPressGesture(minimumDuration: 0.25).exclusively(before: TapGesture()). The 0.25s threshold and .exclusively (NOT .simultaneously) are the load-bearing patterns for SC1's 50-tap iPhone SE manual gate (scheduled in Plan 04 verification).
- 03-03: HeaderBar timer fallback uses .distantPast (not .now) when timerAnchor is nil — TimelineView stops firing entirely; display math returns pausedElapsed regardless of context.date. Practically equivalent but avoids wasted ticks (planner-noted choice).
- 03-03: ToolbarMenu trigger uses theme.typography.headline (17pt semibold) over .title (22pt) — fits Easy/Medium/Hard inside iPhone SE toolbar width; documented planner deviation from UI-SPEC's .title suggestion.
- 03-03: EndStateCard secondary 'Change difficulty' button calls onChangeDifficulty closure which Plan 04 will wire to viewModel.restart() per refined D-03 (W-02). Sheet-presented difficulty picker deferred to P5.
- 03-03: formatElapsed(_:) intentionally duplicated between HeaderBar and EndStateCard — 2 call sites in one game is below the DesignKit-promotion bar (CLAUDE.md §4); P5 may extract MinesweeperTimeFormat.swift if duplication grows.
- 04-01: @Model Date defaults use Date() (not .now) — @Model macro substitution rejects .now shorthand at expansion time; semantically identical because Date() == .now
- 04-01: SwiftData CloudKit-compat constraints validated by Wave-0 SC3 smoke test from day 1 — both .none and .private('iCloud.com.lauterstar.gamekit') configurations pass with isStoredInMemoryOnly: true (Assumption A2 confirmed: CloudKit handshake skipped when in-memory)
- 04-01: Container ID 'iCloud.com.lauterstar.gamekit' is now a load-bearing literal in test source (D-09 forcing-function lock) — any rename anywhere trips the smoke test deliberately on PR
- 04-01: P4 Core tests use @MainActor struct (NOT P2's nonisolated struct) — ModelContext is not Sendable per RESEARCH Pattern 6; locked as standard for ALL P4 Core tests
- 04-01: Comment text rewords 'no @Attribute(.unique)' as 'no SwiftData unique-attribute decorator' so source negative-greps for the literal token stay clean while preserving the documentation intent
- 04-02: GameStats is @MainActor final class with single private let modelContext: ModelContext + os.Logger; record(...) wraps evaluateBestTime in do/catch so flaky predicate cannot block GameRecord persistence (Discretion lock); resetAll uses modelContext.transaction { delete(model:) × 2 } for atomic batch-delete (D-13)
- 04-02: BestTime mutation uses strictly-less-than guard — equal-seconds is no-op on both seconds and achievedAt; matches PROJECT.md calmer-fewer-writes tone and avoids unnecessary CloudKit sync-token consumption when sync flips on in P6
- 04-02: Capture-let predicate pattern locked (let kindRaw = gameKind.rawValue before #Predicate) — RESEARCH Pattern 4 footnote: KeyPath cannot capture self; future P4 service patterns inherit this idiom
- 04-02: TDD plan-level RED→GREEN gate sequence honored — test commit ed5cce6 (build error: 'Cannot find type GameStats in scope') landed BEFORE feat commit f3974bd; verifiable in git log --oneline
- 04-02: os.Logger first-use in GameKit at subsystem 'com.lauterstar.gamekit', category 'persistence' (RESEARCH §Standard Stack); error interpolation uses privacy: .public for diagnostic logs (non-PII fetch error names) — locked as standard for all future P4 services
- 04-03: StatsExporter is @MainActor enum (D-16) — codec namespace pattern matches P2 engines; ModelContext non-Sendable still requires actor isolation even for static surface
- 04-03: Codec layer split into 4 files (envelope/error/document/exporter) instead of inlining — each has a single responsibility; document is the only file requiring SwiftUI/UniformTypeIdentifiers, isolating the SwiftUI dependency to the FileDocument bridge alone
- 04-03: Encoder configuration [.prettyPrinted, .sortedKeys] + .iso8601 is non-negotiable for SC4 byte-for-byte determinism (RESEARCH Pitfall 7); .sortedKeys grepped in CI verify and tested by encoderDeterministic
- 04-03: importing(...) runs decode -> validate schemaVersion == 1 -> transaction { delete x2; insert } -> save (RESEARCH Pitfall 6) — schemaVersion guard sits BEFORE destructive transaction; future-schema files cannot destroy data; proven by schemaVersionMismatchThrows test
- 04-03: roundTripFifty asserts SEMANTIC payload byte-equality (decode both, sort by id, re-encode (gameRecords, bestTimes) under same encoder) instead of raw two-export Data equality — exportedAt = .now makes raw byte-equality structurally impossible across two export() calls; SC4 intent (records survive identically) preserved
- 04-03: UUID + per-row schemaVersion preserved across round-trip via post-init assignment (rec.id = r.id; rec.schemaVersion = r.schemaVersion) — default id: UUID = UUID() would emit fresh UUIDs and break SC4; init param list stays minimal for the GameStats.record(...) call site
- 04-03: TDD plan-level RED -> GREEN gate sequence honored — test commit 453e6ee (Cannot find type StatsExporter in scope) precedes feat commit a9384c8 in git log; identical pattern to Plan 04-02; locked as standard for P4 codec layers
- 04-03: P4 Wave-0 COMPLETE — 4/4 required test artifacts (smoke + GameStats + StatsExporter + InMemoryStatsContainer) shipped before any production wiring; downstream Plans 04-04/05/06 author against locked APIs without risk of cascading fixes back into Wave-0 files
- 04-04: SettingsStore is @Observable @MainActor final class over UserDefaults.standard with cloudSyncEnabled: Bool surface (D-28); didSet writes / init reads at construction (D-29); Foundation+SwiftUI imports only — no SwiftData at the settings layer
- 04-04: Custom EnvironmentKey + EnvironmentValues.settingsStore extension is the iOS-17-canonical injection path for @Observable types — @EnvironmentObject requires ObservableObject and is incompatible with @Observable (P3 RESEARCH Pitfall 1 inheritance). @MainActor static let defaultValue satisfies Swift 6 strict concurrency
- 04-04: Existing @StateObject themeManager seam in GameKitApp.swift preserved VERBATIM — only additive changes per 04-PATTERNS.md line 9 critical correction; @State + _ivar = State(initialValue:) rebinding pattern in App.init() locked for @Observable values that need to be read BEFORE other init
- 04-04: Three-place lock for iCloud.com.lauterstar.gamekit honored end-to-end — PROJECT.md:141 + GameKitApp.swift:52 (production literal in cloudKitDatabase ternary) + ModelContainerSmokeTests.swift:52 (Plan 04-01 smoke test). T-04-16 forcing function: rename in one place trips smoke test on PR
- 04-04: do/catch fatalError on ModelContainer init failure (RESEARCH §Code Examples 1) — silent persistence loss would break PERSIST-02; Plan 04-01 smoke test gates schema regressions at PR time so production fatalError indicates OS-level disk/sandbox issue. P4 Wave-2 COMPLETE (3/3 plans: GameStats + StatsExporter + App composition)
- 04-05: VM 5th seam APPENDED at tail-of-init (D-14 + 04-PATTERNS line 11) — preserves the existing 4 seams verbatim, default nil keeps Plan 03-02 tests green
- 04-05: recordTerminalState ordering enforced at call site — gameState→freezeTimer→recordTerminalState; inverting freeze/record silently records durationSeconds:0 because frozenElapsed reads pausedElapsed (RESEARCH Pitfall 3)
- 04-05: GameStats injection via .task modifier + @State didInjectStats one-shot guard — RESEARCH Pitfall 8 mitigation; never construct GameStats inside body
- 04-05: VM stays Foundation-only — GameStats? forward-resolved within gamekit module per RESEARCH Code Examples 4 line 1131; ARCHITECTURE Anti-Pattern 1 enforced by vmSourceFile_importsOnlyFoundation grep gate
- 04-05: StatsView two @Query declarations + file-private MinesStatsCard/MinesDifficultyStatsRow receive props — CLAUDE.md §8.2 data-driven-not-data-fetching pattern; @Query lives once in parent
- 04-05: SettingsView .fileImporter security-scoped URL bookends LOAD-BEARING for real-device imports — defer-guarded release; if didStart guards against double-release (RESEARCH Pitfall 5)
- 04-05: xcstringstool sync (not Xcode catalog editor) — deterministic command-line catalog population from build-time .stringsdata; default behavior removes orphaned automatic entries while preserving manual ones
- 05-01: MinesweeperPhase enum (5 cases per CONTEXT D-06) declared Equatable + Sendable only — NOT Hashable (would force [MinesweeperIndex] payload Hashable, no consumer needs it), NOT Codable (transient view-layer enum, never persisted, matches MinesweeperGameState precedent)
- 05-01: SettingsStore extended additively — 3 new flags hapticsEnabled (default true) / sfxEnabled (default false) / hasSeenIntro (default false) under keys gamekit.{hapticsEnabled,sfxEnabled,hasSeenIntro}; cloudSyncEnabled + EnvironmentKey injection preserved verbatim
- 05-01: hapticsEnabled init uses (object(forKey:) as? Bool) ?? true pattern — bool(forKey:) returns false for unset keys per Apple docs, and a default-true flag must survive fresh installs without .register(defaults:) (intentionally avoided per existing P4 invariant SettingsStore.swift:25-26)
- 05-01: TDD plan-level RED→GREEN gate honored — test commit 64dc5be (build error: 'no member hapticsEnabledKey/sfxEnabledKey/hasSeenIntroKey' x 14) precedes feat commit 19c4f32 in git log; same TDD pattern locked across P4-02/P4-03/P5-01
- 05-01: isLossShake helper (var isLossShake: Bool) added to MinesweeperPhase per RESEARCH §Pattern 2 — keyframe-trigger reads a Bool value-change rather than payload-bearing case match, so a fresh .lossShake(mineIdx:) doesn't replay against the same payload pointer in .keyframeAnimator
- 05-03: Haptics is @MainActor enum (NOT class) per CONTEXT D-11 — static methods only, no env-key injection; call sites use Haptics.playAHAP(...) directly
- 05-03: SFXPlayer is @MainActor final class injected via custom EnvironmentKey mirroring SettingsStore D-29 pattern; @State sfxPlayer construction in GameKitApp.init() AFTER SettingsStore (D-12)
- 05-03: Both services gate at the source — hapticsEnabled / sfxEnabled is the FIRST guard inside the service method; call sites pass settingsStore.{flag} explicitly so services have NO SettingsStore coupling (D-10)
- 05-03: SFXPlayer init non-throwing under all conditions including missing CAFs — players become nil, play(...) is no-op via optional-chain; critical because Plan 05-02 Task 3 (CAF binaries) deferred and SFXPlayer must construct cleanly so GameKitApp.init() does not crash
- 05-03: Swift Testing .disabled(if: Bundle.main.url(...) == nil, 'TODO(05-02-CAF)...') gates the file-presence assertion — auto un-skips when CAF files land; cleaner than try #require which would fail the test
- 05-03: AVAudioSession.setCategory(.ambient) called ONCE in SFXPlayer.init() — adversarial grep verifies only 1 actual call site in entire gamekit/gamekit/ codebase; threat T-05-07 (audio session drift) mitigated by construction
- 05-03: Test-seam dual pattern locked — lastInvocationAttempt set BEFORE the gate (records every call) + lastPlayedEvent set ONLY AFTER the gate passes; distinguishes 'method called with disabled' from 'method never called', proves D-10 contract directly. All seams #if DEBUG-gated.
- 05-03: TDD plan-level RED→GREEN gate honored for both services — bf38819 precedes 695f753 (Haptics); a7fa1ec precedes a2116a6 (SFXPlayer); 4 commits in TDD order visible in git log --oneline
- 05-04: SettingsToggleRow uses Toggle(label, isOn:) + .labelsHidden() to satisfy A11Y-02 — VoiceOver reads 'Haptics/Sound effects, switch button, on/off' per UI-SPEC line 174-175. Empty-string Toggle initializer NOT used anywhere; adversarial negative-grep gate locks the contract
- 05-04: AcknowledgmentsView extracted to sibling Screens/AcknowledgmentsView.swift instead of file-private inside SettingsView.swift — keeps SettingsView under CLAUDE.md §8.1 ~400-line soft cap (final: 410 lines incl. expanded P5 doc-header). Planner-anticipated fallback per Plan §STEP 9 + UI-SPEC §Component Inventory line 232
- 05-04: P4 DATA section preserved BYTE-IDENTICAL per CONTEXT D-16 — verified via diff of git show HEAD:... lines 125-162 vs current SettingsView.swift lines 187-224; exit code 0. Locked invariant for future Settings touches
- 05-04: Navigation graph for Plan 05/06 LOCKED — RootTabView → SettingsView (NavigationStack owner) → FullThemePickerView (NavigationLink) AND RootTabView → SettingsView → AcknowledgmentsView (NavigationLink). Both destinations DO NOT own their own NavigationStack (CLAUDE.md / ARCHITECTURE Anti-Pattern 3)
- 05-05: Both Skip and Done call dismissIntro() — single source of truth for hasSeenIntro=true + dismiss (PATTERNS line 451). RootTabView.onAppear reads the flag ONCE; cold-relaunch reads persisted true from UserDefaults via SettingsStore.init
- 05-05: Step 3 uses .accessibilityElement(.contain) not .combine — SIWA owns its own a11y label (Apple HIG forbids tint/label override); .contain lets VoiceOver navigate the SIWA button as its own element while still reading title/body in order
- 05-05: Sample stats in Step 2 are hand-coded literals (Easy 12/8/67%/1:42, Medium 5/2/40%/4:15, Hard —/—/—/—) — onboarding never shows the empty state per CLAUDE.md §8.3
- 05-05: SIWA capability registered in P5 (not P6) per RESEARCH §Standard Stack lines 213-214 + 1058 — entitlement key com.apple.developer.applesignin = [Default] in gamekit.entitlements, CODE_SIGN_ENTITLEMENTS set on Debug + Release of gamekit app target only (not test targets). Build proof: codesign now invoked with --entitlements <derived>.xcent (post-Task-2)
- 05-05: pbxproj edit is the legitimate CLAUDE.md §8.8 capability exception (target-config change, not new source file registration); synchronized root group untouched — gamekit.entitlements is a non-source build resource referenced via CODE_SIGN_ENTITLEMENTS only
- 05-06: VM additively publishes phase + revealCount + flagToggleCount; Foundation-only invariant intact (single import Foundation); P3 ViewModelTests still 31/31 green
- 05-06: revealCount idempotency contract — bumps only when RevealEngine returns ≥1 cell (engine D-19 returns (board,[]) for already-revealed); .sensoryFeedback(.selection) does NOT fire on rejected reveals (calmer haptic profile)
- 05-06: Phase set BEFORE freezeTimer in win/loss branches — gameState→phase→freezeTimer→recordTerminalState; preserves P4 04-05 ordering lock and prevents SwiftData failure logging from intercepting the phase change
- 05-06: Loss shake .keyframeAnimator trigger uses viewModel.phase.isLossShake Bool (not payload-bearing case match) — fresh .lossShake(mineIdx:) doesn't replay against same payload pointer (RESEARCH §Pattern 2)
- 05-06: Win-wash Rectangle z-ordered ABOVE board, BELOW end-state DKCard; .allowsHitTesting(false) double-enforces non-blocking; Reduce Motion → phases [0.0] (no fade)
- 05-06: Reduce Motion gates per surface independently (D-04) — BoardView .identity transition; CellView .symbolEffect value=0; GameView .keyframeAnimator trigger=false + .phaseAnimator phases=[0.0]; VM stays Foundation-only (D-05)
- 05-06: TDD plan-level RED→GREEN gate honored — test commit 6b31869 (12 compile errors before any phase property defined) precedes feat commit 421cfcc; same TDD pattern as 04-02/04-03/05-01/05-03
- 06-01: Wave-0 TDD RED-gate shipped — KeychainBackend.swift (126 lines, prod) + InMemoryKeychainBackend.swift (30 lines, tests-only) + AuthStoreTests.swift (190 lines, RED skeleton). Verbatim SC2 attribute set locked: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly + kSecClassGenericPassword + service 'com.lauterstar.gamekit.auth'. Test target compile-fails 9× ('cannot find AuthStore/CredentialStateProvider in scope') — Plan 06-04 feat commit will flip GREEN. Single atomic commit per CLAUDE.md §8.10 (test(06-01): a18a186).
- 06-02: SyncStatus.swift (63 lines, Foundation-only) ships the D-10 4-state contract verbatim (.syncing / .syncedAt(Date) / .notSignedIn / .unavailable(lastSynced: Date?)) as Equatable + Sendable; label(at now: Date) -> String pure function takes `now` explicitly (TimelineView 06-07 + tests drive determinism — no internal Date.now). Verbatim labels locked: 'Syncing…' / 'Synced just now' / 'Synced %@' (RelativeDateTimeFormatter .named .full) / 'Not signed in' / 'iCloud unavailable'. T-06-state-drift mitigation by construction: 5th case = compile error in exhaustive switch.
- 06-02: CloudSyncStatusObserverTests.swift (157 lines) ships @MainActor @Suite skeleton with 9 @Test methods (5 state-machine + 4 label tests); applyEvent_forTesting(type: NSPersistentCloudKitContainer.EventType, endDate: Date?, succeeded: Bool, error: Error?) seam locks Plan 06-05 observer API surface BEFORE the production type exists. RED-gate verbatim: 'cannot find CloudSyncStatusObserver in scope' (line 55:24). Single atomic commit per CLAUDE.md §8.10 (test(06-02): a0d4364) — both tasks shipped together because the test file references SyncStatus symbols introduced in Task 1, so a Task-1-only commit would be intermediate dead code.
- 06-02: Sibling-enum-file pattern locked across the codebase — Outcome.swift / GameKind.swift / SyncStatus.swift all small (≤80 lines) Foundation-only Sendable enums in their own file. Sendable conformer is a pure value type (enum), so no @MainActor crossing protocol isolation — the strict-concurrency error class that bit Plan 06-01 (`@MainActor` on Sendable-protocol conformer requiring `@unchecked Sendable` + non-MainActor class) is structurally avoided here.
- 06-03: Wave-0 capabilities preflight Tasks 1+2 shipped (b1f2956 entitlements doc-comment lock + b0b1ed0 DEBUG-only CloudKitSchemaInitializer + GameKitApp._runtimeDeployCloudKitSchema lldb entry point). Container literal `iCloud.com.lauterstar.gamekit` is now anchored at a 4th canonical site. ENTIRE Core/CloudKitSchemaInitializer.swift gated by single `#if DEBUG ... #endif`; Release build succeeds → production binary contains zero schema-deploy symbols (T-06-schema-prod-leak structurally mitigated). GameKitApp init() body byte-identical to pre-plan; helper appended after preferredScheme. Task 3 = checkpoint:human-verify (Xcode capability sweep + lldb schema deploy + CloudKit Dashboard verification of CD_GameRecord + CD_BestTime in Development env) — BLOCKING for Plan 06-09 SC3, paused awaiting user resume signal.
- 06-04: Wave-1 GREEN gate shipped (e43cc79) — gamekit/gamekit/Core/AuthStore.swift (232 lines, ≤240 budget) flips Plan 06-01's 7 RED AuthStoreTests GREEN. @Observable @MainActor final class composes KeychainBackend (D-16) + CredentialStateProvider (PATTERNS §6 line 384) seams. Selector-based addObserver (NOT block-based with queue:.main) preserves Plan 06-01 Test 2 sync-test contract (state cleared BEFORE NotificationCenter.post returns). MainActor.assumeIsolated inside @objc handleRevocation(_:) is the narrow-correct shape on @MainActor class. Pitfall F early-return (`if error != nil { resume(returning: .notFound); return }`) ensures continuation resumes exactly once. Logger NEVER interpolates userID (T-06-02 lock proven by adversarial grep returning 0). Zero references to UserDefaults/identityToken/SwiftData/ModelContext/ModelContainer (T-06-01/03/08 locks). AuthStore stays single-responsibility — does NOT inject SettingsStore (Q2 RESOLVED-declined per CLAUDE.md §4 "smallest change"). Full regression `** TEST SUCCEEDED **`.
- 06-04: Rule 3 deviation — gamekit/gamekitTests/Core/CloudSyncStatusObserverTests.swift body wrapped in `#if SKIP_OBSERVER_TESTS` so the test target compiles while Plan 06-05 is unshipped. Without the gate, Plan 06-02's symbol-level RED ("cannot find CloudSyncStatusObserver in scope") prevents the entire test target from linking and blocks `xcodebuild test -only-testing:gamekitTests/AuthStoreTests` from running (compile happens before -skip-testing). Plan 06-05 GREEN-gate executor MUST delete both `#if SKIP_OBSERVER_TESTS` and `#endif` lines when shipping Core/CloudSyncStatusObserver.swift; search for `SKIP_OBSERVER_TESTS` to find the exact lines. Plan 06-02's RED contract preserved structurally — removing the gate without the production type immediately resurfaces the same 9-error symbol-level RED.
- 06-05: Wave-1 GREEN gate fully landed (a7d10db) — gamekit/gamekit/Core/CloudSyncStatusObserver.swift (198 lines, ≤200 budget) flips Plan 06-02's 9 RED CloudSyncStatusObserverTests GREEN. @Observable @MainActor final class subscribed to NSPersistentCloudKitContainer.eventChangedNotification; translator (applyEvent) is single source of truth for the 4-state machine, called by both production handleEvent path AND #if DEBUG applyEvent_forTesting seam (PATTERNS §S5 — NSPersistentCloudKitContainer.Event has no public init). private(set) var status enforces observer-only-writer contract. EnvironmentKey injection (\.cloudSyncStatusObserver) mirrors SettingsStore D-29 pattern. Full xcodebuild test green; AuthStoreTests still 7/7 GREEN — no regression. Wave-1 (06-04 AuthStore + 06-05 CloudSyncStatusObserver) COMPLETE; ready for Wave-2 wiring.
- 06-05: Background-then-hop pattern (Task { @MainActor [weak self] in ... }) chosen over MainActor.assumeIsolated — RESEARCH §Q4 RESOLVED locks Apple's eventChangedNotification as background-queue delivery (queue:nil registration), so assumeIsolated would crash on isolation mismatch. Differs deliberately from AuthStore which uses assumeIsolated because credentialRevokedNotification has CONTRACTUAL main-thread delivery (Apple docs). Both shapes are correct in their context — locks the rule that observer-pattern actor-hop choice depends on the notification's posting-thread contract, not on a one-size-fits-all preference.
- 06-05: Event snapshot extracted OFF main before the actor hop — read-only access to Apple value-type-like Event properties (type/endDate/succeeded/error) is thread-safe; only Sendable scalars cross the boundary into Task { @MainActor [weak self] in ... }. Avoids capturing the full Event reference into the Task closure (would require Event: Sendable, which Apple does not declare). Pattern locked for future CloudKit/CoreData notification observers.
- 06-05: Plan 06-04 Rule 3 deviation (#if SKIP_OBSERVER_TESTS gate) cleanly REVERSED — both #if and matching #endif lines deleted from gamekitTests/Core/CloudSyncStatusObserverTests.swift. The 9-test suite now exercises the production CloudSyncStatusObserver type directly. Pattern validated end-to-end: a Rule 3 source-level guard wrapping a TDD RED skeleton is the correct mechanism to keep an upstream test target compiling while a downstream production type ships in a parallel plan — and the next plan in the chain MUST mechanically remove the guard as part of its acceptance criteria.
- 06-06: Wave-2 integration #1 shipped (19f693b) — single atomic commit `feat(06-06): wire AuthStore + observer + scenePhase + Restart alert at app root` (3 files / 95 insertions / 0 deletions, purely additive). GameKitApp.init() construction order is now SettingsStore → SFXPlayer → AuthStore → CloudSyncStatusObserver → schema → ModelContainer; observer initialStatus reads `store.cloudSyncEnabled ? .syncing : .notSignedIn` so a fresh-install/cloudSync-OFF user sees the SettingsView SYNC row at "Not signed in" by Plan 06-07 paint-time without a state-machine flip. Body chain extends `.environmentObject(themeManager)` → `.environment(\\.settingsStore, …)` → `.environment(\\.sfxPlayer, …)` → `.environment(\\.authStore, …)` → `.environment(\\.cloudSyncStatusObserver, …)` → `.preferredColorScheme(…)` → `.modelContainer(…)`. T-06-06 container ID literal `iCloud.com.lauterstar.gamekit` BYTE-IDENTICAL preserved at line 79.
- 06-06: RootTabView consumes only `\\.scenePhase` + `\\.authStore` (NOT `\\.cloudSyncStatusObserver` — observer is read by SettingsView only per CONTEXT D-11). scenePhase observer hops to a Task before awaiting `authStore.validateOnSceneActive()`; revocation→cloudSync flip is a pure RootTabView concern (`onChange(of: authStore.isSignedIn)` / `if wasSignedIn && !isNowSignedIn { settingsStore.cloudSyncEnabled = false }`) which keeps AuthStore single-responsibility (Q2 RESOLVED in 06-04 Summary — AuthStore does NOT inject SettingsStore). Same-store-path D-08 lock means the next cold start reconfigs `cloudKitDatabase: .none` while preserving local rows; cloud rows preserved server-side per Pitfall 4.
- 06-06: Root-level `.alert(isPresented: Bindable(authStore).shouldShowRestartPrompt)` — Bindable constructed in-place at the alert call site (no @Bindable property needed; @Observable + Bindable inits cheaply). Verbatim D-04 copy: title "Restart to enable iCloud sync", body "Your stats will sync to all devices signed in to this iCloud account. Quit GameKit and reopen to finish setup.", Cancel button uses `role: .cancel`, Quit GameKit button uses default role (NOT .destructive — quitting is non-destructive). Both buttons are dismiss-only — empty Button bodies. T-06-05 / D-05 LOCK proven by the negative-grep gate `! grep -E "exit\\(0\\)|UIApplication\\.shared\\.suspend|abort\\(\\)" gamekit/gamekit/Screens/RootTabView.swift gamekit/gamekit/App/GameKitApp.swift` returning zero matches.
- 06-06: Source-comment self-discipline — the Quit GameKit button comment was reworded to remove literal substrings `exit(0)`, `UIApplication.shared.suspend`, `abort()` from prose so the negative-grep gate stays clean even when the comment narrates the prohibition. Same pattern as P4 04-01 "no SwiftData unique-attribute decorator" comment rewording. Locked as standard for any future hard-grep gate that has prose-explanation alongside code-prohibition: rephrase prose to NOT name the literal API tokens.
- 06-06: xcstringstool sync (deterministic CLI per STATE.md 04-05 / 05-04 precedent) added 8 P6 strings — 4 Restart alert (Restart to enable iCloud sync / Quit GameKit / Cancel pre-existing / "Your stats will sync to all devices signed in to this iCloud account. Quit GameKit and reopen to finish setup.") + 4 SyncStatus labels carried forward from Plan 06-02 source (Syncing… / Synced just now / Synced %@ / iCloud unavailable / Not signed in). 24 insertions, 0 deletions, JSON validity preserved. Empty `{ }` entry shape (no localizations) matches existing pre-Cancel auto-extracted entries (e.g. "Reset all stats?", "Privacy") — resolves to development-language source string at runtime; no warning, no broken behavior. Plan 06-07 will rerun sync after SettingsView SYNC section adds remaining strings.
- 06-07: Wave-2 integration #2 shipped (9974f92) — single atomic commit `feat(06-07): settings SYNC section + extracted SettingsSyncSection.swift + xcstrings sync` (3 files / 225 insertions / 0 deletions). New file `Screens/SettingsSyncSection.swift` (215 lines, ≤220 budget) declares `struct SettingsSyncSection: View` consumed by SettingsView body — extraction precedent from P5 05-04 (AcknowledgmentsView) reapplied because adding ~50 lines inline would have pushed SettingsView from 410 to ~460 (well over CLAUDE.md §8.1 ~400 soft cap). SettingsView body change is exactly +1 line (`SettingsSyncSection(theme: theme)`); existing dataSection BYTE-IDENTICAL preserved (P4 D-16 lock proven by zero-line `git show HEAD~ vs HEAD` diff).
- 06-07: D-09 section order locked verbatim in SettingsView body lines 77-81: appearanceSection → audioSection → SettingsSyncSection → dataSection → aboutSection. SYNC inserts strictly between AUDIO and DATA. Forcing function: any future Settings touch that adds another section MUST first extract one of the existing inline sections (appearanceSection / audioSection / aboutSection — dataSection is locked byte-identical) into a sibling file before adding new content; the host file remains exactly at its 411-line cap.
- 06-07: SIWA onCompletion handler shape locked across the codebase (Plan 06-08 IntroFlow Step 3 will mirror): `Task { @MainActor in switch result { case .success(let auth): guard let credential = auth.credential as? ASAuthorizationAppleIDCredential else { logger.error(...); return }; do { try authStore.signIn(userID: credential.user); settingsStore.cloudSyncEnabled = true; authStore.shouldShowRestartPrompt = true } catch { logger.error(...) } case .failure(let error): logger.error(...) } }`. Five threat mitigations enforced structurally: T-06-04 (`request.requestedScopes = []` SC2 verbatim), T-06-03 (only `credential.user` String crosses into AuthStore — never the one-shot JWT), T-06-row-noSignOut (signed-in row body has zero `Button(` declarations — ARCHITECTURE §line 423 + Pitfall 5), T-06-PERSIST05 (no `.alert(...)` modifier anywhere in this file — failure path is silent `os.Logger` only per PERSIST-05 "never nag"), and the `Task { @MainActor in ... }` wrap satisfies Swift 6 strict concurrency for the cross-actor `try authStore.signIn(...)` call.
- 06-07: Source-comment self-discipline rule extended (P6 06-06 precedent) — comments referencing prohibited tokens were rephrased so the negative-grep acceptance gates pass even when the comment narrates the prohibition. Specifically: literal `identityToken` replaced by `one-shot Apple-issued JWT` and literal `.alert(` replaced by `root-level prompt`. Both rephrasings preserve the documentation intent without producing a grep hit. Locks the rule for the third time across the project (P4 04-01 "no SwiftData unique-attribute decorator" + P6 06-06 Quit-button + P6 06-07 SIWA-handler comments).
- 06-07: D-12 sync-status row implementation — `TimelineView(.periodic(from: .now, by: 60))` wraps a `VStack(alignment: .leading, spacing: 2)` containing the primary status `Text` and an OPTIONAL "Last synced X" subline `Text` returned from `unavailableSubline(at: context.date)` (returns `nil` for non-`.unavailable` cases, so `if let subline = ...` cleanly drops the line). The `.periodic(by: 60)` cadence fires once per minute regardless of observer state — Apple's TimelineView+@Observable interaction means a CloudKit event mid-tick still triggers an immediate re-render via the `private(set) var status` read. Two refresh paths compose orthogonally; no observer churn from the timer.
- 06-07: SettingsSyncSection takes `let theme: Theme` as a positional prop (NOT @EnvironmentObject themeManager) — parent SettingsView owns the `themeManager.theme(using: colorScheme)` calculation and passes the result down. CLAUDE.md §8.2 (data-driven, not data-fetching) reapplied for sibling-view extractions. Pattern locked: any extracted Settings/section view receives `theme: Theme` as a prop; only @Environment-injects @Observable singletons (settingsStore / authStore / cloudSyncStatusObserver) plus `\.colorScheme` (needed for SignInWithAppleButton style choice).
- 06-07: xcstringstool sync (rerun per Plan 06-06 closing note) added 3 net-new SYNC-section strings — `SYNC` (section header), `Signed in to iCloud` (D-10 row label), `Last synced %@` (D-10 sub-line for `.unavailable(lastSynced: Date?)`). Combined with the 5 SyncStatus strings (extracted by Plan 06-06 sync from Plan 06-02 SyncStatus.swift source) and the 4 Restart-alert strings, the catalog now carries all 12 P6 strings. JSON valid; zero localization warnings on build. Empty `{ }` entries (no `localizations` block) match existing auto-extracted shape — resolves to development-language source at runtime.
- 06-08: Wave-2 integration #3 (FINAL integration plan) shipped (a5bcfd9) — single atomic commit `feat(06-08): wire IntroFlowView Step 3 SIWA onCompletion (replaces P5 D-21 no-op)` (1 file / 51 insertions / 36 deletions). PERSIST-04 end-to-end functional: BOTH SIWA-success sites (Settings SYNC from 06-07 + IntroFlow Step 3 from 06-08) now flip the same `authStore.shouldShowRestartPrompt`. Handler shape mirrored from 06-07 verbatim — `Task { @MainActor in switch result { case .success: guard credential = ... as? ASAuthorizationAppleIDCredential else { logger; return }; do { try authStore.signIn(userID: credential.user); settingsStore.cloudSyncEnabled = true; authStore.shouldShowRestartPrompt = true; dismissIntro() } catch { logger.error } case .failure: logger.error } }`. Five threat-mitigation locks proven by acceptance grep: T-06-04 (`request.requestedScopes = []` literal in `handleSIWARequest` + zero `.email`/`.fullName` matches), T-06-03 (only `credential.user` extracted, zero `identityToken` matches), T-06-PERSIST05 (zero `.alert(` matches in IntroFlowView — failure path silent os.Logger only), T-06-introdismiss (`dismissIntro()` body byte-identical between HEAD~ and HEAD, `diff` returns 0 lines), CLAUDE.md §8.6 (zero `.foregroundColor(` matches). File length 274→289 (within ≤290 hard cap; required tightening doc-comments and 14 lines off the file header). P5 `signInTapped()` no-op REMOVED — subsumed by `handleSIWARequest`. Zero new user-facing strings added (logger-only paths). All 12 P6 strings + P5 intro strings preserved. Full test suite green: AuthStoreTests 7/7 + CloudSyncStatusObserverTests 9/9 + all P2-P5 suites — `** TEST SUCCEEDED **`.
- 06-08: SIWA-success in intro is treated as Done — calls `dismissIntro()` so the `.fullScreenCover` dismisses (`hasSeenIntro = true` flips) and the user sees the Restart alert at the root level (RootTabView's `.alert(isPresented: Bindable(authStore).shouldShowRestartPrompt)` from Plan 06-06). The user is NOT trapped in the intro after a successful sign-in. Aligns with the spirit of P5 D-21/D-22/D-23 — every Step 3 exit path writes `hasSeenIntro = true` (Skip OR Done OR SIWA-success). Three-caller `dismissIntro()` pattern: P5 had 2 callers (Skip + Done); P6 06-08 adds the third (SIWA-success). Body BYTE-IDENTICAL to P5; only the doc-comment was updated to mention the new third caller.
- 06-08: `IntroStep3SignInView` signature change — `let onSignIn: () -> Void` REMOVED; `let onSIWARequest: (ASAuthorizationAppleIDRequest) -> Void` + `let onSIWACompletion: (Result<ASAuthorization, Error>) -> Void` ADDED. The two new closure props let the parent `IntroFlowView` thread its `handleSIWARequest` and `handleSIWACompletion` instance methods down without the child view depending on `@Environment(\.authStore)` directly — preserves P5's "leaf views are props-only" pattern (CLAUDE.md §8.2). The parent owns environment reads; the child receives shaped closures.
- 06-08: Mirrored handler shape from Plan 06-07 verbatim — both SIWA-success sites are now byte-similar at the call-site logic level. Eases future maintenance (e.g., adding rate-limiting, telemetry, retry on Keychain write failure — would update both sites identically). Locks the rule that any future SIWA-success site (e.g., a hypothetical "promote anonymous → signed-in" sheet from a Stats CTA) MUST follow the same `Task { @MainActor in switch result }` shape with the D-02/D-03 sequence. The handler is effectively a project-level pattern, not a per-screen one.
- 07-01: P7 doc-drift cleanup — refreshed ROADMAP.md plan-completion counts (P3 4/4, P4 6/6, P5 7/7, P6 9/9), synced REQUIREMENTS.md traceability (35/35 Complete), flipped 06-VERIFICATION.md status pending → complete with sign-off rows pointing to 06-UAT.md as canonical evidence per v1.0-MILESTONE-AUDIT.md, advanced STATE.md current_position to Phase 7. Single docs-only commit per CLAUDE.md §8.10. ZERO code changes.
- 2026-05-01: PF-01 verified clean — ROADMAP / REQUIREMENTS / 06-VERIFICATION already in sync from the earlier 07-01 sweep; STATE.md frontmatter + Current Position advanced to Phase 7 pre-flight in this pass. PF-01 row in 07-CHECKLIST.md eligible to tick.
- 2026-05-01: Display name renamed CorePlay → **GameDrawer** (full brand also GameDrawer, no Arcade suffix). Concrete drawer-of-games metaphor preferred over play/core abstraction. Bundle ID + repo unchanged per CLAUDE §1. Naming history GameKit → PixelParlor → PlayCore → CorePlay → GameDrawer logged in `assets/icon/AI_PROVENANCE.md`. P7 PF-07 unsatisfied → re-satisfied with GameDrawer in this pass.
- 2026-05-01: **PF-05 strategy revision** — Privacy + Terms live on `gamedrawer.lauterstar.com/{privacy,terms}.html` (custom domain), skipping the D-08 GitHub Pages stopgap. Settings ABOUT rows already point to those URLs via `AppInfo.privacyURL` / `AppInfo.termsURL` (committed in `d274f3f refactor(screens): SettingsView under §8.5 cap + GameDescriptor-driven Home`). PF-05 + SC2-E now block on a single deploy step (DNS go-live); ASC App Privacy URL field (PF-08) consumes the same URL. v1.0 ships with the production URL — no follow-up ASC edit needed once the website is live.
- 2026-05-01: **CLAUDE/AGENTS §1 wording reconciled** with iCloud-opt-in reality (Phase 06 SIWA + CloudKit). "Offline-only — no backend, no cloud, no accounts" → "Offline-first. Optional iCloud sync via Sign in with Apple. No third-party backend, no analytics SDKs, no required accounts." Closes the audit-flagged constitution drift; future sessions will not steer toward removing the SIWA + CloudKit feature.
- 2026-05-01: **Audit cleanup landed** — SettingsView 556 → 347 LOC (under §8.5 hard cap; About section + AppInfo + MailComposer extracted to `Screens/SettingsAboutSection.swift`). MinesweeperViewModel 472 → 393 LOC (Timer + Persistence + InteractionMode extensions, Foundation-only invariant preserved). Home routing now driven by `Core/GameDescriptor.swift` + `Core/GameRoute.swift` — adding game N is one descriptor entry + one route case + one switch arm. ** TEST SUCCEEDED ** post-refactor.
- 2026-05-01: **iCloud + Background Modes capabilities registered** (commit `bef885d`). `gamekit.entitlements` + `Info.plist` + pbxproj all updated via Xcode UI per CLAUDE §8.8 (no hand-patching). Fixes the SIWA-tap crash flagged by real-device test ("CKContainer.m:748: ... entitlement missing"). Plan 06-03 Task 3's UAT-signed-off claim was wrong — capabilities had never actually been added; this commit closes that gap. Container literal `iCloud.com.lauterstar.gamekit` now matches across PROJECT.md + GameKitApp.swift + ModelContainerSmokeTests + entitlements (4-place lock preserved).
- 2026-05-01: **PF-03 / PF-04 / SC1-B closed — CloudKit Production schema deployed.** Plan 06-03's lldb-driven `_runtimeDeployCloudKitSchema()` flow doesn't work in practice (paused frame lands in libsystem_kernel where Swift module symbols don't resolve), so replaced with a DEBUG-only auto-deploy block in `GameKitApp.init()` (commit `36d65c6`) — UserDefaults-gated, runs once per device, prints success/failure to console, stripped from Release builds. Dev schema materialized CD_GameRecord + CD_BestTime + CD_BestScore (Merge BestScore added to the original P6 two-type spec). Dashboard "Deploy Schema to Production" button promoted Dev → Prod. Production env verified to have all three CD_* types. **Pre-flight blocker for TestFlight upload removed.** Pitfall 11 row "CloudKit container not provisioned for Production" → mitigated (SC3-C..F still pending the actual TestFlight build).
- 2026-05-01: **Game-screen UX hardening** (commit `08d4bee`). Merge dropped from `UpcomingGamesView.upcomingGames` (graduated to playable; HomeView caption "8 games coming" → "7"). MinesweeperGameView + MergeGameView now hide the system back chevron + edge-swipe-to-go-back gesture (`.navigationBarBackButtonHidden(true)`) and ship a custom back ToolbarItem at `.topBarLeading`. Merge's swipe-driven tile interactions were getting hijacked by the system gesture near the left edge; same treatment applied to Minesweeper for consistency (cell long-press + pinch-to-zoom near left edge had the same hijack risk). A11y label "Back to The Drawer" preserved.
- 2026-05-01: **Restart-alert UX fixed** (commit `89c529f`). Hardcoded "GameKit" in the iCloud restart prompt → interpolates `AppInfo.displayName`. Misleading "Restart to enable iCloud sync" + "Quit GameKit" labels → "Quit and reopen to finish iCloud setup" + "Later" / "OK". The dismiss-only invariant from Plan 06-06 D-05 LOCK (no programmatic termination per Apple Review) is preserved structurally — both buttons still have empty bodies.
- 06.1-03: Padding reduced from theme.spacing.l (16pt) to theme.spacing.s (8pt) on Mines board horizontal — RESEARCH open question #1 option (a). Eliminates Easy/Medium clamping-at-floor regression on 390pt iPhones while preserving 1-token visual breath
- 06.1-03: .scaleEffect anchored to LazyVGrid (not ScrollView) — cosmetic-only zoom; ScrollView clipping stays stable for consistent scroll-bumper behavior during pinch
- 06.1-03: cellSize and clampZoomScale extracted as static MinesweeperBoardView funcs — pure-computation testable from gamekitTests without SwiftUI dependency; instance computed property delegates to static helper for single-source-of-truth
- 06.1-03: MagnifyGesture default minimumScaleDelta accepted (Plan §Pitfall 5 mentioned 0.05 as defensive lock); RESEARCH HIGH confidence on .simultaneousGesture parent/child decoupling means manual SC1 50-tap recipe is the empirical gate; bumped only if SC1 surfaces misfires
- 06.1-03: Source-comment self-discipline rule reapplied for the 4th time — rephrased GeometryReader and MagnificationGesture prohibition comments to keep negative-greps clean even where prose narrates the prohibition (precedents P4 04-01 / P6 06-06 / P6 06-07)
- 06.1-03: Four-commit shape (test/feat/feat/docs) honors TDD RED -> GREEN gate (project precedent across Plans 04-02/05-01/05-06/06-01/06-02 locked) AND CLAUDE.md §8.10 atomic-per-coherent-feature; each commit independently bisectable; supersedes plan §Success Criteria's single-commit suggestion
- 06.1-01: Sheet over NavigationLink push (CONTEXT Discretion #2) — preserves HomeView NavigationStack for Mines push and reads as 'directory of placeholder games' modal vs 'going somewhere new' navigation push
- 06.1-01: Single shared tileCard(symbol:iconColor:title:caption:) helper renders both Mines and Upcoming tiles with one .aspectRatio(1, contentMode: .fit) call site — satisfies plan acceptance OR clause without duplicating the modifier per tile
- 06.1-01: GameCard struct KEPT in HomeView.swift (per plan instruction) and consumed by UpcomingGamesView via module-level visibility — DesignKit promotion threshold (2+ games / 3+ call sites) not met
- 06.1-01: xcstringstool sync invocation requires --stringsdata pointing to compiler-generated .stringsdata under DerivedData (NOT --positional-arguments + .swift files); the -print0 | xargs -0 form is load-bearing because shell word-splitting of $(find ...) was being interpreted as a single argument
- 06.1-01: Source-comment self-discipline reapplied for the FIFTH time — UpcomingGamesView header rephrases 'modelContext' prohibition as 'SwiftData context-environment' to keep negative-greps clean (precedents P4 04-01 / P6 06-06 / P6 06-07 / P6.1 06-03)
- 06.1-01: Two-commit shape (feat for code + docs for REQUIREMENTS) over plan's suggested single feat commit — matches CLAUDE.md §8.10 'one feature OR one grouped batch per commit' and 06.1-03 four-commit precedent; both commits independently bisectable
- 06.1-02: TDD plan-level RED -> GREEN gate honored — test commit aa81374 (7 RED InteractionModeTests under @Suite("InteractionMode") with 'cannot find member' compile errors for interactionMode/handleTap/handleLongPress/toggleInteractionMode/modeToggleCount) precedes feat commit 9d824c8 in git log; same shape as Plans 04-02/05-01/05-06/06-01/06-02/06.1-03 all locked test-before-feat
- 06.1-02: MinesweeperInteractionMode enum is file-scope Foundation-only (Sendable, Equatable, Codable). VM extension adds interactionMode + modeToggleCount + toggleInteractionMode() + handleTap(at:) + handleLongPress(at:); restart() resets both interactionMode = .reveal AND modeToggleCount = 0. Foundation-only invariant preserved (single import Foundation; verified by structural test vmSourceFile_importsOnlyFoundation). VM line count 381 -> 461 (within plan's 400-450 explicit acceptance range; under <500 hard cap)
- 06.1-02: GameView FAB (64pt circular Button below board) — icon swap cursorarrow.click <-> flag.fill, tint swap theme.colors.accentPrimary <-> theme.colors.danger (non-error semantic for flag mode per CONTEXT Discretion #6, no new DesignKit token per D-19), .opacity(0) + .allowsHitTesting(false) hide post-terminal preserves layout (RESEARCH open question #2), .sensoryFeedback(.impact(weight: .light), trigger: settingsStore.hapticsEnabled ? viewModel.modeToggleCount : 0) gating-at-source pattern from Plan 05-06
- 06.1-02: CellView + BoardView UNTOUCHED — git diff HEAD~3..HEAD on both files returns 0 lines. LongPressGesture(minimumDuration: 0.25) + .exclusively(before: TapGesture()) + cell-level .sensoryFeedback(.selection / .impact(.light)) all byte-identical preservation. Mode-routing logic lives ENTIRELY in vm.handleTap / vm.handleLongPress (CLAUDE.md §1 lightweight MVVM, ARCHITECTURE Anti-Pattern 1). View tier passes vm.handleTap/handleLongPress closures down via GameView -> BoardView -> CellView with no internal mode awareness
- 06.1-02: Four-commit shape (test/feat/feat/docs) — aa81374 RED gate -> 9d824c8 VM GREEN -> 6b166f0 GameView FAB -> 7276556 docs+xcstrings. Same precedent as 06.1-03 four-commit shape. Plan §Success Criteria suggested single atomic commit; the body §Task 1 explicitly required RED -> GREEN gate making the four-commit shape the only correct interpretation. Each commit independently bisectable
- 06.1-02: Phase 6.1 final REQUIREMENTS.md state — Coverage 38/38 (final target REACHED). Wave 1 (06.1-03) shipped A11Y-05 (graduated A11Y-V2-02 -> v1); Wave 2 plans (06.1-01 SHELL-05, 06.1-02 MINES-12) added two new v1 IDs. Each plan's xcstrings + REQ edits disjoint by section (Accessibility / App Shell / Minesweeper); JSON merge clean across all three
- **2026-05-12 (v1.2 roadmap):** Milestone v1.2 (Video Mode) phases 8–13 appended to ROADMAP.md and REQUIREMENTS.md v1.2 traceability populated 14/14.
- **2026-06-25 (v1.5 roadmap):** Milestone v1.5 (Endless Arcade Primitive) phases 15–18 appended to ROADMAP.md and REQUIREMENTS.md v1.5 traceability populated 22/22. Phase 15 = Arcade Substrate + Skeleton (ARCADE-01..06, ARCADE-09); Phase 16 = Stack (STACK-01..06); Phase 17 = Snake (SNAKE-01..07); Phase 18 = Stats/ADR (ARCADE-07..08). Architecture locked by research: TimelineView(.animation(paused:)) loop driver, fixed-timestep accumulator with min(realDt, 0.1) clamp, pure Foundation-only engine contract, reuse existing BestScore/GameRecord schema. All 4 phases proceed directly to planning (no research phase needed — all patterns codebase-verified). Next: /gsd:plan-phase 15. Phase 8 is a design phase (no app code) per `Docs/GameDrawer-v1.2-Video-Mode-Plan.md` §"Design phase required" — produces screenshot-annotated layout doc + Hard-Mines strategy ADR + compact-row design tokens + win/loss banner sketch consumed by Phases 9–13. Phase numbering continues from v1.0's last integer phase (7); no renumbering of existing phases. Next: `/gsd-plan-phase 8`.
- 08-02: Compact control row tokens locked — picker pill = theme.radii.button (D-05), height = theme.spacing.xl (D-06), gap = theme.spacing.s (D-07); per-game slot mapping for Mines/Merge/Nonogram verbatim from D-08; Sudoku Out of Scope (no game yet); no new radii.pill anchor (CLAUDE.md §2 promotion rule, 1 consumer)
- 08-02: Design spec docs are token-name-only — 08-COMPACT-ROW-TOKENS.md contains zero pt/px values, grep-gated in acceptance criteria; HTML sketch uses CSS variables (--radii-button, --spacing-xl, etc) that mirror DesignKit token names 1:1 with a legend mapping back
- 08-03: Banner placement design lock — opposite-of-PiP anchor rule (D-09) as 6-row table; pill shape with radii.button + spacing.m margins (D-10); explicit DKButton inside banner, never tap-anywhere-to-trigger (D-11, VIDEO-11 SC2); Reduce-Motion dampens to identity per v1.0 05-06 D-04 (D-12); banner haptics/SFX guarded by hapticsEnabled/sfxEnabled FIRST inside firing surfaces (v1.0 05-03 D-10 contract). Spec doc + HTML sketch only, zero gamekit/ touches (Phase 8 SC5 holds).
- Layout doc references all 17 PiP-overlaid screenshots from 08-01 (deviation-extended set)
- Mines Hard strategy deferred to 08-HARD-MINES-ADR.md (Plan 08-05) — NO pre-decision per CONTEXT D-13
- Canonical 4-corner Hard Dracula set chosen as evidence anchor for Small-PiP placement across all games
- **Phase 8 / Plan 06 (2026-05-12):** Phase 8 design locked; Phase 9 unblocked. `08-DESIGN-LOCK.md` records Gabe's verbatim sign-off ("design locked") and indexes all 4 artifacts by SC (SC1→LAYOUTS, SC2→ADR, SC3→TOKENS, SC4→BANNER). SC5 confirmed: zero `gamekit/` files modified during the entire phase. 08-01 17-PNG set adopted as v1.2 design baseline; PNG-count audit relaxed `== 10` → `>= 10` per Rule 1 (deviation accepted upstream in 08-01). v1.2 milestone progress 0/6 → 1/6 phases complete.
- 09-01: Wave 0 RED gate locked — 7 test files / 14 @Test funcs reference VideoModeStore + VideoModeLocation + EnvironmentValues.videoModeStore + videoMode.* xcstrings keys (all Wave 1-3 ships); xcodebuild test build fails on undefined-symbol as designed (CONTEXT D-15 + 09-PATTERNS.md §8)
- 09-01: Per-file (not shared) makeIsolatedDefaults() helper across all 7 Wave-0 test files — Swift Testing parallel execution makes cross-file shared helpers risky (pattern propagated verbatim from SettingsStoreFlagsTests.swift:36-39)
- 09-01: LocalizableCatalogTests uses Bundle.main → #filePath source-tree fallback to keep test runnable in RED state before Wave 2 plan 09-03 recompiles the xcstrings catalog with videoMode.* keys
- 09-02: VideoModeStore + VideoModeLocation shipped. EnvironmentKey extension included in 09-02 (deviation from plan's 09-03 split) — the test bundle compile-gate required EnvironmentValues.videoModeStore symbol to exist. Plan 09-03 scope now narrows to GameKitApp scene-root .environment() injection + GameKitAppTests GREEN flip.
- Plan 09-03 Task 1 was a verified no-op — EnvironmentKey extension shipped early in Plan 09-02 commit 8f7d42d (Rule 3 deviation). Skipped re-edit to avoid duplicate-symbol error; documented as deviation in 09-03-SUMMARY.md.
- VideoModeStore placement in GameKitApp = between SettingsStore and SFXPlayer (property + init + .environment modifier) — canonical 09-PATTERNS.md §6 ordering keeps the two UserDefaults-backed @Observable preference stores adjacent at all three sites.
- Phase 9 Plan 04: 13 videoMode.* keys added to Localizable.xcstrings atomically — LocalizableCatalogTests flipped RED to GREEN; VIDEO-14 verbatim copy now locked at the resource layer (D-10).
- VideoCompactControlRow ships as generic @ViewBuilder<Primary, Picker, Secondary> (09-RESEARCH Topic 1 verdict) — NOT AnyView struct, NOT @Environment slot injection; mirrors DKCard<Content: View> shape
- SC4 (stub call site compiles) satisfied by single in-file #Preview rendering Mines/Merge/Nonogram slot mappings — no DEBUG-only screen, no HomeView dev hook (D-04 lock honored)
- Internal access (not public DesignKit promotion) per CLAUDE.md §2 promote-on-proof rule — re-evaluate after Phase 12 lands as the 2nd cross-game consumer
- 09-06: SettingsView VIDEO MODE card wires Bindable(videoModeStore).isEnabled Toggle + conditional NavigationLink → VideoLocationPickerView (D-01/D-11); +41 lines (356→397, under §8.5 500 cap, at §8.1 400 soft cap). Plan 09-04 xcstrings keys consumed (sectionHeader/toggleLabel/locationRowTitle); interim build error from undefined VideoLocationPickerView is expected and resolves with Plan 09-07 (same Wave 3).
- Selected-zone label uses theme.colors.textPrimary against accentPrimary.opacity(0.25) zone fill — Pitfall 5 lock (text-on-accent-fill Loud-preset legibility)
- VideoLocationPickerView uses GeometryReader + .aspectRatio(9.0/19.5) NOT SwiftUI Grid — zones are irregular (2 full-width bands + 4 corners)
- Combined Wave-3 release-log entry covers Plans 09-06 + 09-07 — Settings card and picker ship as one user-visible payoff
- 09-08: Phase 9 CLOSED 2026-05-12 — SC5 regression test body replaced with real default-off contract assertion (`store.isEnabled == false` + `store.location == .largeBottom` + TODO(P11/P12) snapshot upgrade marker; commit `4c9e352`); Docs/releases/v1.2.md opened with Phase 9 foundation entry (commit `2dcc5f8`); MARKETING_VERSION stays 1.1 (1.1→1.2 bump deferred to Phase 13 ship plan). Theme-audit human-verify checkpoint cleared after 4-iteration gap closure routed as `fix(09-07)` commits (11d109a redesign as size-toggle + stacked bands → 2287552 restore iPhone outline frame → 04ed682 size zones to actual video footprint → 5acc80d 25% shrink for realism). User signed off "approved — Phase 9 audit passed" after trusting iteration #4. All 5 ROADMAP SCs satisfied (SC1 default-off + SC2 6-option picker + SC3 VIDEO-14 verbatim copy + SC4 VideoCompactControlRow exists + SC5 D-15 byte-identical off-state). VIDEO-01/02/03/04/14 flipped to Complete in REQUIREMENTS.md (both `- [x]` checkbox section and Status table synced this pass). Phase 9 progress 8/8; v1.2 milestone progress 2/6 phases complete.
- 09-08: In-phase gap closure pattern locked — when a §8.12 audit on a human-verify checkpoint surfaces UX issues scoped to the prior plan's single deliverable file (here: VideoLocationPickerView.swift + its tests + 3 additive xcstrings keys), route fix commits to the prior plan rather than spinning a new gap-closure plan. The iteration history is captured in the prior plan's SUMMARY's "Follow-ups" section AND in the closing plan's SUMMARY's "Issues Encountered"/"Deviations" section. Locked for future audit cycles.
- 09-08: SC5 regression contract-test pattern established — when the to-be-verified surface (game-view reads of VideoModeStore) has not landed yet, the SC5 test is a CONTRACT test asserting the code-path invariant (default Off + zero game-view reads = byte-identical baseline by code-path analysis), with an inline TODO marker pointing to the snapshot-diff upgrade in the future plan (P11/P12 here). The test stays as the bottom guard once the snapshot harness lands.
- 09-08: REQUIREMENTS.md table-sync rule locked — `requirements mark-complete` (or its manual equivalent) must update BOTH the `- [x]` canonical checkbox section AND the Status table in a single edit. The 09-08 close-out pass discovered the Status table had drifted "Pending" while checkboxes were already complete; future plan closes verify both surfaces.
- 10-01: Wave 0 RED gate locked — VideoModeSlotRouter (24 anchor assertions) + VideoModeAware (off-state + 3 compactness levels) contracts committed before production source. 0.32 band fraction and 0.85x compactness floor scale are now test-source literals; Plans 10-02 + 10-03 must satisfy them to flip GREEN
- 10-01: renderAndCapture probe pattern established — UIHostingController + Color.clear.onAppear writes into @MainActor CompactnessCaptureBox reference type. No ViewInspector SPM dep (RESEARCH §Example 1 recommendation 1). Replicable for any future @Environment(.foo) publication test
- 10-02: VideoModeSlotRouter.swift ships as Foundation-only pure helper at gamekit/gamekit/Core/ with three types (SlotAnchor 6-case Sendable+Equatable enum, SlotAnchorMap 4-named-fields Equatable+Sendable struct, VideoModeSlotRouter enum-namespace) and exhaustive 6-case switch returning the locked SlotAnchorMap per zone. Plan 10-01 VideoModeSlotRouterTests GREEN-flipped: 7/7 @Test funcs / 25/25 #expect passing on iPhone 17 Pro. VIDEO-05 contract LOCKED. Plan 10-03 RED preserved as designed. A3 cross-check confirmed all 6 switch arms align with 08-VIDEO-MODE-LAYOUTS.md 'Where controls go' rows. Verification used temp-stash-and-restore of VideoModeAwareTests.swift to bypass whole-test-target compile dependency on Plan 10-03 symbols.
- Plan 11-01: Working names MinesRemainingChip + TimerChip locked (CONTEXT Discretion accepted); HeaderBar doc-comment trimmed so the file fits ≤ 40 lines (D-05 invariants now documented inside TimerChip).
- 11-02: Easy-section supersession note covers Easy/Medium/Hard transitively via existing 'same slot order' backreferences; one note + one Easy-row update propagates the D-05 change without smearing four near-identical edits across three tables.
- 11-02: Token Anchors table in 08-COMPACT-ROW-TOKENS.md left untouched per acceptance criterion — radii.button / spacing.xl / spacing.s / radii.chip / spacing.l remain Phase 9 D-13 locks and apply unchanged to the revised D-05 slot order.
- Plan 11-03: split MinesweeperGameView into a sibling-file extension (MinesweeperGameView+VideoMode.swift) to stay under the CLAUDE.md §8.5 ≤500-line cap; dropped private modifier from properties consumed by the extension (Rule 3 deviation — Swift file-scoped private is incompatible with separate-file extensions).
- Plan 11-03: Large-zone branch ships as a TODO-11-04 stub that hides the toolbar; Plan 11-04 fills in the VideoCompactControlRow composition per D-05 slot order.
- Plan 11-03: SlotAnchor → ToolbarItemPlacement mapping is defensively exhaustive (6-case switch) — bottom anchors map to .bottomBar (forward-compat for future Small-zone refinements); inCompactRow/hidden map defensively to .topBarLeading (unreachable on Small zones today).
- 11-04: Stacked-chip-in-slot-2 pattern lands in Mines Large-zone branch (D-06). VideoCompactControlRow component preserved verbatim (D-07 5-slot contract intact); slot 2's primaryInfo closure hosts a VStack of MinesRemainingChip + TimerChip. .reducedTime drops only the TimerChip half.
- 11-04: Slot 4+5 composite via secondaryInfo closure. VideoCompactControlRow's secondaryInfo @ViewBuilder hosts BOTH MinesweeperToolbarMenu (slot 4, D-08) AND compactRestartButton (slot 5, D-05). VideoCompactControlRow.onSettings is unused on Mines Large-zone path. No API change to the shared component.
- 11-04: D-18 .collapsedSettings uses Menu(primaryAction: viewModel.restart) attached to Restart icon. Tap = restart; long-press / chevron = surface Change-difficulty Section. A11Y label Restart game preserved across both compactness levels.
- Plan 11-05: minCellSizeVideoMode locked at 12pt after §8.12 audit on Dracula + Voltage (Hard 16×30). ADR §Rollback did NOT fire. D-12 single-gate + D-17 untouched contract preserved.
- Plan 11-07: Hard rows reference locked 12pt floor (Plan 11-05) + ADR screenshots in dual-citation Notes column
- Plan 11-07: 11-VIDEO-MANUAL-CHECK.md ships blank per CONTEXT D-15; Plan 11-08 fills SC1 + SC3 rows during the manual sweep
- Phase 12 Plan 01: TimerChip moved from Games/Minesweeper/ to Core/VideoModeTimerChip.swift — shared primitive across Mines + Merge + Nonogram (D-12-CHIPS); MergeScoreChip + MergeBestChip extracted with compact:Bool=false API preserving v1.1 off-path byte-identity (D-12-OFFRESTORE).
- P12-02: D-MG-17 PROVEN — MergeBoardView.swift SHA 4aec1416 byte-identical across plan (verified git rev-parse pre/post).
- P12-02: D-MG-01 slot mapping shipped verbatim — VideoCompactControlRow consumed without per-game fork (onSettings:nil, MergeScoreChip slot 2, MergeModePill slot 3, MergeBestChip + restartWithOverflowMenu slot 4+5).
- P12-02: sibling-extension pattern adopted up front (MergeGameView 148 + MergeGameView+VideoMode 308) — both well under §8.5 500-line cap; mirrors P11-03 split-from-the-start lesson.
- Plan 12-03: NonogramHeaderBar collapsed to thin composer (128 → 44 lines); NonogramSizeChip + NonogramLivesChip extracted with compact:Bool = false API; D-12-OFFRESTORE preserved (grep 'compact:' inside HeaderBar = 0); NonogramBoardView SHA unchanged (D-NG-17 untouched until Plan 12-05)
- 12-03: D-12-OFFRESTORE preserved for Nonogram off-path — HeaderBar consumes all 3 chips with compact defaulted
- 12-03: NonogramBoardView SHA fa6c2c0 unchanged across plan; D-NG-17 untouched contract preserved (floor seam deferred to 12-05)
- D-NG-17 proven: NonogramBoardView.swift SHA fa6c2c0... byte-identical from plan start to plan end across Plan 12-04 (commits 77e02bd→a327935). Slide gesture / super-cell rules / hint geometry / fill+X-mark rendering all bit-for-bit unchanged. Plan 12-05 will modify BoardView for the first time in Phase 12 on this known-clean baseline.
- D-NG-01 shipped verbatim: Slot 1 backButton + onBack closure / Slot 2 single-slot Size↔Lives swap on viewModel.gameMode == .lives (NOT a stacked composite — D-06 stays superseded) / Slot 3 NonogramModePill(compact:true) center-anchored / Slot 4+5 HStack(VideoModeTimerChip(compact:true) gated on != .reducedTime + restartWithOverflowMenu folding Change-size+Change-mode 2-section menu) / Slot 6 onSettings:nil (Fill/Mark picker covers settings).
- Plan 12-05: minCellSizeVideoMode locked at 12pt after §8.12 audit on Dracula + Voltage @ Hard 15×15 largeBottom (worst-case zone). D-NG-15 single-gate held (0 grep matches for location.isLarge / difficulty conditioning); D-NG-17 byte-identity proven vs git HEAD~2 (gesture/geometry/drag-state grep counts unchanged: 4 / 22 / 42). D-NG-15 rollback NOT fired. Off-path returns 14pt verbatim (SC4 preserved).
- Plan 12-05: Sibling-extension split mandatory (Option B). NonogramBoardView pre-plan was 512 LOC — already 12 LOC past §8.5's 500-line cap (pre-existing drift). Static constants + helper extracted to NonogramBoardView+VideoMode.swift (55 lines); host growth limited to +6 LOC (env read + access promotion comment + computeLayout call-site update). minCellSize access promoted from private → internal so the extension can read it (literal `14` byte-identical). Pre-existing 12-LOC over-cap drift on host remains as a deferred item.
- Plan 12-05: §8.12 audit screenshots NOT persisted to disk — auditor evaluated on running simulator and confirmed pass; Plan 12-06's manual-check doc will capture the final-render parity matrix including the locked Hard rows.
- Phase 12 closes PARTIAL (gaps_found) — SC1 + SC3 FAIL on small-zone picker/chip routing; P11 carryforward defect, closure via Phase 12.1
- Phase 12.1-01: SlotAnchorMap extended with headerBar field (D-01 LOCKED) — named-fields shape preserves compile-time exhaustiveness; 6 per-zone values match D-02 matrix; back/settings/picker/fab byte-identical (D-03 lock).
- [Phase 16-stack]: Closed-form tri() for SC2 ProMotion-equivalence — Closed-form tri(blockElapsed * oscSpeed) ensures position is identical for any dt granularity. Velocity-bounce shifts phase at reflections, causing 60Hz/120Hz divergence.
- [Phase 16-stack]: nonisolated struct StackConfig to satisfy Swift 6 MainActor isolation — Under -default-isolation MainActor, plain static lets are implicitly @MainActor and cannot be used as default parameter values in nonisolated contexts. Marking the struct and its static presets nonisolated fixes the compiler error without any behavior change.
- [Phase 16-stack]: proMotionEquivalence uses center-crossing steps for bit-exact width equality — Trim drop widths differ by ~1 ULP between 60Hz/120Hz accumulation paths. Dropping at center-crossing steps ensures all drops are PERFECT (offset << tolerance), making width = top.width (cx-independent) and bit-exact equal. Eliminates ULP noise from different FP accumulation paths.
- [Phase ?]: StackGameView game-over pre-roll: .grayscale easeOut on Canvas + 500ms sleep before banner (RM/animations-off: instant cut per DESIGN §10.3)
- [Phase ?]: 17-01: SnakeEngine stores rng as any RandomNumberGenerator existential — SeededGenerator (test) and SystemRandomNumberGenerator (prod) inject through some RandomNumberGenerator init parameter
- [Phase ?]: 17-01: Self-collision check uses body.dropLast() tail-exclusion — sliding move never falsely collides on the vacating tail cell; startLength=5 required in selfCollision test for loop body > perimeter
- [Phase ?]: 17-02
- [Phase ?]: 17-02
- [Phase ?]: DESIGN.md §12.6 Stack: Video Mode adopted; haptic vocabulary and Reduce Motion jump-cut spec documented as-built
- [Phase ?]: DESIGN.md §12.7 Snake: Video Mode exempt; body-ramp token map and stats shape documented
- [Phase ?]: Engine purity gate SC5 verified against flat files (Games/Stack/ and Games/Snake/) — not the non-existent Games/*/Engine subdir
- [Phase ?]: Phase 18-02
- [Phase 19.1]: A1 FAIL: rounded type is RoundedType.font(_:weight:) with an explicit rounded design; never .fontDesign(.rounded) on a container (it overrides monoNumber)
- [Phase 19.1]: Wave 0 spikes A2, A3, A4, A6, A8 PASS: plans 02, 03, 05, 06 take primary paths; PHASE_BASE eb0839ba0bcdc50e0bf21305c205ff708aa0bd11 in 19.1-SPIKES.md
- [Phase 19.1]: A1 FAIL: rounded type is RoundedType.font (explicit design), never fontDesign on a container
- [Phase 19.1]: Piece edge: neutral = surface plus textPrimary 28%, filled = fill plus 32% black; contact shadow on large only
- [Phase 19.1]: Strength switch is DEBUG-only via @AppStorage in the style; not in SettingsStore
- [Phase 19.1]: 03: unit and win ripple use per-cell KeyframeAnimator (A3 PASS); keyframe timelines must never be zero-length (blanked the board); correctCompletedCells is @MainActor
- [Phase 19.1]: 19.1-04: GameStats.recordReportingBest returns RecordResult; record(...) stays a Void forwarder so other games compile warning-free. Fixture games (id suffix -debug-near-win) never write stats or touch the saved game. SudokuViewModel.swift ratchet is now 636.
- [Phase 19.1]: 19.1-05: large-piece contact shadow is cast by the edge layer (radius 3, y 2); the plan 02 face-position shadow read as a halo around the button
- [Phase 19.1]: 19.1-05: Sudoku win card stays one centered DKCard overlay (D-15) with PieceCTAButton pieces; badge only under record.setBestTime == true
- [Phase 19.1]: Plan 06: Gabe picked Medium strength (approved, no adjusted values); device build confirmation inferred from the pick, frame cost not measured
- [Phase 19.1]: Phase 19.1 P07: the piece is locked at Medium (2.5 / 4 / 6pt edge, press 0.05s, release 0.2 / 0.55), picked by Gabe on device 2026-11-27; the Subtle/Bold strengths and the debug switch are deleted and DESIGN.md 3.8 is the spec
- [Phase 19.1]: Phase 19.1 P07: a piece fires no haptic of its own; the board event it causes does. Sudoku's milestone intensity (0.85 vs 8.2's 1.0) and haptic stacking on the winning move are unchanged from 1.6 and not settled
- [Phase 19.1]: Phase 19.1 P07: LANG-20 left unmarked because its wording still requires the mini-board primitive, which CONTEXT.md moved to Phase 20
- [Phase 19.1]: Plan 19.1-08: the used-up key's pulse scale is the return value of SudokuPadPulse.scale(pulsing:motion:), 1 with animations off or Reduce Motion on, unit-tested; the view takes its scale from nowhere else
- [Phase 19.1]: Plan 19.1-08: counter-triggered keyframe animators keep a plain counter as their trigger and gate the keyframe values, never the trigger (DESIGN.md 10.2, code review WR-04)
- [Phase 19.1]: Plan 19.1-08: its DESIGN.md 10.2 commit (121935c), SUMMARY and state updates are on 2.0 only because the dispatch pinned the checkout to 2.0; carrying them to main per CLAUDE.md 8.18 is open (.planning/WINDOWS.md entry 1)
- [Phase 19.1]: Plan 19.1-09: the win card's primary is tappable at the largest text size on iOS 27.2 (verdict TAPPABLE, commit 08fbb8e); the hittability flag was a false negative, so the card was left alone and testLargestTextSize now proves both card actions by tapping them
- [Phase 19.1]: Plan 19.1-09: Sudoku pad labels scale to fit their key's width at accessibility text sizes only (floor 0.4) and keep their height via fixedSize(vertical:); letting them shrink in height pushed the pad off the iPhone SE screen
- [Phase 19.1]: Plan 19.1-09: LANG-20 is not marked complete; the mini-board is Phase 20 and the device proof is still open
- [Phase 19.2]: 19.2-01: face glyph floor is 8 pt; a face keeps its tones at every size and drops smaller glyphs, so the 44 pt strip tile shows the board shape with no text
- [Phase 19.2]: 19.2-01: drawer tile titles wrap one line per word (max two), scale to 0.5, type capped at accessibility1
- [Phase 19.2]: reset() returns faces to their openings but keeps the turn, so resuming does not always restart on the first game
- [Phase 19.2]: GridFaces.isPlaying drives the DEBUG gridFaces.playing probe so it reads none whenever the loop is not running
- [Phase 19.2]: Face frame changes are a plain cut: Canvas does not interpolate under .animation
- [Phase 19.2]: 19.2-03: Minesweeper window = frontier cells, then revealed, then row-major; Nonogram window = filled+marked, then filled, then row-major; origins clamped to 0...(n-5)
- [Phase 19.2]: 19.2-03: Nonogram's resumable rule moved onto NonogramSaveState.isResumable; the view model calls it and keeps its own slot removal
- [Phase 19.2]: 19.2-03: mappers multiply dimensions with multipliedReportingOverflow so decoded Int.max cannot trap
- [Phase 19.2]: Card faces: four foundations in suit order over the four leftmost non-empty column tops; a face-down top is a back, the stock, waste and free cells are never drawn
- [Phase 19.2]: Five Letter's unknown-mode save is no longer offered and is left in its slot; isResumable (a guess and a known mode) is the one rule
- [Phase 19.2]: Math Crossword's tile reads the solution only at given positions; its opening is the game's own 5x5 block of six equations
- [Phase 19.2]: Word Grid's unknown-mode or not-4x4 save is no longer offered and is left in its slot
- [Phase 19.2]: 19.2-06: Paper and Ink give given a fill a step above plain so Math Crossword givens read without digits at 78 pt
- [Phase 19.2]: 19.2-06: Paper and Ink fill cards with textPrimary 0.10 plus a border, not the theme background, which reads as holes on dark presets
- [Phase 19.2]: 19.2-06: the drawer rereads the DEBUG look on rescan and when the grid is visible again, so closing Settings repaints it
- [Phase 19.2]: 19.2-07: gallery fixtures seed idempotently by a version marker in their own suite gamekit.debug.faceGallery (card and Merge tiles encode random UUIDs)
- [Phase 19.2]: 19.2-07: Paper and Ink give plain, given, crossed and entered cells the theme border stroke so lattices read on dark presets
- [Phase 19.2]: 19.2-07: glyph floor gap at 78 pt left for Gabe's device decision in plan 08; the gallery shows it at 44, 78, 96 and 160 pt
- [Phase 19.2]: Color ships as the face look (Gabe, from simulator screenshots); device check deferred until after plan 09
- [Phase 19.2]: Plan 09 at 78 pt: suit-only red/black cards for Solitaire and FreeCell, Merge cropped 4x4 or smaller, Minesweeper 4x4; Five Letter and Math Crossword stay shape-only; all five calls kept
- [Phase 19.2]: 19.2-09: Color is the only face palette in every build; Paper, Ink and the DEBUG switch are deleted
- [Phase 19.2]: 19.2-09: tiles of 78 pt and smaller draw a compact window (Minesweeper 4x4 inside its 5x5, Merge 3x3 by most tiles); cards too small for rank and suit draw one red or black suit; empty foundations are a faint muted slot
- [Phase 19.2]: 19.2-09: DESIGN.md 3.9 and the phase documents were committed on 2.0 per the run's instruction; carry them to main at phase close
- [Phase 20]: Resume without asking is GameLaunch(route, SaveEntry) plus SaveResumable.consumePendingSave, called right after each game's save read (20-01)
- [Phase 20]: 20-01 committed on the 2.0 line, not feat/personal-home (orchestrator instruction); later plans' branch step needs a decision
- [Phase 20]: Root-pinned UI assertions expect Home selected on a returning launch and Library selected after Back from a Library-launched game
- [Phase 20]: DEBUG launch argument --start-tab library is read once by RootTabView.initialTab inside #if DEBUG; Release always starts on Home (D-15)
- [Phase 20]: 20-03: back control's VoiceOver label is plain Back (true from either tab); Upcoming opens in place below a flat Library row; RootSheet is the single sheet owner
- [Phase 20]: 20-04: FreeCell consumes the pending save after its Deal # check, so no deal-entry sheet can open over a resumed board
- [Phase 20]: 20-04: FreeCell's resume route is read from the save: known difficulty gives .random(d), otherwise .deal(dealNumber), never .enterDeal
- [Phase 20]: 20-05: an unfinished Five Letter Daily from an earlier day appears in Continue and resumes as the game resumes it (Continue mirrors the game, D-20); shown to Gabe in 20-12
- [Phase 20]: 20-05: Five Letter, Word Grid and Math Crossword consume the pending save inside the view model init, right after the existing read, so no dialog frame is drawn
- [Phase 20]: 20-06: SavedGamesSnapshot and SavedFace stay main-actor isolated; GameRoute's Equatable conformance is main-actor isolated
- [Phase 20]: 20-06: See all reloads its list on every appearance and releases it on disappearance
- [Phase 20]: 20-06: working sizes lead 120 pt, Continue pieces 88 pt, See all rows 44 pt; settled in 20-12
- [Phase 20]: Pin format confirmed by Gabe 2026-12-02 (option A): GameKind raw value plus the mode's save-slot suffix (dotted for Sudoku and Nonogram, deal for FreeCell Deal #); backup stays version 3; chip ids never stored
- [Phase 20]: Pins are preferences in UserDefaults gamekit.pins: survive Reset stats, not synced; a backup applies stats first, then pins only on success; a backup without pins leaves them; over six keeps the first six
- [Phase 20]: SaveSlotCatalog.key(opening:) matches on game and save name (modeKey), not the literal route, so Math Crossword chips (Easy) find their slot (easy)
- [Phase 20]: 20-08: A whole-game pin wears the game's newest saved face (In progress), else its opening captioned All modes; Stack and Snake carry no caption
- [Phase 20]: 20-08: At six pins every control that would add a pin is disabled with a hint and the panel shows one line; no alert, sheet or toast
- [Phase 20]: 20-08: Mode panel chip grids are adaptive at 140 pt (two columns on iPhone, room for the 44 pt pin toggle), one column at accessibility sizes
- [Phase 20]: 20-08: Pinned is three to a row at 88 pt, two at accessibility sizes; titles bind the middle dot to the preceding word; sizes settle in 20-12
- [Phase 20]: 20-08: Home takes PinStore as a prop from the root; a whole-game pin raises RootSheet.modePanel, whose chip closes the sheet and pushes on Home's stack
- [Phase 20]: 20-09: one custom DragGesture (no long press) reorders pins on every supported system; it passed the touch spike on iPhone 17 iOS 27.2 and iPhone SE iOS 18.5, so reorderable() waits for an iOS 27 deployment target
- [Phase 20]: 20-09: one PieceAction list drives both the long-press menu and the VoiceOver actions on Home pieces and Library tiles; disabled items show their reason in the menu only
- [Phase 20]: 20-09: the Edit remove control is neutral, not red, because it removes a shortcut and never a game (D-20); shown to Gabe in 20-12
- [Phase 20]: 20-10: Best While Watching starts as Merge, Nonogram, Sudoku and FreeCell, held in GameDescriptor.watchFriendly; shown to Gabe in 20-12
- [Phase 20]: 20-10: Featured is Minesweeper Easy, the lead of a Home with no saves
- [Phase 20]: 20-10: Suggestions are the first three unsaved, unpinned games in Library order that are neither watch-friendly nor Featured
- [Phase 20]: Three DEBUG Home arrangements for Gabe's on-device pick: Stacked (lead 120, sections 88), Shelf (lead 140, flat Jump back in and Discover blocks, 72/76 pt three-column grids), Pins first (lead 104 beside Continue 72, Pinned 120 two across, shelves 104)
- [Phase 20]: DEBUG fixture states (First visit, Returning 5 saves/3 pins, Heavy 9 saves/6 pins) live in gamekit.debug.homeFixtures.<state>; Home launches nothing and raises no mode panel there; Library stays real
- [Phase 20]: Lead and Continue titles bind the middle dot to the word before it, as Pinned does (display only)
- [Phase 20]: 20-13: Five Letter Daily is offered on Home only on its own day; applied in the snapshot, Library and the game unchanged (Gabe call 8)
- [Phase 20]: 20-13: a pin hides from Home while a save it would open is offered; Edit lists every pin; PinStore untouched (supersedes call 3)
- [Phase 20]: 20-13: pin title is the game on one line, mode in the caption; Home titles break only between ' · ' parts
- [Phase 20]: 20-13: Best while watching caption is Self-paced; panel text uses textPrimary, game color on glyphs only

### Pending Todos (none open — closed 2026-11-21)

The three entries below describe v1.5, v1.2 and v1.0 work that has all
shipped. Nothing here is pending.

- **v1.5 work queued:** Roadmap written 2026-06-25. 4 phases (15–18), 22 requirements. Phase 15 = Arcade Substrate + Skeleton. All phases proceed directly to planning. Next: `/gsd:plan-phase 15` (Arcade Substrate + Skeleton — ARCADE-01..06, ARCADE-09). See `.planning/ROADMAP.md` §Milestone v1.5 for full phase details.
- **v1.2 work queued:** Phases 8 (Design) and 9 (Foundation) are **complete** as of 2026-05-12. v1.2 shipped 2026-05-14. See `.planning/ROADMAP.md` §Milestone v1.2 for archived details.
- **P7 work queued (v1.0 carry-over):** Plans 07-02 (icon production), 07-03 (CloudKit Production schema deploy), 07-04 (App Store metadata + privacy policy + screenshots), 07-05 (release checklist + 07-VERIFICATION.md template), 07-06 (TestFlight upload + SC1-SC5 manual sweep + submit). See `.planning/phases/07-release/` for plan files. v1.0 release work runs in parallel as non-coding tasks (DNS / ASC / nutrition label) and is NOT a blocker for v1.2 code work.

### Blockers/Concerns (none open — closed 2026-11-21)

Both entries below are from v1.2 (shipped 2026-05-14); Phase 12.1 was
completed in that milestone.

- *(no active v1.2 blockers — Phase 9 foundation closed 2026-05-12; Phase 10 layout primitives ready to plan (research-flagged). v1.0 Phase 7 release pre-flight items continue in parallel; see §v1.0 Carry-Over for the open checklist.)*
- Phase 12.1 required — small-zone ModePill + HeaderBar chip routing across all 3 adopter games (Mines, Merge, Nonogram). VideoModeSlotRouter.anchors(for:).picker not wired into existingLayout on Small zones.

## Deferred Items

Items acknowledged and carried forward from previous milestone close:

| Category | Item | Status | Deferred At |
|----------|------|--------|-------------|
| *(none)* | | | |

## Session Continuity

Last session: 2026-12-16T05:57:49.609141+00:00
Stopped at: Phase 20.1 logic group review
Resume file: .planning/phases/20.1-pieces-in-every-game-inserted/20.1-04-PLAN.md

**Planned Phase:** 20.1 (Pieces in Every Game) — 14 plans — 2026-12-13
