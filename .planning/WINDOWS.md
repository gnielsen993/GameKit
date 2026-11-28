---
schema_version: 1
open_count: 0
waived_count: 0
fixed_count: 1
total_count: 1
last_updated: 2026-11-28T18:42:53.631Z
---

# Broken Windows Ledger

> Cross-phase defect register. With `workflow.windows_enforce` enabled, `/gsd-ship` blocks while `open_count > 0`.
> Waive with `gsd-tools windows waive <id> "<reason>"` (reason required).
> Mark fixed with `gsd-tools windows fixed <id>`.

| id | phase | kind | file | line | description | status | reason | recorded_at | resolved_at |
|----|-------|------|------|------|-------------|--------|--------|-------------|-------------|
| 1 | 19.1 | deviation | DESIGN.md |  | Plan 19.1-08: the DESIGN.md 10.2 commit (121935c) is on 2.0 only; CLAUDE.md 8.18 and the plan want it on main, then main merged into 2.0 | fixed |  | 2026-11-28T17:52:41.693Z | 2026-11-28T18:42:53.631Z |

````json
[
  {
    "id": 1,
    "kind": "deviation",
    "phase": "19.1",
    "file": "DESIGN.md",
    "line": null,
    "description": "Plan 19.1-08: the DESIGN.md 10.2 commit (121935c) is on 2.0 only; CLAUDE.md 8.18 and the plan want it on main, then main merged into 2.0",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-11-28T17:52:41.693Z",
    "resolved_at": "2026-11-28T18:42:53.631Z",
    "milestone": "v2.0"
  }
]
````
