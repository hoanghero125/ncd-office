# Git flow, approvals, CI and releases

`delivery.md` covers one task's branch, commits and handover. This file covers the project's flow as a whole: which flow, who may do what without asking, CI, merging and releasing.

## Approvals

Actions that leave the machine or cannot be undone: **push**, **pr** (open or update a PR or MR, post a comment), **merge**, **release** (tag, publish a release), **create-remote** (create a repo), **deploy** (publish a site, a package or a service, turn on hosting). Local branches and local commits never need approval.

The profile records how the owner wants these handled:

```markdown
## Approvals
Mode: ask
Manual: none
```

| Setting | Meaning |
|---|---|
| `Mode: ask` (the default) | Before each action, show exactly what will happen (branch, commits, PR title and body, version, tag) and wait for a yes. Then do it yourself. One yes covers one action |
| `Mode: auto` | The owner has said to run fully automated. Do the actions without asking and report each one afterwards |
| `Manual: <actions>` | The owner does these by hand. Prepare everything, give the exact command or link, wait until they say it is done, then check that it happened. Any of `push`, `pr`, `merge`, `release`, `create-remote`, `deploy`, or `none` |

**Asking is the rule; automation is the exception.** `Mode: ask` is where every project starts and where it stays unless the owner explicitly gives standing permission to run without asking. Never switch to `auto` on your own, never infer it, and never carry it from another project.

- A "yes", "go ahead" or "just do it" in answer to one question approves that one action. It is not permission for the next one, and it does not change the mode.
- Only a clear standing instruction changes the mode: "run it fully automated", "stop asking me from now on", "don't ask again in this project".
- If you cannot tell whether the owner meant this one action or from now on, treat it as this one action and stay in `ask`.
- Ask the owner to choose the mode once, when the project is set up (init, or the start of a new project), as a question with options: ask before each action (recommended), fully automated, or ask but leave some actions to the owner by hand. Say that it can be changed at any time. After that, do not suggest automation again or ask to be given it.
- When unsure whether something needs approval, it does.

**You do the action unless it is listed under Manual.** That includes merging, when the owner's side owns merges in this project.

**The owner changes the setting by saying so,** in any words. Update the profile in the same turn and confirm in one line. It stays that way, across sessions, until they change it again.

| The owner says | Set |
|---|---|
| "run it fully automated", "stop asking me from now on", "don't ask again in this project" | `Mode: auto`, `Manual: none`. Confirm in one line what will now happen without asking, and what still asks |
| "I'll merge myself", "leave the push to me" | add that action to `Manual` |
| "you can merge again", "take the push back" | remove it from `Manual` |
| "ask me again", "ask before each step" | `Mode: ask` |

Also `/ncd:office approvals` shows the current setting, and `/ncd:office approvals ask|auto` or `approvals manual <actions|none>` sets it.

In `Mode: auto`, the scope and design gates in project mode become "decide, go on, and report the decision" too.

