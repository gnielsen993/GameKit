---
phase: 20-personal-home
plan: 12
status: complete
---

# 20-12 Summary: Gabe picks Home's arrangement on device

## Pre-review

- Unit suite and UI classes: not re-run in 20-12. The first 20-12 executor was stopped before writing anything, and the code is unchanged since 20-11's runs at the same HEAD (34756c8): full unit suite 879 cases, 878 passed, 1 skipped, 0 failed; PersonalHomeTests 28/28 plus HomeMatrixTests 3/3 on iPhone 17 (and HomeMatrixTests 3/3 on iPhone SE iOS 18.5). This plan changes no app code, so those results stand for this build.
- Release `strings` check (run by the orchestrator, 2026-12-02, Release simulator build): `control=8`, `debug=0`. No debug type, key, probe or launch argument from 19.2 or Phase 20 is in the Release binary.
- Screenshots: HomeMatrixTests exports from 20-11, scratchpad `home-matrix-iphone17` and `home-matrix-iphoneSE` (regenerable by re-running HomeMatrixTests).
- Device: not installed. `xcrun devicectl list devices` shows no iPhone connected (only the paired Apple Watch and simulators). Gabe installs the Debug build from Xcode.

## Arrangement picked

Gabe on his iPhone, Debug build, 2026-12-06: **Stacked, approved.**

### Calls
Keep: 1, 2, 4, 5, 6, 7, 9, 10, 11, 12.
Superseded: 3 (by the pin-hiding rule below).
Changed: **8.** An unfinished Five Letter Daily from an earlier day no longer shows in Continue or resumes from Home; only today's Daily does. Gabe's reason: the product is moving toward streaks, a reward for coming in and playing that day, so carrying a daily over to another day works against that goal. (He first wrote "10"; confirmed as 8 on follow-up. Call 10, FreeCell's "In progress", stays.)

### Pins and Continue (Gabe)
Telling a mode pin from a whole-game pin was clear, but the pieces were large enough that titles ran to several lines, which he did not like. A game that is both pinned and in progress read unclearly: Continue says plainly that a game is in progress, a pin does not. His direction: do the opposite of showing it twice; while a pin's game is in progress, hide the pin from Home (do not unpin it), and show it in Pinned again once finished.

Interpretation for 20-13 (orchestrator, to confirm at verify-work):
- A pin is hidden from Home's Pinned while a resumable save it would open exists: a mode pin whose mode has a save; a whole-game pin whose game has any save. The save shows through the lead, Continue or See all.
- Hiding never changes the pin store, the order, the six-pin cap or the backup. Edit shows every pin, hidden ones included, so they can be reordered or removed.
- If every pin is hidden, the Pinned section is absent from Home, as with no pins.

### Fixes for 20-13 (Gabe picked)
1. Sudoku won card: "Back to the drawer" becomes "Back".
2. "Pin game" legible on Dracula and other dark presets (Math Crossword purple).
3. Titles never start a line with the middle dot, including Continue at AX XXXL.
4. Upcoming list: its last row scrolls clear of the tab bar when opened.
5. Shorter caption than "Fits beside a video" so Best while watching captions sit on one line.
6. Pinned titles in Stacked should not run to two or three lines (smaller pieces, more columns or a tighter title treatment; 20-13 picks and shows screenshots).

### Quick-tap sink
Not separately reported; Gabe raised no issue.
