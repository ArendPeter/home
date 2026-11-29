# Shared shell config: sourced by each machine's local shell config (see docs/adr/0004-shell-config-is-sourced.md).
# Must work in both bash and zsh. HOME_REPO is set by the line that sources this file.

# Commit everything with a message: gc "message". unalias first so a plugin alias (e.g. Oh My Zsh's gc) can't break the definition.
unalias gc 2>/dev/null
gc() { git add --all && git commit -m "$1"; }

# Bring this machine into line with Home, in interactive shells only.
case $- in *i*) [ -n "${HOME_REPO:-}" ] && bash "$HOME_REPO/bin/migrate" ;; esac
