#!/usr/bin/env bash
set -euo pipefail

# Guardrail: Scan for secrets in file writes
# Blocks tool calls that would write secrets to files.
# Exit 0 = allow, Exit 1 = deny

INPUT=$(cat)

TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // empty')

# Only check file write operations
if [[ "$TOOL_NAME" != "Write" ]] && [[ "$TOOL_NAME" != "Edit" ]]; then
  exit 0
fi

CONTENT=$(echo "$INPUT" | jq -r '.tool_input.content // .tool_input.new_string // empty')

if [[ -z "$CONTENT" ]]; then
  exit 0
fi

# Secret patterns
SECRET_PATTERNS=(
  'AKIA[0-9A-Z]{16}'                          # AWS Access Key
  'sk-[a-zA-Z0-9]{32,}'                       # OpenAI / Anthropic API key
  'ghp_[a-zA-Z0-9]{36}'                       # GitHub PAT
  'github_pat_[a-zA-Z0-9_]{82}'               # GitHub fine-grained PAT
  'glpat-[a-zA-Z0-9\-]{20}'                   # GitLab PAT
  'xox[bpors]-[a-zA-Z0-9\-]+'                 # Slack token
  'sk_live_[a-zA-Z0-9]{24,}'                  # Stripe secret key
  'SG\.[a-zA-Z0-9_\-]{22}\.[a-zA-Z0-9_\-]+' # SendGrid API key
)

for pattern in "${SECRET_PATTERNS[@]}"; do
  if echo "$CONTENT" | grep -qP "$pattern"; then
    echo "BLOCKED: Content appears to contain a secret matching pattern: ${pattern:0:20}..." >&2
    exit 1
  fi
done

exit 0
