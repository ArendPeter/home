# Home

Arend's personal machine configuration, kept identical across every machine he works on. Owned by one person; nothing in it is specific to Star Garden Games.

## Language

**Home**:
This repo, cloned at `w/home` on every machine.
_Avoid_: dotfiles, config repo

**Machine**:
One environment with its own home directory: Windows Git Bash, WSL Ubuntu, the work MacBook, the personal MacBook. WSL is a separate machine from the Windows install it runs on.
_Avoid_: host, box

**Migrate**:
The act of bringing a machine into line with Home: pulling, installing missing common software, and linking files into place.
_Avoid_: sync, install, bootstrap

**Common software**:
The software Home expects every machine to have, such as Git and jq.
_Avoid_: prerequisite, dependency, requirement

**Shared shell config**:
Home's shell startup file, the same on every machine and readable by both bash and zsh.
_Avoid_: the bashrc, dotfiles

**Local shell config**:
A machine's own shell startup file, which sources the shared shell config and keeps anything that belongs only to that machine, including secrets.
_Avoid_: the bashrc

**Link**:
Any connection migrate keeps between a file on a machine and Home: a symlink or junction, a line sourcing Home's file, an import, or an entry merged into the machine's file.
_Avoid_: symlink (when meaning the general idea)

**Shared Claude settings**:
The Claude Code settings Home applies on every machine. Where they disagree with a machine's own value, Home's wins.
_Avoid_: the settings.json, global settings

**Local Claude settings**:
A machine's own Claude Code settings file, holding the shared Claude settings plus anything that belongs only to that machine.
_Avoid_: user settings, settings.json

**Shared skill**:
A Claude skill Home puts on every machine.
_Avoid_: global skill, synced skill (claude.ai's skill sync is something else)

**Local skill**:
A Claude skill on one machine that Home doesn't own, such as one synced from claude.ai or installed by SGGCore or another installer.
_Avoid_: personal skill, synced skill

**Jingle**:
The sound a machine plays when Claude finishes a turn or stops to ask permission, so Arend notices without watching.
_Avoid_: beep, chime, notification

**Local jingle**:
A machine's own jingle, a sound file at `~/.claude/jingle.wav` kept outside Home, which replaces Home's default jingle on that machine.
_Avoid_: custom jingle, override
