#!/usr/bin/env bash
set -euo pipefail

# Install IndyDevDan's Claude Code hooks ecosystem
# Clones the hooks-mastery repo and symlinks hooks into the kit.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
HOOKS_REPO="https://github.com/indydevdan/claude-code-hooks-mastery.git"
HOOKS_DIR="$HOME/indydevdan/claude-code-hooks-mastery"

echo "  Installing IndyDevDan's hooks ecosystem..."

if [[ -d "$HOOKS_DIR" ]]; then
  echo "  Hooks repo already exists at $HOOKS_DIR"
  echo "  Pulling latest changes..."
  cd "$HOOKS_DIR" && git pull --ff-only 2>/dev/null || echo "  (pull skipped — may have local changes)"
else
  echo "  Cloning hooks repo..."
  mkdir -p "$HOME/indydevdan"
  git clone "$HOOKS_REPO" "$HOOKS_DIR"
fi

echo "  Hooks ecosystem installed at: $HOOKS_DIR"
echo "  Configure hooks in: $PROJECT_DIR/configs/hooks.yaml"
