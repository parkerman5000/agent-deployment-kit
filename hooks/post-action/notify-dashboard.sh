#!/usr/bin/env bash
set -euo pipefail

# Post-action hook: Send notification to observability dashboard via WebSocket

INPUT=$(cat)

DASHBOARD_PORT="${ADK_DASHBOARD_PORT:-5173}"
DASHBOARD_HOST="${ADK_DASHBOARD_HOST:-localhost}"

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // "unknown"')
SESSION_ID=$(echo "$INPUT" | jq -r '.session_id // "unknown"')

# Send event to dashboard API (fire-and-forget)
curl -s -X POST "http://${DASHBOARD_HOST}:${DASHBOARD_PORT}/api/events" \
  -H "Content-Type: application/json" \
  -d "{\"timestamp\":\"$TIMESTAMP\",\"tool\":\"$TOOL_NAME\",\"session\":\"$SESSION_ID\",\"type\":\"notification\"}" \
  --connect-timeout 1 \
  --max-time 2 \
  2>/dev/null || true

exit 0
