#!/usr/bin/env bash
set -euo pipefail

# Start the observability stack in tmux sessions
# - obs-server: Metrics API on port 4000
# - obs-client: Dashboard on port 5173

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
HOOKS_DIR="$HOME/indydevdan/claude-code-hooks-mastery"

echo "=== Starting Observability Stack ==="

# Check if hooks ecosystem is installed
if [[ ! -d "$HOOKS_DIR" ]]; then
  echo "ERROR: Hooks ecosystem not found at $HOOKS_DIR"
  echo "Run ./scripts/install-hooks.sh first"
  exit 1
fi

# Start metrics server
if tmux has-session -t obs-server 2>/dev/null; then
  echo "  obs-server session already running"
else
  echo "  Starting obs-server (port 4000)..."
  tmux new-session -d -s obs-server -c "$HOOKS_DIR" \
    "npm run server 2>&1 || echo 'obs-server exited'; read"
  echo "  obs-server started"
fi

# Start dashboard client
if tmux has-session -t obs-client 2>/dev/null; then
  echo "  obs-client session already running"
else
  echo "  Starting obs-client (port 5173)..."
  tmux new-session -d -s obs-client -c "$HOOKS_DIR" \
    "npm run client 2>&1 || echo 'obs-client exited'; read"
  echo "  obs-client started"
fi

echo ""
echo "=== Observability Stack Running ==="
echo "  Dashboard:   http://localhost:5173"
echo "  Metrics API: http://localhost:4000"
echo ""
echo "  Attach to sessions:"
echo "    tmux attach -t obs-server"
echo "    tmux attach -t obs-client"
echo ""
