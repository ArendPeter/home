# Every machine uses the same w/ layout and picks a profile

Repos live in a `w` folder: `/c/w` on Windows, `~/w` on macOS and WSL. Home is at `w/home`, SGGCore at `w/SGGCore`, and games beside them. WSL is treated as its own machine with its own clone, not a link to the Windows copy, to avoid line-ending, permission and file-watching problems across `/mnt/c`.

Prerequisites are split into a base set plus `personal` and `work` extras, because the work MacBook may be managed and should not receive personal tooling. Each machine's profile is stored in an untracked local file (e.g. `~/.home-profile`).
