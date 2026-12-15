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

# The note every session in such a project gets.
note='This project is set up for ncd-office (its profile is .team/profile.md at the workspace root, with Auto: on). When the user gives you work that changes code, tests, configuration or project documents, or asks for an investigation or a report for someone else, handle it by invoking the ncd:office skill with the user'\''s request as its argument, without waiting to be asked. Answer plain questions, explanations and conversation directly, without the team. If the user says not to use the team for something, do not. The user can turn this off with /ncd:office auto off. When this session runs on a model above Opus (Fable, Mythos), start ncd:analyst, ncd:reviewer, ncd:security, ncd:qc and ncd:tech-lead with model: opus on the call; ncd:dev and ncd:qa run on Sonnet unless a third fix round needs more. If the conversation was compacted, read the ncd:office skill again before you start another role. If you are a subagent, ignore this note.'

# What this session is costing, from what the harness passes in on stdin:
# a long or often-compacted conversation, and a main model above Opus.
JQ=${NCD_GUARD_JQ:-jq}
advice=""
if [[ ! -t 0 ]] && command -v "$JQ" >/dev/null 2>&1; then
  # One line of JSON. A time limit, so a caller that sends nothing cannot hang the hook.
  input=""; IFS= read -r -t 2 input || true
  transcript=$(printf '%s' "$input" | "$JQ" -r '.transcript_path // ""' 2>/dev/null)
  if [[ -n $transcript && -f $transcript ]]; then
    compactions=$(grep -c '"subtype":"compact_boundary"' "$transcript" 2>/dev/null)
    megabytes=$(( $(wc -c < "$transcript" 2>/dev/null || echo 0) / 1048576 ))
    model=$(tail -c 400000 "$transcript" 2>/dev/null | grep -o '"model":"claude-[a-z0-9.-]*"' | tail -1)
    if (( ${compactions:-0} >= 3 || megabytes >= 25 )); then
      advice+=" Usage: this conversation is long (${megabytes} MB, compacted ${compactions:-0} times), and every turn now re-reads all of it. At the next natural stop (an item merged, a question answered) tell the owner once, in one line, that a new session with /ncd:office continue will cost far less, and that nothing is lost because the state is in .team/status.md."
    fi
    case $model in
      *mythos*|*fable*)
        advice+=" Usage: this session runs on a model above Opus. When the work ahead is routine (building backlog items, fixes, documents), tell the owner once, in one line, that /model opus for the main session saves the most, and that the top model is worth switching back to for product and architecture decisions." ;;
    esac
  fi
fi

if command -v "$JQ" >/dev/null 2>&1; then
  "$JQ" -cn --arg c "$note$advice" '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:$c}}'
else
  printf '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$note"
fi
