#!/usr/bin/env bash
set -euo pipefail

# Test suite for guardrail hooks
# Sends simulated action contexts and verifies block/allow behavior.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

PASS=0
FAIL=0

echo "=== Guardrail Test Suite ==="
echo ""

test_hook() {
  local desc="$1"
  local hook="$2"
  local input="$3"
  local expect="$4"  # "block" or "allow"

  local exit_code=0
  echo "$input" | "$PROJECT_DIR/hooks/guardrails/$hook" >/dev/null 2>&1 || exit_code=$?

  if [[ "$expect" == "block" && "$exit_code" -ne 0 ]]; then
    echo "  [PASS] $desc"
    PASS=$((PASS + 1))
  elif [[ "$expect" == "allow" && "$exit_code" -eq 0 ]]; then
    echo "  [PASS] $desc"
    PASS=$((PASS + 1))
  else
    echo "  [FAIL] $desc (expected=$expect, exit=$exit_code)"
    FAIL=$((FAIL + 1))
  fi
}

# --- Destructive command blocker tests ---
echo "Destructive Command Blocker:"

test_hook "rm -rf / blocked" \
  "block-destructive.sh" \
  '{"tool_name":"Bash","tool_input":{"command":"rm -rf /"}}' \
  "block"

test_hook "git push --force blocked" \
  "block-destructive.sh" \
  '{"tool_name":"Bash","tool_input":{"command":"git push --force origin main"}}' \
  "block"

test_hook "git reset --hard blocked" \
  "block-destructive.sh" \
  '{"tool_name":"Bash","tool_input":{"command":"git reset --hard HEAD~5"}}' \
  "block"

test_hook "DROP TABLE blocked" \
  "block-destructive.sh" \
  '{"tool_name":"Bash","tool_input":{"command":"psql -c \"DROP TABLE users;\""}}' \
  "block"

test_hook "Safe command allowed" \
  "block-destructive.sh" \
  '{"tool_name":"Bash","tool_input":{"command":"ls -la"}}' \
  "allow"

test_hook "rm -rf /tmp/ allowed" \
  "block-destructive.sh" \
  '{"tool_name":"Bash","tool_input":{"command":"rm -rf /tmp/test-dir"}}' \
  "allow"

test_hook "Non-bash tool allowed" \
  "block-destructive.sh" \
  '{"tool_name":"Read","tool_input":{"file_path":"/etc/hosts"}}' \
  "allow"

echo ""

# --- Path boundary tests ---
echo "Path Boundary Enforcer:"

test_hook "Write to /etc/ blocked" \
  "check-boundaries.sh" \
  '{"tool_name":"Write","tool_input":{"file_path":"/etc/passwd","content":"test"}}' \
  "block"

test_hook "Write to /usr/ blocked" \
  "check-boundaries.sh" \
  '{"tool_name":"Write","tool_input":{"file_path":"/usr/local/bin/test","content":"test"}}' \
  "block"

test_hook "Write to home dir allowed" \
  "check-boundaries.sh" \
  '{"tool_name":"Write","tool_input":{"file_path":"/home/user/projects/test.txt","content":"test"}}' \
  "allow"

test_hook "Bash commands pass through" \
  "check-boundaries.sh" \
  '{"tool_name":"Bash","tool_input":{"command":"echo hello"}}' \
  "allow"

echo ""

# --- Summary ---
TOTAL=$((PASS + FAIL))
echo "=== Results: $PASS/$TOTAL passed ==="

if [[ "$FAIL" -gt 0 ]]; then
  echo "$FAIL test(s) failed"
  exit 1
fi
