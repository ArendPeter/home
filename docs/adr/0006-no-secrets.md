# Home never contains secrets or machine-local state

Credentials (`~/.claude/.credentials.json`, keys, recovery phrases), `settings.local.json`, Claude's `projects/` (including memory), history and caches never enter Home. Scripts read secrets from the environment or a password manager. Home's `.gitignore` refuses these files explicitly so a link or copy cannot commit them by accident.
