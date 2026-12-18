#!/bin/zsh
# Set up this Mac from the dotfiles repository. Safe to run again.
#
#   ./install.sh            install packages, link configs, set up Node and Docker
#   ./install.sh --dry-run  print what would change, change nothing
#   ./install.sh --cleanup  also uninstall Homebrew packages missing from the Brewfile

emulate -L zsh
setopt err_exit no_unset pipe_fail extended_glob

DOTFILES=${0:A:h}
dry_run=false
cleanup=false

for arg in "$@"; do
  case $arg in
    --dry-run) dry_run=true ;;
    --cleanup) cleanup=true ;;
    -h|--help) sed -n '2,6s/^# \{0,1\}//p' "$0"; exit 0 ;;
    *) print -u2 "Unknown option: $arg"; exit 2 ;;
  esac
done

step() { print -P "\n%B==> $*%b" }
note() { print -r -- "    $*" }
run() {
  if $dry_run; then
    print -r -- "    would run: ${(j: :)${(q-)@}}"
  else
    "$@"
  fi
}

# Homebrew ---------------------------------------------------------------

step "Homebrew"
for brew_bin in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  [[ -x $brew_bin ]] && break
done
if [[ ! -x $brew_bin ]]; then
  print -u2 "Homebrew is not installed. Install it, then run this script again:"
  print -u2 '  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
  exit 1
fi
eval "$($brew_bin shellenv)"
note "$(brew --version | head -1)"

step "Brewfile packages"
if brew bundle check --no-upgrade --file="$DOTFILES/Brewfile" >/dev/null; then
  note "All Brewfile packages are installed."
else
  run brew bundle install --no-upgrade --file="$DOTFILES/Brewfile"
fi

if $cleanup; then
  step "Packages missing from the Brewfile"
  if $dry_run; then
    brew bundle cleanup --file="$DOTFILES/Brewfile" || true
  else
    brew bundle cleanup --force --file="$DOTFILES/Brewfile"
  fi
fi

# Links ------------------------------------------------------------------

