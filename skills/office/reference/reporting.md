# Status and reporting

## status.md

You keep `.team/status.md` current. It is what `status`, `continue` and the Reporter read. Update it when a task starts, at each step change, when it blocks, and when it ends.

```markdown
# Status

Updated: <date time>

## Active
### <task> — <one-line title>
- Type / size: <…>   Branch: <…>   Repo: <…>
- Step: <where in the pipeline>   Round: <n>
- Next: <the exact next action>
- Blocked on: <owner decision | nothing>
- Open questions: <count, see tasks/<task>/questions.md>

## Done
- <date> <task> — <result in one line; branch or PR>

## Waiting on others
- <who> — <what was asked, when>
```

Keep it short. Detail lives in the task folders.

## The report at the end of every task

After delivery, brief `ncd:reporter` for a "task finished" draft and include its text in your final message to the owner, under your own summary. Skip it only when the profile says the project has no reports, or the owner said they do not want one.

## `/ncd:office report …`

| Request | Kind | Sources to give the Reporter |
|---|---|---|
| `report` or `report <task>` | Task finished, or progress if it is not done | The task folder, the diff, `status.md` |
| `report today` / `report week` | Daily or weekly summary | `status.md`, every task folder touched in the period, the owner's commits in the period across the workspace's repos |
| `report blocker` | Blocker update | `status.md`, the task's `questions.md` and `defects.md` |
| `report questions` | Questions for a PM, lead or ticket author | The task's `questions.md` |

If the request names a reader or a channel ("for the client", "as a chat message"), pass that on.

## The Reporter's brief

Add to the standard brief:

- **Kind** of report and the **reader**.
- **Sources:** the exact files and the git range or dates.
- **Rules:** the profile's "Reporting" section, and the path of the project's own reporting rules file if it has one. Say that these win over the Reporter's default shape.
- **Voice:** `~/.claude/ncd-office/voice.md`, if it exists.
- **Save to:** where the profile says reports are kept, or `.team/tasks/<task>/report.md`.
- **Skills:** the prose-polishing skill from SKILL.md, "Borrowed skills", if installed.

## Checking the draft

Read it before you show it. It is the owner's name on it.

- Every statement matches the evidence. Nothing unfinished is described as done.
- No trace of the process: no agents, roles, rounds, `.team/`, or private paths.
- It follows the project's rules for language, length and layout.
- A reader with two minutes knows what happened and what they must decide.

Fix small things yourself. Send larger problems back to the same Reporter.

## The voice file

`~/.claude/ncd-office/voice.md` holds the owner's writing style and a few of their past reports and messages. It applies across projects.

- If it does not exist the first time a report is wanted, say so in one line and offer to create it from two or three reports or messages the owner pastes. Go on without it meanwhile.
- When the owner edits a draft and shows you the result, compare the two and add what changed to the voice file as a short rule with the example. Their edit is the best evidence of their voice.

Nothing is ever sent for the owner. The report is text they copy.
