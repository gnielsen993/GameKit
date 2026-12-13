# CLAUDE.md
## GameKit — agent working rules (Claude Code · Codex · any agent tool)

Claude Code reads this file at the start of every session. Treat it as
the project constitution.

`AGENTS.md` is a **symlink to this file**, so Codex and any other agent
tool read byte-identical rules. Edit only this file, never a copy — the
two were hand-maintained mirrors until 2026-07-26 and had drifted apart
(AGENTS.md still claimed "MVP scope: Minesweeper only" long after v1.5
shipped with Stack and Snake). Do not recreate AGENTS.md as a regular
file.

> Codex note: where a rule below is Claude-specific (Claude Code memory,
> the Obsidian brain in §10), it is marked as such. Everything else
> applies to every agent equally.

---

## 0) What you are building

**GameKit** (ships as **GameDrawer**) — a clean, ad-free iOS suite of
classic logic, card, word and arcade games; the eleven that ship are listed
in §0.1. Local-only. No accounts. No ads. Powered by the shared
**DesignKit** Swift Package.

Sister projects in the same ecosystem (same DesignKit, same rules):
DesignKit · HabitTracker · FitnessTracker (ships as **Stack**). PantryPlanner
is named in the older ecosystem docs but is **dormant** — an untouched early
prototype in `../DietTracker`, not a shipping app; do not treat it as a second
consumer when weighing a DesignKit change.

---

## 0.1) Project status — current facts

Slow-moving facts. **Update in the same commit** when any change.
Ordered by how often a session needs them.

| Fact | Value | Last updated |
|------|-------|--------------|
| Display name (home screen) | **GameDrawer** | 2026-05-01 |
| Full brand (App Store / marketing) | **GameDrawer** (no suffix) | 2026-05-01 |
| Bundle ID | `com.lauterstar.gamekit` | locked — never change per §1 |
| Repo / target name | `gamekit` | locked |
| Target iOS | 17+ | — |
| Swift / UI | Swift 6 + SwiftUI | — |
| Shipped version | `v1.6` (Be Kind + Math Crossword, build 4) — tag `v1.6` marks the uploaded commit; absorbed the never-released 1.5.1 | 2026-11-21 |
| Current milestone | `2.0` — personal Home (Pinned, Continue Playing, Library); direction in `.planning/v2.0-VISION.md`. Release line `2.0` is cut. Navigation (Home plus Library tab) and the design language (pieces, `DESIGN.md` §0) were approved 2026-11-26; Phase 19.1 built the language in Sudoku and Gabe passed it on device 2026-11-29; Phase 19.2 (mini-board faces for all eleven games, locked Color look) passed on device 2026-12-01; Phase 20 (personal Home) passed all nine acceptance checks and merged into `2.0` on 2026-12-13. Phase 20.1 carries the identity through play in all eleven games before release. Phase 20.2 revisits Be Kind hints before onboarding. See the roadmap for 21–23. `MARKETING_VERSION` stays 1.6 until a slice is ready to ship. | 2026-12-13 |
| Shipped games (11) | Minesweeper · Merge · Nonogram · Sudoku · Klondike · FreeCell · Five Letter · Word Grid · Stack · Snake · Math Crossword | 2026-11-21 |
| Next game (post-MVP) | TBD — Flow / Pattern Memory / Chess puzzles remain roadmap candidates | 2026-06-22 |
| Icon | 9A.2 Video drawer (unified light / dark / tinted) | 2026-07-18 |
| Classic preset | Chrome Diner (cream + brushed grey + diner red) | 2026-04-28 |

Naming history (display name only — bundle ID never changes):
GameKit (internal/repo) → PixelParlor (rejected — genre mismatch) →
PlayCore (superseded same day) → CorePlay (superseded next day —
abstraction over concrete metaphor) → **GameDrawer** (current).
Full provenance: `assets/icon/AI_PROVENANCE.md`.

## 0.2) Where to look for live state

Don't duplicate fast-moving state in this file. Read the canonical
sources at session start instead.

