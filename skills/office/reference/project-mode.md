# Project mode: starting from scratch

Use this when there is no project yet, or when the owner asks for a whole product or a multi-milestone piece of work rather than one task. You wear three hats in turn: product, delivery, tech lead. All three are you, because all three need to talk to the owner.

## 0. How to work with the owner

Before anything else, ask the one setting that shapes every gate below (`git-flow.md`, "Approvals"), through the question dialog: ask before each action (recommended), fully automated, or ask but leave some actions to the owner by hand. Say it can be changed at any time. Keep the answer and write it into the profile when the profile is created. In fully automated mode the scope and design gates below become "decide, go on, and report the decision".

Then ask the pace as its own question: thorough (the checks each change's risk asks for, recommended) or fast (one level lighter; `pipelines.md`, "Pace"). It goes on the profile's `Pace:` line and can be changed at any time.

## 1. Product (your product hat)

Find out what the owner wants before anything is designed. If a brainstorming skill is installed, use it (`models-and-skills.md`); otherwise ask one question at a time until you can state:

- who it is for and what they do with it;
- what "working" looks like for a first version;
- what is deliberately left out;
- constraints: platform, stack preferences, budget, deadline, where it will be hosted and published;
- when there are screens: one or two products it should feel like;
- **what will be judged or handed in at the end,** item by item. The plan is made backwards from that list.

Write `.team/product/brief.md` (one page: problem, users, the first version, non-goals, constraints) and `.team/product/backlog.md`:

```markdown
# Backlog

## Milestone 1 — <name>: <the outcome a user gets>
**Finish line:** <what must be true for this milestone to be finished, as a short list that can be ticked>

| ID | Item | Kind | Risk | Depends on | State |
|---|---|---|---|---|---|
| M1-1 | <one deliverable piece> | feature | medium | — | todo |

## Later
- <ideas not yet planned>
```

Each item is one task the pipeline can take: one deliverable, with its own acceptance criteria. Keep the first milestone small enough to finish and use. **Put what people will see early:** one real screen and the documents others wait for come before the tenth improvement behind them.

**Gate:** show the owner the brief and milestone 1 in a message, then ask for approval of the scope through the question dialog.

## 2. Architecture

Brief `ncd:architect` with the product brief and milestone 1. It returns the stack, the structure, the commands, a first rules file, and the work breakdown.

**Gate:** show the owner the decision in a message, then ask each point that needs approval through the question dialog, one at a time.

Then set the project up:

1. Ask the owner the fields only they know, one question at a time through the question dialog, each with options (SKILL.md, "Asking and approvals"). Approvals and pace were already chosen in step 0. Tell them every choice can be changed later.
   - The git flow: simple or full GitFlow, with the comparison from `git-flow.md`.
   - Where it will be published: GitHub, GitLab, nowhere yet.
   - When the flow uses a PR per task, when the remote repo is created: private now and public at launch (recommended), public now, or local only until the end, with no PRs or CI until then.
   - If it will go public or live at the end: whether you may do that yourself once every item is merged, the checks are green and the release is cut. A yes is a one-time standing approval; write it into the profile with those conditions.
   - The delivery mode, the git identity (name and email that will appear in commits, which matters on a public repo), the license, and whether they want reports.
2. Write `.team/profile.md` from the answers and from what was just decided (no Scout needed: you know the rest).
3. Create the repo locally (`git init`, with the flow's long-lived branches) if there is none. If the owner chose to have the remote now, create it before the first task, push the long-lived branches, and set the default branch to the flow's base branch. Creating a remote is a `create-remote` action and making it public always asks (`git-flow.md`, "Approvals").
4. Brief `ncd:dev` to scaffold the structure the Architect described, with a build, a first passing test, the CI workflow (`git-flow.md`, "CI"), a `.gitignore` for the stack, and a short README (what it is, how to run it, how to test it). Ask the owner which license they want before adding one; do not pick it for them. The scaffold's tools (linter, formatter, test runner, type checker) must honor git's ignore rules, including `.git/info/exclude`, so they never scan the team's working folder: turn on the tool's own git-ignore setting rather than naming the folder in a config file, which would be a leak.

## 3. The milestone loop (your delivery hat)

For each backlog item, in dependency order, at most two open at once:

1. Mark it `doing` in the backlog and in `status.md`.
2. Run its path (`pipelines.md`, and `ui.md` or `documents.md` when it is that kind). Medium and smaller: yourself. A high-risk item or one with several pieces: a nested `ncd:tech-lead` (`briefs.md`), which leaves `wip:` commits on the item's branch and returns a compact result.
3. Check the result yourself: read the diff, run the tests, use what is visible.
4. Deliver (`delivery.md`, `git-flow.md`): one branch and one PR per item, checks green, merged per the approval setting, trackers updated. Mark it `done`.
5. **Count against the finish line** and tell the owner in two lines: what is finished, how many are left.
6. What came up on the way and is not needed for the finish line goes to "Later". Do not start it because it is nearby.

Stop and ask the owner when an item turns out to change the scope, needs a new dependency or a paid service, or contradicts the brief.

## 4. End of milestone

1. **Product acceptance (product hat).** Walk through the product brief's first-version outcomes and check each against the running thing, not against the tickets. What a user would notice is missing goes into the backlog.
2. **Security on the whole product,** when `pipelines.md`, "Security" asks for it: the first release, going public or live, changed sign-in, permissions, payments or personal data. Its blockers and majors are fixed before the release.
3. **Demo to the owner.** What works, how to run it, what is not done.
4. **Retrospective (delivery hat).** Look at the defect logs and the rounds across the milestone:
   - What kept coming back in review? → a convention in the profile.
   - Where were briefs unclear? → a note in the profile's "Lessons".
   - Which risks were misjudged: what was checked too much, what slipped through? → the profile's "Risk" line.
   - What did the owner have to say twice? → `ui-direction.md`, or a convention.
   Add at most five lines. A lesson that repeats an existing rule is not added.
5. **Release.** Offer a release of the milestone (`git-flow.md`, "Releases"). The first one is `0.1.0`.
6. **Plan the next milestone** with the owner from the backlog's "Later" list and what acceptance turned up. Gate: the owner approves its scope.

## Resuming

`.team/status.md` and the backlog's State column are the memory. On `continue`, read both, tell the owner where things stand, and pick up the first item that is `doing` or the next `todo`.

**Pausing.** When the owner says to pause: start nothing new. Readers may finish; a writer finishes its current step so the tree is not left half-changed. Write the exact step and what comes next into `status.md`. If they name a point to stop at, go on to that point.

**After an outage** (a closed session, a sleeping machine, a usage limit, a lost connection) every running role is gone, and its work is wherever its files were left.

1. Look at `git status` in each working copy, read the task's `assessment.md` and `defects.md`, run the fast check.
2. Start a fresh role with the saved brief file and what you found. Do not redo finished work. For a dead nested Tech Lead, start a new one: its state is in the task's `assessment.md`.
3. Stop servers a dead role left running.
4. Tell the owner in one line what was lost and what was not.
