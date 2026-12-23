# Changelog

## 0.2.3 - 2026-12-24

### Fixed

- The file hook follows a link whose target ends in a slash to the right folder. Before, a project opened through such a link was not protected.
- The command hook reads a command after a comment line that ends in a backslash.

## 0.2.2 - 2026-12-24

### Fixed

- The attack-surface scan reads new files with accented or quoted names, files that are not UTF-8, and says so when git will not show a file as text.
- Locked tests stay protected when the project is opened through a link (0.2.1 lost this), and when a locked test is itself a link.
- The command hook reads commands that continue on the next line, and every order of options in `gh api`.

## 0.2.1 - 2026-12-24

### Fixed

- The attack-surface scan also reads removed lines and deleted files, so a change that takes a permission check away gets its security audit. It recognizes names such as `has_permission` and `hasPermission`, reads code that follows a comment, cannot be misled by an added line that looks like a file header, and asks for an audit when a new file cannot be read.
- The file hook follows links, so a link in a temporary folder no longer leads around the rules for the project.
- The command hook also reads `bash -c`, `eval`, full paths such as `/usr/bin/git`, and `gh api` calls that write.

## 0.2.0 - 2026-12-24

### Changed

- **Risk decides the checks.** Each change is low, medium or high risk. Wording and spacing take an edit, a look and CI. Ordinary work takes one review, with a security audit beside it when there is something to attack. Money, permissions, stored data and the like keep the full path: tests first, review and security side by side, a last gate.
- **Minors no longer start rounds.** They are fixed in one batch that the Lead verifies. The last gate says NO-GO only for a blocker or a major.
- **Fast** now means one level lighter than the risk asks for.
- The main skill file is less than half its former length, so all of it survives a context compaction.
- `status.md` holds only what is active and what comes next; finished work moves to `log.md`.
- Dev writes the tests with the code on ordinary work. QA writes acceptance tests first where a mistake is costly. Mistakes in QA's tests are collected and fixed in one go.

### Added

- **A path for anything a person looks at:** a direction from a real reference, one real screen shown before the rest is built, one fixed address to look at, a checklist of what people notice first.
- **A Designer role** that uses the running product, watches it change frame by frame, and says what the owner would send back.
- **A scan for attack surface** decides whether a Security audit runs on ordinary work, so that it no longer depends on the Lead's judgment. High-risk work is always audited, no pace drops the audit, and the whole product is audited once before a release.
- **A path for documents:** sources close first, derived documents after, whole documents are read.
- **A finish line** in every milestone, with a count of what is left, and at most two items open at once.
- People, trackers, the address to look at and the project's own risks in the profile.
- A hook that refuses commands which would stop a role at a confirmation prompt, the shared git stash, and publishing by a role.
- Roles compact their conversation at 200,000 to 250,000 tokens; a nested Tech Lead keeps its cache for an hour. Needs Claude Code 2.1.296 or later; older versions ignore it.

### Fixed

- The session note was missing when a session was opened in the parent folder of the project.
- After a compaction, the note says what to read again.
- Roles could not write helper scripts in temporary folders.
- A role whose folder had been removed could no longer write its own task files, and locked tests were no longer protected from it.
- QA could not edit test configuration and some common test folders.

## 0.1.0 - 2026-12-09

First public version.

- One command, `/ncd:office`, that sizes a task and runs it through a team of role subagents: Scout, Analyst, Architect, Dev, QA, Reviewer, Security, QC, Reporter, Helper and a nested Tech Lead.
- `init` for existing projects and a project mode for starting from nothing, with a product brief, a design, a backlog and milestones.
- Three sizes (Light, Standard, Full), eight work types, and a thorough and a fast pace.
- Approvals: ask before each outward action by default, fully automated on the owner's word, or by hand per action.
- Simple flow or full GitFlow, Conventional Commits, CI from the start, releases; GitHub and GitLab.
- Borrowed skills: each role uses the installed skills that fit its job.
- Reports and messages in the owner's voice.
- A hook that keeps each role to the files of its job, and a hook for automatic use.
