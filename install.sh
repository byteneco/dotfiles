#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KNOWN_MODULES=(zsh nvim tmux starship ghostty)
INSTALL_BREW=1
FORCE_MODE=0
BACKUP_DIR=""
ZSH_BLOCK_START="# >>> dotfiles zsh >>>"
ZSH_BLOCK_END="# <<< dotfiles zsh <<<"

log() {
  echo "==> $*"
}

warn() {
  echo "WARNING: $*"
}

has_cmd() {
  command -v "$1" >/dev/null 2>&1
}

resolve_path() {
  local path="$1"

  if has_cmd realpath; then
    realpath "$path"
    return
  fi

  if [ -d "$path" ]; then
    (
      cd "$path" >/dev/null 2>&1
      pwd -P
    )
    return
  fi

  (
    cd "$(dirname "$path")" >/dev/null 2>&1
    printf '%s/%s\n' "$(pwd -P)" "$(basename "$path")"
  )
}

same_link_target() {
  local target="$1"
  local source="$2"
  local target_resolved
  local source_resolved

  [ -L "$target" ] || return 1

  target_resolved="$(resolve_path "$target")"
  source_resolved="$(resolve_path "$source")"
  [ "$target_resolved" = "$source_resolved" ]
}

usage() {
  cat <<'EOF'
Usage:
  ./install.sh [--no-brew] [--force] [module...]

Examples:
  ./install.sh
  ./install.sh --no-brew
  ./install.sh --force zsh nvim
  ./install.sh zsh nvim ghostty
EOF
}

validate_module() {
  local module
  for module in "${KNOWN_MODULES[@]}"; do
    if [ "$module" = "$1" ]; then
      return 0
    fi
  done
  return 1
}

ensure_backup_dir() {
  if [ -z "$BACKUP_DIR" ]; then
    BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$BACKUP_DIR"
    log "Backing up conflicts to $BACKUP_DIR"
  fi
}

backup_target() {
  local target="$1"
  local rel_target="${target#$HOME/}"
  local backup_target="$BACKUP_DIR/$rel_target"

  mkdir -p "$(dirname "$backup_target")"
  mv "$target" "$backup_target"
}

module_links() {
  local module="$1"

  case "$module" in
    zsh)
      return
      ;;
    nvim)
      echo "$DOTFILES_DIR/nvim|$HOME/.config/nvim"
      ;;
    tmux)
      echo "$DOTFILES_DIR/tmux/.tmux.conf|$HOME/.tmux.conf"
      ;;
    starship)
      echo "$DOTFILES_DIR/starship/starship.toml|$HOME/.config/starship.toml"
      ;;
    ghostty)
      echo "$DOTFILES_DIR/ghostty|$HOME/.config/ghostty"
      ;;
  esac
}

zsh_source_block() {
  cat <<EOF
$ZSH_BLOCK_START
[ -f "$DOTFILES_DIR/zsh/shared.zsh" ] && source "$DOTFILES_DIR/zsh/shared.zsh"
$ZSH_BLOCK_END
EOF
}

strip_managed_block() {
  local target="$1"
  local tmp_file="$2"

  awk -v start="$ZSH_BLOCK_START" -v end="$ZSH_BLOCK_END" '
    $0 == start { skip = 1; next }
    $0 == end { skip = 0; next }
    !skip { print }
  ' "$target" > "$tmp_file"
}

install_zsh_entrypoint() {
  local target="$1"
  local tmp_file

  if [ -L "$target" ]; then
    if [ "$FORCE_MODE" -ne 1 ]; then
      warn "Target is a symlink, rerun with --force to replace it: $target"
      return 1
    fi

    ensure_backup_dir
    log "Backing up $target"
    backup_target "$target"
  fi

  if [ -f "$target" ]; then
    tmp_file="$(mktemp)"
    strip_managed_block "$target" "$tmp_file"
    mv "$tmp_file" "$target"
  else
    : > "$target"
  fi

  {
    if [ -s "$target" ]; then
      printf '\n'
    fi
    zsh_source_block
    printf '\n'
  } >> "$target"

  log "Updated $target"
}

install_zsh_module() {
  mkdir -p "$HOME"
  install_zsh_entrypoint "$HOME/.zshrc"
}

backup_conflicts_for_module() {
  local module="$1"
  local source
  local target

  while IFS='|' read -r source target; do
    if [ -z "$source" ] || [ -z "$target" ]; then
      continue
    fi

    if [ ! -e "$target" ] && [ ! -L "$target" ]; then
      continue
    fi

    if same_link_target "$target" "$source"; then
      continue
    fi

    ensure_backup_dir
    log "Backing up $target"
    backup_target "$target"
  done < <(module_links "$module")
}

link_module() {
  local module="$1"
  local source
  local target

  while IFS='|' read -r source target; do
    if [ -z "$source" ] || [ -z "$target" ]; then
      continue
    fi

    mkdir -p "$(dirname "$target")"

    if same_link_target "$target" "$source"; then
      log "Already linked $target"
      continue
    fi

    if [ -e "$target" ] || [ -L "$target" ]; then
      warn "Target exists, skip: $target"
      continue
    fi

    ln -s "$source" "$target"
    log "Linked $target -> $source"
  done < <(module_links "$module")
}

log "Start dotfiles install"

if [ ! -d "$DOTFILES_DIR" ]; then
  echo "Dotfiles dir not found: $DOTFILES_DIR"
  exit 1
fi

MODULES=()

while [ "$#" -gt 0 ]; do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    --no-brew)
      INSTALL_BREW=0
      ;;
    --force)
      FORCE_MODE=1
      ;;
    *)
      MODULES+=("$1")
      ;;
  esac
  shift
done

if [ "${#MODULES[@]}" -eq 0 ]; then
  MODULES=("${KNOWN_MODULES[@]}")
fi

mkdir -p "$HOME/.config"
mkdir -p "$HOME/.ssh"

# -------------------------
# Homebrew
# -------------------------
if [ "$INSTALL_BREW" -eq 0 ]; then
  log "Skipping Homebrew bundle"
elif ! has_cmd brew; then
  warn "Homebrew not found. Please install Homebrew first:"
  warn "https://brew.sh"
else
  log "Installing packages from Brewfile"

  if [ -f "$DOTFILES_DIR/Brewfile" ]; then
    if ! brew bundle --file "$DOTFILES_DIR/Brewfile"; then
      warn "brew bundle failed"
      warn "You can retry manually with: brew bundle --file \"$DOTFILES_DIR/Brewfile\""
      warn "Or skip Homebrew for now with: ./install.sh --no-brew"
      exit 1
    fi
  else
    warn "Brewfile not found, skip brew bundle"
  fi
fi

for module in "${MODULES[@]}"; do
  if ! validate_module "$module"; then
    warn "Unknown module: $module"
    usage
    exit 1
  fi

  if [ ! -d "$module" ]; then
    warn "Skip missing module directory: $module"
    continue
  fi

  if [ "$FORCE_MODE" -eq 1 ]; then
    backup_conflicts_for_module "$module"
  fi

  log "Linking $module"
  if [ "$module" = "zsh" ]; then
    install_zsh_module
  else
    link_module "$module"
  fi
done

log "Done"
