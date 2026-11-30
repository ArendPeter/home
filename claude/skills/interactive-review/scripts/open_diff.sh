#!/usr/bin/env bash
# Open one file of a PR in VS Code's side-by-side diff view.
#
# Usage: open_diff.sh <owner/repo> <base_sha> <head_sha> <path> [old_path]
#   old_path: the file's path at base, if the PR renamed it.
#
# Each version comes from local git when the commit is present, and from the
# GitHub API otherwise. A file that is added or deleted gets an empty other side.
# The copies go under $TMPDIR/interactive-review/ so the tab titles show the real filename.
set -euo pipefail

repo=$1 base=$2 head=$3 path=$4 old=${5:-$4}
root="${TMPDIR:-/tmp}/interactive-review/${repo//\//_}/${head:0:12}"
left="$root/base/$old"
right="$root/head/$path"

fetch() { # <sha> <path> <out>
  local sha=$1 p=$2 out=$3
  mkdir -p "$(dirname "$out")"
  if git cat-file -e "$sha:$p" 2>/dev/null; then
    git show "$sha:$p" > "$out"
    return
  fi
  local enc
  enc=$(python3 -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1]))' "$p")
  if ! gh api -H "Accept: application/vnd.github.raw" "repos/$repo/contents/$enc?ref=$sha" > "$out" 2>/dev/null; then
    : > "$out"   # the file doesn't exist on this side (added or deleted)
  fi
}

find_code() {
  if command -v code >/dev/null 2>&1; then command -v code; return; fi
  local app
  for app in "/Applications/Visual Studio Code.app" "$HOME/Applications/Visual Studio Code.app" \
             "$(mdfind "kMDItemCFBundleIdentifier == 'com.microsoft.VSCode'" 2>/dev/null | head -1)"; do
    if [[ -n "$app" && -x "$app/Contents/Resources/app/bin/code" ]]; then
      echo "$app/Contents/Resources/app/bin/code"; return
    fi
  done
  echo "error: VS Code CLI not found" >&2
  return 1
}

fetch "$base" "$old" "$left"
fetch "$head" "$path" "$right"
"$(find_code)" --diff "$left" "$right"
echo "opened: $left <-> $right"
