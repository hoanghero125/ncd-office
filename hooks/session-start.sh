#!/usr/bin/env bash
# SessionStart hook: in a project set up with /ncd:office init, tell the main
# session to hand work to the team without being asked. Prints nothing otherwise.

start=${CLAUDE_PROJECT_DIR:-$PWD}

# The workspace root is the nearest folder at or above the start that holds
# .team/profile.md, or (for a git worktree) the repo's main checkout.
find_profile() {
  local dir=$1 common
  while [[ -n $dir ]]; do
    if [[ -f $dir/.team/profile.md ]]; then echo "$dir/.team/profile.md"; return; fi
    [[ $dir == / ]] && break
    dir=$(dirname "$dir")
  done
  common=$(git -C "$1" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || return
  dir=$(dirname "$common")
  [[ -f $dir/.team/profile.md ]] && echo "$dir/.team/profile.md"
}

profile=$(find_profile "$start")
[[ -n $profile ]] || exit 0
grep -qiE '^auto:[[:space:]]*off' "$profile" && exit 0

cat <<'JSON'
{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"This project is set up for ncd-office (its profile is .team/profile.md at the workspace root, with Auto: on). When the user gives you work that changes code, tests, configuration or project documents, or asks for an investigation or a report for someone else, handle it by invoking the ncd:office skill with the user's request as its argument, without waiting to be asked. Answer plain questions, explanations and conversation directly, without the team. If the user says not to use the team for something, do not. The user can turn this off with /ncd:office auto off. When this session runs on a model above Opus (Fable, Mythos), start ncd:analyst, ncd:reviewer, ncd:security, ncd:qc and ncd:tech-lead with model: opus on the call; ncd:dev and ncd:qa run on Sonnet unless a third fix round needs more. If the conversation was compacted, read the ncd:office skill again before you start another role. If you are a subagent, ignore this note."}}
JSON
