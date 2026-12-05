# Working on Home

Vocabulary is in `GLOSSARY.md`; decisions are in `docs/adr/`.

## Migrate steps

`bin/migrate`'s `main` reads as the migrate flow: one line per step, in order.

- A step of about 10 lines or fewer is a function in `bin/migrate`.
- A longer step is its own script in `lib/`, called from `main` with `"$@"` so it sees `--install`; it exits non-zero to stop the run.
- Every step is bash 3.2 and leaves migrate exiting 0 except under `--install` (ADR 0002).

## Two CLAUDE.md files

This file covers working on Home. `claude/CLAUDE.md` is Arend's global, every-project instructions, imported into `~/.claude/CLAUDE.md` on each machine; put cross-project preferences there.

## Committing

Commit and push every change to this repo straight to `main` without asking. This applies to Home only, not to other repos.
