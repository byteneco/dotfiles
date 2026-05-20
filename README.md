# dotfiles

Personal development environment installed with a small symlink script.

## Layout

Each top-level directory is a module organized around the real target path.
Examples:

- `nvim/` maps to `~/.config/nvim`
- `ghostty/` maps to `~/.config/ghostty`
- `starship/starship.toml` maps to `~/.config/starship.toml`
- `zsh/shared.zsh` is sourced by local `~/.zshrc`

## Prerequisites

- macOS
- Homebrew

## Bootstrap

```bash
git clone <your-repo-url> "$HOME/dotfiles"
cd "$HOME/dotfiles"
./install.sh
```

If Homebrew packages are already managed elsewhere, skip them:

```bash
./install.sh --no-brew
```

## Brewfile

The Brewfile is grouped into a few small sections:

- Core CLI tools
- Development
- GUI apps

Install it manually if you prefer:

```bash
brew bundle --file "$HOME/dotfiles/Brewfile"
```

## Modules

- `zsh`: shell config injected into local zsh entrypoints
- `nvim`: Neovim config
- `tmux`: tmux config
- `starship`: prompt config
- `ghostty`: Ghostty terminal config

## Selective install

```bash
./install.sh zsh nvim ghostty
```

If no module names are passed, `install.sh` installs every known module.

## Force repository version

If you want to overwrite local files with the versions in this repository, use:

```bash
./install.sh --force zsh nvim
```

Conflicting files are moved to:

```bash
~/.dotfiles-backup/<timestamp>/
```

## Notes

- Adjust the starter Neovim plugin list to match your language/tooling needs.
