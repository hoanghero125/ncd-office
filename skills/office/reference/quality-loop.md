# The quality loop

## Defects

One entry per defect in `.team/tasks/<task>/defects.md`. Paste this format into the briefs of the roles that check.

```markdown
### D-<n> · <blocker | major | minor> · <open | fixed | verified | rejected>
- **Raised by:** <reviewer | security | designer | qc | lead | owner | pr-comment | auto-check>   **Round:** <n>
- **AC:** <AC-id, or "convention", "scope", "leak", "regression", "look">
- **Where:** <file:line, or screen and element>
- **Expected / actual:** <…>
- **Repro:** <command or steps>
- **Answer:** <what was changed, or why not>
```

- **blocker:** a wrong result, lost data, a security hole, a broken build, a leak of the process.
- **major:** a criterion not met, a regression, a broken project convention, real scope creep; on a screen, something the owner would send back.
- **minor:** worth knowing. The product is right without it. A test that would not notice an artificial change to correct code is a minor.

## Triage

You own the log.

1. Wait for every role that is reading, then merge their findings and remove duplicates. Send Dev one list, not a trickle.
2. Open each blocker and major at its line before sending it on. Wrong ones are `rejected`, with the reason.
3. A mistake in QA's test goes to QA; everything else to Dev.
4. A defect that shows the spec or the design is wrong stops the loop until that is fixed.
5. Findings from other plugins' automatic checks are logged as `auto-check` and verified like any other. After two rounds on the same lines, stop and list what is left.

## Rounds

A round: the open blockers and majors, with the minors that are cheap to fix along the way, go to Dev. You read the diff. Then:

- **Medium risk:** you verify the fixes yourself. Done.
- **High risk:** the role that raised a blocker or major re-checks that defect and what the fix touched. Nothing else is read again.

| Situation | What happens |
|---|---|
| Blockers or majors are still open | Another round: medium one more, high up to three |
| Only minors are left | **No round.** One batch: Dev fixes them, you verify by the diff and the suite. No role reads them again |
| The owner wants every minor fixed | The same batch, before delivery. The rule is about fixing them, not about sending them through review and QC again |
| QC says NO-GO | Fix it. You verify it when the fix is in tests or text; QC looks again only when product code changed |
| QA's own test is wrong | QA fixes all of them in one go. Not a round |
| A new criterion appears | Its test and its code go into the same round |
| A defect in a parallel item's files | Yours, after both are merged. Not a round |

- **The third round** goes to a fresh `ncd:dev` on a stronger model (`models-and-skills.md`).
- **After the last allowed round** (the second at medium risk, the third at high), stop and tell the owner what is open, what was tried and what you would do.
- **Two rounds that each find new minors** mean the change is good enough and the checking has turned into polishing. Deliver.
- Make a checkpoint commit after each round (`wip: round 1`). They are rewritten before anything is pushed.

## The last gate

QC runs at high risk, once, on the final state. `NO-GO` needs a blocker or a major: a criterion without evidence, a regression, a weakened test, a defect still open. Minors are listed under `GO`. QC does not repeat the Reviewer's mutation checks.

## Acceptance tests

`.team/locked-tests.txt` lists the tests Dev may not edit, one path per line. A hook enforces it.

- QA runs the formatter and the linter on its files before it reports.
- Dev may run the project's own formatter or linter with its fix option over locked tests; that changes no meaning. Anything else that is wrong in them (a type, a constant, an assertion that cannot hold) goes into Dev's report as **one list at the end**, and QA fixes the list in one run. Tests and code must not bounce back and forth one line at a time.
- Remove the task's lines when the task is delivered.

## What counts as proof

- **A fix needs a cause.** "The test passes now" is not one. A fix whose cause was not found is reported as exactly that.
- **A new test must have been seen failing,** against the old code in a scratch copy if need be. Otherwise say it has not.
- **A test that fails only in the full run is explained before it is called flaky.**
- **The final state is checked from clean:** linters and type checkers without their caches (`ruff --no-cache`, `mypy --no-incremental`), as CI does.
- **"Verified" covers the files as they were then.** After a later change it is history.
- **A green suite says nothing about how a screen looks or feels.** That takes using it (`ui.md`).

## Where the time went

Add one line per role run to `.team/tasks/<task>/usage.md`: role, model, tokens, minutes, what it did. The notice of a resumed agent carries its running total, not this run. Look at it when the item is done; the run that cost far more than the others shows where the next brief must be sharper.

## Before you call it done

- Blockers and majors are closed, each with what closed it.
- The full check ran after the last change, by you or by QC.
- Security ran, or the scan found no surface; the report says which.
- The diff holds only what the task asked for, and no trace of the team.
- For anything visible: you used it, at the address the owner will open.