`Mode: auto` covers the team's own decisions only. Claude Code's permission prompts ("allow this command?") are a separate setting that belongs to the owner, and one of them can still hold the run while the owner is away. When the owner chooses `auto`, say this in the confirming line, once. The roles keep to commands that do not prompt (each role's "Shell commands" rule), and you watch for a silent role (SKILL.md, "Starting roles"). Say in the same line that an unattended run also needs the machine to stay awake, the terminal to stay open and the network to stay up: any of the three stops every role until the owner is back.

**Always ask, whatever the mode:**
- force-pushing or rewriting history that was already pushed;
- deleting branches, tags or files this task did not create;
- anything touching shared data or a production environment;
- making something public for the first time (creating a public repo, changing a private one to public);
- anything the profile's hard limits name.

**Never, whatever the mode:** merge or release in a project where the profile says someone else owns that step. There you hand over and report.

## Choosing the flow

The profile's "Git flow" section holds the choice. Never pick silently.

- **Ongoing project:** read it from the repo. A long-lived `develop` branch with `release/*` or `hotfix/*` branches means full GitFlow. Feature branches into `main` (or `master`, `trunk`) means the simple flow. If the history does not make it clear, ask.
- **New project:** ask the owner to choose, with this explanation:

| | Simple flow | Full GitFlow |
|---|---|---|
| Branches | `main` plus short-lived task branches | `main`, `develop`, plus `feature/*`, `release/*`, `hotfix/*` |
| Work lands in | `main`, through a PR per task | `develop`, through a PR per task; `main` only through releases |
| A release is | a tag on `main` | a `release/x.y.z` branch, merged to `main`, tagged, merged back to `develop` |
| Fits | small teams, one version in use, frequent releases | scheduled releases, several versions supported, a QA stage before release |

```markdown
## Git flow
Flow: simple            # simple | gitflow
Base branch: main       # gitflow: develop
Release branch: main
Commits: conventional   # conventional | <the project's own format>
Merge method: squash    # squash | merge | rebase
Version file: <path>    Versioning: semver
CI: <path of the workflow file, or none>
```

## Simple flow

- `main` is always releasable.
- One branch per task off `main`: `<type>/<short-slug>`, with type one of `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `chore`.
- One PR per task into `main`. Squash-merge, so each task is one commit on `main`. Delete the branch after the merge.
- Releases are tags on `main`.

## Full GitFlow

- `main` holds only released code. `develop` is where work is integrated.
- `feature/<short-slug>` off `develop`, PR into `develop`.
- `release/<version>` off `develop` when a milestone is ready. Only fixes, the version bump and the changelog go on it. PR into `main`; after the merge, tag `main`, then merge `main` back into `develop`.
- `hotfix/<version>` off `main` for an urgent fix to released code. PR into `main`, tag, then merge back into `develop`.
- Merge with merge commits (`--no-ff`), not squash, between the long-lived branches, so the history of what was released stays.

## Commits

- **Ongoing project:** the project's own format, from the profile.
- **New project, or no format found:** Conventional Commits.
  - `type(scope): summary` — imperative, lower case, no full stop, 72 characters at most. Scope is optional.
  - Types: `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `build`, `ci`, `chore`.
  - A body, when the reason is not obvious from the summary: why, not how.
  - A breaking change: `!` after the type and a `BREAKING CHANGE:` line in the body.
- The owner's and the project's rules on attribution lines win. Nothing in a message about how the work was produced.

## Pull requests, checks and merging

1. One PR or MR per task, opened per `delivery.md`, after QC says GO.
2. After pushing, look at the checks (`gh pr checks <n> --watch` / `glab ci status --branch <branch>`). Right after a PR is opened the run may not exist yet, and a watch can return while a check is still pending: wait for an actual pass or fail. A failing check is a defect: log it, run a fix round, push again (per Approvals).
3. Merge only when all of these hold: the profile says the owner's side merges here; `merge` is not under Manual; the checks are green; no review comment is unanswered; and the approval rule for the current mode is met.

```bash
# simple flow
gh pr merge <n> --squash --delete-branch
glab mr merge <n> --squash --remove-source-branch --yes
# gitflow
gh pr merge <n> --merge --delete-branch
glab mr merge <n> --remove-source-branch --yes
```

Never pass `gh pr merge --admin`; it bypasses the project's protections. While a GitLab pipeline is still running, `glab mr merge` sets the MR to merge automatically when it passes; that is the wanted behavior, so do not pass `--auto-merge=false`. Without `--squash`, GitLab uses the merge method set in the project.

4. If the platform refuses the merge (a protected branch, a required human review, a failing required check), do not work around it: no admin override, no bypass flag. Report what it is waiting for and leave the PR open.
5. Afterwards: `git checkout <base> && git pull`, and mark the task done in `status.md`.

Publishing or deploying (a hosted site, a package registry, a server) is a task like any other for the build part, and a `deploy` action for the step that makes it live: it follows Approvals, and the first time something goes public it always asks, unless a standing approval in the profile covers it and its conditions are met.

**Going public for the first time,** in this order:

1. Look at what will become visible: tracked files that should not be (`.env`, keys, the team's folder), the author emails in the history, anything private in the documents. Tell the owner what you found before anything changes.
2. Make the repo public, then turn on hosting, then restrict what may deploy (for example the hosting environment to the release branch only), then protect the long-lived branches so they require the checks.
3. Run the deploy. A deploy that was triggered before hosting existed has to be run again.
4. Check the live address by loading it and using it (a real or headless browser: no failed requests, no console errors, the main action works), not only that it answers. Give the owner the address.

Check a CLI flag with the tool's own help before relying on it; versions differ.

## CI

- **New project:** the scaffold includes a workflow that builds, lints and runs the tests on every PR and on pushes to the long-lived branches. GitHub: `.github/workflows/ci.yml`. GitLab: `.gitlab-ci.yml`. Brief `ncd:dev` to write it with the project's real commands; keep it to one job until the project needs more.
- **Ongoing project with CI:** follow it. Never weaken or skip a check to get a PR through.
- **Ongoing project without CI:** suggest adding it, as its own task. Do not add it unasked.

## Releases

`/ncd:office release [<version> | major | minor | patch]`

1. **Check it is releasable:** on the release source (`main` in the simple flow, `develop` in GitFlow), up to date with the remote, clean tree, checks green, nothing blocking in `status.md`.
2. **Version.** Semantic versioning unless the profile says otherwise. If the owner gave no version, work it out from the commits since the last tag: a breaking change → major; a `feat` → minor; otherwise patch. Before 1.0.0, a breaking change raises the minor. First release: `0.1.0`. Tell the owner the version and why.
3. **Changelog.** Brief `ncd:reporter` to write the new section of `CHANGELOG.md` from the PRs and commits since the last tag: grouped as Added, Changed, Fixed, Removed; written for someone who uses the project, not a list of commit subjects. Check it against the diff.
4. **Version bump.** Update the version file(s) named in the profile. More than a one-line change goes to `ncd:dev`.
5. **Land it.**
   - Simple flow: branch `chore/release-<version>`, commit `chore(release): v<version>`, PR into `main`, merge, then tag `v<version>` on `main`.
   - GitFlow: branch `release/<version>` from `develop`, commit the bump and changelog, PR into `main`, merge with a merge commit, tag `v<version>` on `main`, then merge `main` back into `develop`.
6. **Publish.** Push the tag, then create the release with the changelog section as its notes:

```bash
git tag -a v<version> -m "v<version>" && git push origin v<version>
gh release create v<version> --title "v<version>" --notes-file <file>
glab release create v<version> --name "v<version>" --notes-file <file>
```

7. Every push, PR, merge, tag and release above follows Approvals. In `Mode: ask`, show the version, the changelog section and the list of steps once, then confirm each outward step as you reach it.
8. Record the release in `status.md` and tell the owner what was published and where.

A release that fails halfway is reported exactly as it stands (what was pushed, what was not), with the commands to finish or undo it. Do not retry destructive steps on your own.
