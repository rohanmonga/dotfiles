#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR=""
CREATED_BACKUP=0

ensure_backup_dir() {
    if [ "$CREATED_BACKUP" -eq 0 ]; then
        BACKUP_DIR="$HOME/.dotfiles_backup/$(date +%Y%m%d_%H%M%S)"
        mkdir -p "$BACKUP_DIR"
        CREATED_BACKUP=1
        printf 'Backing up existing files to %s\n' "$BACKUP_DIR"
    fi
}

backup_item() {
    local target="$1"
    local rel
    ensure_backup_dir
    if [ "${target#"$HOME"/}" != "$target" ]; then
        rel="${target#"$HOME"/}"
    else
        rel="$(basename "$target")"
    fi
    mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    mv "$target" "$BACKUP_DIR/$rel"
    printf 'BACKUP: %s -> %s/%s\n' "$target" "$BACKUP_DIR" "$rel"
}

link_item() {
    local src="$1"
    local dst="$2"

    mkdir -p "$(dirname "$dst")"

    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
        printf 'OK: %s -> %s\n' "$dst" "$src"
        return 0
    fi

    if [ -e "$dst" ] || [ -L "$dst" ]; then
        backup_item "$dst"
    fi

    ln -s "$src" "$dst"
    printf 'LINKED: %s -> %s\n' "$dst" "$src"
}

link_item "$DOTFILES_DIR/.bash_profile" "$HOME/.bash_profile"
link_item "$DOTFILES_DIR/.bashrc" "$HOME/.bashrc"
link_item "$DOTFILES_DIR/agents/AGENTS.md" "$HOME/.gemini/AGENTS.md"
link_item "$DOTFILES_DIR/agents/rules" "$HOME/.gemini/config/rules"
link_item "$DOTFILES_DIR/agents/skills" "$HOME/.gemini/config/skills"
link_item "$DOTFILES_DIR/agents/mcp_config.json" "$HOME/.gemini/config/mcp_config.json"

# Remove empty legacy ~/.gemini/GEMINI.md so ~/.gemini/AGENTS.md is the single global rules file
if [ -f "$HOME/.gemini/GEMINI.md" ] && [ ! -L "$HOME/.gemini/GEMINI.md" ] && [ ! -s "$HOME/.gemini/GEMINI.md" ]; then
    rm "$HOME/.gemini/GEMINI.md"
    printf 'REMOVED: empty %s/.gemini/GEMINI.md\n' "$HOME"
fi

# Clean up stale backup file if present
if [ -e "$HOME/.bash_profile~" ] || [ -L "$HOME/.bash_profile~" ]; then
    backup_item "$HOME/.bash_profile~"
fi

if [ "${SHELL:-}" != "/opt/homebrew/bin/bash" ] && [ -x "/opt/homebrew/bin/bash" ]; then
    printf '\nTo switch your login shell to Homebrew Bash 5, run:\n'
    printf '  echo /opt/homebrew/bin/bash | sudo tee -a /etc/shells\n'
    printf '  chsh -s /opt/homebrew/bin/bash\n'
fi
