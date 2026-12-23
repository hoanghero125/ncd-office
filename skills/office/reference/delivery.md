# Git and delivery

You own all git. Roles never branch, push or open PRs. A role commits only when its brief says so; a nested Tech Lead makes `wip:` commits on its item's branch. This file covers one task's branch, commits and handover. The project's flow, the approval setting, CI, merging and releases are in `git-flow.md`.

## Before the work

1. **Identity.** Compare `git config user.name` and `user.email` in the repo with the profile's "Git identity". If they differ, stop and ask. Never change the config yourself.
2. **Clean tree.** `git status --short`. Uncommitted changes in tracked files: in `Mode: auto`, work in a new worktree (`git worktree add ../<repo>-wt1 -b <branch>`) and say so; in `Mode: ask`, ask. Untracked files never stop you, and are never staged.
3. **Branch.** Name it per the profile's git flow, from its base branch (`main` in the simple flow, `develop` in GitFlow). Without a profile: `<type>/<short-slug>` from the current branch.
4. **Several repos.** One task may touch more than one repo in a workspace. Each repo gets its own branch with the same name, its own checks and its own handover.

## During the work

- Make local checkpoint commits after tests are written and after each round. Message them plainly (`wip: tests`, `wip: round 1`); they will be rewritten.
- Never commit `.team/`. It is excluded locally; if `git status` ever shows it, fix the exclude before committing anything.
- Stage by path: only the files this task created or changed. Never `git add -A` or `git add .`; other files in the tree belong to the owner.
- Before every commit, look at the staged list. Nothing that looks like a secret or a local setting goes in (`.env`, key and certificate files, credentials, machine-specific config). If the task seems to need one committed, stop and ask.

## After the last gate

1. **Final commits.** If the branch has never been pushed, replace the checkpoints with commits in the project's format: `git reset --soft <base>` and commit again, as one commit or a few logical ones (when the base was merged into the branch meanwhile, reset to the updated base, and check the tree is unchanged afterwards). If it has been pushed (a fix round after a PR was opened, review comments), do not rewrite it: add new commits on top in the project's format. Follow the profile's commit rules exactly, including attribution rules (the owner's and the project's rules on co-author or tool trailers come first; where they say nothing, your normal default applies; "leave no trace" is about the team and its process, in either case); a project with no format of its own gets Conventional Commits (`git-flow.md`, "Commits"). Write messages about the change and its reason, never about how it was produced.
2. **Leak check.** `git log <base>..HEAD` and `git diff <base>...HEAD`: no mention of the team, agents, briefs, `.team/`, or private paths from the profile.
3. **Nothing changed since the last check?** `git diff <last checked commit> HEAD` is empty: do not run the suite again. Otherwise run the full check once, with linters and type checkers from clean (no cache), as CI does.
4. **Hand over** per the delivery mode below.
5. **After the merge:** update every tracker the profile lists (issues closed or commented, cards moved, links both ways), refresh the address the owner looks at, and tell them. "Is the board up to date?" should never need asking.
6. **Clean up:** remove a worktree only when no role that started in it is still alive; a role whose folder is gone can no longer write anywhere. Work from the repository root with `git -C`.

## Delivery modes

| Mode | What you do | Outward actions |
|---|---|---|
| `files-only` | Leave the result in the working tree or the documents folder. Report where | None |
| `local-branch-and-report` | Leave the branch local. Give the owner the branch name, the commits, and the report draft | None |
| `pushed-branch` | Push the branch. Report the branch name | push |
| `pr` | Push, open the PR or MR, watch the checks, and merge it when the project's side owns merges | push, pr, merge |

Each outward action follows the profile's approval setting (`git-flow.md`, "Approvals"): in `ask` mode show exactly what will leave the machine (branch, commits, PR title and body) and wait for a yes, then do it; in `auto` mode do it and report; an action marked manual is prepared for the owner to do. Merging rules and commands are in `git-flow.md`. Never approve a PR, and never merge where the profile says someone else owns merges.

## PR and MR text

Use the project's template if it has one. Otherwise:

```markdown
<title in the project's commit style>

## What and why
<two or three sentences>

## How it was verified
<AC → test or check, one line each>

## How to test
<commands or steps>

## Open questions
<if any>
```

No mention of the team or of how the work was produced.

## GitHub (`gh`)

```bash
git push -u origin <branch>
gh pr create --base <base> --title "<title>" --body-file <file>      # add --draft when someone else reviews and merges
gh pr ready <n>                                            # a draft must be marked ready before it can merge
gh pr view <n> --json title,state,reviewDecision,url
gh pr view <n> --comments                                  # conversation comments
gh api repos/{owner}/{repo}/pulls/<n>/comments             # inline review comments, with path and line
gh pr checks <n>                                           # CI status
```

## GitLab (`glab`)

```bash
git push -u origin <branch>
glab mr create --target-branch <base> --title "<title>" --description-file <file> --yes   # add --draft when someone else reviews and merges
glab mr update <n> --ready                                 # a draft must be marked ready before it can merge
glab mr view <n> --comments
glab api "projects/:id/merge_requests/<n>/discussions"     # inline discussions, with path and line
glab ci status --branch <branch>
```

**Creating the remote repo** (a `create-remote` action; making it public always asks):

```bash
gh repo create <name> --private --source . --remote origin      # or --public
glab repo create <name> --private                                # then: git remote add origin <url>
```

Check sign-in first (`gh auth status` / `glab auth status`). If the CLI is missing or not signed in, tell the owner the command to run and stop there. On any other platform, use `pushed-branch` or `local-branch-and-report`, and give the owner the PR text to paste.

## Review comments

For `/ncd:office review-comments`:

1. Find the PR or MR for the current branch (`gh pr view` / `glab mr view`).
2. Have `ncd:helper` fetch the comments and return them as defect entries (`quality-loop.md` format, raised by `pr-comment`), keeping author, file and line.
3. Triage them yourself. A comment that is a question or a matter of taste is not a defect: list it for the owner with a suggested reply.
4. Judge the risk of what the comments ask for. Low: edit and look. Medium: Dev fixes, you verify. High: whoever raised or owns the point re-checks it, and QC runs only when product code changed.
5. Show the owner the new commits and the suggested replies. Push per the approval setting. Posting a reply is a `pr` action: in `ask` mode, show the reply text and wait for a yes.
