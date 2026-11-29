# Claude settings are merged, not linked

Home keeps the shared Claude settings in `claude/settings.json` as a fragment. Migrate merges it into each machine's plain `~/.claude/settings.json` with `jq` instead of linking the file. Claude Code writes to that file itself (`/config`, `/model`, plugin installs), and there is no user-level `settings.local.json` to take those writes. It also has reported bugs that replace a symlinked settings file with a regular one, so the link breaks without anyone noticing, and Home picks up uncommitted changes that stop migrate pulling.

The merge rules:

- **Home wins.** On keys Home sets, Home's value overwrites the machine's on every run. Objects merge key by key. Lists such as `permissions.allow` and each hook event's list are combined without duplicates.
- **Machine-only keys stay.** Keys Home doesn't set are left alone.
- **Changes flow one way.** Migrate never copies a machine's changes back into Home. A setting meant for every machine is changed in `claude/settings.json`.
- **Removals are manual.** Deleting a key from the fragment does not delete it on machines that already have it.

The fragment refers to Home as `@HOME_REPO@`. Migrate replaces it with the path it resolved, in native form (`C:/w/home` on Windows), so hook and status line commands reach Home's scripts on every machine.

This replaces the settings part of ADR 0003. Skills are still linked one by one.

## Consequences

- Changing a Home-owned setting with `/config` lasts only until the next migrate.
- A machine's own entries in a list (an extra allow rule, an extra hook) survive the merge.
- Editing an entry in one of Home's lists adds the new entry and leaves the old one on every machine, the same as a removal. A changed hook command has to be cleaned up by hand, or it runs twice.
