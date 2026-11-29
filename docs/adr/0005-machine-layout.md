# Every machine uses the same w/ layout

Repos live in a `w` folder: `/c/w` on Windows, `~/w` on macOS and WSL. Home is at `w/home`, SGGCore at `w/SGGCore`, and games beside them. WSL is treated as its own machine with its own clone, not a link to the Windows copy, to avoid line-ending, permission and file-watching problems across `/mnt/c`.
