# Assessment and pipelines

## Assess

Decide four things and write them to `.team/tasks/<task>/assessment.md` (ten lines, not an essay). `<task>` is a short slug; use the ticket or story ID when there is one.

**Work type**

| Type | It is this when |
|---|---|
| Feature | New behavior is asked for |
| Bug fix | Existing behavior is wrong |
| Refactor | Structure changes, behavior must not |
| Performance | The goal is a number: time, memory, cost |
| Migration | Schema, data, platform or major dependency moves |
| Research | The output is knowledge: an investigation, a comparison, a test campaign |
| Tests / docs | Only tests or documentation change |
| Scaffold | A new project's skeleton: build, lint, tests, CI, README |

**Size**

| Size | Signs |
|---|---|
| Light | A few lines in one place that fix or adjust behavior that already exists, and the request leaves nothing to decide |
| Standard | One module or a few files; the approach is clear from the existing code. Also any new function, option or behavior others will call, however small, and any change where you had to choose something the request did not say |
| Full | Several modules, or any of: new schema, public API change, new dependency, auth or permission change, shared data, an approach that has to be designed |

When unsure between two sizes, take the larger. The owner can override with `light` or `go full`.

**Existing artifacts.** Look for a spec or ticket, a design, tests, a plan (including ones written earlier by other skills, for example under `docs/superpowers/`). For each: exists → follow it; partial → the matching role fills only the gaps; missing → the matching role writes it.

**Roles.** From the tables below. Add what `--with` names.

## Pipelines by size

| Size | Pipeline |
|---|---|
| Light | Dev → Reviewer → you run the tests (see SKILL.md) |
| Standard | (Analyst if the spec is missing) → QA writes tests → Dev → Reviewer ∥ Security ∥ QA runs tests → QC |
| Full | Analyst → Architect → owner approves the design → QA writes tests → Dev → Reviewer ∥ Security ∥ QA runs tests → QC |

## What the work type changes

| Type | Difference |
|---|---|
| Feature | None |
| Bug fix | QA first writes a test that reproduces the bug and confirms it fails for the reported reason. If the bug cannot be reproduced, stop and tell the owner what was tried |
| Refactor | QA pins current behavior with tests that pass before the change. QC confirms the same tests pass unchanged after |
| Performance | QA writes a repeatable benchmark and records the baseline. QC compares before and after, measured the same way |
| Migration | Always Full. The Architect writes the steps and the rollback plan. Owner approval before anything touches shared data |
| Research | Dev investigates (Analyst if it is documents only) and writes findings with the evidence for each claim → Reviewer re-derives the key figures from the raw data → Reporter writes it up. No QC, no branch needed, no PR |
| Tests / docs | Dev → Reviewer. No QA, Security or QC |
| UI work (on top of its type) | The acceptance criteria name the window sizes and the states to check: at least a phone, a common laptop (1366 x 768 or 1280 x 800), a large desktop, and the longest content each block can show. QA's tests measure layout at those sizes (overlap, minimum sizes, nothing cut off), not only at one default window. Dev saves screenshots of each to the task folder. You look at them before review, and the Reviewer still reviews: your look does not replace it |
| Scaffold | Dev → Reviewer ∥ Security → QC. QA cannot write tests before a test runner exists, so the acceptance criteria are command-level checks (clean install, build, lint, tests, the CI file) that QC runs. Say so in the assessment |

## The Standard pipeline, step by step

1. **AC.** If a spec exists, have `ncd:helper` copy its acceptance criteria into `.team/tasks/<task>/ac.md`, or do it yourself if it is short. If the spec is missing or thin, brief `ncd:analyst`. Answer or ask its blocking questions before going on.
2. **Baseline.** Run the project's test command once and save the result to `.team/tasks/<task>/baseline.txt`. QC compares against it.
3. **Tests first.** Brief `ncd:qa` (job 1). When it returns, check that the tests exist and fail for the right reason, add their paths to `.team/locked-tests.txt`, and make a checkpoint commit.
4. **Build.** Brief `ncd:dev` with the AC, the design if any, the files, the decisions, and the acceptance tests as the target.
5. **Check Dev's claim.** Read the diff. Run the tests yourself.
6. **Review, security and test, in parallel.** Brief `ncd:reviewer`, `ncd:security` and `ncd:qa` (job 2) in one message. Security runs on every Standard and Full code change; on a change with nothing to attack its report is short. It is skipped only for Research and Tests / docs.
7. **Fix rounds** per `quality-loop.md`.
8. **QC.** Brief `ncd:qc`. `NO-GO` goes back into the fix loop and counts as a round.
9. Clear this task's lines from `.team/locked-tests.txt`. Deliver.

