# The quality loop

## Defect format

One entry per defect in `.team/tasks/<task>/defects.md`. Paste this format into the Reviewer's, QA's and QC's briefs.

```markdown
### D-<n> · <blocker | major | minor> · <open | fixed | verified | rejected>
- **Raised by:** <reviewer | security | qa | qc | lead | pr-comment | auto-check>   **Round:** <n>
- **AC:** <AC-id, or "convention", "scope", "leak", "regression">
- **Where:** <file:line>
- **Expected:** <…>
- **Actual:** <…>
- **Repro:** <command or steps>
- **Dev's answer:** <filled in the fix round>
- **Re-check:** <who re-checked, result>
```

**Severity**
- **blocker:** wrong result, data loss, security hole, a broken build, or a process leak.
- **major:** an AC item not met, a broken project convention, real scope creep, a regression.
- **minor:** worth knowing, does not block.

## Triage

You own the defect log. When Reviewer, Security and QA return:

1. Merge their findings into `defects.md`. Remove duplicates; keep the clearer wording.
2. Check each blocker and major before sending it on: open the file at the line. A finding that is simply wrong is marked `rejected` with one line saying why.
3. A defect about a QA test itself (the test is wrong, not the code) goes to QA, not to Dev.
4. A defect that shows the spec or the design is wrong stops the loop: fix the spec or design first (Analyst or Architect, or the owner's decision), then continue.
5. Minors do not start a fix round on their own and never keep one going. Two exceptions, both your call: when a round is happening anyway, add the minors that are cheap to fix; and when there are no blockers or majors but the minors are cheap hardening that gets costlier later, run one clean-up pass. One pass only; whatever is left is listed in the final report.
6. A defect you find yourself while checking is logged the same way, raised by `lead`.
7. Do not send Dev a fix round while the Reviewer, Security or QA is still running: they are reading and testing the same files. Wait for all of them, then send one combined list.

## Findings from automated checks

Other plugins may review the work on their own and report into the session, for example a security review after an edit or a commit. Treat them as one more reviewer:

1. Log each finding as a defect, raised by `auto-check`.
2. Verify it like any other: open the code. A finding that does not apply is `rejected` with one line saying why.
3. Blockers and majors go through the normal fix round and count as a round.
4. Such checks can keep finding rarer cases in the same few lines. After two rounds on the same code, stop: list what is left as minors with your reasons, and tell the owner rather than starting another round.

## Rounds

- A round: the open blockers and majors go to Dev; Dev answers each by ID; you read the diff; then only the roles that raised a defect re-check it, and only those defects plus anything the fix touched.
- **Rounds 1 and 2** go to the same Dev agent (send it a message), so it keeps its context. If that agent can no longer be reached (a new session, a context reset), start a fresh `ncd:dev` and give it what the old one knew: the AC, the design, the current diff, and the open defects with their evidence.
- **Round 3** starts a fresh `ncd:dev` on your own model, capped by the ceiling in `models-and-skills.md` (pass the model on the call), briefed from `defects.md` and the diff. A resumed agent cannot change model, and a defect that survived two rounds needs a stronger look, not a third attempt by the same mind.
- **After round 3**, stop. Tell the owner what is still open, what was tried, and what you would do next. Do not start a fourth round on your own.
- Make a checkpoint commit after each round so rounds can be compared and undone. A nested Tech Lead may not commit: it records checksums of the locked tests in the task folder after each round instead, and QC compares against them.

## What counts as a round

| Situation | Counts? | Who fixes |
|---|---|---|
| Blockers or majors from review, security, QA or an automated check | yes | Dev |
| A QC `NO-GO` | yes | Dev |
| A mistake in QA's own test, found before review | no (log it as round 0) | QA |
| A new acceptance criterion added during a round | part of that round | QA writes its test first, then Dev |
| A defect in files that belong to a parallel piece or team (an integration defect) | no, and it is not a `NO-GO` for the item that found it | you, after both are merged |
| Minors only | no; at most one clean-up pass (Triage, point 5) | Dev |

**In fast mode** there is one round. A blocker, or a regression caused by the fix itself, gets another pass anyway: tell the owner you went past the limit and why. Everything else still open is listed, not chased.

## What counts as proof

- **A fix needs a cause.** "The test passes now" is not a cause. Say what was shown to be wrong and how the change removes it. A fix whose cause was not found is reported as exactly that.
- **A new test must be seen failing.** A test that first ran after the fix was in has proved nothing. Have QA, the Reviewer or QC run it against the old code in a scratch copy, or say plainly that it has not been seen failing.
- **A test that fails only in the full run is not "flaky" until someone has explained it.** Run it alone, then ask QC or the Reviewer what in the product could make it slow or order-dependent. A timing problem in the test goes to QA; a real slowness in the product is a defect or a known issue the owner hears about.
- **Your own look is not a review.** A screenshot or a read of the diff by you catches what you thought to look for. It never replaces the Reviewer's pass.
- **A role's "verified" covers what it ran,** on the files as they were then. After a later change, the earlier verification is history.

## Locked tests

`.team/locked-tests.txt` lists the acceptance tests Dev may not change, one path per line, relative to the workspace root. A hook enforces it when `jq` is installed; QC's test-diff check enforces it always.

- Add QA's test files to it when QA finishes writing them.
- If a test must change, QA changes it and says why in its report.
- Remove the task's lines when the task is delivered.

## Where the time went

Each role's completion notice carries its tokens and duration. Add one line per role run to `.team/tasks/<task>/usage.md` (role, model, tokens, minutes, what it did). A nested Tech Lead does the same for the roles it starts and gives the totals in its report. At the end of an item, look at it: a role that took far longer than the others is where the next brief should be sharper. Give the owner the totals when they ask how a run went.

## Before you call it done

- Every blocker and major is `verified` or `rejected` with a reason.
- QC said `GO` (Standard and Full), and you have read its evidence table.
- You ran the full test command yourself after the last change.
- The diff contains only what the task asked for.
- A search of the diff and the commit messages finds no mention of the team, agents or `.team/`.
