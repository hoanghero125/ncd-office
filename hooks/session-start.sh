#!/usr/bin/env bash
# SessionStart hook: in a project set up with /ncd:office init, tell the main
# session to hand work to the team without being asked, and after a context
# compaction tell it what to read again. Prints nothing in other projects.

start=${CLAUDE_PROJECT_DIR:-$PWD}
JQ=${NCD_GUARD_JQ:-jq}
has_jq=0; command -v "$JQ" >/dev/null 2>&1 && has_jq=1

# Profiles that apply here: the nearest .team/profile.md at or above the start
# folder; for a git worktree, the one in the repo's main checkout; otherwise any
# one or two folders below, because a session is often opened in the parent
# folder of the project.
find_profiles() {
  local dir=$1 common p
  while [[ -n $dir ]]; do
    if [[ -f $dir/.team/profile.md ]]; then echo "$dir/.team/profile.md"; return; fi
    [[ $dir == / ]] && break
    dir=$(dirname "$dir")
  done
  if common=$(git -C "$1" rev-parse --path-format=absolute --git-common-dir 2>/dev/null); then
    dir=$(dirname "$common")
    if [[ -f $dir/.team/profile.md ]]; then echo "$dir/.team/profile.md"; return; fi
  fi
  for p in "$1"/*/.team/profile.md "$1"/*/*/.team/profile.md; do
    [[ -f $p ]] && echo "$p"
  done
}

profiles=()
while IFS= read -r p; do
  [[ -n $p ]] || continue
  grep -qiE '^auto:[[:space:]]*off' "$p" && continue
  profiles+=("$p")
done < <(find_profiles "$start" | head -5)
((${#profiles[@]})) || exit 0

root=$(dirname "$(dirname "${profiles[0]}")")
if ((${#profiles[@]} == 1)); then
  where="The project in $root is set up for ncd-office (profile: ${profiles[0]}, Auto: on)."
  scope="When the user gives you work in it that"
else
  where="These projects are set up for ncd-office (Auto: on), one profile each:"
  for p in "${profiles[@]}"; do where+=" $p;"; done
  scope="When the user gives you work in one of them that"
fi
note="$where $scope changes code, tests, configuration or project documents, or asks for an investigation or a report for someone else, handle it by invoking the ncd:office skill with the user's request as its argument, without waiting to be asked. Answer plain questions, explanations and conversation directly, without the team. If the user says not to use the team for something, do not. The user can turn this off with /ncd:office auto off."

# What the harness passes on stdin: why the session started, and its transcript.
# One line of JSON, with a time limit so a caller that sends nothing cannot hang it.
source=""; transcript=""
if ((has_jq)) && [[ ! -t 0 ]]; then
  input=""; IFS= read -r -t 2 input || true
  source=$(printf '%s' "$input" | "$JQ" -r '.source // ""' 2>/dev/null)
  transcript=$(printf '%s' "$input" | "$JQ" -r '.transcript_path // ""' 2>/dev/null)
fi

if [[ $source == compact ]]; then
  refs=$(cd "$(dirname "${BASH_SOURCE[0]}")/../skills/office/reference" 2>/dev/null && pwd)
  note+=" This conversation was just compacted. Only the start of the ncd:office skill text may still be with you, and none of its reference files. If a run is under way, read these before you start or answer another role: .team/status.md, then pipelines.md and quality-loop.md in $refs, and ui.md or documents.md there when the work in hand is that kind."
fi

if [[ -n $transcript && -f $transcript ]]; then
  compactions=$(grep -c '"subtype":"compact_boundary"' "$transcript" 2>/dev/null)
  model=$(tail -c 400000 "$transcript" 2>/dev/null | grep -o '"model":"claude-[a-z0-9.-]*"' | tail -1)
  if (( ${compactions:-0} >= 2 )); then
    note+=" Usage: this conversation has been compacted ${compactions} times, and every turn re-reads all of what it holds. At the next natural stop (an item merged, a question answered) tell the user once, in one line: a new session with /ncd:office continue costs far less and loses nothing, and /autocompact 200k keeps any session smaller. Before you say it, make sure .team/status.md holds the exact next step."
  fi
  case $model in
    *mythos*|*fable*)
      note+=" Usage: this session runs on a model above Opus. Start ncd:analyst, ncd:reviewer, ncd:security, ncd:qc, ncd:designer and ncd:tech-lead with model: opus on the call. When the work ahead is routine, tell the user once, in one line, that /model opus for the main session saves the most." ;;
  esac
fi

for p in "${profiles[@]}"; do
  st=$(dirname "$p")/status.md
  if [[ -f $st ]] && (( $(wc -c < "$st") > 12000 )); then
    note+=" $st has grown to $(( $(wc -c < "$st") / 1024 )) KB. Move everything that is finished to log.md beside it, so that status.md again holds only what is active and what comes next."
  fi
done

note+=" If you are a subagent, ignore this note."
if ((has_jq)); then
  "$JQ" -cn --arg c "$note" '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:$c}}'
else
  esc=${note//\\/\\\\}; esc=${esc//\"/\\\"}
  printf '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$esc"
fi
