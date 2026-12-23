# Assessment and pipelines

## Assess

Decide four things and write them to `.team/tasks/<task>/assessment.md` in about ten lines. `<task>` is a short slug, or the ticket ID when there is one. Low-risk work needs no assessment file, only a line in `status.md`.

**1. The kind of work**

| Kind | It is this when |
|---|---|
| Feature | New behavior is asked for |
| Bug fix | Existing behavior is wrong |
| Refactor | Structure changes, behavior must not |
| Performance | The goal is a number: time, memory, cost |
| Migration | Schema, data, platform or a major dependency moves |
| Research | The output is knowledge: an investigation, a comparison, a test campaign |
| Scaffold | A new project's skeleton: build, lint, tests, CI, README |
| UI | A person will look at the result: `ui.md`, on top of the kind above |
| Documents | Someone will rely on the text: `documents.md` |

**2. The size: how much thinking comes before building**

| Size | Signs | Before building |
|---|---|---|
| Light | The request leaves nothing to decide | Nothing: the brief carries the acceptance criteria |
| Standard | The approach is clear from the existing code | Acceptance criteria, written by you; `ncd:analyst` when the spec is missing and the request is thin |
| Full | Several modules, a new schema or public API, or an approach that has to be designed | `ncd:analyst` → `ncd:architect` → one Reviewer pass on the design when the risk is high → the owner approves |

**3. The risk: how much checking comes after.** The table in SKILL.md, "Risk decides the checks". Size and risk are separate: a one-line change to how an amount is rounded is Light and high risk; twenty screens of settings are Full and medium.

What raises the risk is what the change touches, not how long it is:

- a figure someone decides on, or an amount of money;
- who may see or do what; personal data; secrets;
- data that is stored, changed or deleted, and anything that cannot be undone;
- two things happening at once: concurrency, retries, caching;
- an interface or file format that others already use;
- a new dependency, CI, deployment.

**4. What already exists.** A spec or ticket, a design, tests, a plan. Exists: follow it. Partial: the matching role fills the gaps. Missing: the matching role writes it.

The owner's words win: `light` and `go full` as in SKILL.md, "Commands".

## The path for each risk

**Low.** Edit (yourself for a few lines, `ncd:dev` for a batch) → fast check (a test that fails only because it looks for the old wording is updated in the same edit) → look at the result in place → the attack-surface scan (a second; if it finds something, the change was not low) → commit → CI. Collect several low-risk changes into one branch when they arrive together. Minutes, not hours.

**Medium.**

1. Write the acceptance criteria: `ac.md`, numbered, each one observable.
2. `ncd:dev` builds, and writes the tests with the code. It runs the fast check while it works.
3. Read the diff, run what it claims, and make a checkpoint commit by path (`wip: build`), new files included. `git diff <base>` does not show untracked files, so an uncommitted new module would reach the Reviewer unseen.
4. Run the scan: `bash <skill folder>/scripts/attack-surface.sh <base> <working copy>`. Then `ncd:reviewer`, one pass over the whole change, and in the same message `ncd:security` when the scan says SURFACE FOUND, with the scan's output in its brief. They run side by side, so it costs no waiting.
5. One fix round for blockers and majors, together with the minors that are cheap. A second only for a blocker or major that is still open.
6. You verify the fixes, run the full suite once, and match each criterion to a test or an observation.

**High.**

1. **Criteria and baseline.** Run the full check once and save the result with the tool versions to `baseline.txt`. Compare the versions with the ones CI installs; even a different patch version can pass here and fail there.
2. **Tests first.** `ncd:qa` writes the acceptance tests. Check that they fail for the right reason, list them in `.team/locked-tests.txt`, make a checkpoint commit.
3. **Build.** `ncd:dev`, against those tests.
4. **Read the diff,** run the acceptance tests yourself, and make a checkpoint commit by path, new files included.
5. **`ncd:reviewer` ∥ `ncd:security`,** in one message, always. A rule that decides on money or approval can be abused without a single line that looks like security. Changing the code on purpose to see whether a test notices (a mutation check) is done once, here, by the Reviewer, and only on the logic that carries the risk.
6. **Fix rounds** per `quality-loop.md`.
7. **`ncd:qc`,** once, on the final state.
8. Clear the task's lines from `locked-tests.txt` and deliver.

