---
phase: 20-personal-home
plan: 15
subsystem: planning
tags: [validation, release-notes, merge-back, fence]
status: complete

requires:
  - phase: 20-personal-home
    provides: "20-14 matrix and cold-start results"
provides:
  - "20-VALIDATION.md signed off (status: validated, nyquist_compliant: true)"
  - "Release notes held for the version-bump commit"
  - "Merge-back steps for after /gsd-verify-work"
  - "CLAUDE.md §0.5 test counts and simulator advice corrected on main"
affects: [verify-work]

actuals:
  tasks: 2
---

# 20-15 Summary: closing the books

Run inline by the orchestrator (documents only, no simulator).

## Release notes (for the version-bump commit)

The release-log entry is deferred to the commit that bumps `MARKETING_VERSION` from 1.6; no file under `Docs/releases/` was created or edited (CLAUDE.md §0.3, the 19.1 and 19.2 precedent).

### Summary
- GameDrawer opens on a personal Home, with Library as the second tab. The newest unfinished game is one tap away, and up to six pins keep favourite games and modes at hand. Does not ship on its own: it waits for Phase 20.1.

### User-facing changes
- The app opens on Home; Library holds every game.
- The newest unfinished game leads Home and resumes with no question; Continue shows the next ones and See all lists every save.
- A Five Letter Daily from an earlier day is not offered on Home: dailies belong to their day. The save itself is kept.
- Pin up to six games or modes, from a game's panel or with a long press; reorder or remove them in Edit. A pin hides from Home while its game is in progress and returns when it is finished.
- A first visit shows a Featured game, suggestions and Best while watching (self-paced games).
- Upcoming games is a row at the bottom of Library.
- The back button in a game says "Back".
- Pins travel in the backup.

### Internal changes
- `GameLaunch` and `SaveResumable` across nine games; every save slot carries the routes that open it.
- One saved-games snapshot, read once per change, with a signpost; offer rules (Daily on its day) applied while it reads.
- `PinID` (game raw value plus the mode's save name) and `PinStore` (ordered, six at most, UserDefaults).
- The backup carries an optional pins list at schema version 3, so 1.6 still restores stats from a new backup.
- `HomeContent` (pure Home logic), `HomeFaces` and the shared face playback; `HomePieceTitle` for where titles may break.
- `GameDestinationView`, `UpcomingGamesView` and `GameIconView` removed; the Home arrangement switch removed after Gabe's pick.

### Fixes
- Word Grid: switching mode no longer deletes the other mode's unfinished board (pre-existing since 1.6; fixed in 2.0, not as a hotfix, Gabe's call).

### Risks / notes
- Not shippable on its own; ships with Phase 20.1.
- Cold start in the simulator is within the margin but 6.6% slower than 1.6 and 7.7% slower than the pre-phase 2.0 (20-14); check on device.
- iOS 17 not verified (no runtime installed); iOS 18.4 and 18.5 are the lowest checked.
- UI tests flaky in long class runs, each green alone: listed in 20-14 `## Gaps`.

### QA checklist
- [ ] Core user flow sanity checked
- [ ] Crash-free startup on clean install
- [ ] Theme/preset spot-check (Classic + one Loud/Moody preset per CLAUDE §8.12)

## Merge back (after /gsd-verify-work passes)

Not run in this plan.

1. `git checkout 2.0 && git merge --no-ff feat/personal-home`
2. Run the full unit suite on `2.0` (`-only-testing:gamekitTests`, iPhone 17 by id).
3. `git push origin 2.0`
4. `git branch -d feat/personal-home && git push origin --delete feat/personal-home`
5. `scripts/sync-planning-to-main.sh` (CLAUDE.md §8.18).

## Fence gate

Printed: `frozen=2 main_code=0 tags=0 dirty=0`.

The two "frozen" files are `Core/BoardFace.swift` and `Core/MiniBoardView.swift`, changed in `19a017e` (20-08) by three comment lines that named the deleted `GameIconView` ("as `GameIconView` scales to its canvas" became "as the 1.6 game icons scaled to their canvas"). No code in either file changed, the five capped view models are untouched, nothing reached main, no tag contains the phase base, and DesignKit is clean. Recorded as is rather than reported as zero.

## Gaps for /gsd-verify-work

None blocking. Human checks carried from the plans: Home Continue for the 20-04 games; backup export and import on device; Accessibility Inspector on the menus; calm pacing on device; mode versus whole-game pins told apart; cold start on Gabe's iPhone. Open product question from 20-13: a Daily mode pin still opens Five Letter, whose own prompt can offer an earlier day's save.

## Self-Check: PASSED
