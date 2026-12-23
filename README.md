# ncd-office

An adaptive software team in one command, for [Claude Code](https://claude.com/claude-code).

*ncd* is *nhà cộng đồng*, Vietnamese for "community house": everyone has a job, and nothing leaves until someone else has looked it over.

`/ncd:office <anything>` runs your work that way, with a household of role subagents:

- a **Lead** that talks to you and owns git;
- a **Dev** that builds, and a **QA** that writes the tests first where a mistake is costly;
- a **Reviewer** and a **Security** auditor that read the change;
- a **Designer** that uses the product and says what you would send back;
- a **QC** that gives the final GO or NO-GO.

It learns how your project works and checks each change as hard as its risk asks: a wording fix takes minutes, a change to an amount of money gets the whole household. The agent that writes the code does not decide whether it is correct.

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

Needs git. `gh` or `glab` are needed only for opening PRs or merge requests. `jq` is needed for the hooks that keep each role to its job (without it they let everything through).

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
| `/ncd:office fast on` / `fast off` | Check each change one level lighter in this project, or go back to thorough |
| `/ncd:office profile` | Show or correct what it knows about this project |

Add `light`, `go full`, `--fast`, `--thorough`, `--economy` or `--with <roles>` to override its choices.

### Leaving it to run

Fully automated mode covers the team's own decisions (push, PR, merge, release). It cannot answer Claude Code's own permission prompts, and it stops when the machine sleeps, the terminal closes, the network drops or your usage limit is reached. For a long unattended run, keep the machine awake and the session open, and use a permission mode that does not prompt. A hook refuses the commands that would still prompt a role, such as a delete with a wildcard, and tells the role what to do instead.

## Automatic use

After `/ncd:office init`, you do not need the command in that project. Start a new session and ask for the work in plain words; the team takes anything that builds, changes, fixes, investigates or reports, and plain questions are answered directly as usual. Small requests stay small: a wording or spacing change is made, looked at and committed without starting the team.

It also works when you open the session in the folder above the project.

It is per project, and only in projects you initialized. Turn it off with `/ncd:office auto off`.

## How it adapts

**It learns the project first.** On an existing project, a Scout reads the rules files, READMEs, git history and CI config and writes a short profile: platform, conventions, commands, who opens PRs and who merges, where documents live, how reports are written, and what must never be touched. Anything costly it cannot find, it asks you once. On a new project, the profile is written as the project is founded.

**It checks by risk.** What decides how much a change is checked is what it touches, not how long it is.

| Risk | For example | How it is checked |
|---|---|---|
| Low | wording, colour, spacing, labels, typos | edit → a look at the result → CI |
| Medium | ordinary features, screens, bug fixes, refactors | Dev with tests → one Reviewer, with Security beside it when the change has an attack surface → one fix round → the Lead runs the full suite |
| High | money and figures, sign-in, permissions, personal data, stored data, public APIs, new dependencies, deployment | QA writes tests first → Dev → Reviewer ∥ Security → up to three fix rounds → QC |

Work that has to be thought out first gets an Analyst and an Architect before that, and your approval of the design. `fast` checks one level lighter; high never drops below medium. Minor findings are fixed in one batch and do not start another round.

**Security does not depend on anyone's judgment.** A script reads every ordinary change and looks for what could be attacked: files and requests that are read, sign-in and permissions, stored data, money and approvals, secrets, dependencies, deployment. If it finds any, a Security audit runs beside the review, at every pace. High-risk work is always audited, and the whole product once before it is released or goes public. For a project with real users or payments, `Security: always` in the profile audits every ordinary change too. Each report says whether Security ran.

**It shows you screens early.** Anything a person looks at starts from a product you name as the reference. You see one real screen, at an address, before the others are built; a fully automated run waits for you there once. The Designer and the Lead use the running product, watch it change, and read every word, because tests cannot tell that something is ugly or tiring.

**It closes documents.** Sources are read whole by someone who did not write them, fixed, and frozen. Summaries, translations and decks are made after that.

**It has a finish line.** Each milestone says what must be true to be finished and how many items are left. At most two are open at once; ideas found on the way wait on a list.

**It shapes the path to the work.** A bug fix starts with a failing test that reproduces the bug. A refactor pins behavior before the change. Performance work measures before and after. Research is investigated by one agent and its figures re-derived by another, then written up; no PR.

**It hands over the way your project does:** a PR or merge request (GitHub and GitLab), a pushed branch, a local branch with a report, or just files.

**Starting from scratch,** it works out the product with you, proposes the architecture, builds a backlog, and takes each item through the path its risk asks for, milestone by milestone.

## The team

The main session is the **Lead**. It runs on the model you picked with `/model`, talks to you, plans, staffs, checks every claim, and owns all git.

| Role | Does | Session on Opus or below | Session on Fable or Mythos |
|---|---|---|---|
| Lead (the main session) | Talks to you, plans, staffs, checks, owns git | your `/model` choice | your `/model` choice |
| Architect | Stack, structure, design, rollback plans | your `/model` choice | your `/model` choice |
| Analyst | Spec and acceptance criteria; open questions | your `/model` choice | **Opus** |
| Reviewer | Correctness, conventions, scope creep, fit with the design | your `/model` choice | **Opus** |
| Security | Audits the change for vulnerabilities: input, injection, auth, secrets, dependencies | your `/model` choice | **Opus** |
| Designer | Direction from a real reference; uses the running product and judges it as you would | your `/model` choice | **Opus** |
| QC | Final GO / NO-GO with evidence on high-risk work; checks tests were not weakened | your `/model` choice | **Opus** |
| Tech Lead (nested, on long projects) | Runs one backlog item for the Lead | your `/model` choice | **Opus** |
| Dev | Implementation and its tests | Sonnet | Sonnet |
| QA | Acceptance tests before the code exists, on high-risk work | Sonnet | Sonnet |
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
- **One branch and one PR per task,** opened after its last check, with clean commits in the project's format. A project with no format of its own gets Conventional Commits.
- **CI from the start** on new projects: a workflow that builds, lints and tests every PR. A failing check goes back through a fix round.
- **Releases** with `/ncd:office release`: semantic version worked out from the commits, a changelog written for users, tag, and a GitHub or GitLab release.

## What waits for you

By default the team **asks before every push, PR, comment, merge, tag and release**, shows you exactly what will happen, and then does it itself.

- Asking is the rule. It only runs without asking after you explicitly say so ("run it fully automated"); a yes to one action approves that action only. Then it reports each action after doing it.
- Say "I'll merge myself" (or push, or release) and it prepares that step and leaves it to you.
- Either choice is remembered for the project until you change it.

Whatever the setting, it always asks before force-pushing, deleting things it did not create, touching shared data or production, making something public for the first time, spending money, adding a dependency the design does not name, or changing the scope. It never merges or releases in a project where someone else owns that step.

## It leaves no trace

Nothing in your code, comments, tests, commit messages, PR text or reports mentions the team or how the work was produced. Its working files live in `.team/` at the workspace root, hidden from git through `.git/info/exclude`, so nothing is added to your repo's `.gitignore`.

## Role limits are a guardrail, not a sandbox

Hooks keep each role to its job:

- **Files:** the Reviewer, Security, QC and Helper change nothing in the project; QA writes only test files; Dev cannot change QA's acceptance tests; the Designer and the other document roles write only documents. Every role may use temporary folders.
- **Commands:** a role is refused the usual commands that push or publish, the git stash (all worktrees share it), and deletes that would stop at a confirmation prompt.
- **Models:** the cap described above.

They cover the file-editing tools and the usual forms of a command, not every way a shell can hide one. A role that runs commands could still change files through the shell. What must never be possible belongs in Claude Code's own deny rules, or in credentials the session does not have. The real checks do not depend on the hooks: the Lead reads every diff, and tests that were weakened are looked for by the Reviewer and by QC.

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
| Reviewer | `agent-skills:code-review-and-quality`, `agent-skills:accessibility-engineering`, `agent-skills:security-and-hardening` | the review; a UI's code; calling for an audit |
| Security | `agent-skills:security-and-hardening`, `agent-skills:ci-cd-and-automation` | the audit; workflow files |
| Designer | an installed skill for the platform or the part (tables, a design system, redesign), `frontend-design:frontend-design` | the direction, and judging the result |
| QC | `superpowers:verification-before-completion` | the final gate |
| Reporter | `humanizer:humanizer` | reports, changelogs and messages that read as yours |

For anything with a UI, also install `playwright` or `chrome-devtools-mcp`: the Designer, Dev and Lead use them to open the product. Useful as well: `security-guidance` (its automatic findings are triaged like any reviewer's), a language-server plugin for your stack, and `context7` for current library documentation.

`init` tells you once which of these are missing. If a skill it does not know is installed and fits a step or the task's subject, the Lead prefers it the same way. Change the mapping in `~/.claude/ncd-office/skill-map.md`.

## Files it keeps

| Where | What |
|---|---|
| `.team/profile.md` | How this project works |
| `.team/status.md` | What is active and what comes next, for `status` and `continue` |
| `.team/log.md` | What is finished |
| `.team/tasks/<task>/` | Assessment, acceptance criteria, defect log, evidence, report draft |
| `.team/product/` | Product brief, backlog, and the direction for the look |
| `~/.claude/ncd-office/voice.md` | Your writing style and sample reports |
| `~/.claude/ncd-office/settings.md` | Model overrides and defaults |
| `~/.claude/ncd-office/process-notes.md` | Where the process itself got in the way, one line each, for improving the skill |

## Cost

Independent checks cost tokens, so they go where the risk is. Most of what a long run costs is not what agents write but what they read again: every step re-reads the whole conversation. The team is built around that:

- Roles compact their conversation at 200,000 to 250,000 tokens, and a role that has gone cold is replaced by a fresh one with a short brief.
- Roles that wait do not poll.
- The judgment roles stay on Opus when your session runs on Fable or Mythos.
- When your own conversation has been compacted twice or more, the Lead tells you once that a new session with `/ncd:office continue` costs less.
- Each task folder records the tokens and minutes of every role run.

**What you can do:** set `/autocompact 200k` once, start a new session per milestone, and use `/model opus` for routine work.

It never lowers a check on its own to save usage; `fast` and `--economy` are yours to switch on.

## Known limits

- The GitLab commands are written from GitLab's documentation and have not run against a live GitLab project.
- The hooks have run on Linux and WSL. macOS and Windows outside WSL are untested.
- The conversation limits per role need Claude Code 2.1.296 or later. Older versions ignore them.
- The risk levels, the Designer and the document path are new in 0.2.0.
- A running session keeps the plugin text it loaded. After an update, type `/reload-plugins` in that session.

## License

MIT
