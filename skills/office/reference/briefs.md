# Briefs and task files

A role sees nothing of the conversation. Its brief is everything it knows, and the brief is where most runs succeed or fail. If a brief is hard to write, the thinking is not finished: go back and finish it.

## Task files

```
.team/tasks/<task>/
  assessment.md     type, size, existing artifacts, roles, pipeline
  ac.md             the acceptance criteria, numbered AC-1, AC-2, …
  questions.md      open questions, grouped by who must answer
  baseline.txt      test results before the change
  defects.md        the defect log (format in quality-loop.md)
  review-<n>.md     the Reviewer's report, round n
  security-<n>.md   the Security report, round n
  qa-<n>.md         QA's report, round n
  qc.md             the QC report
  report.md         the report draft for the owner
  usage.md          tokens and minutes per role run (quality-loop.md, "Where the time went")
  shots/            screenshots, for UI work
```

Reviewer, Security, QC and Helper cannot write files. Save their reports yourself when you need them on disk.

## Every brief has these parts

```markdown
**Role and job:** <one line: what you are asked to do in this run>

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

In **Verify**, give commands that cannot raise a confirmation prompt (see each role's "Shell commands" rule); a brief that asks for a wildcard `rm` or a `git clean` asks for a stalled run.

**Point, do not pour.** A role reads everything the brief lists, every time. Name the sections of a long design the role needs for this job ("design.md sections 7 and 9.2"), and give the whole document only to the Architect, the Reviewer and QC. Put the three or four decisions that matter most in **Decisions already made**, so a role that skims still has them.

**While iterating, roles run the profile's `Fast check`** and the tests for the files they touched. The full check runs when the brief says so: once before review, and by QC. Say which in **Verify**.

Give absolute paths. Give the working directory when it is not the workspace root (a worktree, one repo in a workspace). Say what size and work type the task is.

## Per role, what to add

**ncd:scout:** the workspace root; the profile template from `profile.md` (paste it in); which fields matter most for the task at hand.

**ncd:analyst:** the request in the owner's words; pointers to the ticket or documents; where the spec goes per the profile; the path for `questions.md`; whether the profile says "ask when unsure".

**ncd:architect:** the spec and AC; the code areas involved; constraints the owner stated; where the design document goes.

**ncd:qa, job 1 (write tests):** the AC file; the interface to test against (from the design or the existing code); the work type (bug fix, refactor and performance change the job); where tests live and how they run.

**ncd:dev:** the AC file; the design or the approach; the files to change; the acceptance tests it must make pass and may not edit; the build and test commands. In a fix round: only the open defects from `defects.md`, by ID, with their evidence.

**ncd:reviewer:** the base to diff against (`git diff <base>...`); that commits named `wip: …` are local checkpoints which are replaced by properly formatted commits before anything is pushed, so their messages are not under review; the AC file; the design and spec to check against; the defect format from `quality-loop.md` (paste it in); any private paths that must not leak, from the profile.

**ncd:security:** the base to diff against; what the change is for; what data and trust boundaries the project has, from the profile; the defect format from `quality-loop.md` (paste it in).

**ncd:qa, job 2 (run tests):** the test commands; the defect format; the baseline file.

**ncd:qc:** the AC file; the base to diff against; the baseline file; the defect log; the Definition of Done from the profile; the work type.

**ncd:reporter:** see `reporting.md`.

**ncd:helper:** the one chore, the exact source or command, and the exact output format.

**ncd:tech-lead:** the item and its entry in the design (scope, files owned, what it must not touch); the working directory and branch; the pace; the models to pass for judgment roles; the absolute paths of this skill's reference files; decisions already made; the lock command when anything is shared; what its report must start with. More in `project-mode.md`.

**UI work, any role:** the window sizes and states from the acceptance criteria; where screenshots go.

## Reading a report

1. Does the first line or the "Verified" section state a result with evidence, or only a claim?
2. Check the claim: read the diff, run the command.
3. Sort the role's questions: ones you can answer from the profile or the conversation, answer; ones that are the owner's and costly to guess, ask; the rest, decide and note as an assumption in `questions.md`.
4. A report that says the brief was wrong sends you back to planning, not to another round with the same brief.
