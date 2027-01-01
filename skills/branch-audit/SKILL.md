---
name: branch-audit
description: Report which local branches and worktrees are merged, pushed, have a PR, or have a Linear issue, then clean up only what the user approves. Use for "which worktrees aren't merged", "what has a PR", "clean up merged worktrees/branches", "make PRs for completed branches", "what hasn't been merged into main/develop".
---

# Branch audit

## 1. Find the base and the worktrees

- Base branch: the repo's integration branch (`develop` when it exists, else the default branch from `git remote show origin`). Use the one the user names if they name one.
- `git fetch --prune origin` first so merged state is current.
- Worktrees: `wt list` (fall back to `git worktree list`). Also list local branches with no worktree, and folders in the repo root that are not worktrees (scratch folders).

## 2. Collect, per branch

- Merged into base: `git merge-base --is-ancestor <branch> origin/<base>`. A squash-merged branch won't show as an ancestor, so also check whether its PR is merged.
- Pushed: upstream exists and `git rev-list --count @{u}..<branch>` is 0.
- Uncommitted changes in its worktree (`git -C <wt> status --short`).
- PR: use the host CLI. GitHub: `gh pr list --state all --head <branch> --json number,state,isDraft,url`. Azure DevOps: `az repos pr list --source-branch <branch> --status all`.
- Linear issue: the issue ID in the branch name (e.g. `werx-557-…`, `feature/aoh-1316-…`). Look up its state with the Linear tools when the user asks about issues.

## 3. Report

One table, sorted so actionable rows come first. Columns: branch, merged, pushed, dirty, PR (state + link), issue, suggested action. Refer to branches by **name**, never by PR number alone. No prose beyond a one-line summary.

Suggested actions: `remove` (merged, clean), `push`, `open PR`, `keep` (work in progress), `ask` (dirty or unclear).

## 4. Act only on approval

- Never delete, close, push or open anything until the user approves the specific rows.
- Remove worktrees with `wt remove <branch>`. Never remove a worktree with uncommitted changes or unpushed commits without asking about that branch by name.
- Skip branches the user excludes (e.g. "except the connectors branches").
- To open PRs for several branches, use the `create-pr` skill once per branch.
- Report what you did per branch, by name.
