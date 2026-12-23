#!/usr/bin/env bash
# PreToolUse hook for Bash, for ncd:* roles only.
# Some commands make Claude Code ask the owner for confirmation in every
# permission mode. A role runs unattended, so such a prompt holds the whole run
# until the owner comes back. This hook refuses those commands at once and says
# what to do instead. It also keeps roles from publishing, and from using the
# git stash, which every worktree of a repository shares.
# It reads the usual forms of a command, not every way a shell can hide one: it
# keeps a role from stopping the run or publishing by habit. What must never be
# possible belongs in Claude Code's own deny rules or in missing credentials.
# Exit 0 = allow. Exit 2 + a line on stderr = refuse.

JQ=${NCD_GUARD_JQ:-jq}
command -v "$JQ" >/dev/null 2>&1 || exit 0
input=$(cat)
agent=$(printf '%s' "$input" | "$JQ" -r '.agent_type // "" | tostring' 2>/dev/null)
[[ $agent == ncd:* ]] || exit 0
cmd=$(printf '%s' "$input" | "$JQ" -r '.tool_input.command // "" | tostring' 2>/dev/null)
[[ -n $cmd ]] || exit 0
cmd+=$'\n'${cmd//\\$'\n'/}  # and once more with lines that end in a backslash joined

refuse() { echo "ncd-office: $1" >&2; exit 2; }

# The commands of a script, one per line: split at ; & | ( ) { } and at the
# shell words that start a new command. Text inside quotes may be split too;
# that can only refuse too much, never too little.
parts=$(printf '%s\n' "$cmd" | sed -E 's/(&&|\|\||[;&|(){}`])/\n/g; s/(^|[[:space:]])(do|then|else|if|while|until|xargs|exec|env|command|nohup|time|timeout([[:space:]]+(-[^[:space:]]+|[0-9.]+[smhd]?|[A-Z]+))+|flock([[:space:]]+-[^[:space:]]+([[:space:]]+[0-9.]+)?)*[[:space:]]+[^[:space:]]+)[[:space:]]+/\n/g' \
  | sed -E "s/(^|[[:space:]])((ba|z|da|k)?sh([[:space:]]+-[a-z]+)*[[:space:]]+-[a-z]*c|eval)[[:space:]]+[\"']?/\\n/g" \
  | sed -E 's/^[[:space:]]+//; s/["'\'']+[[:space:]]*$//; s/^([A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)+//; s#^\\?[\"'"'"']?(/[^[:space:]]*/)?(rm|rmdir|git|gh|glab|sudo|npm|pnpm|yarn|bun)[\"'"'"']?([[:space:]]|$)#\2\3#')
# { } above also splits a brace list (a/{b,c}), so look for that form in the raw text.
brace_rm='(^|[;&|(`[:space:]])(rm|rmdir)[[:space:]][^;&|]*\{[^}]*,'

if [[ $cmd =~ $brace_rm ]] || grep -qE '^(rm|rmdir)[[:space:]]([^#]*[^\\])?[*?]' <<<"$parts"; then
  refuse "a delete with a wildcard or a brace list asks the owner for confirmation and would hold this run. Do not empty a folder: write to a new one from 'mktemp -d'. To remove files, name each one."
fi
if grep -qE '^rm[[:space:]]+(-[A-Za-z-]+[[:space:]]+)*(-[A-Za-z]*[rR][A-Za-z]*|--recursive)[[:space:]].*\$' <<<"$parts"; then
  refuse "a recursive delete of a path held in a variable asks the owner for confirmation and would hold this run. Leave scratch folders where they are and use a new one from 'mktemp -d'."
fi
if grep -qE '^(rm|rmdir)[[:space:]]+(-[A-Za-z-]+[[:space:]]+)*"?(~|\.\.?|/[A-Za-z]*)/?"?([[:space:]]|$)' <<<"$parts"; then
  refuse "a delete of the working folder, its parent, the home folder or a top-level folder asks the owner for confirmation and would hold this run. Name the exact file or subfolder, or leave it and use a new folder from 'mktemp -d'."
fi
if grep -qE '^sudo[[:space:]]' <<<"$parts"; then
  refuse "sudo waits for a password nobody is there to type. Report what needs it instead."
fi
if grep -qE '^git[[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+[[:space:]]+|--[^[:space:]]+[[:space:]]+)*(clean[[:space:]]+(-[A-Za-z]+[[:space:]]+)*-[A-Za-z]*f|reset[[:space:]]+([^-][^[:space:]]*[[:space:]]+|-q[[:space:]]+)*--hard)' <<<"$parts"; then
  refuse "git clean and git reset --hard can destroy work that is not yours. To start from a clean copy, clone or copy the repository into a new folder from 'mktemp -d'; to undo your own change to a file, edit it back or use 'git show <ref>:<file>'."
fi
if grep -qE '^git[[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+[[:space:]]+|--[^[:space:]]+[[:space:]]+)*stash([[:space:]]*$|[[:space:]]+(-|push|pop|apply|drop|clear|save|branch))' <<<"$parts"; then
  refuse "the git stash is shared by every worktree of this repository, so another role's work could be taken or lost. To compare with an earlier version, use 'git show <ref>:<file>' or a copy in a new folder from 'mktemp -d'."
fi
if grep -qE '^git[[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+[[:space:]]+|--[^[:space:]]+[[:space:]]+)*push([[:space:]]|$)|^(npm|pnpm|yarn|bun|cargo|poetry|uv|twine|gem)[[:space:]]+(publish|upload)([[:space:]]|$)|^gh[[:space:]]+api([[:space:]]|[[:space:]].*[[:space:]])((-X|--method)[[:space:]=]*(POST|PUT|PATCH|DELETE)|-[fF]|--(field|raw-field|input)([[:space:]=]|$))|^gh[[:space:]]+(pr[[:space:]]+(create|merge|comment|review|edit|close)|release[[:space:]]+(create|edit|delete)|repo[[:space:]]+(create|edit|delete)|issue[[:space:]]+(create|comment|close|edit))|^glab[[:space:]]+(mr|issue|release|repo)[[:space:]]+(create|merge|note|close|update|delete)' <<<"$parts"; then
  refuse "roles do not push, open or change anything on the remote. The Lead does that. Put what should be published in your report."
fi
exit 0
