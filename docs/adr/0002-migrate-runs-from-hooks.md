# One migrate script, run from hooks, never blocks

A single bash script (`migrate`) brings a machine into line with Home. It is written for bash 3.2 so it runs unchanged on macOS, Git Bash and WSL, and it locates its own repo rather than assuming a path. It runs synchronously from shell startup and from a Claude Code SessionStart hook in `~/.claude/settings.json`; there is no cron or scheduled task, and git hooks are out of scope for now.

Each run does `git pull --ff-only`, installs missing prerequisites automatically, and refreshes links. It never stashes, commits, merges or resets: local changes or a diverged branch mean it skips the pull and says so. When an install needs sudo or an admin prompt it skips that install and leaves a message asking Arend to run `migrate --install` himself. Any failure prints one line and exits 0, so a broken migrate never stops a shell or Claude session from starting.

## Consequences

- Every new shell waits for a network pull. Accepted for now; revisit if startup gets slow.
- SGGCore has its own copy of this logic (see SGGCore ADRs). The two are copied, not shared, so neither repo depends on the other.
