# Home links each skill individually into ~/.claude

Migrate links each skill in Home into `~/.claude/skills/<name>` on its own, rather than linking the whole `~/.claude/skills` folder. Other things write into that folder (claude.ai skill sync, other skill installers, SGGCore), and per-skill links keep their files out of Home. Migrate only creates or removes links that point into Home, so it never touches SGGCore's links or anything it did not create. Skill names follow no convention; clashes will be dealt with if they happen.

Folders are linked with directory junctions on Windows (no Developer Mode needed) and `ln -s` elsewhere; migrate fails loudly rather than letting Git Bash silently copy. Home links no single files: `~/.claude/settings.json` is merged instead (ADR 0007), so Windows machines need no Developer Mode. If a single-file link is ever needed, it will need a real symlink and Developer Mode with it. Files that support imports, such as `~/.claude/CLAUDE.md`, get a one-line `@` import instead of a link. That import points at `claude/CLAUDE.md`, never Home's root `CLAUDE.md`, which holds instructions for working on Home itself and must not load in every project. Migrate only ever appends that line; it never removes what else is in the file. On Windows the import uses the `C:/w/home/...` form, because Claude Code reads paths as Windows paths, not Git Bash's `/c/w/home`.

## Consequences

- When Claude Code writes to a linked file, the change appears as an uncommitted change in Home. That is expected; Arend commits it or discards it. Settings avoid this by being merged instead (ADR 0007).
