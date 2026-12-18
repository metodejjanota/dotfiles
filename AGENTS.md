# dotfiles

Read the shared rules in `../skills/AGENTS.md` when the sibling `skills` checkout is available. Project-specific rules are below.

The owner's macOS setup. `README.md` is the install guide and `install.sh` runs it; `.config/` is linked into `~/.config` and `zsh/` into `~` with GNU Stow (`stow --ignore='\.DS_Store' --target="$HOME/.config" .config`, `stow --target="$HOME" zsh`).

- Every file here is live on the owner's machine through a symlink: a change takes effect at once. Say what will change before editing, and never delete or move a linked folder without a yes.
- After moving the repo or adding a folder, run `./install.sh` (try `--dry-run` first) and check that `~/.config` and `~/.zshrc` links resolve.
- No secrets, tokens or machine-specific private paths in committed files.
- An app that needs a setting to read its linked config gets that setting in `install.sh`, not as manual steps in `README.md`.
- Agent shells load no profile, so `node`, `npm` and `pnpm` are missing there: run them through `mise exec --` or put `~/.local/share/mise/shims` and `~/.local/bin` first on `PATH`.
- Run `sh scripts/check.sh` after changing `install.sh`; the `Validate` workflow runs the same command on a macOS runner.