| Question | Source |
|----------|--------|
| What changed recently? | `git log --oneline -20` |
| What phase / plan are we on? | `.planning/STATE.md` (front-matter + Current Position) |
| What's the milestone scope? | `.planning/v2.0-VISION.md` (direction) + `.planning/ROADMAP.md` (phases, once the milestone is opened) |
| What's the active phase doing? | `.planning/phases/<NN>-<name>/PLAN.md` (latest mtime) |
| Why was X chosen? | matching ADR/PRD in `.planning/phases/.../` + commit body |
| Icon / branding history | `assets/icon/AI_PROVENANCE.md` |
| Persistent decisions across sessions | Claude Code memory (auto-loaded) — Claude only; Codex should read `.planning/STATE.md` and recent commit bodies instead |

Rule: when the user asks "what's going on" / "status" / "where are
we", read `STATE.md` + `git log` first, then this §0.1 block — do
not answer from prior-session memory alone.

## 0.4) Sister repos

### Business partner source

`cxnielsen` is Gabe's business partner's GitHub account. Gabe confirmed on
2026-09-08 that taking or reusing code from those repositories is generally
preapproved. Record the source commit and adaptations when reusing it.
Changes to the partner's upstream repositories are less preapproved: inspect
and prepare proposed changes, but obtain scoped authorization before writing
upstream. `cxnielsen/solvara` supplies the Math Crossword engine under review.

| Repo | Path | Purpose |
|------|------|---------|
| GameKitWebsite | `~/Developer/GameKitWebsite` | Marketing site for GameDrawer — `index.html`, `updates.html`, `press.html`, `about.html`, `privacy.html`, `support.html`, `terms.html`. When the user says "update the website", edit files in this repo. |

All repos live under `~/Developer/`. Grouped convenience symlinks exist at
`~/Desktop/Projects/<Group>/<Repo>` (e.g. `~/Desktop/Projects/GameDrawer/GameKitWebsite`).
Bare `~/Desktop/<Repo>` paths are dead — never write one into a doc, a
script, or a command.

## 0.5) Commands

The Xcode project is at `gamekit/gamekit.xcodeproj` — there is no
`.xcodeproj` at the repo root and no `.xcworkspace`. The scheme is
lowercase `gamekit` (schemes: `gamekit`, `DesignKit`, `SudokuCore`).

```bash
# Build (run from repo root)
xcodebuild -project gamekit/gamekit.xcodeproj -scheme gamekit \
  -destination 'platform=iOS Simulator,id=E550B6B2-B04A-4204-B8DA-B64796E9899B' -quiet build

# Test — unit tests (the default; about 3 minutes, 895 tests, 2026-12-08)
xcodebuild -project gamekit/gamekit.xcodeproj -scheme gamekit \
  -destination 'platform=iOS Simulator,id=E550B6B2-B04A-4204-B8DA-B64796E9899B' -quiet \
  -only-testing:gamekitTests test

# Open
open gamekit/gamekit.xcodeproj
```

- **Destination: give the simulator by `id=`.** `name=iPhone 17` now
  resolves under several runtimes on this machine, as `iPhone 16` did
  before it ("Unable to find a device matching the provided destination
  specifier"). Ids: iPhone 17 (iOS 27.2) `E550B6B2-B04A-4204-B8DA-B64796E9899B`,
  iPhone SE 2nd gen (iOS 18.5) `56119D72-B9E6-48BD-88E9-1CF32AA0784B`,
  iPad (A16) (iOS 27.2) `EFDCE748-7510-4298-BD83-720A7363F37B`; `xcrun simctl
  list devices` for others. `OS=27.2` with the name also works. Verified
  2026-12-08.
- **A bare `test` with no `-only-testing` also runs all 119 UI tests in 13
  classes** — layout audits, the 1.6 closure journeys, the Home matrix and
  App Store screenshot capture. One pass of every class on iPhone 17 takes
  about 2.5 hours and looks hung (2026-12-08). Run UI tests by name
  (`-only-testing:gamekitUITests/<Class>/<test>`) with
  `-parallel-testing-enabled NO`: under parallel clones the 3-second startup
  assertion in `testDelayedStartupShowsProgressFeedback` fails from load
  alone. Verified 2026-11-21.
- **Wrap long runs in `caffeinate -i`.** A Mac that sleeps mid-run kills
  the test runner and the agent with it (Phase 20, 2026-12-06). Long class
  runs also slow the simulator down until queries time out; shut the
  simulators down (`xcrun simctl shutdown all`) between long runs and
  rerun a single failure alone before calling it real.
- Bundle ID for `xcrun simctl uninstall` (see §8.9): `com.lauterstar.gamekit`.
- Prefer `-quiet`; drop it only when diagnosing a failure.
- Don't claim "verified" without saying which of {build, test,
  simulator run} you actually ran.
