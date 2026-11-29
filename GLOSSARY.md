# Home

Arend's personal machine configuration, kept identical across every machine he works on. Owned by one person; nothing in it is specific to Star Garden Games.

## Language

**Home**:
This repo, cloned at `w/home` on every machine.
_Avoid_: dotfiles, config repo

**Machine**:
One environment with its own home directory: Windows Git Bash, WSL Ubuntu, the work MacBook, the personal MacBook. WSL is a separate machine from the Windows install it runs on.
_Avoid_: host, box

**Profile**:
The set of extras a machine receives on top of the base set: `personal` or `work`. Chosen once per machine.
_Avoid_: environment, role

**Migrate**:
The act of bringing a machine into line with Home: pulling, installing missing software, and linking files into place.
_Avoid_: sync, install, bootstrap

**Prerequisite**:
A piece of software Home expects every machine (or every machine of a profile) to have, such as Git or Docker.
_Avoid_: dependency, requirement
