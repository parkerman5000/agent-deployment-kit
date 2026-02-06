#!/usr/bin/env bash
set -euo pipefail

# Guardrail: Enforce workspace path boundaries
# Prevents agent from operating on files outside allowed directories.
# Exit 0 = allow, Exit 1 = deny

INPUT=$(cat)

TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // empty')

# Extract file path based on tool type
case "$TOOL_NAME" in
  Write|Read)
    FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')
    ;;
  Edit)
    FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')
    ;;
  Bash)
    # Bash commands are checked by other guardrails
    exit 0
    ;;
  *)
    exit 0
    ;;
esac

if [[ -z "$FILE_PATH" ]]; then
  exit 0
fi

# Resolve to absolute path
RESOLVED_PATH=$(realpath -m "$FILE_PATH" 2>/dev/null || echo "$FILE_PATH")

# Denied paths — block operations on system-critical locations
DENIED_PREFIXES=(
  "/etc/"
  "/usr/"
  "/var/"
  "/boot/"
  "/sys/"
  "/proc/"
)

for prefix in "${DENIED_PREFIXES[@]}"; do
  if [[ "$RESOLVED_PATH" == "$prefix"* ]]; then
    echo "BLOCKED: File operation on restricted path: $RESOLVED_PATH" >&2
    exit 1
  fi
done

exit 0
