# Shell startup files source Home instead of being replaced

Home keeps a shared `.bashrc`. Migrate does not link over `~/.bashrc` or `~/.zshrc`; it only checks that each contains a line sourcing Home's copy and appends one if missing. The line uses the path migrate resolved for Home, not a fixed `~/w/home` (Home is at `/c/w/home` on Windows), and passes that path in so the shared file never has to locate itself, which zsh cannot do the bash way:

```sh
HOME_REPO=/c/w/home; [ -f "$HOME_REPO/.bashrc" ] && . "$HOME_REPO/.bashrc"
```

`~/.bashrc` is checked on every machine and `~/.zshrc` on macOS. This leaves each machine free to keep its own lines (including secrets, which never move into Home), and the same shared file serves bash on Windows/WSL and zsh on macOS, so it must stay compatible with both.

The shared file runs migrate only in interactive shells, so scripts and other non-interactive shells that source it do not trigger a pull.
