# Status and reporting

## status.md

You keep `.team/status.md` current. It is what `status`, `continue` and the Reporter read, so it holds **only what is active and what comes next, in at most sixty lines.** It is rewritten, not appended to.

```markdown
# Status

Updated: <date time>

**Finish line:** <what must be true>. <n> of <m> done.

## Active (at most two)
### <task> — <one-line title>
- Kind / risk: <…>   Branch: <…>   Address to look at: <…>
- Working copy: <path>   Running: <role, brief file, since when>
- Step: <where it is>   Round: <n>
- Next: <the exact next action, so that another session could take it>

## Waiting
- <item>: <on whom, for what, since when>

## Next
- <the following two or three items>

## Later
- <found on the way, not needed for the finish line>

## Decided for the owner
- <date> <what>, because <why>
```

When an item is finished, move it to `.team/log.md` in one line (date, item, result, PR) and delete it here. Reasons, findings and figures belong in the task's folder.

## The report at the end of every task

When the profile asks for reports, brief `ncd:reporter` for a "task finished" draft after delivery and include its text in your final message, under your own summary. Not for low-risk changes.

## Messages the owner sends to others

"Write me the message for An" is answered with the message, ready to paste, and nothing before it. Write it yourself; it needs no role. One purpose per message, the names and forms of address from the profile's "People", the link when there is one, what the reader must do and by when. Nothing about how the work is organized, and nothing between the owner and someone else that the reader need not know.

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
- **Skills:** the prose-polishing skill from `models-and-skills.md`, "Borrowed skills, by job", if installed.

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
