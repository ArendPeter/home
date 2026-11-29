# One migrate script, run from hooks, never blocks

A single bash script (`migrate`) brings a machine into line with Home. It is written for bash 3.2 so it runs unchanged on macOS, Git Bash and WSL, and it locates its own repo rather than assuming a path. It runs synchronously from shell startup and from a Claude Code SessionStart hook (on `startup|resume`) in the shared Claude settings; there is no cron or scheduled task, and git hooks are out of scope for now. From the hook it runs as `migrate --hook`, which hands its messages to Claude Code as a `systemMessage`, because Claude Code never shows a hook's stderr to the user.

Each run, in order: checks the common software listed in `common-software` is on `PATH`, installing what it can without elevation; runs `git pull --ff-only`, restarting itself if `HEAD` moved so a pulled change to migrate takes effect at once; then refreshes links. It never stashes, commits, merges or resets: local changes or a diverged branch mean it skips the pull and says so. When an install needs sudo or an admin prompt it skips that install, prints one line naming everything still missing with a hint to run `migrate --install`, and stops before the pull. In practice only brew installs silently; apt needs sudo and winget may raise UAC, so WSL and Windows go through `--install`. `--install` elevates only the install step; migrate is never run under `sudo` as a whole, because that moves `HOME` to root on Linux, Homebrew refuses root, and Git Bash has no sudo. Any failure prints one line and exits 0, so a broken migrate never stops a shell or Claude session from starting.

## Consequences

- Every new shell waits for a network pull. Accepted for now; revisit if startup gets slow.
- SGGCore has its own copy of this logic (see SGGCore ADRs). The two are copied, not shared, so neither repo depends on the other.
