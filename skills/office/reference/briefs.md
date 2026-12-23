# Briefs and task files

A role sees nothing of the conversation. Its brief is everything it knows, and the brief is where most runs succeed or fail. If a brief is hard to write, the thinking is not finished: go back and finish it.

## Task files

```
.team/tasks/<task>/
  assessment.md     kind, size, risk, path; one line per step while it runs
  ac.md             the acceptance criteria, numbered AC-1, AC-2, …
  brief-<role>-<n>.md   each brief, saved before the role starts
  questions.md      open questions and what you decided for the owner
  baseline.txt      test results and tool versions before the change (high risk)
  defects.md        the defect log (quality-loop.md)
  review-<n>.md, security-<n>.md, design-<n>.md, qc.md    the reports, as they arrive
  report.md         the report draft for the owner
  usage.md          tokens and minutes per role run
  shots/            pictures and frames, for work a person looks at
```

Only write the files the work needs: low risk needs none, medium needs `assessment.md`, `ac.md`, the briefs and `defects.md`.

**Write the brief to its file, then start the role with one line:** "Your brief is <absolute path>. Read it first." A restart after an outage, or a role whose conversation was compacted, uses the same file. A `Ceiling: lifted` line stays in the call itself, because the hook reads only that.

Reviewer, Security, QC and Helper cannot write files. Save their reports yourself.

## Every brief has these parts

```markdown
**Role and job:** <one line: what you are asked to do in this run, and at what risk>

**Goal:** <what is being built or found out, and why, in two or three sentences>

**Read first:**
- .team/profile.md
- <AC file; the design by section heading, not "the design"; the code files that matter>

**Scope:** <what to change or produce; what not to touch>

**Decisions already made:** <names, interfaces, values, approach. The role must not re-decide these>

**Skills to use:** <up to three installed skills that fit this job, in the order they should win, each with a few words on what it is for; or "none">

**Verify:** <the exact command or check that proves the job is done>

**Report:** <the format the role's own instructions give, plus anything extra you need>
```

**Verify** never asks for a delete with a wildcard, a `git clean` or a `git stash`: a hook refuses them. Give a new output folder instead.

**Point, do not pour.** A role reads everything the brief lists, every time. Name the sections of a long design the role needs for this job ("design.md sections 7 and 9.2"), and give the whole document only to the Architect, the Reviewer and QC. Put the three or four decisions that matter most in **Decisions already made**, so a role that skims still has them.

**Roles iterate on the profile's `Fast check`** and the tests for the files they touched. Say in **Verify** when the full suite is wanted; for most roles it is not.

**Say how deep to go, and when to stop.** "One pass over the diff" and "re-check D-4 and D-7 and what their fixes touched, nothing else" are different jobs. A role that is not told where to stop goes on finding smaller things.

Give absolute paths. Give the working directory when it is not the workspace root (a worktree, one repo in a workspace). Say what kind of work it is.

## Per role, what to add

**ncd:scout:** the workspace root; the profile template from `profile.md` (paste it in); which fields matter most for the task at hand.

**ncd:analyst:** the request in the owner's words; pointers to the ticket or documents; where the spec goes per the profile; the path for `questions.md`; whether the profile says "ask when unsure".

**ncd:architect:** the spec and AC; the code areas involved; constraints the owner stated; where the design document goes.

**ncd:qa:** the criteria; the interface to test against (from the design or the existing code); the kind of work (a bug fix, a refactor and performance change the job); where tests live and how they run; which criteria carry the risk.

**ncd:dev:** the criteria; the approach; the files to change; the tests it must make pass, or that it writes them itself; the fast check. Whether it may commit, and on which branch. In a fix round: only the open defects, by ID, with their evidence.

**ncd:reviewer:** the base to diff against; the criteria; the design sections to check against; whether `ncd:security` runs beside it; whether a mutation check is wanted, and on what; the defect format; private paths that must not leak. For a document: "read the whole document against <product, sources>". Commits named `wip: …` are local checkpoints whose messages are not under review.

**ncd:security:** the base to diff against; what the change is for; the scan's output, as a place to start and not a limit; who uses this and who could want to abuse it; what data and trust boundaries the project has; the defect format. For a release: "the whole product", with its entry points.

**ncd:designer:** job 1 or 2; the path of `ui.md`; the reference; the running address and how to sign in; who uses this and for what; the languages; where pictures go.

**ncd:qc:** the criteria; the base; `baseline.txt`; the defect log; the Definition of Done; the kind of work.

**A fresh role that continues earlier work** (a fix round, a re-check): the criteria, the diff, the open defects with their evidence, and what was tried. Not the history.

**ncd:reporter:** see `reporting.md`.

**ncd:helper:** the one chore, the exact source or command, and the exact output format.

**ncd:tech-lead:** the item and its entry in the design (scope, files it owns, what it must not touch); the risk you expect; the working directory and branch; the pace; the models to pass; the absolute paths of this skill's `pipelines.md`, `briefs.md`, `quality-loop.md` and, for screens or documents, `ui.md` or `documents.md`, and of `scripts/attack-surface.sh`; decisions already made; the lock command when anything is shared; about how long it should take.

## Reading a report

1. Does the first line or the "Verified" section state a result with evidence, or only a claim?
2. Check the claim: read the diff, run the command.
3. Sort the role's questions: ones you can answer from the profile or the conversation, answer; ones that are the owner's and costly to guess, ask; the rest, decide and note as an assumption in `questions.md`.
4. A report that says the brief was wrong sends you back to planning, not to another round with the same brief.
