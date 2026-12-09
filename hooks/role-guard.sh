#!/usr/bin/env bash
# PreToolUse hook: limits which files each ncd:* role may write.
# Exit 0 = allow. Exit 2 + one line on stderr = block.

block() { echo "$1" >&2; exit 2; }
lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

# 1. No jq -> allow.
JQ=${NCD_GUARD_JQ:-jq}
command -v "$JQ" >/dev/null 2>&1 || exit 0

# 2. Only ncd:* agents are guarded.
input=$(cat)
# The values are read one per line, so a line break inside one of them would
# shift the others. The first line counts such values; any is refused below.
{
  IFS= read -r multiline
  IFS= read -r agent_type
  IFS= read -r cwd
  IFS= read -r path
} < <(printf '%s' "$input" | "$JQ" -r '
  ([.agent_type, .cwd, .tool_input.file_path, .tool_input.notebook_path]
    | map(select(type == "string" and test("[\\n\\r]"))) | length | tostring),
  (.agent_type // "" | tostring | split("\n")[0] // ""),
  (.cwd // "" | tostring | split("\n")[0] // ""),
  (.tool_input.file_path // .tool_input.notebook_path // "" | tostring | split("\n")[0] // "")' 2>/dev/null)

[[ $agent_type == ncd:* ]] || exit 0
role=$(lower "${agent_type##*:}")
if [[ $multiline != 0 ]]; then
  echo "ncd-office: a path or folder name with a line break in it is refused for the $role role." >&2
  exit 2
fi

# 3. Absolute, slash-separated path with . and .. resolved.
[[ -n $path ]] || exit 0

# Backslashes -> /, drive paths (C:\x) -> /c/x (Git Bash form).
slashes() {
  local p=${1//\\//}
  if [[ $p =~ ^([A-Za-z]):(/.*)?$ ]]; then
    p="/$(lower "${BASH_REMATCH[1]}")${BASH_REMATCH[2]}"
  fi
  echo "$p"
}

normalize() {
  local p seg
  p=$(slashes "$1")
  local -a parts out=()
  IFS=/ read -ra parts <<< "$p"
  for seg in "${parts[@]}"; do
    case $seg in
      ''|.) ;;
      ..) ((${#out[@]})) && unset 'out[${#out[@]}-1]' ;;
      *)
        if ((windows)); then
          # Windows treats "name.", "name " and "name:stream" as "name".
          seg=${seg%%:*}
          seg=${seg%"${seg##*[!. ]}"}
        fi
        [[ -n $seg ]] && out+=("$seg")
        ;;
    esac
  done
  local IFS=/
  echo "/${out[*]}"
}

# Windows-only path rules apply only on a Windows host (Git Bash, MSYS, Cygwin).
# On other systems a trailing dot or a colon is part of a real, different name.
windows=0
case ${NCD_GUARD_OS:-$OSTYPE} in msys*|cygwin*|win32*|windows*) windows=1 ;; esac
# Also when the target is clearly a Windows drive: C:\x, back-slashed paths, or WSL's /mnt/c/.
for wp in "$cwd" "$path"; do
  if [[ $wp =~ ^[A-Za-z]: || $wp == *\\* || $wp =~ ^/mnt/[A-Za-z](/|$) ]]; then windows=1; fi
done
if [[ $path != /* && $cwd =~ ^/mnt/[A-Za-z](/|$) ]]; then windows=1; fi

# Windows short names (PROGRA~1) cannot be compared as text, so refuse them.
if ((windows)) && [[ $path =~ (^|[/\\])[^/\\]*~[0-9][^/\\]*([/\\]|$) ]]; then
  block "ncd-office: Windows short path names (like NAME~1) are not accepted. Use the full path."
fi

# On Windows "..  " or "..:x" still means the parent folder. Refuse any segment
# that only becomes ".", ".." or empty after Windows trimming.
if ((windows)); then
  IFS=/ read -ra wsegs <<< "$(slashes "$path")"
  for seg in "${wsegs[@]}"; do
    t=${seg%%:*}
    t=${t%"${t##*[!. ]}"}
    if [[ $t != "$seg" && ( -z $t || $t == . || $t == .. ) ]]; then
      block "ncd-office: this path has a segment Windows would read differently ('$seg'). Use a plain path."
    fi
  done
fi

cwd=$(normalize "${cwd:-$PWD}")
[[ $(slashes "$path") == /* ]] || path="$cwd/$path"
path=$(normalize "$path")

# 4. Team root: nearest directory at or above cwd containing .team/.
root=""
dir=$cwd
while :; do
  if [[ -d ${dir%/}/.team ]]; then root=${dir%/}; break; fi
  [[ $dir == / ]] && break
  dir=$(dirname "$dir")
done

# A git worktree sits outside the main checkout. Use the main checkout's
# .team/, and treat the worktree as the project copy ("area") for relative paths.
area=$root
if [[ -z $root ]]; then
  common=$(git -C "$cwd" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
  if [[ -n $common ]]; then
    main=$(normalize "$(dirname "$common")")
    if [[ -d $main/.team ]]; then
      root=$main
      area=$(normalize "$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null)")
    fi
  fi
fi

# The agent's cwd may be the main checkout while the file is in a worktree of
# the same repository: that worktree is the project copy for this file.
if [[ -n $root && $path != "$root/"* ]]; then
  pdir=$(dirname "$path")
  while [[ ! -d $pdir && $pdir != / ]]; do pdir=$(dirname "$pdir"); done
  common=$(git -C "$pdir" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
  if [[ -n $common ]]; then
    main=$(normalize "$(dirname "$common")")
    if [[ $main == "$root" || $main == "$root/"* ]]; then
      area=$(normalize "$(git -C "$pdir" rev-parse --show-toplevel 2>/dev/null)")
    fi
  fi
fi

# Control files (locked-tests*, test-paths* in any .team folder): only the Lead may change them.
lcpath=$(lower "$path")
cbase=${lcpath##*/}
cbase=${cbase%"${cbase##*[!. ]}"}
case $cbase in
  locked-tests*|test-paths*)
    IFS=/ read -ra csegs <<< "${lcpath%/*}"
    for seg in "${csegs[@]}"; do
      if [[ $seg == .team ]]; then
        [[ $role == tech-lead ]] && break  # falls through to the normal rules below
        block "ncd-office: this file is maintained by the Lead and may not be changed by the $role role."
      fi
    done
    ;;
esac

# 5. Working files under .team/ are open to every role.
if [[ -n $root && $path == "$root/.team/"* ]]; then exit 0; fi

# Read a list file, skipping blank lines and # comments.
list_lines() {
  local line
  while IFS= read -r line || [[ -n $line ]]; do
    line=${line%$'\r'}
    [[ -z $line || $line == \#* ]] && continue
    echo "$line"
  done < "$1"
}

is_test_path() {
  local lc base obase seg glob rel
  # With a team root, only files inside it count.
  [[ -n $root && $path != "$root/"* && $path != "$area/"* ]] && return 1
  lc=$(lower "$path")
  base=${lc##*/}
  obase=${path##*/}
  local -a segs
  IFS=/ read -ra segs <<< "${lc%/*}"
  for seg in "${segs[@]}"; do
    case $seg in
      test|tests|__tests__|spec|specs|e2e|*.tests|*.test) return 0 ;;
    esac
  done
  case $base in
    test_*|*_test.*|*-test.*|*.test.*|*_spec.*|*-spec.*|*.spec.*|conftest.py) return 0 ;;
  esac
  case $obase in
    *Test.*|*Tests.*|*Spec.*|Test[[:upper:]]*) return 0 ;;
  esac
  if [[ -n $root && -f $root/.team/test-paths.txt ]]; then
    rel=${path#"$area/"}
    [[ $rel == "$path" ]] && rel=${path#"$root/"}
    while IFS= read -r glob; do
      # shellcheck disable=SC2053
      [[ $rel == $glob ]] && return 0
    done < <(list_lines "$root/.team/test-paths.txt")
  fi
  return 1
}

# 6. Rules by role.
case $role in
  reviewer|security|qc|helper|tech-lead)
    block "ncd-office: the $role role may not edit project files. Put your findings in your report."
    ;;
  scout|analyst|architect|reporter)
    base=${path##*/}
    ext=""
    [[ $base == *.* ]] && ext=${base##*.}
    case $(lower "$ext") in
      md|mdx|txt|rst|adoc) ;;
      *) block "ncd-office: the $role role may only write documents (.md, .txt). Code changes belong to dev." ;;
    esac
    ;;
  qa)
    is_test_path || block "ncd-office: the qa role may only write test files. Report anything else that needs changing."
    ;;
  dev)
    if [[ -n $root && -f $root/.team/locked-tests.txt ]]; then
      while IFS= read -r line; do
        if [[ $line == /* ]]; then cands=("$line"); else cands=("$root/$line" "$area/$line"); fi
        for cand in "${cands[@]}"; do
          [[ $(lower "$(normalize "$cand")") == "$(lower "$path")" ]] || continue
          block "ncd-office: this is an acceptance test written by QA and may not be changed by dev. Report the problem instead."
        done
      done < <(list_lines "$root/.team/locked-tests.txt")
    fi
    ;;
esac
exit 0