For Full, the Architect runs after the Analyst. Show the owner the design decision and the points that need approval, and wait. Its work breakdown tells you whether Dev's work splits into pieces.

## Fast mode

The owner's choice: faster, with somewhat less caught. On when the profile says `Pace: fast` or the request carries `--fast`; `--thorough` on a request overrides the profile for that task. Say "fast mode" in the announce line. Light tasks do not change.

| Step | Thorough (the default) | Fast |
|---|---|---|
| Tests | QA writes acceptance tests first, then Dev builds | Dev writes the tests with the code, from the acceptance criteria you wrote. No separate QA run |
| Review | Reviewer and Security side by side | One pass by the Reviewer, which also covers the security checklist. Security still runs on its own when the change touches input handling, auth, secrets, file paths, shell commands, dependencies or CI |
| Fix rounds | up to three | one. A blocker, or a regression caused by the fix itself, gets another pass and you tell the owner. Anything else still open is listed |
| The full suite | you after Dev, QA in its run, QC, and again after each fix round | you once before QC, and QC. Roles iterate on the profile's `Fast check` at either pace |
| QC | re-runs everything, maps each criterion to evidence, mutation checks | re-runs the full suite once and maps each criterion to evidence. No mutation checks |
| A Full task in pieces | review per piece when pieces are independent | build all pieces, then one review of the whole change |

What fast mode never drops: an independent Reviewer on every change, QC on Standard and Full work, your own run of the checks and reading of the diff, the leak check, approvals, and everything under "Always ask". The agent that wrote the code still never decides it is correct.

Tell the owner at the end which checks were skipped because of fast mode, in one line, so the result is not mistaken for a thorough one. Keep it apart from what the size leaves out: a Light task has no QC at either pace, and that is not fast mode's doing.

Fast mode changes how much is checked, never the size. Size the task first, by the rules above, as if the pace were thorough.

## A Full task with several pieces

When the Architect's work breakdown has more than one piece, do not hand the whole thing to one Dev in one brief. Treat the pieces as a short backlog, in the breakdown's order:

1. Per piece: QA writes that piece's acceptance tests → Dev builds it → you read the diff and run the tests → checkpoint commit.
2. A piece that is large or risky on its own gets Reviewer ∥ Security ∥ QA before the next piece starts, so defects do not pile up.
3. When all pieces are in: Reviewer ∥ Security ∥ QA on the whole change, then QC on the whole change. These always run on the combined result, whatever ran per piece.
4. Independent pieces may run in parallel, each in its own worktree (below).

Record the pieces and their state in `.team/tasks/<task>/assessment.md`, so the task can be resumed between pieces.

## Parallel work

**The rule:** agents that only read may always run in parallel. Agents that write run in parallel only when they cannot touch the same files. Never more than three agents at once. If you are not sure pieces are independent, run them one after another.

| Always fine in parallel | Why |
|---|---|
| Reviewer ∥ Security ∥ QA running tests | None of them changes the code |
| Scout ∥ Analyst | One writes the profile, the other the spec |
| Several investigators on a research task | Each writes its own findings file |
| Helper chores alongside anything | They only fetch and summarize |

**Two writers never share a working copy.** To run writers in parallel (several Devs on independent pieces, or QA writing tests while Dev builds from a precise design):

1. Confirm independence: the pieces touch different files and share no interface that is still undecided. The Architect's work breakdown should say so.
2. From the task branch, create one git worktree and branch per writer: `git worktree add ../<repo>-wt-<piece> -b <task-branch>-<piece>`.
3. Brief each writer with its worktree path as its working directory and its own file scope.
4. When they return, check each one's diff and tests in its worktree.
5. Merge the piece branches into the task branch one at a time, running the tests after each. A conflict means the pieces were not independent: resolve it by briefing one Dev with both diffs, not by guessing.
6. Remove the worktrees and the piece branches.

Review and QC always run on the merged result.

**What parallel work needs**

- **Neutral worktree names** (`wt1`, `wt2`). A name that contains a word from the code (`scan`, `auth`) makes test-name filters match every file under it.
- **A lock on anything shared.** When the suites of two working copies use the same port, database or build folder, every role wraps its runs in one lock command (`flock <lock-file> <command>`). Put it in every brief.
- **Limits.** At most three roles at once under one lead, and at most two nested Tech Leads at once, each on its own item in its own worktree, and only when the design says the items own different files.
- **Integration defects.** A defect one side finds in the other side's files is logged as an integration defect (`quality-loop.md`, "What counts as a round"). It is yours, it is fixed after both are merged, and it does not fail the item that found it.
- **An integration round afterwards.** The pieces have never run together. After the merges, brief one Dev with the merged tree and the known integration defects, then run the Reviewer and QC on the result. Plan for it; it is not a sign that something went wrong.
