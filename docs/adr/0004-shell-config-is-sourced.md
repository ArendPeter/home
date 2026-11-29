# Shell startup files source Home instead of being replaced

Home keeps a shared `.bashrc`. Migrate does not link over `~/.bashrc` or `~/.zshrc`; it only checks that each contains a line sourcing Home's copy (e.g. `source ~/w/home/.bashrc`) and adds it if missing. This leaves each machine free to keep its own lines, and the same shared file serves bash on Windows/WSL and zsh on macOS, so it must stay compatible with both.
