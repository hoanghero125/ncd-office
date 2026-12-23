#!/usr/bin/env bash
# PreToolUse hook for the Agent tool: when the calling session runs on a model
# above Opus, the judgment roles must be started with an explicit model.
# Without one they inherit the caller's model and cost far more than needed.
# Exit 0 allows the call; exit 2 blocks it and tells the caller what to pass.

JQ=${NCD_GUARD_JQ:-jq}
command -v "$JQ" >/dev/null 2>&1 || exit 0

input=$(cat)
field() { printf '%s' "$input" | "$JQ" -r "$1 // \"\" | tostring" 2>/dev/null; }

role=$(field '.tool_input.subagent_type')
case $role in
  ncd:analyst|ncd:reviewer|ncd:security|ncd:qc|ncd:designer|ncd:tech-lead) ;;
  *) exit 0 ;;
esac

# An explicit model on the call is the caller's decision.
[[ -n $(field '.tool_input.model') ]] && exit 0

# The owner lifted the ceiling: in the settings, or for this request (--max).
settings=${NCD_SETTINGS:-$HOME/.claude/ncd-office/settings.md}
if [[ -f $settings ]] && grep -qiE '^[[:space:]]*ceiling:[[:space:]]*none' "$settings"; then exit 0; fi
if field '.tool_input.prompt' | grep -qiE '^[[:space:]]*\**ceiling:?\**[[:space:]]*lifted'; then exit 0; fi

# The caller's model is the last one recorded in its transcript.
transcript=$(field '.transcript_path')
[[ -n $transcript && -f $transcript ]] || exit 0
model=$(tail -c 400000 "$transcript" 2>/dev/null | grep -o '"model":"claude-[a-z0-9.-]*"' | tail -1)
case $model in
  *mythos*|*fable*) ;;
  *) exit 0 ;;
esac

echo "ncd-office: this session runs on a model above Opus, and ${role} was started without a model, so it would inherit that model. Start it again with model: opus (the ceiling in reference/models-and-skills.md). If the owner asked for --max, put the line 'Ceiling: lifted' in the brief instead." >&2
exit 2
