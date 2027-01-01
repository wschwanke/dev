---
name: new-worktree
description: Create a git worktree with the `wt` CLI. Picks the branch name from the repo's own naming pattern or the Linear issue, bases it on the freshly fetched integration branch, creates it, and reports the path. Use whenever the user asks to "make a worktree", "new worktree", "spin up a worktree for X", "start a branch for WERX-123", "check out that PR / branch in a worktree", or wants new work started somewhere other than the current checkout, even when they don't say "worktree".
---

# New worktree

A worktree is cheap and easy to remove, so create it without asking first. Ask only when you can't tell what the work is.

## 1. Look first

- `git fetch origin`, then `wt list`. If a branch or worktree for this work already exists, don't make a second one: report its path (`wt switch <branch> --no-cd --format json`) and stop.
- `git branch -a --sort=-committerdate | head -30` shows how this repo names branches. Repos differ (`chore/…`, `bug/…`, `feature/aoh-1316-…`, `werx-902-…`), so copy what is there.

## 2. Name the branch

- The user gave an exact name: use it as written.
- The work belongs to a Linear issue: take the branch name from the issue (`gitBranchName` from the Linear tools) and shape it like this repo's other issue branches, for example without a username prefix if they have none.
- No issue: `<type>/<short-topic>`, lowercase with hyphens, two to four words. The type is the kind of work the user named (chore, feat, bug and so on), spelled the way this repo's branches spell it.

## 3. Pick the base

- Default: the integration branch, which is `develop` when `origin/develop` exists and the repo's default branch otherwise. Base on `origin/<base>`, not the local branch. The local copy is often a few commits behind, and bringing it up to date would mean pulling inside a worktree that may hold someone's uncommitted work.
- The user asks for a branch on top of other work ("off my current branch", "stacked on X"): base on that local branch (`--base=@` for the current one), because its unpushed commits are the point. Uncommitted changes there don't come along, so say so if it has any.

## 4. Create it

```bash
wt switch --create <branch> --base origin/<base> --no-cd --format json
```

`--no-cd` because the session's shell can't follow the switch. `--format json` prints a line holding the new worktree's `path`, so there's no need to guess where `wt` put it.

- Branch already exists, locally or only on the remote: drop `--create` and `--base`.
- A pull request: `wt switch pr:<N>` on GitHub. On Azure DevOps, get the branch from `az repos pr show --id <N> --query sourceRefName` and switch to that.
- Let the hooks run. They do the project's setup, such as copying `.env` files. If `wt` asks to approve a project hook, show the user the command instead of passing `--yes`.
- "Path occupied" or a stale directory: look at what is in it and tell the user. `--clobber` deletes it, so use it only once they agree.
- No `wt` on the machine: `git worktree add --no-track -b <branch> <path> origin/<base>`, with `<path>` beside the repo's other worktrees.

## 5. Check and report

- Confirm with `git -C <path> branch --show-current` and `git -C <path> log --oneline -1`.
- Leave the branch unpushed with no upstream. The first push sets it.
- Don't install dependencies, build or start anything unless asked.
- Report in two or three lines: the branch, the absolute path, the base and the commit it starts from, and anything a hook did or failed to do.

The session's working directory has not moved. For work that follows, use the worktree's absolute path (`git -C <path>`, `cd <path> && …`) so no edit lands in the base worktree.
