# Mac DEV dotfiles setup

## Setup

Install Homebrew and follow the installer's shell setup instructions to activate `brew`.

```zsh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

```zsh
mkdir -p "$HOME/Projects/personal"
git clone https://github.com/metodejjanota/dotfiles.git "$HOME/Projects/personal/dotfiles"
cd "$HOME/Projects/personal/dotfiles"
brew bundle install --no-upgrade
mkdir -p "$HOME/.config" "$HOME/.local/bin"
stow -n -v --ignore='\.DS_Store' --target="$HOME/.config" .config
stow -n -v --target="$HOME" zsh
```

If Stow reports a conflict, back up the existing file outside the Stow target and review its settings before linking. Keep personal settings in a local file outside this public repository.

```zsh
stow --ignore='\.DS_Store' --target="$HOME/.config" .config
stow --target="$HOME" zsh
```

Start JankyBorders as a login service after linking its configuration:

```zsh
brew services start borders
```

## Tuna

Tuna reads its configuration from `~/Library/Application Support/Tuna` until you point it at the linked folder:

1. Open Tuna settings and go to General.
2. Turn on Use custom config folder.
3. Click Choose Config Folder and pick `~/.config/tuna` (press `Cmd+Shift+.` to show hidden folders).

The folder holds `config.toml` and the `Prompts` used by AI Prompts and dictation clean-up.

## Node and pnpm

Install the default Node version from the linked mise configuration. Corepack selects the pnpm version specified by a project's `packageManager` field.

```zsh
mise install node &&
mise exec -- npm install --global --prefix "$HOME/.local" corepack &&
mise exec -- "$HOME/.local/bin/corepack" enable --install-directory "$HOME/.local/bin" pnpm
```

Open a new terminal to load the mise shims from `.zshrc`. To make them available in non-interactive login shells, add the following line to your existing `~/.zprofile` after the Homebrew shell setup:

```zsh
eval "$(mise activate zsh --shims)"
typeset -U path PATH
path=("$HOME/.local/bin" "${path[@]}")
```

```zsh
node -v
pnpm --version
```

Mise selects Node from the nearest `.nvmrc` or `.node-version`. If the version is missing, run `mise install node` from that project. Scripts that start without your shell profile can resolve the Node binary with `mise which node` and use it only if the lookup succeeds.

## Docker

If `docker compose version` reports an unknown command, find Homebrew's plugin directory:

```zsh
printf '%s\n' "$(brew --prefix)/lib/docker/cli-plugins"
```

Add the printed path to `cliPluginsExtraDirs` in your local Docker configuration (`~/.docker/config.json`, or `config.json` in `$DOCKER_CONFIG` if set). Merge the entry into any existing configuration. For example, on Apple Silicon with the default Homebrew prefix:

```json
{
  "cliPluginsExtraDirs": ["/opt/homebrew/lib/docker/cli-plugins"]
}
```

```zsh
colima start
docker context use colima
docker ps
```

## Terminal

- Press `Ctrl-R` to search command history with fzf.
- Use `z <name>` to jump to a directory you have visited before.
- Run `fastfetch` to show system information.
- Neovim installs its Tree-sitter parsers on first launch. This needs network access and the macOS Command Line Tools.

## Verify

```zsh
brew bundle check --no-upgrade --verbose
command -v node pnpm fzf zoxide fastfetch tree-sitter
docker compose version
ls -ld "$HOME/.config/nvim" "$HOME/.config/wezterm" "$HOME/.zshrc"
```