- Install the git hooks once per clone: `./scripts/install-hooks.sh`
  (sets `core.hooksPath` to `.githooks`). What the hook enforces: §8.19.

---

## 0.3) Release Log — `Docs/releases/`

Per-version release notes for the iOS app live in `Docs/releases/`,
keyed off `MARKETING_VERSION` (in
`gamekit/gamekit.xcodeproj/project.pbxproj`). Mirrors the convention
used in sibling repos (ParkedUp / FitnessTracker / DesignKit) so a
session crossing repos sees the same shape.

**Steps for every significant feature, fix, or change:**
1. Check the current `MARKETING_VERSION` in the project file.
2. If `Docs/releases/v{version}.md` does not exist, create it from
   [`Docs/releases/TEMPLATE.md`](Docs/releases/TEMPLATE.md).
3. Append the change under the appropriate section (Summary,
   User-facing changes, Internal changes, Fixes, Risks/notes).
4. Keep entries brief — bullet points, what + why, no per-file lists.
5. Land the release-log update **in the same commit as the code
   change** (or as the wrap-up commit of a multi-commit feature
   batch).

A new file is opened when `MARKETING_VERSION` is bumped — never
mutate a shipped version's file.

What NOT to log: self-explanatory commits, doc-only changes, comment
tweaks, in-flight work that did not ship in that `MARKETING_VERSION`.

---

## 1) Absolute Constraints (Do Not Violate)

### Stack
- Swift 6 + SwiftUI
- SwiftData for stats persistence (default; UserDefaults acceptable
  for tiny key-value shapes)
- Lightweight MVVM
- iOS 17+
- **Offline-first. Optional iCloud sync via Sign in with Apple
  (Phase 06).** No third-party backend, no analytics SDKs, no
  required accounts. iCloud sync never gates gameplay — the user
  can play forever signed-out, and signing out preserves local
  stats. CloudKit container `iCloud.com.lauterstar.gamekit` is the
  only network surface; SIWA is the only auth surface.

### Product
- **No coins. No fake currency. No energy systems. No aggressive
  subscriptions.** Ever. This is the differentiator.
- **Ads: none shipped, and "no ads" (present tense) stays accurate
  in all copy. The "no ads ever" pledge was retired 2026-07-12 —
  stance is under review. Never write "no ads ever" / "never ads" /
  "permanent" ad claims in any internal or external copy.**
- App must launch instantly. Cold-start latency is a P0 bug.
- No popups, modals, or push-y UX on first run.
- Settings stays small — theme · haptics · reset stats · about.
- Any haptics, confetti, sound, or celebratory animation must respect
  user settings and accessibility. If a feature adds a delight layer,
  it must be gated by the existing haptics / SFX / animations settings
  and Reduce Motion where applicable. Do not ship a new win, loss, or
  feedback treatment that cannot be turned down/off.

### Data safety
- Implement Export/Import JSON with `schemaVersion` for stats.
- Schema changes additive when possible.
- Never delete user data automatically.
- Avoid bundle ID changes once the app is in daily use.

### Design (non-negotiable)
- **No hard-coded colors / radii / spacing in UI.**
- All styling reads DesignKit semantic tokens.
- Games must remain usable under **any** DesignKit preset (Classic /
  Sweet / Bright / Soft / Moody / Loud) — don't assume a fixed
  aesthetic. Verify legibility on at least 4 contrasting presets
  before calling a game-screen polish pass done.
- "Personality" comes from preset + layout emphasis, not random
  styling.
- **The bar is "put together", not "minimal".** When Gabe says clean he
  means cohesive, deliberate and finished. It never means sparse, and
  "make it cleaner" is never answered by removing things. `DESIGN.md`
  section 0 ("less, with weight") limits clutter and interruption; it is
  not a reason to ship a screen with no life in it.
