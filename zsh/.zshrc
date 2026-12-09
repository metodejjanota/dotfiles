(( $+commands[mise] )) && eval "$(mise activate zsh --shims)"

typeset -U path PATH
path=("$HOME/.local/bin" "${path[@]}")

(( $+commands[starship] )) && eval "$(starship init zsh)"

brew_prefix="$HOMEBREW_PREFIX"
if [[ -z "$brew_prefix" ]] && (( $+commands[brew] )); then
    brew_prefix="$(brew --prefix)"
fi

HISTFILE=~/.zsh_history
HISTSIZE=5000
SAVEHIST=5000
setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE

setopt AUTO_CD
setopt CORRECT
setopt NO_BEEP

bindkey '^P' up-history
bindkey '^N' down-history

autoload -Uz +X compinit && compinit

zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' menu select

if [[ -t 0 && -o zle ]] && (( $+commands[fzf] )); then
    source <(fzf --zsh)
fi
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

[[ -s "${brew_prefix}/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] &&
    source "${brew_prefix}/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
[[ -s "${brew_prefix}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] &&
    source "${brew_prefix}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
unset brew_prefix
