---
phase: 20-personal-home
review: 20-REVIEW.md
critical: 1
warning: 5
info: 8
dispositioned: 2026-12-09
---

# Phase 20 review: what happened to each finding

| ID | Severity | Disposition | Where |
|----|----------|-------------|-------|
| CR-01 | critical | fixed: Home's onMove maps shown positions to pins; `PinStore.move(_:toPositionOf:)` moves by identity | HomeView, PinStore; `HomeReviewFixesTests` |
| WR-01 | warning | fixed: a shared slot (FreeCell) fills only the pin for its save's mode; `snapshotTwoFreeCellPins` updated to the new rule | SavedGames; `HomeReviewFixesTests`, `SaveSlotCatalogSnapshotTests` |
| WR-02 | warning | fixed: RootTabView rescans on `.NSCalendarDayChanged`; scene activation already rescans | RootTabView |
| WR-03 | warning | fixed: the envelope writes pins only when present (`encodeIfPresent`); `export` has no default for pins | StatsExportEnvelope, StatsExporter; `HomeReviewFixesTests` |
| WR-04 | warning | fixed: backup pins decode entry by entry (`LossyPin`); a list where no entry decodes still reads as absent, so damage never clears pins | StatsExportEnvelope; `HomeReviewFixesTests`, `malformedPinsDoNotStopStats` |
| WR-05 | warning | fixed: Library's panel is identified by game (`.id(kind)`), so a mode chosen in one game is not carried into another | LibraryView |
| IN-01 | info | open: DEBUG probe state in Release; cosmetic, small | |
| IN-02 | info | open: DEBUG fixture reseeded on RootTabView init; DEBUG only | |
| IN-03 | info | open: stale doc comment in HomeFixtures | |
| IN-04 | info | open: sizes carried verbatim from 1.6 Home; pre-existing | |
| IN-05 | info | UAT 8 decision by delegation. Featured should skip pinned games. Fixed in 20-16. UAT 8 recheck pending. | 667b6ff |
| IN-06 | info | accepted in UAT 7 by delegation. Hide Pinned and Edit while all pins are hidden. Reordering returns with the first visible pin. | |
| IN-07 | info | open: default PinStore in the environment key is unused today | |
| IN-08 | info | open: routeless-save guards cannot fire now that all nine games have routes; harmless | |
