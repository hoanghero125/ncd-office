# The project profile

The profile is why the team fits different projects. Read it at the start of every run. It overrides this skill's defaults.

## Finding the workspace root

The root is where `.team/` lives.

1. If a `.team/` folder exists in the current folder or any parent, that parent is the root.
2. Otherwise, if the current folder is inside a git repo, the root is the repo's main checkout: `dirname "$(git rev-parse --path-format=absolute --git-common-dir)"`. This way every worktree of the repo shares one `.team/`.
3. Otherwise, if a folder one or two levels below has a `.team/` and the work belongs to that project, that folder is the root: the session was opened above it. Work with its absolute path.
4. Otherwise the root is the current folder. This covers a workspace folder that holds several repos side by side, and work with no repo at all.

When you create `.team/` inside a git repo, hide it locally: add the line `.team/` to `<repo>/.git/info/exclude` (never to `.gitignore`, which is a committed file). A workspace folder that is not itself a repo needs nothing.

## Layout

```
.team/profile.md          this project's profile
.team/status.md           what is active and what comes next (see reporting.md)
.team/log.md              what is finished, newest first; nobody reads it unless asked
.team/locked-tests.txt    acceptance tests Dev may not change (see quality-loop.md)
.team/test-paths.txt      optional: extra globs that count as test files for QA
.team/product/            brief, backlog, ui-direction.md
.team/tasks/<task>/       one folder per task (see briefs.md)
```

Documents that belong to the project (specs, designs, reports) go where the profile's "Documents" field says, not into `.team/`.

## Template

```markdown
# Project profile

Updated: <date>
Auto: on
Pace: thorough          # thorough | fast (see pipelines.md, "Pace")

## Shape
<one repo | workspace of repos: list each with its path and purpose | no repo>

## Platform
<GitHub | GitLab | other host (git only) | none>  Remote(s): <urls>

## Owner's role and handover
<who opens PRs/MRs, who merges, who decides merge order; solo?>
Delivery mode: <pr | pushed-branch | local-branch-and-report | files-only>

## People
<one line each: name, role, what they decide, how to address them (Vietnamese and some other languages need this), where to reach them. "none" when solo>

## Trackers
<where progress is recorded and must be kept current at each merge: issues, a board, a changelog, a chat channel; the rules for each. "none">

## Source of truth
<tickets / design documents / spec folder / the owner's words; where they are>
When unsure: <ask every time | assume and note it>

## Git flow
Flow: <simple | gitflow>   Base branch: <main | develop>   Release branch: <main>
Branch: <pattern>
Commits: <conventional | the project's format, with one real example>
Merge method: <squash | merge | rebase>   Who merges: <owner's side | someone else: who>
Version file: <path>   CI: <workflow path | none>

## Approvals
Mode: ask
Manual: none
Standing approvals: <none | a one-time approval given in advance, with its exact conditions; mark it USED with the date when it is used>

## Conventions
PR/MR: <template or rules>
Definition of Done: <list>
Build: `<cmd>`  Test: `<cmd>`  Lint: `<cmd>`  Run: `<cmd>`
Fast check: `<the quick command for iterating: unit tests, lint, type check, without the slow suites; or "same as Test">`
Look at it: `<the command that serves the product, and the one fixed address the owner opens>`   Reference for the look: <products named by the owner>
Versions: <the language and tool versions CI installs, and the ones here when they differ>
Risk: <the parts of this project that are always high risk (paths or features), and anything the owner wants treated as low>
Security: by scan          # by scan | always (see pipelines.md, "Security")
Test baseline: <known failures or skips, so they are not reported as regressions>

## Documents
<where specs, designs and reports live; naming; language>

## Reporting
Reader: <who>  Language: <…>  Length and layout: <…>
Message style: <…>
Rules file: <path, if the project has its own reporting rules>

## Hard limits
<never touch, never mention, read-only environments, approvals required>

## Git identity
<expected author name and email for this project>

## Lessons
<added by retrospectives: one line each>
```

The `Auto:` line must start at the beginning of its own line. `Auto: on` makes new sessions in this project hand work to the team without the command; `Auto: off` means only when asked.

## Init

`/ncd:office init` sets a project up once. It is also what runs when a task arrives in a project that has no profile.

1. **Find the root** (above). If `.team/profile.md` already exists, show it, ask whether to re-scan, and stop there unless the owner says yes.
2. **Look at what is here.**
   - Code, repos or documents exist: this is an ongoing project. Go on with step 3.
   - The folder is empty or has no project: ask the owner what they are starting. If it is a product or a codebase, switch to `project-mode.md`; the profile is written there once the stack is decided. If it is something small, write a minimal profile from their answers.
