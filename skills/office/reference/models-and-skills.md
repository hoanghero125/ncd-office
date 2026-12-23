# Models and borrowed skills

## Which model runs each role

A role's model matches the cost of that role being wrong.

| Tier | Model | Roles | Why |
|---|---|---|---|
| Decide | The owner's `/model` choice (the model you are running on) | You, `ncd:analyst`, `ncd:architect`, `ncd:reviewer`, `ncd:security`, `ncd:designer`, `ncd:qc`, `ncd:tech-lead` | A wrong decision or a wrong GO spoils everything after it. The checker should be at least as strong as the author |
| Build | Sonnet | `ncd:dev`, `ncd:qa`, `ncd:scout`, `ncd:reporter` | Works from a clear brief or clear facts |
| Fetch | Haiku | `ncd:helper` | High volume, little judgment; mistakes are cheap and caught by the next step |

## The ceiling: Opus for the Decide tier

Models above Opus (Fable, Mythos) use far more of the owner's usage per task. A checker has to be at least as strong as the author, and the authors run on Sonnet, so Opus already clears that bar. Running every judgment role on the top model buys little and costs a lot.

So when you are running on a model above Opus:

| Role | Runs on | Why |
|---|---|---|
| You (the Lead) | your model | The owner chose it for the session |
| `ncd:architect` | your model (pass nothing) | Runs once per project or big change; every later role builds on its decisions |
| `ncd:analyst`, `ncd:reviewer`, `ncd:security`, `ncd:designer`, `ncd:qc`, `ncd:tech-lead` | Opus (pass `opus` on the call) | Judgment roles that run on every task; Opus is strong enough to check Sonnet's work |

- A nested `ncd:tech-lead` started on Opus passes that on: the roles it starts inherit Opus, except the Architect, which it starts with your model named in its brief.
- Round 3 of a fix loop runs the fresh Dev on Opus, not on your model. If Opus cannot close the defect, stop and report, as after any third round.
- `--max` in the request, or `ceiling: none` in the settings, lifts the ceiling for work the owner calls critical: every Decide-tier role then runs on your model.
- When you are running on Opus or below, nothing changes: the Decide tier follows your model.

**A hook enforces the ceiling.** When the calling session is on a model above Opus and one of these roles is started with no model on the call, the call is refused with a note to pass `opus`. This matters most after the conversation has been compacted, when this rule is no longer in front of you. For `--max`, put the line `Ceiling: lifted` in the role's brief; `ceiling: none` in the settings turns the check off.

**Build-tier roles stay on Sonnet.** Pass a bigger model for `ncd:dev` or `ncd:qa` only for round 3 of a fix loop. A job that seems too hard for Sonnet usually has a brief that is not finished: sharpen the brief, or split the job. Documents, diagrams and write-ups are not a reason to raise Dev's model; they go to the Reporter or the Analyst.

Each agent file already sets its model. Pass one on the call only for the ceiling, for round 3, for `--economy` (`sonnet` for every Decide-tier role in this run), or for an override from the settings below.

## What a run really costs

Most of what a role or a session costs is not what it writes. It is **reading its own conversation again at every step,** and writing all of it again when its cache has gone cold, which for a role is after five minutes. That is why SKILL.md prefers fresh roles, forbids polling and keeps your own session short. Each role compacts at 200,000 to 250,000 tokens (`autoCompactWindow` in its file); for your own session the owner can set `/autocompact 200k`. Large outputs go to a file: ask for the count and the failures, not the log.

## Settings

Read `~/.claude/ncd-office/settings.md` if it exists. A project's `.team/profile.md` may carry the same section and wins for that project.

```markdown
## Models
| Role | Model |
|---|---|
| qa | inherit |

## Defaults
economy: false
ceiling: opus          # opus | none. Caps the Decide tier when the session runs on a model above Opus
report-after-task: true
max-parallel: 3
```

Only listed roles are overridden. `inherit` means the owner's `/model` choice.

## Borrowed skills, by job

Installed skills beat built-in instructions for the step they cover; the built-in instructions are the fallback. Before the first brief of a session, look at the skills that are installed and take every row that applies.

| Job | Who | Skills, in order of preference |
|---|---|---|
| Unclear request, product discovery | you | `superpowers:brainstorming`, `agent-skills:idea-refine` |
| Plan for a Full task | you | `superpowers:writing-plans`, `agent-skills:planning-and-task-breakdown` |
| Parallel writers | you | `superpowers:using-git-worktrees` |
| Spec and acceptance criteria | analyst | `agent-skills:spec-driven-development` |
| Design | architect | `agent-skills:api-and-interface-design`, `agent-skills:documentation-and-adrs` |
| Building anything | dev | `superpowers:test-driven-development`, `agent-skills:test-driven-development` |
| Bug fix, a cause nobody has proven | dev, reviewer | `superpowers:systematic-debugging`, `agent-skills:debugging-and-error-recovery` |
| Building what a person looks at | dev | `frontend-design:frontend-design`, `agent-skills:frontend-ui-engineering` |
| Direction and use of a screen | designer | an installed skill for the platform or the part (tables, a design system, redesign, modern web features), `frontend-design:frontend-design` |
| Performance | dev, qa | `agent-skills:performance-optimization` |
| CI, deploy workflows | dev, security | `agent-skills:ci-cd-and-automation` |
| Fixing review comments | dev | `superpowers:receiving-code-review` |
| Writing tests | qa, dev | `agent-skills:test-driven-development` |
| Tests for a web UI | qa | `agent-skills:browser-testing-with-devtools` |
| Review | reviewer | `agent-skills:code-review-and-quality` |
| Review of a UI's code | reviewer | `agent-skills:accessibility-engineering` |
| Security | security, and reviewer when security is included | `agent-skills:security-and-hardening`, `security-review` (needs a pushed branch with `origin/HEAD` set) |
| Last gate | qc | `superpowers:verification-before-completion` |
| Reports, documents, messages | reporter, analyst | `humanizer:humanizer` |
| A file format (Word, slides, sheets, PDF) | whoever writes it | the installed skill for that format |

- **Within a row** the entries are alternatives: use the first one installed. **Across rows** they add up: a Dev building a screen gets a test-driven skill and a design skill.
- **The table is not the limit.** An installed skill that is specialized in the job or its subject is added the same way.
- List them in the order they should win: the one that sets the way of working first, subject knowledge after. At most three per brief.
- A skill that fails to load inside a role is noted, not a defect.
- `~/.claude/ncd-office/skill-map.md`, if it exists, holds the owner's changes in the same form: a row there replaces the row for that job, a new row adds a job, `none` turns borrowing off for that job.

## Recommended plugins

The team is built to lean on these. None is required; each one replaces a role's built-in instructions for its step with something better tested. The first four matter most.

| Plugin | Install | Who uses it, for what |
|---|---|---|
| superpowers | `claude plugin install superpowers@claude-plugins-official` | You: brainstorming, plans, worktrees. Dev: test-driven development, debugging, handling review comments. QC: verification before completion |
| agent-skills | `claude plugin marketplace add addyosmani/agent-skills` then `claude plugin install agent-skills@addy-agent-skills` | Analyst: spec. Architect: interface design, decision records. QA: tests, browser testing. Reviewer: code review. Security: hardening audit. Dev: performance, CI |
| frontend-design | `claude plugin install frontend-design@claude-plugins-official` | Dev, on anything a person looks at |
| humanizer | `claude plugin marketplace add blader/humanizer` then `claude plugin install humanizer@humanizer` | Reporter: reports, changelogs, messages |
| playwright or chrome-devtools-mcp | `claude plugin install playwright@claude-plugins-official` | Designer, Dev and you: using the product in a real browser. Needed for anything with screens |
| security-guidance | `claude plugin install security-guidance@claude-plugins-official` | Runs by itself after edits; its findings come in as `auto-check` defects |
| A language server for the stack | for example `claude plugin install typescript-lsp@claude-plugins-official` | Dev and Reviewer: type errors and references without a full build |
| context7 | `claude plugin install context7@claude-plugins-official` | Architect and Dev: current library documentation instead of memory |

At init, compare this list with the skills in the session. Tell the owner once which of the first four are missing, with the install lines, and go on without them. Do not install anything yourself, and do not raise it again.

## Rules for borrowing

1. **Optional, never required.** The team works with no other plugin installed.
2. **You are the conductor.** Borrow techniques, not other skills' team-running steps. Do not hand the run to a skill that starts its own implementers and reviewers (for example subagent-driven development or plan execution skills); two systems would staff the same task twice.
3. **Skills that ask the owner questions run only in the main session.** Roles cannot ask. Never name an interactive skill in a role's brief.
4. **Existing output counts.** A spec or plan written earlier by another skill is an existing artifact: follow it.
5. **Gates still apply.** If a borrowed skill wants to commit, push or open a PR, the delivery rules of this skill decide when that happens.
6. **Each skill on a brief earns its place.** One role can use several and one can serve several roles, but each costs context at every step of that role's run.
