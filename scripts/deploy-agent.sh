#!/usr/bin/env bash
set -euo pipefail

# Deploy an agent from an example directory
# Usage: ./scripts/deploy-agent.sh <example-dir>

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <example-directory>"
  echo "Example: $0 examples/hello-agent/"
  exit 1
fi

EXAMPLE_DIR="$1"

if [[ ! -d "$EXAMPLE_DIR" ]]; then
  echo "ERROR: Example directory not found: $EXAMPLE_DIR"
  exit 1
fi

AGENT_CONFIG="$EXAMPLE_DIR/agent-task.md"
if [[ ! -f "$AGENT_CONFIG" ]]; then
  echo "ERROR: No agent-task.md found in $EXAMPLE_DIR"
  exit 1
fi

echo "=== Deploying Agent ==="
echo "  Source: $EXAMPLE_DIR"
echo "  Task:   $AGENT_CONFIG"
echo ""

# Verify hooks are active
"$SCRIPT_DIR/verify-hooks.sh" --quiet || {
  echo "WARNING: Hooks verification failed. Proceeding with caution."
}

echo ""
echo "Starting Claude Code with agent task..."
echo "---"

# Launch Claude Code with the task file
claude --task-file "$AGENT_CONFIG"
