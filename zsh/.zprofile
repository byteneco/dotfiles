export EDITOR="nvim"
export VISUAL="nvim"
export LANG="en_US.UTF-8"
export LESS="-FR"

if [ -d "$HOME/.local/bin" ]; then
  export PATH="$HOME/.local/bin:$PATH"
fi

if [ -d "/opt/homebrew/bin" ]; then
  export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
fi
