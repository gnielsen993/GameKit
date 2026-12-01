#!/usr/bin/env bash
# Copy the release line's .planning/ onto main, then merge main back into the line.
#
# Why: GSD's execute, verify and phase-complete steps must run on the release line
# (verification digests read the code there), so they write STATE.md, ROADMAP.md
# and phase records on that line. CLAUDE.md 8.18 wants planning documents on main.
# Cherry-picking those commits one by one conflicts, because executor commits mix
# plan checkboxes with code. This copies the whole folder in one docs commit.
#
# Safe because main must already be an ancestor of the line (checked below), so
# the line's .planning/ already contains everything main has.
#
# Usage: scripts/sync-planning-to-main.sh [release-line]   (default: 2.0)
set -euo pipefail

LINE="${1:-2.0}"
cd "$(git rev-parse --show-toplevel)"

if [ -n "$(git status --porcelain)" ]; then
  echo "Working tree is not clean; commit or stash first." >&2
  exit 1
fi

START="$(git branch --show-current)"
git fetch -q origin

# Bring main into the line first so the line holds every planning edit made on main.
git checkout -q "$LINE"
git merge -q --ff-only "origin/$LINE" 2>/dev/null || true
git merge -q --no-edit main

if ! git merge-base --is-ancestor main "$LINE"; then
  echo "main is not an ancestor of $LINE; resolve by hand." >&2
  exit 1
fi

if git diff --quiet main "$LINE" -- .planning; then
  echo ".planning is already identical on main and $LINE."
else
  git checkout -q main
  git merge -q --ff-only origin/main 2>/dev/null || true
  git checkout "$LINE" -- .planning
  git commit -q -m "docs(planning): sync .planning from $LINE"
  git push -q origin main
  git checkout -q "$LINE"
  git merge -q --no-edit main
  echo "Synced .planning from $LINE to main."
fi

git push -q origin "$LINE"
git checkout -q "$START"
