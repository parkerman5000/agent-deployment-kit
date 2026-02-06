#!/usr/bin/env bash
set -euo pipefail

# Pre-action hook: Log incoming action to audit trail
# Always allows (exit 0) — purely for observability.

INPUT=$(cat)

LOG_DIR="${ADK_LOG_DIR:-./logs}"
AUDIT_FILE="$LOG_DIR/audit.jsonl"

mkdir -p "$LOG_DIR"

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // "unknown"')
SESSION_ID=$(echo "$INPUT" | jq -r '.session_id // "unknown"')

jq -nc \
  --arg ts "$TIMESTAMP" \
  --arg phase "pre" \
  --arg tool "$TOOL_NAME" \
  --arg session "$SESSION_ID" \
  --argjson input "$INPUT" \
  '{timestamp: $ts, phase: $phase, tool: $tool, session: $session, context: $input}' \
  >> "$AUDIT_FILE"

exit 0
