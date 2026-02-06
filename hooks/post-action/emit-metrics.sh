#!/usr/bin/env bash
set -euo pipefail

# Post-action hook: Emit metrics to observability server

INPUT=$(cat)

METRICS_PORT="${ADK_METRICS_PORT:-4000}"
METRICS_HOST="${ADK_METRICS_HOST:-localhost}"

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // "unknown"')
HOOK_TYPE=$(echo "$INPUT" | jq -r '.hook_type // "unknown"')

# Emit metric via HTTP POST (fire-and-forget)
curl -s -X POST "http://${METRICS_HOST}:${METRICS_PORT}/api/metrics" \
  -H "Content-Type: application/json" \
  -d "{\"timestamp\":\"$TIMESTAMP\",\"tool\":\"$TOOL_NAME\",\"hook\":\"$HOOK_TYPE\",\"type\":\"action_completed\"}" \
  --connect-timeout 1 \
  --max-time 2 \
  2>/dev/null || true

exit 0