3. **Create `.team/`** and hide it from git as described above. In a workspace of several repos, the workspace folder is the root; check that no repo would pick `.team/` up.
4. **Learn the project:** run the onboarding steps below (Scout, check, ask).
5. **Ask what only the owner knows,** one question at a time through the question dialog, each with options (SKILL.md, "Asking and approvals"), skipping anything the Scout found:
   - Approvals, always asked, as its own question: (1) ask before every push, PR, merge and release, then do it (recommended); (2) fully automated: do them without asking and report after; (3) ask, but the owner does some of them by hand (then ask which). Whatever they pick goes into the profile's Approvals section.
   - Pace, as its own question: (1) thorough: the checks each change's risk asks for (recommended); (2) fast: each change is checked one level lighter (`pipelines.md`, "Pace"). It goes on the profile's `Pace:` line and can be changed at any time with `/ncd:office fast on|off`.
   - How work is handed over here: PR or MR, pushed branch, local branch plus a report, or just files. Who merges.
   - The git flow, when the repo's history does not show it: the simple flow or full GitFlow (`git-flow.md`, "Choosing the flow"). On a new project, always ask.
   - Whether the project's tools honor git's ignore rules: run the lint and test commands once after `.team/` exists. If a tool reports files under `.team/`, tell the owner and suggest the tool's own git-ignore setting. Never add `.team` to a tracked config file.
   - Who else is involved, and where progress has to be recorded, when the Scout found signs of either (issues, a board, several authors).
   - When the Scout found sign-in, payments, personal data or uploads: whether every ordinary change should get a security audit too (`Security: always`), or only those the scan picks out (recommended). Write the parts it found into "Risk" either way.
   - Anything the team must never touch or mention.
   - Whether reports are wanted after tasks, for whom, and in what language.
   - Automatic use: should new sessions in this project give work to the team without the command? Default is on.
6. **Check the tools** the profile needs and name any that are missing: `git`; `jq` (for the file-permission hook); `gh` or `glab` when the delivery mode is `pr`; the project's build and test commands (the Scout ran them once). Then the recommended plugins (`models-and-skills.md`, "Recommended plugins"): name the missing ones once, with their install lines. If the session's context window is large and the project is long, mention `/autocompact 200k` once: it keeps every turn cheaper.
7. **Voice.** If reports are wanted and `~/.claude/ncd-office/voice.md` does not exist, offer to create it from two or three reports or messages the owner pastes (`reporting.md`).
8. **Write `.team/status.md`** with an empty Active section, and finish the profile with the owner's answers and `Auto: on` or `Auto: off`.
9. **Tell the owner,** in a short list: what the team will follow in this project, what is still unknown, that every one of these choices can be changed at any time (by saying so, or with `/ncd:office profile` and `/ncd:office approvals`), and how to use it from now on (with Auto on: just ask for the work in a new session; otherwise `/ncd:office <task>`). If a task was waiting, start it now.

## Onboarding an existing project

1. Brief `ncd:scout` to write the profile (brief template in `briefs.md`). If the task also needs a spec, `ncd:analyst` may run in parallel.
2. Read the profile it wrote. Check two or three of its facts against the project yourself.
3. For each `UNKNOWN` field: if a wrong guess would be costly, ask the owner. Ask at most a handful of questions, one at a time through the question dialog, each with the options the Scout saw. These are always worth asking when unknown: delivery mode, who owns PRs and merges, hard limits, git identity.
4. Leave cheap unknowns as the safest default and note them as assumptions in the profile.
5. Tell the owner in three or four lines what the team will follow here, so a wrong reading is caught early.

## Safest defaults (no profile, or a field is unknown)

- Delivery mode: `local-branch-and-report`. Nothing is pushed.
- Approvals: `Mode: ask`, `Manual: none`.
- When unsure: ask.
- Branch: `<type>/<short-slug>` from the current branch. Commits: follow the style of the last ten commits; Conventional Commits if there is no clear style.
- No new dependencies, no changes outside the task's files, no touching anything outside the machine.

## Keeping it current

- The owner can correct any field at any time with `/ncd:office profile`.
- When a run shows the profile is wrong or missing something (a command that no longer works, a rule the owner states), fix the profile in the same run.
- Retrospectives add lessons (see `project-mode.md`). Keep the file short: a lesson that has become a convention moves into its field.
