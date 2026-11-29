# Phase 20: Personal Home - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-11-29
**Phase:** 20-Personal Home
**Areas discussed:** The mini-board, How pinning works, Library tab and app chrome

Four areas were offered. "What Home leads with" was not selected, so it
follows `DESIGN.md` §0 rule 1 and the arrangement is left to planning.

---

## The mini-board

### What a saved game's face shows

| Option | Description | Selected |
|--------|-------------|----------|
| Real data, cropped (Recommended) | The actual position: whole board where it fits, a true legible crop where it does not. Eleven small tested mappers from save to face. | Yes |
| Whole board, always | The entire real board scaled down as a texture. One rule, but Sudoku digits and large Minesweeper boards become unreadable. | |
| Fixed face plus progress | One designed face per game, with a progress mark when saved. Cheapest; gives up rule 4's real position. | |

**User's choice:** Real data, cropped.
**Notes:** Findings presented first: the sketches' mini-boards are 3 to 5 cells per side with scripted positions, not real boards; a 9x9 Sudoku at about 60pt gives about 6pt cells; every save state already holds the full position.

### Whether a face plays itself in this phase

| Option | Description | Selected |
|--------|-------------|----------|
| Yes, unsaved faces only (Recommended) | All eleven games get a fixed opening and a short scripted loop. One at a time, slowly. A saved face never moves. | Yes |
| Prove on a few, finish in 20.1 | Same rules, two or three games scripted now. | |
| Still faces only for now | No motion in Phase 20; decide after seeing Home on device. | |

**User's choice:** Yes, unsaved faces only.
**Notes:** Claude's restriction, accepted with the option: a saved face is the player's real board and must not show moves they did not make.

---

## How pinning works

### Tapping a Continue piece when the game would prompt

| Option | Description | Selected |
|--------|-------------|----------|
| Resume directly (Recommended) | Continue opens the saved board with no prompt; pins and Library chips keep the prompt. Nine games gain a resume-without-asking entry. | Yes |
| Keep the prompt everywhere | The roadmap as written; resuming takes two taps. | |
| Skip it for pins too | Continue and pins both resume silently. | |

**User's choice:** Resume directly.
**Notes:** Raised by Claude as a contradiction: all nine saving games prompt on entry, the roadmap said to leave that prompt alone, and the phase goal is one tap. Amends the roadmap sentence.

### What can be pinned and what a tap does

| Option | Description | Selected |
|--------|-------------|----------|
| Modes only, launch directly (Recommended) | One pin kind; Stack and Snake pin as the game. | |
| Modes and whole games | As sketch 010: a pin per mode chip plus Pin game; a whole-game pin opens the mode panel. | Yes |
| Pin opens the panel | Every pin opens the panel with its mode preselected. | |

**User's choice:** Modes and whole games.
**Notes:** Chosen against the recommendation. Sketch 010's own notes flag the two kinds as confusable; the walkthrough's pin task is recorded as the check.

### Pinning, unpinning and reordering

| Option | Description | Selected |
|--------|-------------|----------|
| Panel + menu + Edit (Recommended) | Pin toggles in the mode panel, long-press context menu as shortcut, Edit/Done on the Pinned section for drag reorder and remove. | Yes |
| Panel + long-press drag | Home-screen-style drag, no context menus, no Edit button. | |
| Panel + menu only | Unpin and Move earlier/later in the menu; no drag. | |

**User's choice:** Panel + menu + Edit.

### A pinned mode that also has a save

| Option | Description | Selected |
|--------|-------------|----------|
| In both sections (Recommended) | The pin stays put with an In progress mark; the save also shows in Continue if among the newest three. | Yes |
| Pin only | Left out of Continue; the pin carries the state. | |
| Continue only while saved | The pin steps aside until the board is finished. | |

**User's choice:** In both sections.

---

## Library tab and app chrome

### How the mode panel appears from Home

| Option | Description | Selected |
|--------|-------------|----------|
| Sheet on Home, in place in Library (Recommended) | One panel; Library keeps the 1.6 expand-in-place, Home presents it as a sheet. | Yes |
| Sheet everywhere | Always a sheet, in Library too. | |
| Jump to Library | Home switches to the Library tab with the game expanded. | |

**User's choice:** Sheet on Home, in place in Library.

### Tabs and chrome

| Option | Description | Selected |
|--------|-------------|----------|
| System tab bar, two tabs (Recommended) | Native TabView; Video Mode button and profile menu atop both tabs; hidden inside a game. | Yes |
| Custom piece switch | A GameDrawer-drawn control as in sketch 012. | |
| Try both on device | System bar first, a piece-styled candidate behind a debug switch. | |

**User's choice:** System tab bar, two tabs.

### Library as the default landing tab

| Option | Description | Selected |
|--------|-------------|----------|
| No, always Home (Recommended) | Cold launch opens on Home; no setting. | Yes |
| Remember the last tab | Cold launch reopens the last tab. | |
| Add the setting now | An "Open to" row in Settings. | |

**User's choice:** No, always Home.
**Notes:** Stated alongside, not asked, and not objected to: within a session, returning from a game lands on the tab it was launched from; Upcoming moves to a quiet row at the bottom of Library.

---

## Claude's Discretion

- Home's composition and order, under `DESIGN.md` §0 rule 1 (area not selected for discussion).
- The look of the faces: two or three real SwiftUI treatments for Gabe to pick on device.
- Featured and Best While Watching selection rules.
- The full saved-games list and its empty state.
- Pin storage shape and backup behavior (additive export field; import replaces pins; a backup without pins leaves them alone).
- The seventh-pin message, where the mini-board code lives, how the resume intent is expressed in routing, and how stale saves are kept off Home.

## Deferred Ideas

- iCloud sync of pins.
- An "open to Library" setting.
- A custom piece-styled tab control.
- Folders or more than six pins.
- Recently Played as its own section.
- The Today card (Phase 22) and the first pin in onboarding (Phase 21).