step "Stale links from an earlier checkout"
stale=()
for link in $HOME/.config/*(N@) $HOME/*(DN@); do
  [[ -e $link ]] && continue
  [[ $(readlink "$link") == *dotfiles/* ]] && stale+=("$link")
done
if (( ${#stale} )); then
  for link in $stale; do
    note "$link -> $(readlink "$link")"
    run rm "$link"
  done
else
  note "None."
fi

step "Config links (GNU Stow)"
run mkdir -p "$HOME/.config" "$HOME/.local/bin"
stow_config=(stow --dir="$DOTFILES" --ignore='\.DS_Store' --target="$HOME/.config" --restow .config)
stow_zsh=(stow --dir="$DOTFILES" --target="$HOME" --restow zsh)
if ! (( $+commands[stow] )); then
  # Before the Brewfile is installed, a dry run can only list the commands.
  if ! $dry_run; then
    print -u2 "stow is not installed. Check the Brewfile step above."
    exit 1
  fi
else
  # Stow refuses a missing target folder; a folder that does not exist yet has no conflicts.
  conflicts=false
  if [[ -d $HOME/.config ]] && ! "${stow_config[@]}" --simulate 2>/dev/null; then
    "${stow_config[@]}" --simulate || true
    conflicts=true
  fi
  if ! "${stow_zsh[@]}" --simulate 2>/dev/null; then
    "${stow_zsh[@]}" --simulate || true
    conflicts=true
  fi
  if $conflicts; then
    print -u2 "\nStow found existing files in the way. Back them up outside ~/.config and ~, then run this script again."
    exit 1
  fi
fi
run "${stow_config[@]}"
run "${stow_zsh[@]}"

step "Tuna config folder"
# Tuna keeps config.toml and Prompts in Application Support unless these
# preferences point it at a custom folder. It rewrites its preferences when it
# quits, so it is stopped before the change and started again afterwards.
tuna_dir=$HOME/.config/tuna
tuna_prefs=com.brnbw.Tuna
if [[ ! -d /Applications/Tuna.app ]]; then
  note "Tuna is not installed."
elif [[ $(defaults read $tuna_prefs ConfigSyncUsesCustomFolder 2>/dev/null) == 1 &&
        $(defaults read $tuna_prefs ConfigSyncCustomFolderPath 2>/dev/null) == $tuna_dir ]]; then
  note "Tuna reads ${tuna_dir/#$HOME/~}."
else
  tuna_running=false
  pgrep -qx Tuna && tuna_running=true
  if $tuna_running; then
    run osascript -e 'quit app "Tuna"'
    if ! $dry_run; then
      for _ in {1..50}; do pgrep -qx Tuna || break; sleep 0.1; done
      if pgrep -qx Tuna; then
        print -u2 "Tuna did not quit. Quit it and run this script again."
        exit 1
      fi
    fi
  fi
  run defaults write $tuna_prefs ConfigSyncUsesCustomFolder -bool true
  run defaults write $tuna_prefs ConfigSyncCustomFolderPath -string "$tuna_dir"
  $tuna_running && run open -a Tuna
fi

step "JankyBorders"
if pgrep -qx borders; then
  note "Already running."
else
  run brew services start borders
fi

# Node and pnpm ----------------------------------------------------------

step "Node (mise)"
run mise install node

step "pnpm (Corepack)"
if [[ ! -x $HOME/.local/bin/corepack ]]; then
  run mise exec -- npm install --global --prefix "$HOME/.local" corepack
fi
run mise exec -- "$HOME/.local/bin/corepack" enable --install-directory "$HOME/.local/bin" pnpm

step "~/.zprofile"
zprofile=$HOME/.zprofile
[[ -e $zprofile ]] || run touch "$zprofile"
brew_line="eval \"\$($brew_bin shellenv)\""
mise_block='eval "$(mise activate zsh --shims)"
typeset -U path PATH
path=("$HOME/.local/bin" "${path[@]}")'
if [[ -e $zprofile ]] && grep -qF 'brew shellenv' "$zprofile"; then
  note "Homebrew setup is present."
elif $dry_run; then
  note "would add at the top: $brew_line"
else
  # At the top, so the PATH entries added below it still come first.
  print -r -- "$brew_line" | cat - "$zprofile" > "$zprofile.tmp" && mv "$zprofile.tmp" "$zprofile"
  note "Added the Homebrew setup."
fi
if [[ -e $zprofile ]] && grep -qF 'mise activate zsh' "$zprofile"; then
  note "mise shims are present."
elif $dry_run; then
  note "would add the mise shims and ~/.local/bin to PATH"
else
  print -r -- "$mise_block" >> "$zprofile"
  note "Added the mise shims and ~/.local/bin."
fi

# Docker -----------------------------------------------------------------

step "Docker Compose plugin"
plugin_dir="$(brew --prefix)/lib/docker/cli-plugins"
docker_config="${DOCKER_CONFIG:-$HOME/.docker}/config.json"
if [[ -e $docker_config ]] && grep -qF "$plugin_dir" "$docker_config"; then
  note "$docker_config already lists $plugin_dir."
elif $dry_run; then
  note "would add $plugin_dir to cliPluginsExtraDirs in $docker_config"
else
  mkdir -p "${docker_config:h}"
  # Merge into the existing settings instead of overwriting them.
  mise exec -- node -e '
    const fs = require("fs");
    const [file, dir] = process.argv.slice(1);
    const config = fs.existsSync(file) ? JSON.parse(fs.readFileSync(file, "utf8")) : {};
    config.cliPluginsExtraDirs = [...new Set([...(config.cliPluginsExtraDirs ?? []), dir])];
    fs.writeFileSync(file, JSON.stringify(config, null, 2) + "\n");
  ' "$docker_config" "$plugin_dir"
  note "Added $plugin_dir to $docker_config."
fi

# Verify -----------------------------------------------------------------

$dry_run && { step "Dry run finished. Nothing was changed."; exit 0 }

step "Verify"
failed=0
brew bundle check --no-upgrade --file="$DOTFILES/Brewfile" >/dev/null && note "Brewfile: ok" || { note "Brewfile: missing packages"; failed=1 }
for tool in node pnpm fzf zoxide fastfetch tree-sitter gh; do
  if PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$PATH" whence -p $tool >/dev/null; then
    note "$tool: ok"
  else
    note "$tool: not found"; failed=1
  fi
done
docker compose version >/dev/null 2>&1 && note "docker compose: ok" || { note "docker compose: not found"; failed=1 }
if [[ -d /Applications/Tuna.app ]]; then
  [[ $(defaults read $tuna_prefs ConfigSyncCustomFolderPath 2>/dev/null) == $tuna_dir ]] &&
    note "Tuna config folder: ok" || { note "Tuna config folder: not set"; failed=1 }
fi
for link in $HOME/.config/nvim $HOME/.config/wezterm $HOME/.config/tuna $HOME/.zshrc; do
  [[ -L $link && -e $link ]] && note "${link/#$HOME/~}: ok" || { note "${link/#$HOME/~}: not linked"; failed=1 }
done

if (( failed )); then
  step "Some checks failed. See above."
  exit 1
fi
step "Done. Open a new terminal to load the shell setup."
