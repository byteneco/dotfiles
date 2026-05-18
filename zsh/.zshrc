export ZDOTDIR="${ZDOTDIR:-$HOME}"

HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000

setopt autocd
setopt interactivecomments
setopt no_beep
setopt auto_pushd
setopt pushd_ignore_dups
setopt extended_history
setopt hist_ignore_dups
setopt hist_ignore_space
setopt hist_reduce_blanks
setopt inc_append_history
setopt share_history

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

if command -v fd >/dev/null 2>&1; then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
fi

autoload -Uz compinit
compinit

[ -f "$HOME/.aliases" ] && source "$HOME/.aliases"

bindkey -e
bindkey '^P' up-history
bindkey '^N' down-history

if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

if [ -f "/opt/homebrew/opt/fzf/shell/completion.zsh" ]; then
  source "/opt/homebrew/opt/fzf/shell/completion.zsh"
fi

if [ -f "/opt/homebrew/opt/fzf/shell/key-bindings.zsh" ]; then
  source "/opt/homebrew/opt/fzf/shell/key-bindings.zsh"
fi

if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

if [ -f "/opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]; then
  source "/opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

if [ -f "/opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]; then
  source "/opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi
