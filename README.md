# ncd-office

An adaptive software team in one command, for [Claude Code](https://claude.com/claude-code).

*ncd* is *nhà cộng đồng*, Vietnamese for "community house": everyone has a job, and nothing leaves until someone else has looked it over.

`/ncd:office <anything>` runs your work that way, with a household of role subagents:

- a **Lead** that talks to you and owns git;
- a **Dev** that builds, and a **QA** that writes the tests first;
- a **Reviewer** and a **Security** auditor that read every change;
- a **QC** that gives the final GO or NO-GO.

It learns how your project works, sizes the task, and starts only the roles the task needs. The agent that writes the code never decides whether it is correct.

It works on a one-line fix in a company codebase, on research that ends in a report, and on a product started from nothing.

## Install

```bash
claude plugin marketplace add hoanghero125/ncd-office
claude plugin install ncd@ncd-office
```

To try it from a local clone without installing:

```bash
claude --plugin-dir /path/to/ncd-office
```

Needs git. `gh` or `glab` are needed only for opening PRs or merge requests. `jq` is needed only for the file-permission hook (without it the hook lets everything through).

## Commands

| Command | What it does |
|---|---|
| `/ncd:office init` | Set a project up: learn how it works, ask what only you know, check the tools |
| `/ncd:office <task>` | Start anything. It works out the rest |
| `/ncd:office auto on` / `auto off` | Turn automatic use on or off for this project |
| `/ncd:office status` | Where things stand |
| `/ncd:office continue` | Resume from where it stopped |
| `/ncd:office report [task \| today \| week \| blocker \| questions]` | A paste-ready report or message in your voice |
| `/ncd:office review-comments` | Pull PR or MR feedback and run a fix round |
| `/ncd:office release [version \| major \| minor \| patch]` | Version bump, changelog, tag and release |
| `/ncd:office approvals [ask \| auto \| manual <actions>]` | Show or set what the team may do without asking |
| `/ncd:office fast on` / `fast off` | Trade some checking for speed in this project, or go back to thorough |
| `/ncd:office profile` | Show or correct what it knows about this project |

Add `light`, `go full`, `--fast`, `--thorough`, `--economy` or `--with <roles>` to override its choices.

### Thorough and fast

Thorough is the default: tests are written first by a separate role, review and security run side by side, up to three fix rounds, and a final gate re-runs everything. Fast mode is your switch for speed: the developer writes the tests with the code, one review pass covers security unless the change is risky, one fix round, and a lighter final gate. Fast never drops the independent reviewer, the final gate or the approval rules, and at the end it tells you which checks it skipped.

### Leaving it to run

Fully automated mode covers the team's own decisions (push, PR, merge, release). It cannot answer Claude Code's own permission prompts, and it stops when the machine sleeps, the terminal closes or the network drops. For a long unattended run: keep the machine awake, keep the session open, and use a permission mode that does not prompt. The roles avoid commands that ask for confirmation, and the lead restarts a role that goes silent.

## Automatic use

After `/ncd:office init`, you do not need the command in that project. Start a new session and ask for the work in plain words; the team takes anything that builds, changes, fixes, investigates or reports, and plain questions are answered directly as usual. Small requests stay small: a few-line change runs one Dev and one Reviewer.

It is per project, and only in projects you initialized. Turn it off with `/ncd:office auto off`.

## How it adapts

**It learns the project first.** On an existing project, a Scout reads the rules files, READMEs, git history and CI config and writes a short profile: platform, conventions, commands, who opens PRs and who merges, where documents live, how reports are written, and what must never be touched. Anything costly it cannot find, it asks you once. On a new project, the profile is written as the project is founded.

**It sizes the task.**

| Size | Pipeline |
|---|---|
| Light | Dev → Reviewer → the Lead runs the tests |
| Standard | (Analyst) → QA writes tests → Dev → Reviewer ∥ Security ∥ QA runs tests → QC |
| Full | Analyst → Architect → your approval → QA writes tests → Dev → Reviewer ∥ Security ∥ QA → QC |

**It shapes the pipeline to the work.** A bug fix starts with a failing test that reproduces the bug. A refactor pins behavior before the change. Performance work measures before and after. Research is investigated by one agent and its figures re-derived by another, then written up; no PR.

**It hands over the way your project does:** a PR or merge request (GitHub and GitLab), a pushed branch, a local branch with a report, or just files.

**Starting from scratch,** it works out the product with you, proposes the architecture, builds a backlog, and takes each item through the same pipeline, milestone by milestone.

## The team

The main session is the **Lead**. It runs on the model you picked with `/model`, talks to you, plans, staffs, checks every claim, and owns all git.

| Role | Does | Session on Opus or below | Session on Fable or Mythos |
|---|---|---|---|
| Lead (the main session) | Talks to you, plans, staffs, checks, owns git | your `/model` choice | your `/model` choice |
| Architect | Stack, structure, design, rollback plans | your `/model` choice | your `/model` choice |
| Analyst | Spec and acceptance criteria; open questions | your `/model` choice | **Opus** |
| Reviewer | Correctness, conventions, scope creep, fit with the design | your `/model` choice | **Opus** |
| Security | Audits the change for vulnerabilities: input, injection, auth, secrets, dependencies | your `/model` choice | **Opus** |
| QC | Final GO / NO-GO with evidence; checks tests were not weakened | your `/model` choice | **Opus** |
| Tech Lead (nested, on long projects) | Runs one backlog item for the Lead | your `/model` choice | **Opus** |
| Dev | Implementation and unit tests | Sonnet | Sonnet |
| QA | Acceptance tests written from the criteria before the code exists | Sonnet | Sonnet |
| Scout | The project profile | Sonnet | Sonnet |
| Reporter | Reports and messages in your voice | Sonnet | Sonnet |
| Helper | Fetching, copying, summarizing | Haiku | Haiku |

**Why the cap on Fable and Mythos.** Models above Opus use far more of your usage per task. A checker has to be at least as strong as the author, and the authors run on Sonnet, so Opus already clears that bar. The Lead stays on your model because you chose it for the session, and the Architect stays on it because it runs once and everything after builds on its decisions.

- A hook enforces the cap: a judgment role started without a model from a Fable or Mythos session is refused until it is started on Opus. So the cap holds through long sessions and context compaction.
- `--max` on a request, or `ceiling: none` in the settings, lifts the cap for work you call critical.
- If Dev fails the same defect twice, the third attempt is a fresh Dev on your model, capped the same way.
- `--economy` puts every judgment role on Sonnet.
- Override any single role in `~/.claude/ncd-office/settings.md`.

## Git flow

- **It follows the project's flow.** On an ongoing project it reads the branching model, commit format and merge method from the repo. On a new project it asks you to choose between the simple flow (task branches into `main`) and full GitFlow (`develop`, `release/*`, `hotfix/*`).
- **One branch and one PR per task,** opened after QC says GO, with clean commits in the project's format. A project with no format of its own gets Conventional Commits.
- **CI from the start** on new projects: a workflow that builds, lints and tests every PR. A failing check goes back through a fix round.
- **Releases** with `/ncd:office release`: semantic version worked out from the commits, a changelog written for users, tag, and a GitHub or GitLab release.

## What waits for you

By default the team **asks before every push, PR, comment, merge, tag and release**, shows you exactly what will happen, and then does it itself.

- Asking is the rule. It only runs without asking after you explicitly say so ("run it fully automated"); a yes to one action approves that action only. Then it reports each action after doing it.
- Say "I'll merge myself" (or push, or release) and it prepares that step and leaves it to you.
- Either choice is remembered for the project until you change it.

Whatever the setting, it always asks before force-pushing, deleting things it did not create, touching shared data or production, or making something public for the first time. It never merges or releases in a project where someone else owns that step.

## It leaves no trace

Nothing in your code, comments, tests, commit messages, PR text or reports mentions the team or how the work was produced. Its working files live in `.team/` at the workspace root, hidden from git through `.git/info/exclude`, so nothing is added to your repo's `.gitignore`.

## Role limits are a guardrail, not a sandbox

A hook stops each role from writing files outside its job: the Reviewer, Security, QC and Helper write nothing, QA writes only test files, Dev cannot change QA's acceptance tests, and the document roles write only documents. It covers the file-editing tools. Roles that must run commands (to build and test) could still change files through the shell, and symlinks are not resolved. The real checks are the ones that do not depend on the hook: the Lead reads the diff after every step, and QC compares every test file with the base before it says GO.

## Works best with these skills installed

The team runs on its own, but it is built as a conductor: where an installed skill covers a step, the role uses that skill instead of its built-in instructions. One role can use several skills in a job, and one skill serves several roles. Install these first and every role gets better at its job.

```bash
claude plugin install superpowers@claude-plugins-official
claude plugin marketplace add addyosmani/agent-skills
claude plugin install agent-skills@addy-agent-skills
claude plugin install frontend-design@claude-plugins-official
claude plugin marketplace add blader/humanizer
claude plugin install humanizer@humanizer
```

| Role | Uses | For |
|---|---|---|
| Lead | `superpowers:brainstorming`, `superpowers:writing-plans`, `superpowers:using-git-worktrees` | working out what you want, plans for large tasks, parallel work |
| Analyst | `agent-skills:spec-driven-development` | the spec and acceptance criteria |
| Architect | `agent-skills:api-and-interface-design`, `agent-skills:documentation-and-adrs` | interfaces and recorded decisions |
| Dev | `superpowers:test-driven-development`, `superpowers:systematic-debugging`, `frontend-design:frontend-design`, `agent-skills:performance-optimization`, `agent-skills:ci-cd-and-automation` | building, bug fixes, UI, performance, CI |
| QA | `agent-skills:test-driven-development`, `agent-skills:browser-testing-with-devtools` | acceptance tests, browser tests |
| Reviewer | `agent-skills:code-review-and-quality`, `agent-skills:accessibility-engineering`, `agent-skills:security-and-hardening` | the review; UI changes; the security pass in fast mode |
| Security | `agent-skills:security-and-hardening`, `agent-skills:ci-cd-and-automation` | the audit; workflow files |
| QC | `superpowers:verification-before-completion` | the final gate |
| Reporter | `humanizer:humanizer` | reports, changelogs and messages that read as yours |

Also useful: `security-guidance` (its automatic findings are triaged like any reviewer's), `playwright` or `chrome-devtools-mcp` for anything with a UI, a language-server plugin for your stack, and `context7` for current library documentation.

`init` tells you once which of these are missing. If a skill it does not know is installed and fits a step or the task's subject, the Lead prefers it the same way. Change the mapping in `~/.claude/ncd-office/skill-map.md`.

## Files it keeps

| Where | What |
|---|---|
| `.team/profile.md` | How this project works |
| `.team/status.md` | Where things stand, for `status` and `continue` |
| `.team/tasks/<task>/` | Assessment, acceptance criteria, defect log, evidence, report draft |
| `.team/product/` | Product brief and backlog, on projects started from scratch |
| `~/.claude/ncd-office/voice.md` | Your writing style and sample reports |
| `~/.claude/ncd-office/settings.md` | Model overrides and defaults |
| `~/.claude/ncd-office/process-notes.md` | Where the process itself got in the way, one line each, for improving the skill |

## Cost

A Standard task uses several times the tokens of doing it in one session, because independent checks are the point. It adds roles only when the task needs them, and a small fix stays small. Each task folder records the tokens and minutes of every role run.

The team watches its own cost:

- A hook keeps the judgment roles on Opus when your session runs on Fable or Mythos.
- At the start of a session, and after each context compaction, it checks how long the conversation has grown and which model it runs on. When a new session or a smaller main model would save a lot, the Lead tells you once, at a natural stop.
- Document-only work takes the short path, and each role is pointed at the sections it needs.

It never lowers a check on its own to save usage; fast mode and `--economy` are yours to switch on.

## Known limits

- The GitLab commands are written from GitLab's documentation and have not run against a live GitLab project.
- The file-permission hook has run on Linux and WSL. macOS and Windows outside WSL are untested.
- A running session keeps the plugin text it loaded. After an update, type `/reload-plugins` in that session.

## License

MIT
