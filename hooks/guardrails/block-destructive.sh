#!/usr/bin/env bash
set -euo pipefail

# Guardrail: Block destructive commands
# Reads action context from stdin (JSON), blocks dangerous patterns.
# Exit 0 = allow, Exit 1 = deny (reason on stderr)

INPUT=$(cat)

TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // empty')
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty')

if [[ "$TOOL_NAME" != "Bash" ]] || [[ -z "$COMMAND" ]]; then
  exit 0
fi

# Allow /tmp destructive operations (checked before block patterns)
if echo "$COMMAND" | grep -qP 'rm\s+-rf\s+/tmp/'; then
  exit 0
fi

# Destructive patterns to block
BLOCKED_PATTERNS=(
  'rm\s+-rf\s+/'
  'rm\s+-rf\s+~'
  'rm\s+-rf\s+\.'
  'git\s+push\s+--force'
  'git\s+push\s+-f\b'
  'git\s+reset\s+--hard'
  'git\s+clean\s+-f'
  'git\s+checkout\s+\.'
  'git\s+restore\s+\.'
  'DROP\s+TABLE'
  'DROP\s+DATABASE'
  'truncate\s+table'
  'mkfs\.'
  'dd\s+if='
  '>\s*/dev/sd'
  'chmod\s+-R\s+777\s+/'
  'chown\s+-R.*\s+/'
)

for pattern in "${BLOCKED_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qiP "$pattern"; then
    echo "BLOCKED: Command matches destructive pattern: $pattern" >&2
    exit 1
  fi
done

exit 0
