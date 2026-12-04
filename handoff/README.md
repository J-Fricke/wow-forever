# Handoff queue

Briefs written in Claude project threads (cloud, no access to the gaming PC) for a local Claude session (VS Code / CLI) that can read the WoW: Forever folder, including `WTF/` SavedVariables.

## Picking up work (local session)
1. `git pull`, then read every brief in this folder except this README.
2. Each brief has a **Status** line. Take the first `open` one, set it to `in progress (local)`, and commit.
3. Do the work, asking Joshua before pushing to `main` or opening a PR.
4. When done, set **Status** to `done` with a one-line result (PR link or commit) and commit. Delete briefs once Joshua is happy.

## Adding work (cloud thread)
Add `handoff/<short-name>.md` with a `Status: open` line near the top, the goal, context, and first steps. Push it on a branch and merge, or ask Joshua to.