- **Direction for 2.0 (Gabe, 2026-11-27): life and excitement without
  overstimulation.** How much is decided through the 2.0 work, on device,
  not up front. New York Times Games is his leading reference and still
  open. The working distinction: the game answering the player's own move
  (weight, snap, sound, a unit clearing in sequence) is life and can be
  turned up; the game interrupting unprompted (praise popups, shake,
  countdowns, upsells) is overstimulation and stays out. Behind it is a
  business question he has not settled, subscription versus ads, so do
  not design toward ad-style attention grabbing on your own.
- **Design natively.** Explore and present UI as real SwiftUI: a
  `#Preview` rendered through Xcode, or the app in the simulator. Never
  an HTML or browser prototype. Earlier 2.0 sketches under
  `.planning/sketches/` were HTML; take the decisions from them, and
  build anything new on device.
- **Look before you say done.** Check a rendered screenshot of the
  changed screen, on a Classic and a Loud preset (section 8.12).
- **Design exploration is not a bug fix.** Section 4's "smallest change"
  and "do not invent" govern fixes and plumbing. When Gabe asks for a
  new look or says something feels off, build two or three directions
  that are actually different and let him choose. Product-shaping
  questions are a dialogue, one at a time, with a researched position.

### Classic preset — restomod policy
The `Classic` preset (`ThemePreset.classicMuted` in DesignKit) is
**Chrome Diner**: cream paper bg, white card surfaces, brushed-grey
bezels, diner-red accent. The aesthetic is "rethink of classics with
modern styles" — old design language, modern execution.

Hard rules for new games and screens:
- **Layout, spacing, radii, motion, typography weights stay modern.**
  Classic only changes colors + surface treatment ("the skin"). Do NOT
  add serif fonts, skeuomorphic depth, or retro layout shifts when the
  preset is Classic.
- **Default consumer baseline = Chrome Diner.** A new game ships with
  no Classic-specific code — it inherits Chrome Diner from DesignKit.
- **Per-context overrides arrive only when needed.** Felt-table games
  (Solitaire, Sudoku) will need a green-felt board surface. When the
  first such game lands, plumb a `@Environment(\.classicAnchorOverride)`
  hook from DesignKit so consumers can swap a narrow subset of anchors
  (typically just the game-board background) without forking the whole
  preset. Until then: don't speculate-build the override surface.
- **Visual audit on Classic + one Loud preset (Voltage / Dracula).**
  Game-screen changes still need the §8.12 contrast pass.

### Widgets (if requested)
None ship today. When one is asked for:
- WidgetKit + App Intents for quick actions where applicable.
- Shared theme snapshot logic for widget chrome.
- Widgets are timeline-driven, not real-time.

---

## 2) DesignKit: how to consume it

### What goes into DesignKit
- Tokens: colors, typography, spacing, radii, motion
- ThemeManager: mode + preset + overrides + saved customs
- Generic components: `DKCard`, `DKButton`, `DKProgressRing`,
  `DKBadge`, `DKSectionHeader`, `DKThemePicker`
- Chart helpers (Swift Charts) — irrelevant to games for now

### What does NOT go into DesignKit
- Game logic (board generation, flood-fill, merge math, dictionary
  lookup, etc.)
- Game-specific views (`MinesweeperCellView`, `MergeTileView`)
- Game models (`MinesweeperCell`, `MergeBoard`, …)
- Game-specific haptics patterns *unless* the same pattern is reused
  in 2+ games — only then promote to `DKHaptics`.

Future hooks (allowed, not required now): category / icon colour
overrides. Do not implement unless asked.

### Missing a token? Add it to DesignKit
GameKit must not duplicate or re-derive DesignKit styling logic. If the
token you need doesn't exist, **add it to DesignKit** — don't work
around it with a local constant. A local workaround is exactly how
hard-coded colors get back in (§1) and how the two repos drift.

### Available tokens — verify before using
Radii: `card | button | chip | sheet` (no `.medium` / `.small`).
Spacing: `xs | s | m | l | xl | xxl`.
Chart opacities: `theme.charts.{axisLabelOpacity, gridlineOpacity}`
(no hardcoded `0.3` / `0.5`). When reaching for a token, check
`../DesignKit/Sources/DesignKit/Layout/*.swift` or
`../DesignKit/Sources/DesignKit/Theme/Tokens.swift` first.

