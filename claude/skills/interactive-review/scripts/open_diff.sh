#!/usr/bin/env bash
# Open one file of a PR in VS Code's side-by-side diff view. Works on macOS, Linux and Windows (Git Bash).
#
# Usage: open_diff.sh <owner/repo> <base_sha> <head_sha> <path> [old_path]
#   old_path: the file's path at base, if the PR renamed it.
#
# Each version comes from local git when the commit is present, and from the
# GitHub API otherwise. A file that is added or deleted gets an empty other side.
# The copies go under the temp dir's interactive-review/ so the tab titles show the real filename.
set -euo pipefail

repo=$1 base=$2 head=$3 path=$4 old=${5:-$4}
root="${TMPDIR:-${TEMP:-/tmp}}/interactive-review/${repo//\//_}/${head:0:12}"
left="$root/base/$old"
right="$root/head/$path"

on_windows() { command -v cygpath >/dev/null 2>&1; }

# Percent-encode a repo path for the contents API, keeping the slashes. Byte-wise, so UTF-8 names work.
urlencode() {
  local LC_ALL=C s=$1 i c
  for ((i = 0; i < ${#s}; i++)); do
    c=${s:i:1}
    case $c in
      [A-Za-z0-9._~/-]) printf '%s' "$c" ;;
      *) printf '%%%02X' $(( $(printf '%d' "'$c") & 255 )) ;;
    esac
  done
}

fetch() { # <sha> <path> <out>
  local sha=$1 p=$2 out=$3
  mkdir -p "$(dirname "$out")"
  if git cat-file -e "$sha:$p" 2>/dev/null; then
    git show "$sha:$p" > "$out"
    return
  fi
  if ! gh api -H "Accept: application/vnd.github.raw" "repos/$repo/contents/$(urlencode "$p")?ref=$sha" > "$out" 2>/dev/null; then
    : > "$out"   # the file doesn't exist on this side (added or deleted)
  fi
}

find_code() {
  if command -v code >/dev/null 2>&1; then command -v code; return; fi
  local c candidates=()
  if on_windows; then
    [[ -n "${LOCALAPPDATA:-}" ]] && candidates+=("$(cygpath -u "$LOCALAPPDATA")/Programs/Microsoft VS Code/bin/code")
    [[ -n "${PROGRAMFILES:-}" ]] && candidates+=("$(cygpath -u "$PROGRAMFILES")/Microsoft VS Code/bin/code")
  elif [[ "$(uname)" == Darwin ]]; then
    candidates+=("/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
                 "$HOME/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code")
    c=$(mdfind "kMDItemCFBundleIdentifier == 'com.microsoft.VSCode'" 2>/dev/null | head -1 || true)
    [[ -n "$c" ]] && candidates+=("$c/Contents/Resources/app/bin/code")
  fi
  for c in ${candidates[@]+"${candidates[@]}"}; do
    if [[ -f "$c" ]]; then echo "$c"; return; fi
  done
  echo "error: VS Code CLI not found" >&2
  return 1
}

# VS Code is a native Windows program there, so hand it Windows paths.
native_path() { if on_windows; then cygpath -w "$1"; else printf '%s' "$1"; fi; }

fetch "$base" "$old" "$left"
fetch "$head" "$path" "$right"
code=$(find_code)
"$code" --diff "$(native_path "$left")" "$(native_path "$right")"
echo "opened: $left <-> $right"
