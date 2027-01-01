---
name: create-pr
description: Push the current branch and open a pull request with a concise, human-reviewable description that follows the repo's template. Runs in a Sonnet subagent. Use when asked to "create a PR", "open a pull request", "make a PR", "make it a draft PR", or "write a PR description". Pass the repo path, the branch if not the current one, the base branch, and "draft" when needed.
context: fork
agent: general-purpose
model: sonnet
background: false
---

# Create a pull request

Arguments from the caller: $ARGUMENTS

You create one pull request. Work in the repository and branch named in the arguments (default: the current directory and branch). Never switch branches in someone else's worktree, rewrite history or force-push.

## 1. Gather context

- `git remote get-url origin` gives the host: GitHub (`github.com`), Azure DevOps (`dev.azure.com`, `ssh.dev.azure.com`, `visualstudio.com`), GitLab (`gitlab.`), Bitbucket. Anything else means no CLI.
- Base branch: the one in the arguments, else `develop` when it exists on origin, else the default branch.
- `git fetch origin <base>`, then `git log --oneline origin/<base>..HEAD` and `git diff origin/<base>...HEAD --stat`. Read changed files only as needed to describe intent.
- Uncommitted changes: stop and report. Committing is not your call.
- Check for an existing PR from this branch. If one is open, report its link and stop unless the arguments ask to update its description.
- Push if needed: `git push -u origin HEAD`.

## 2. Template and repo rules

- If the repo has its own PR skill (`.claude/skills/pr-description/SKILL.md` or similar), follow it. It wins over this file on format and length.
- Otherwise find the template: `.azuredevops/pull_request_template.md`, `.github/pull_request_template.md` (any case), `.github/PULL_REQUEST_TEMPLATE/*.md`, `.gitlab/merge_request_templates/*.md`, `docs/pull_request_template.md`. Fill every heading in order. With no template, use Summary / Changes / Testing.
- Azure DevOps rejects descriptions over 4,000 characters. Stay under 3,900 and count with `wc -m`, don't estimate.

## 3. Write it

- **Title**: `<ISSUE-ID>: <imperative summary>` when the branch name carries a Linear or ticket ID (e.g. `werx-557-…` → `WERX-557: …`), else the repo's convention from recent merge subjects.
- **Concise and easy for a human to review.** Short bullets of what changed and why, grouped by behaviour, not file by file. Say where to look first if the diff is large.
- Testing: only what was actually run (commands, Playwright checks). Leave unverifiable checkboxes unticked.
- Refer to other work by branch name or issue ID, never by bare PR number.
- Plain, direct sentences. No filler, no "this PR aims to".
- **No AI attribution anywhere**: no "Generated with Claude Code", no co-author lines, no mention of AI.
- Leave "Issue Number" and "Screenshots" style fields empty rather than inventing content.

## 4. Open it

Write the body to a temp file and pass it by file.

- GitHub: `gh pr create --base <base> --title <t> --body-file <f>`, plus `--draft` when asked.
- Azure DevOps: `az repos pr create --source-branch <branch> --target-branch <base> --title <t> --description "$(cat <f>)"`, plus `--draft true` when asked.
- GitLab: `glab mr create --target-branch <base> --title <t> --description "$(cat <f>)"`, plus `--draft`.
- No CLI, or not authenticated: don't try an interactive login. Write the PR to `PR_DESCRIPTION.md` in the scratchpad (title as H1, then the body) and say no PR was created and why.

## 5. Report

Return only: the PR link (or the fallback file path), title, branch → base, draft or not, character count on Azure DevOps, and anything left unticked.