### Theme picker UX convention
- Main Settings: 5 Classic swatches (`PresetCatalog.core`) inline +
  "More themes & custom colors" `NavigationLink`.
- Linked screen: full `DKThemePicker(catalog: .all, maxGridHeight: nil)`.
- Rationale: forward-facing settings should not feel like a theme gallery.

---

## 3) Project structure (keep consistent)

```
App/         GameKitApp.swift, root scene, ThemeManager wiring
Core/        cross-game stores: GameStats, SettingsStore, ThemeStore
Games/
  <GameName>/  view + viewmodel + models + difficulty enum
Screens/     HomeView, SettingsView, StatsView (cross-game shells)
Resources/   assets, localized strings
Docs/        per-feature READMEs as needed
```

A new game = a new folder under `Games/`. Each game owns its view,
view model, models, and engine. Cross-game shells live in `Screens/`.
Cross-game shared state lives in `Core/`.

---

## 4) Rules for AI-assisted changes (avoid drift)

Working order for any task — **Explore → Plan → Implement → Verify**:
1. **Explore** — locate the relevant files, note the existing patterns.
2. **Plan** — a minimal change list plus the files it touches. Keep it
   in the reply; do not write a plan file unless asked.
3. **Implement** — small diffs, follow structure + tokens.
4. **Verify** — build / run tests (§0.5); state what was run, what
   changed, and which presets were spot-checked for game-screen changes.

- **Reuse existing patterns in the repo.** Do not invent new
  architectures.
- **View models stay small and testable.** Use `final` on classes where
  appropriate.
- **Smallest change that satisfies the requirement.** A bug fix isn't
  a refactor. A one-shot doesn't need a helper.
- **Promote to DesignKit only when proven** — used in 2+ games. Until
  then, keep it local to the game folder.
- **Game engines are pure / testable** — deterministic, no SwiftUI
  imports, no `modelContext`. Examples:
  - Minesweeper: `BoardGenerator`, `RevealEngine`, `WinDetector`
  - Merge: `MergeEngine`, `ScoreEngine`
  - Word Grid: `DictionaryService`, `PathValidator`
- **Write code immediately when asked to implement.** If a plan
  exists, implement it — do not produce another plan file. Plan only
  when explicitly asked.
- **Check the codebase before suggesting.** Use Grep/Read to verify
  what exists before recommending features or fixes. Do not assume
  something is missing without checking.

---

## 5) Testing expectations

- Unit tests for game engines (board gen, flood-fill, win detection,
  merge math, scoring) — these are the core IP and must be
  deterministic.
- Verify Export/Import round-trip where stats persist.
- UI tests minimal unless explicitly requested.
- New pure services ship with tests **in the same commit**: happy
  path · empty input · one edge case (first-tap-safe placement,
  flag-on-revealed-cell rejection, full-board win, etc.).

---

## 6) Definition of done (any task)

A task is done when:
- code compiles
- behavior is verified (state what was run / checked)
- structure + token rules followed
- works under at least one Classic preset *and* one Loud/Moody preset
  (game UI tasks)
- no new drift introduced

---

## 7) When unsure
Choose:
- vertical slice > architecture
- clarity > abstraction
- TODO hook > overbuilding

---

## 8) Session-derived rules (avoid repeating past pain)

### 8.1 File size cap (~400 lines)
If a view or service crosses ~400 lines, split by concern into sibling
files. Smells: multiple unrelated MARKs, multiple distinct `@State`
groups, more than two independent data-load paths in one view.

### 8.2 Reusable views are data-driven, not data-fetching
A view used in 2+ places takes props only — the parent owns the
SwiftData query. A reusable `BestTimesCard` gets `times: [BestTime]`,
never touches `modelContext`. Keeps fetch logic in one place and makes
SwiftUI previews trivial.