For a Full task at high risk, **one Reviewer pass on the design comes before any code.** Defects found there cost a paragraph; the same ones found later cost a round. The Architect answers them once; do not loop on the design until no minor is left.

## What the kind of work changes

| Kind | Difference |
|---|---|
| Bug fix | A test that reproduces the bug comes first, and fails for the reported reason: from QA at high risk, from Dev otherwise. If it cannot be reproduced, stop and tell the owner what was tried |
| Refactor | The current behavior is pinned with tests that pass before the change and pass unchanged after |
| Performance | A repeatable benchmark first. Before and after are measured the same way |
| Migration | Always high. The Architect writes the steps and the rollback. The owner approves before shared data is touched |
| Research | Dev investigates (Analyst for documents) and writes findings with the evidence for each claim → Reviewer re-derives the key figures from the raw data → Reporter writes it up. No branch, no PR |
| Scaffold | Dev → Reviewer ∥ Security. The criteria are commands: clean install, build, lint, tests, the CI file |

## Pace

`Pace:` in the profile, or a flag on the request.

- **thorough** (the default): the checks the risk asks for.
- **fast**: one level lighter. Medium work is checked like low work, except that you also run its new tests and read the whole diff. High-risk work is checked like medium work. **No pace drops Security:** where the scan or the risk asks for it, it runs.

The pace never changes the size or the risk you assessed. In your last message, say in one line which checks the pace left out. You never switch the pace yourself.

## Security

One audit is cheap: it runs beside the review and is short when there is little to attack. What costs is repeating it. So:

- **High risk:** always. **Medium:** when the scan finds a surface. **Low:** never; if the scan finds something, the change was not low, and takes the medium path.
- **The profile's "Security" line** can say `always`: then every medium change is audited, for projects with real users, payments or other people's data. Its "Risk" line names the parts of the project that are always high.
- **The scan errs towards finding.** You may add Security where it found nothing. You may not leave it out where it found something.
- **The Reviewer can call for it:** a report that says "SECURITY NEEDED" starts it.
- **One pass, then only its own blockers and majors are re-checked,** in what their fixes touched.
- **Once per release, on the whole product,** not on a diff: before the first release, before anything goes public or live, and before each release that changed sign-in, permissions, payments or stored personal data. Changes that were safe one by one can be unsafe together.

## A Full task with several pieces

Treat the design's work breakdown as a short backlog. Per piece: build and check at that piece's own risk, checkpoint commit, next piece. Review the pieces that carry the risk as they land, so defects do not pile up; review the rest once, together, at the end. The last gate runs on the whole. Keep the pieces and their state in `assessment.md`.

## Parallel work

Readers always run in parallel. Writers run in parallel only on files that cannot overlap, each in its own worktree: `git worktree add ../<repo>-wt1 -b <branch>`.

- **Two items under one roof at most.** Three branches that touch the same files are slower than three in a row: each merge breaks the others.
- **Neutral worktree names** (`wt1`, `wt2`). A name with a word from the code makes test-name filters match every file.
- **A lock on anything shared.** When two working copies use the same port, database or build folder, every role wraps its runs in one lock command (`flock <lock-file> <command>`). Put it in every brief.
- **A defect in the other side's files** is an integration defect: yours, fixed after both are merged, never a reason to fail the item that found it.
- **After the merge, one integration round:** one Dev with the merged tree and the known defects, then the check the risk asks for. Plan for it.
- **Clean up** the worktrees and branches when their roles have ended and their work is merged.

## Nested Tech Leads

`ncd:tech-lead` runs one backlog item in its own conversation, which keeps yours short. Use it for a high-risk item or one with several pieces; run a medium item yourself. At most two at once. Its brief: `briefs.md`.
