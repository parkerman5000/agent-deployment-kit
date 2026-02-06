#!/usr/bin/env bash
set -euo pipefail

# Agent Deployment Kit — Full Setup Script
# Verifies prerequisites, installs hooks, and configures the environment.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "=== Agent Deployment Kit Setup ==="
echo ""

# Check prerequisites
echo "[1/5] Checking prerequisites..."

check_command() {
  if ! command -v "$1" &>/dev/null; then
    echo "  MISSING: $1 — $2"
    return 1
  else
    echo "  OK: $1 ($(command -v "$1"))"
    return 0
  fi
}

MISSING=0
check_command node "Install via nvm: https://github.com/nvm-sh/nvm" || MISSING=1
check_command npm "Comes with Node.js" || MISSING=1
check_command git "sudo apt install git" || MISSING=1
check_command tmux "sudo apt install tmux" || MISSING=1
check_command jq "sudo apt install jq" || MISSING=1
check_command curl "sudo apt install curl" || MISSING=1

if [[ "$MISSING" -eq 1 ]]; then
  echo ""
  echo "ERROR: Missing prerequisites. Install them and re-run this script."
  exit 1
fi

echo ""

# Create local config
echo "[2/5] Creating local configuration..."
if [[ ! -f "$PROJECT_DIR/configs/agent.yaml" ]]; then
  cp "$PROJECT_DIR/configs/agent.example.yaml" "$PROJECT_DIR/configs/agent.yaml"
  echo "  Created configs/agent.yaml from template"
  echo "  Edit this file to match your environment"
else
  echo "  configs/agent.yaml already exists, skipping"
fi

echo ""

# Install hooks
echo "[3/5] Installing hooks ecosystem..."
"$SCRIPT_DIR/install-hooks.sh"

echo ""

# Create log directory
echo "[4/5] Setting up logging..."
mkdir -p "$PROJECT_DIR/logs"
echo "  Created logs/ directory"

echo ""

# Make all scripts executable
echo "[5/5] Finalizing..."
chmod +x "$SCRIPT_DIR"/*.sh
chmod +x "$PROJECT_DIR"/hooks/guardrails/*.sh
chmod +x "$PROJECT_DIR"/hooks/pre-action/*.sh
chmod +x "$PROJECT_DIR"/hooks/post-action/*.sh
echo "  Made all scripts executable"

echo ""
echo "=== Setup Complete ==="
echo ""
echo "Next steps:"
echo "  1. Edit configs/agent.yaml with your workspace path"
echo "  2. Run: ./scripts/start-observability.sh"
echo "  3. Run: ./scripts/deploy-agent.sh examples/hello-agent/"
echo ""
