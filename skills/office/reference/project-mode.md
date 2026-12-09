# Project mode: starting from scratch

Use this when there is no project yet, or when the owner asks for a whole product or a multi-milestone piece of work rather than one task. You wear three hats in turn: product, delivery, tech lead. All three are you, because all three need to talk to the owner.

## 0. How to work with the owner

Before anything else, ask the one setting that shapes every gate below (`git-flow.md`, "Approvals"), through the question dialog: ask before each action (recommended), fully automated, or ask but leave some actions to the owner by hand. Say it can be changed at any time. Keep the answer and write it into the profile when the profile is created. In fully automated mode the scope and design gates below become "decide, go on, and report the decision".

Then ask the pace as its own question: thorough (every check, recommended) or fast (lighter checks for speed; `pipelines.md`, "Fast mode"). It goes on the profile's `Pace:` line and can be changed at any time.

## 1. Product (your product hat)

Find out what the owner wants before anything is designed. If a brainstorming skill is installed, use it (`models-and-skills.md`); otherwise ask one question at a time until you can state:

- who it is for and what they do with it;
- what "working" looks like for a first version;
- what is deliberately left out;
- constraints: platform, stack preferences, budget, deadline, where it will be hosted and published.

Write `.team/product/brief.md` (one page: problem, users, the first version, non-goals, constraints) and `.team/product/backlog.md`:

```markdown
# Backlog

## Milestone 1 — <name>: <the outcome a user gets>
| ID | Item | Type | Size | Depends on | State |
|---|---|---|---|---|---|
| M1-1 | <one deliverable piece> | feature | Standard | — | todo |

## Later
- <ideas not yet planned>
```

Each item is one task the pipeline can take: one deliverable, with its own acceptance criteria. Keep the first milestone small enough to finish and use.

**Gate:** show the owner the brief and milestone 1 in a message, then ask for approval of the scope through the question dialog.

## 2. Architecture

Brief `ncd:architect` with the product brief and milestone 1. It returns the stack, the structure, the commands, a first rules file, and the work breakdown.

**Gate:** show the owner the decision in a message, then ask each point that needs approval through the question dialog, one at a time.

Then set the project up:

1. Ask the owner the fields only they know, one question at a time through the question dialog, each with options (SKILL.md, "Asking the owner"). Approvals and pace were already chosen in step 0. Tell them every choice can be changed later.
   - The git flow: simple or full GitFlow, with the comparison from `git-flow.md`.
   - Where it will be published: GitHub, GitLab, nowhere yet.
   - When the flow uses a PR per task, when the remote repo is created: private now and public at launch (recommended), public now, or local only until the end, with no PRs or CI until then.
   - If it will go public or live at the end: whether you may do that yourself once every item is merged, the checks are green and the release is cut. A yes is a one-time standing approval; write it into the profile with those conditions.
   - The delivery mode, the git identity (name and email that will appear in commits, which matters on a public repo), the license, and whether they want reports.
2. Write `.team/profile.md` from the answers and from what was just decided (no Scout needed: you know the rest).
3. Create the repo locally (`git init`, with the flow's long-lived branches) if there is none. If the owner chose to have the remote now, create it before the first task, push the long-lived branches, and set the default branch to the flow's base branch. Creating a remote is a `create-remote` action and making it public always asks (`git-flow.md`, "Approvals").
4. Brief `ncd:dev` to scaffold the structure the Architect described, with a build, a first passing test, the CI workflow (`git-flow.md`, "CI"), a `.gitignore` for the stack, and a short README (what it is, how to run it, how to test it). Ask the owner which license they want before adding one; do not pick it for them. The scaffold's tools (linter, formatter, test runner, type checker) must honor git's ignore rules, including `.git/info/exclude`, so they never scan the team's working folder: turn on the tool's own git-ignore setting rather than naming the folder in a config file, which would be a leak.

## 3. The milestone loop (your delivery hat)

For each backlog item, in dependency order:

1. Mark it `doing` in the backlog and in `status.md`.
2. Run the task pipeline for it (`pipelines.md`).
   - Small projects: run it yourself in the main session.
   - Long milestones: hand the item to a nested `ncd:tech-lead` to keep your context small. Its brief (`briefs.md`) carries the item and the design's own entry for it, the profile path, the pace, the models for the judgment roles, the working directory and branch, and the absolute paths of this skill's reference files (`pipelines.md`, `briefs.md`, `quality-loop.md`, `models-and-skills.md`). It returns a compact result and leaves the changes uncommitted.
3. Check the result yourself: read the diff, run the tests.
4. Deliver per `delivery.md` and `git-flow.md`: one branch and one PR per item, checks green, merged per the approval setting. Mark the item `done`.
5. Independent items may run in parallel, each in its own worktree (`pipelines.md`, "Parallel work"), within the limits there. Expect an integration round after they merge.
6. While a slow CI run is going, start the next item, or the changelog, or the next brief.

Stop and ask the owner when an item turns out to change the scope, needs a new dependency or a paid service, or contradicts the brief.

## 4. End of milestone

1. **Product acceptance (product hat).** Walk through the product brief's first-version outcomes and check each against the running thing, not against the tickets. What a user would notice is missing goes into the backlog.
2. **Demo to the owner.** What works, how to run it, what is not done.
3. **Retrospective (delivery hat).** Look at the defect logs and the rounds across the milestone:
   - What kept coming back in review? → a convention in the profile.
   - Where were briefs unclear? → a note in the profile's "Lessons".
   - Which sizes were misjudged? → a note in "Lessons".
   Add at most five lines. A lesson that repeats an existing rule is not added.
4. **Release.** Offer a release of the milestone (`git-flow.md`, "Releases"). The first one is `0.1.0`.
5. **Plan the next milestone** with the owner from the backlog's "Later" list and what acceptance turned up. Gate: the owner approves its scope.

## Resuming

`.team/status.md` and the backlog's State column are the memory. On `continue`, read both, tell the owner where things stand, and pick up the first item that is `doing` or the next `todo`.

After an outage, follow SKILL.md, "Pausing and resuming".