### 8.3 Every data-driven view ships with an explicit empty state
No blank screens. Write the copy ("No games played yet.", "No best
times for Hard.") before the chart or list is considered done.

### 8.4 Verify theme tokens exist before using them
See §2 — radii are `{card, button, chip, sheet}` only. Spacing is the
6-step scale. Don't invent tokens.

### 8.5 No monolithic Swift files (<500 lines hard cap)
Never generate a single Swift file over 500 lines. Split by view /
component / extension from the start.

### 8.6 SwiftUI correctness
Use `.foregroundStyle` not `.foregroundColor` (iOS 17+ targets).
Respect access modifiers. Confirm layout changes don't push content
off-screen on the smallest supported device.

### 8.7 Never tolerate Finder-dupe files (`X 2.swift`)
Xcode 16 (`objectVersion = 77`) uses `PBXFileSystemSynchronizedRootGroup`
— every `.swift` in the folder is compiled. Byte-identical `X 2.swift`
dupes cause "invalid redeclaration" and block the whole target. If one
appears in `git status` as `??`, confirm with `diff` then delete before
doing anything else.

### 8.8 New `.swift` files in existing folders auto-register
Do not hand-patch `project.pbxproj` to add a file. Dropping the file
into `Games/<game>/` or `Core/` is enough — synchronized root group
picks it up on next build. Only edit `project.pbxproj` for new
top-level folders or target-membership changes.

### 8.9 Test-runner crashes in `NSStagedMigrationManager` → uninstall, don't debug
If `xcodebuild test` aborts during host-app launch with
`_findCurrentMigrationStageFromModelChecksum:` in the crash report,
the simulator has a stale SwiftData store from a prior schema
version. Fix: `xcrun simctl uninstall <device-id> com.<bundle-id>`,
then retry. Not a code bug.

### 8.10 Commit discipline — one feature or one grouped batch per commit
Each large feature lands in its own commit. Small unrelated changes
get grouped into a single coherent commit. Never bundle a large
feature with unrelated fixes. If `git status` shows more than one
unrelated area modified, stage + commit them separately before
continuing. Always prompt to commit after a feature is verified —
don't let uncommitted work pile up.

### 8.11 First-tap safety in Minesweeper is a hard requirement
Do not place mines until *after* the user's first tap, then exclude
the tapped cell + its 8 neighbors from mine placement. A first-tap
loss is a bug, not RNG.

### 8.12 Game-screen theme passes are mandatory before "done"
Every game-screen change is verified against at least one Loud or
Moody preset (e.g. Voltage / Dracula) in addition to the default
Classic preset. If mines / numbers / flags stop being legible under
any preset, fix the token usage — don't carve out an exception.

### 8.13 Brand / project-status changes update §0.1 in the same commit
When any user-facing fact in §0.1 changes (display name, full brand,
bundle ID, target iOS, current milestone label, MVP/next-game pick,
icon direction, Classic-preset character), update in the same commit:
1. The `CLAUDE.md` §0.1 row + its `Last updated` date
2. The canonical artifact (e.g. `AI_PROVENANCE.md` for icon / naming,
   `pbxproj` for display name)
3. The relevant memory file under `~/.claude/projects/.../memory/` if
   the fact is also pinned there (e.g. `project_app_name.md`) —
   Claude only.

There is no AGENTS.md mirror step: `AGENTS.md` is a symlink to this
file, so updating §0.1 here updates it everywhere by construction.

Never let §0.1 drift past truth — a stale §0.1 misleads every future
session.

### 8.14 Every significant change appends to `Docs/releases/v{current}.md`
See §0.3. Pull `MARKETING_VERSION` from `pbxproj`, append a bullet
under the right section, land in the same commit as the code. Skip
only for: self-explanatory refactors, comment / doc-only edits, and
work that didn't actually ship in this `MARKETING_VERSION`.

### 8.15 Release wrap-up fires on "wrap up", "shipping", "ship vX.X", "release vX.X"
Full procedure in [`WRAPUP.md`](WRAPUP.md). Summary: finalize release notes →
update `~/Developer/GameKitWebsite` (index, about, updates) and push → update
`Docs/store/app-store-copy.md` → deliver What's New copy to user.

### 8.16 Push cadence — don't let unpushed commits pile up
Keep local and `origin` close so a lost machine or a stale checkout
never costs much. Push when **either** trigger fires:
- a commit that completes a verified feature or fix lands (the §6
  done bar — code compiles + behavior checked), **or**
- local is **≥3 commits ahead** of upstream (hard cap — never sit on
  more, even mid-feature).

Plus push as part of release wrap-up (§8.15). Don't push a commit you
know leaves the build broken unless the ≥3 cap forces it — finish the
fix first when you can. No need to ask before pushing once a trigger
is met; this rule is the standing authorization. Push the current
branch to its upstream; which branch that should be is §8.18.

### 8.17 Logging — `os.Logger` via `AppLog`, never `print()`
Diagnostics go through `Core/AppLog.swift` (`AppLog.puzzles.error(...)`,
`AppLog.audio.warning(...)`, etc.), never `print()` / `debugPrint()` and
never a hand-rolled `Logger(subsystem:category:)` at the call site.
`os.Logger` is levelled, filterable in Console.app / `log stream`,
privacy-aware, and compiled out of the hot path when not collected — so
it needs no `#if DEBUG` guard, unlike `print`. Interpolate diagnostic
values as `privacy: .public`; none of ours carry user PII. Mirrors
FitnessTracker §9.13 so a session crossing repos sees one convention.

Need a category that doesn't exist? Add it to `AppLog` rather than
constructing a `Logger` locally.

**Carve-out — dev-only tooling keeps `print()`.** `ScreenshotSeeder`,
`DummyDataSeeder`, and the CloudKit schema-deploy branch in
`AppStartupController` are operator consoles run from a debug build;
their output is meant for a human watching Xcode's console, not for
`log stream`. They are exempt, and the pre-commit hook does not scan
them. No other file is.

**No emoji in log strings** (per the account-wide no-emoji rule) —
severity is carried by the `Logger` level, not by a glyph.

### 8.18 Branching — release line + tags, never develop on `main`
Same model as FitnessTracker and the account-wide rule; stated here because
this repo committed straight to `main` through 1.6 and that habit is over.

- **`main` is the last released state of the code** — what is in the App
  Store. App code only reaches it when a version ships.
- **Planning documents and agent rules live on `main`; branches carry code.**
  A plan, a roadmap edit, a `CLAUDE.md` rule or a hook changes no shipped
  behavior, and a document that exists only on a branch is invisible to any
  session that starts elsewhere. Commit those on `main`, then merge `main`
  into the release line so both stay current.
- **Exception: files GSD writes while running.** Execute, verify and
  phase-complete must run on the release line, because the verification
  digest reads the code there. Let them commit `STATE.md`, `ROADMAP.md`
  and phase records on the line. At the end of each phase run
  `scripts/sync-planning-to-main.sh` to copy `.planning/` to `main` in
  one commit and merge it back. Do not cherry-pick those commits one by one:
  executor commits mix plan checkboxes with code and conflict (19.1 and 19.2).
- **Work happens on the release line**, named for the version in flight
  (currently `2.0`), branched from `main`. Normal verified work commits
  straight to it. Risky or large work (schema migration, root-navigation
  change, anything that could leave the line unshippable) gets a short-lived
  `feat/<slug>` or `fix/<slug>` off the line and merges back once verified.
- **Tag every App Store Connect upload** at the exact uploaded commit:
  `v<version>-rcN` for candidates, `v<version>` for the one that ships. The
  first tag here is `v1.6`; earlier versions are untagged legacy.
- **A slice that ships as a 1.x** (the 2.0 vision allows it) still merges the
  line into `main` and is tagged with the version it shipped as; the line
  keeps its name and carries on.
- **Production hotfix while the line is in flight:** `fix/<slug>` off `main`,
  merge to `main`, tag, then forward-merge `main` into the release line.
- **On ship:** merge the line into `main`, tag, then update §0.1.

If a session starts on `main`, switch to the release line before editing code.

### 8.19 Pre-commit hook — what is mechanical
`.githooks/pre-commit` blocks commits that violate rules already stated
above; it adds no policy. It covers §8.7 (Finder dupes), §1 (hard-coded
colors, numeric `cornerRadius:` / `.padding()`), §8.17 (`print`), and §8.5
(the 500-line hard cap).

The size check is a ratchet. Files that were already over 500 lines when
enforcement began are listed in `.githooks/file-size-baseline.txt`: each may
shrink or be edited at its recorded size, but not grow. A new file over 500
lines, or any other file crossing it, fails. After splitting a baseline file
run `scripts/refresh-size-baseline.sh` so the ratchet tightens. Splitting
those files is not a standalone task — do it when the work touches them.

Read the hook itself for the specifics; do not restate them here. Line-level
escape hatch: a trailing `// token-exempt: <reason>` comment.
`git commit --no-verify` is the last resort, not the habit.

---

## 9) Design rules — [`DESIGN.md`](DESIGN.md)

All visual and interaction consistency rules live in **`DESIGN.md`**
at the repo root. Read it before touching any game screen's chrome,
components, or animations. Key sections:

- **§2 Color semantics** — which token means what (danger = lives/errors,
  accent = player choice, etc.)
- **§3 Component dictionary** — exact specs for lives chips (hearts,
  always), timer chip (VideoModeTimerChip, always compact in compact rows),
  info chips, mode pills, compact control rows, end-state banners
- **§4 Typography** — which token per use case; timers always monospacedDigit
- **§5 Layout** — ZStack/VStack skeleton, board always layoutPriority(1) + m
  H-padding, info row timer-left/lives-right, mode pill centered with ZStack
- **§6 Navigation** — back chevron, restart, toolbar menu placements + sizes
- **§7 Video Mode** — large-zone compact row rules, small-zone ≤2-chip limit,
  board corner overlays for lives+timer, cell-size floor 12pt when on
- **§8 Haptic design** — haptics carry information (vocabulary table); §8.3
  design checklist for new interactions; counter-trigger pattern
- **§10 Animation design** — animations explain causality (not decoration);
  §10.2 vocabulary table; §10.3 pre-roll sequencing; §10.5 design checklist;
  §10.6 compound triple (visual + haptic + animation per event)
- **§12 Game-specific rules** — per-game chrome decisions that must not drift

DESIGN.md is the tiebreaker for visual/interaction decisions. When CLAUDE.md
and DESIGN.md conflict on a non-functional detail, DESIGN.md wins.
New games must pass the §12.5 checklist before shipping.

---

## 10) Brain (Obsidian knowledge base — Claude only)

Durable knowledge from this project goes in my Obsidian brain under the
[[GameKit]] MOC, tagged `gamekit` (covers the GameKitWebsite repo too).
Global conventions — format, when to read/write — are in `~/.claude/CLAUDE.md`.

Worth capturing here: game-engine design decisions and rationale, preset/
legibility learnings from theme passes, App Store learnings, approaches tried
and rejected. Ecosystem-wide learnings (DesignKit usage, SwiftUI patterns)
become atomic notes linked from every relevant MOC, not buried here.

---

## 11) Project skills

Rules that always apply live in this file. A procedure that only applies to
one kind of task is a skill; a repeated command sequence is a script in
`scripts/`; a rule that can be checked mechanically goes in the hook (§8.19).
Reach for the lightest of those, and only once the friction has recurred.

- **GSD model routing** — `.planning/config.json` sets
  `"model_profile": "inherit"`, so planning, research, execution and
  verification run on the session model; only mechanical agents (doc
  writers, mappers) go to cheaper models. Changed 2026-11-27: under the
  old `balanced` profile every executor run was Sonnet and planning was
  Opus, so the session model wrote none of the code. For a phase that is
  purely mechanical, add `"gsd-executor": "sonnet"` to `model_overrides`
  for that phase. Reason: `~/.claude/CLAUDE.md`, "Models, effort and
  sessions".
- **`impeccable`** — it is web-first: use its native references
  (`reference/ios.md`, `reference/audit.native.md`) and never its `live`
  browser mode. Its edit and stop hooks only inspect web file types, so
  they were removed from `.claude/settings.local.json` on 2026-11-27;
  do not re-add them after an update. What it is for: design planning,
  critique, audit and polish for any screen or UI work. Tracked in `.claude/skills/impeccable` (Claude) and
  `.agents/skills/impeccable` (Codex, wired by `.codex/hooks.json`), copied
  from FitnessTracker at its commit `859f314` (v4.1.1) so both repos run the
  same version. Update both repos together. It reads `PRODUCT.md` for product
  truth and `DESIGN.md` for the visual contract; `DESIGN.md` still wins.

> Codex note: skills are a Claude Code feature. Under Codex, read the
> referenced material as docs.
