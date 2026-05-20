zsh_path_prepend() {
  case ":$PATH:" in
    *":$1:"*) ;;
    *) export PATH="$1:$PATH" ;;
  esac
}

export EDITOR="nvim"
export VISUAL="nvim"
export LANG="en_US.UTF-8"
export LESS="-FR"

if [ -d "$HOME/.local/bin" ]; then
  zsh_path_prepend "$HOME/.local/bin"
fi

if [ -d "/opt/homebrew/bin" ]; then
  zsh_path_prepend "/opt/homebrew/sbin"
  zsh_path_prepend "/opt/homebrew/bin"
fi

export NVM_DIR="$HOME/.nvm"
if [ -s "$NVM_DIR/nvm.sh" ]; then
  . "$NVM_DIR/nvm.sh" --no-use
  if [ -f "$NVM_DIR/alias/default" ]; then
    nvm use --silent default >/dev/null 2>&1
  fi
fi

if [[ ! -o interactive ]]; then
  unset -f zsh_path_prepend
  return 0
fi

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

ZSH_SHARED_DIR="${${(%):-%N}:A:h}"
[ -f "$ZSH_SHARED_DIR/.aliases" ] && source "$ZSH_SHARED_DIR/.aliases"

if [[ -o zle ]]; then
  bindkey -e
  bindkey '^P' up-history
  bindkey '^N' down-history
fi

if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

if [[ -t 0 && -t 1 ]]; then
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
fi

unset -f zsh_path_prepend
