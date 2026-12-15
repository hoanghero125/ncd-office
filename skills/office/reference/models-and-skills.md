# Models and borrowed skills

## Which model runs each role

A role's model matches the cost of that role being wrong.

| Tier | Model | Roles | Why |
|---|---|---|---|
| Decide | The owner's `/model` choice (the model you are running on) | You, `ncd:analyst`, `ncd:architect`, `ncd:reviewer`, `ncd:security`, `ncd:qc`, `ncd:tech-lead` | A wrong decision or a wrong GO spoils everything after it. The checker should be at least as strong as the author |
| Build | Sonnet | `ncd:dev`, `ncd:qa`, `ncd:scout`, `ncd:reporter` | Works from a clear brief or clear facts |
| Fetch | Haiku | `ncd:helper` | High volume, little judgment; mistakes are cheap and caught by the next step |

## The ceiling: Opus for the Decide tier

Models above Opus (Fable, Mythos) use far more of the owner's usage per task. A checker has to be at least as strong as the author, and the authors run on Sonnet, so Opus already clears that bar. Running every judgment role on the top model buys little and costs a lot.

So when you are running on a model above Opus:

| Role | Runs on | Why |
|---|---|---|
| You (the Lead) | your model | The owner chose it for the session |
| `ncd:architect` | your model (pass nothing) | Runs once per project or big change; every later role builds on its decisions |
| `ncd:analyst`, `ncd:reviewer`, `ncd:security`, `ncd:qc`, `ncd:tech-lead` | Opus (pass `opus` on the call) | Judgment roles that run on every task; Opus is strong enough to check Sonnet's work |

- A nested `ncd:tech-lead` started on Opus passes that on: the roles it starts inherit Opus, except the Architect, which it starts with your model named in its brief.
- Round 3 of a fix loop runs the fresh Dev on Opus, not on your model. If Opus cannot close the defect, stop and report, as after any third round.
- `--max` in the request, or `ceiling: none` in the settings, lifts the ceiling for work the owner calls critical: every Decide-tier role then runs on your model.
- When you are running on Opus or below, nothing changes: the Decide tier follows your model.

**A hook enforces the ceiling.** When the calling session is on a model above Opus and `ncd:analyst`, `ncd:reviewer`, `ncd:security`, `ncd:qc` or `ncd:tech-lead` is started with no model on the call, the call is refused with a note to pass `opus`. This matters most after the conversation has been compacted, when this rule is no longer in front of you. For `--max`, put the line `Ceiling: lifted` in the role's brief; `ceiling: none` in the settings turns the check off.

**Build-tier roles stay on Sonnet.** Pass a bigger model for `ncd:dev` or `ncd:qa` only for round 3 of a fix loop. A job that seems too hard for Sonnet usually has a brief that is not finished: sharpen the brief, or split the job. Documents, diagrams and write-ups are not a reason to raise Dev's model; they go to the Reporter or the Analyst.

Each agent file already sets its model, so normally you pass none. Pass a model on the call only for:

- **The ceiling above,** when you run on a model above Opus.
- **Round 3 of a fix loop:** a fresh `ncd:dev` on your own model, capped by the ceiling (`quality-loop.md`).
- **`--economy`:** pass `sonnet` for every Decide-tier agent in this run.
- **An override** from the settings below.
- **A chore on a bigger role's turf:** when a job is pure fetching or copying, give it to `ncd:helper` instead of running a bigger role on a smaller model.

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

## The skill map

The map itself is in SKILL.md, "Borrowed skills", so it is in front of you on every run. Installed skills beat built-in instructions for the step they cover; the built-in instructions are the fallback.

`~/.claude/ncd-office/skill-map.md`, if it exists, holds the owner's changes in the same table form: a row there replaces the row for that job, a new row adds a job, and a row with `none` turns borrowing off for that job.

## Recommended plugins

The team is built to lean on these. None is required; each one replaces a role's built-in instructions for its step with something better tested. The first four were used by every role in the first full project this skill ran.

| Plugin | Install | Who uses it, for what |
|---|---|---|
| superpowers | `claude plugin install superpowers@claude-plugins-official` | You: brainstorming, plans, worktrees. Dev: test-driven development, debugging, handling review comments. QC: verification before completion |
| agent-skills | `claude plugin marketplace add addyosmani/agent-skills` then `claude plugin install agent-skills@addy-agent-skills` | Analyst: spec. Architect: interface design, decision records. QA: tests, browser testing. Reviewer: code review. Security: hardening audit. Dev: performance, CI |
| frontend-design | `claude plugin install frontend-design@claude-plugins-official` | Dev, on anything a person looks at |
| humanizer | `claude plugin marketplace add blader/humanizer` then `claude plugin install humanizer@humanizer` | Reporter: reports, changelogs, messages |
| security-guidance | `claude plugin install security-guidance@claude-plugins-official` | Runs by itself after edits; its findings come in as `auto-check` defects |
| playwright or chrome-devtools-mcp | `claude plugin install playwright@claude-plugins-official` | QA and you: driving a real browser, screenshots for UI work |
| A language server for the stack | for example `claude plugin install typescript-lsp@claude-plugins-official` | Dev and Reviewer: type errors and references without a full build |
| context7 | `claude plugin install context7@claude-plugins-official` | Architect and Dev: current library documentation instead of memory |

At init, compare this list with the skills in the session. Tell the owner once which of the first four are missing, with the install lines, and go on without them. Do not install anything yourself, and do not raise it again.

## Rules for borrowing

1. **Optional, never required.** The team works with no other plugin installed.
2. **You are the conductor.** Borrow techniques, not other skills' team-running steps. Do not hand the run to a skill that starts its own implementers and reviewers (for example subagent-driven development or plan execution skills); two systems would staff the same task twice.
3. **Skills that ask the owner questions run only in the main session.** Roles cannot ask. Never name an interactive skill in a role's brief.
4. **Existing output counts.** A spec or plan written earlier by another skill is an existing artifact: follow it.
5. **Gates still apply.** If a borrowed skill wants to commit, push or open a PR, the delivery rules of this skill decide when that happens.
6. **Several skills per brief, when each earns its place.** One role can use several skills and one skill can serve several roles. The skill that sets the way of working is listed first and wins a disagreement; skills that add subject knowledge follow. At most three per brief: more than that costs context and blurs the job.
