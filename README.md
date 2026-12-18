# Mac DEV dotfiles setup

## Setup

Install Homebrew and follow the installer's shell setup instructions to activate `brew`.

```zsh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Clone the repository and run the install script. It is safe to run again after pulling changes.

```zsh
mkdir -p "$HOME/Projects/personal"
git clone https://github.com/metodejjanota/dotfiles.git "$HOME/Projects/personal/dotfiles"
cd "$HOME/Projects/personal/dotfiles"
./install.sh --dry-run
./install.sh
```

`install.sh` does the following, skipping what is already done:

1. Installs the [Brewfile](Brewfile) packages without upgrading installed ones.
2. Removes broken links in `~/.config` and `~` that point into a previous dotfiles checkout.
3. Links `.config/` into `~/.config` and `zsh/` into `~` with GNU Stow. If a real file is in the way, it stops and changes nothing. Back up the existing file outside the Stow target, review its settings, and run the script again. Keep personal settings in a local file outside this public repository.
4. Points Tuna at the linked `~/.config/tuna` folder (its custom config folder setting), quitting and reopening Tuna if it is running.
5. Starts JankyBorders as a login service.
6. Installs Node from the linked mise configuration and enables pnpm through Corepack.
7. Adds the Homebrew setup (at the top), the mise shims and `~/.local/bin` to `~/.zprofile`, so non-interactive login shells find them too.
8. Adds Homebrew's Docker CLI plugin directory to `cliPluginsExtraDirs` in `~/.docker/config.json` (or `$DOCKER_CONFIG`), keeping the existing settings, so `docker compose` works.
9. Checks the packages, tools and links.

| Option | Effect |
| --- | --- |
| `--dry-run` | Print what would change and change nothing. |
| `--cleanup` | Also uninstall Homebrew packages, apps and taps that are not in the Brewfile. Uninstalled apps are removed, not moved to the Trash. Combine with `--dry-run` to see the list first. |

Open a new terminal afterwards to load the shell setup.

Clone the sibling repositories (`skills`, `second-brain`) into `~/Projects/personal` as well, and open agent sessions from `~/Projects/personal` or a repository in it, so the shared workspace rules and the Second Brain load.

## Tuna

`~/.config/tuna` holds `config.toml` and the `Prompts` used by AI Prompts and dictation clean-up. `install.sh` sets it as Tuna's custom config folder, the same as General → Use custom config folder in Tuna's settings. Change settings in Tuna as usual: it writes them to this folder, so review and commit the diff.

## Node and pnpm

Corepack selects the pnpm version specified by a project's `packageManager` field. Mise selects Node from the nearest `.nvmrc` or `.node-version`. If the version is missing, run `mise install node` from that project. Scripts that start without your shell profile can resolve the Node binary with `mise which node` and use it only if the lookup succeeds.

## Docker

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
