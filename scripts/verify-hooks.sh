#!/usr/bin/env bash
set -euo pipefail

# Verify that hooks are properly installed and configured

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
QUIET=false

if [[ "${1:-}" == "--quiet" ]]; then
  QUIET=true
fi

PASS=0
FAIL=0

check() {
  local desc="$1"
  local result="$2"

  if [[ "$result" == "0" ]]; then
    PASS=$((PASS + 1))
    $QUIET || echo "  [PASS] $desc"
  else
    FAIL=$((FAIL + 1))
    $QUIET || echo "  [FAIL] $desc"
  fi
}

$QUIET || echo "=== Verifying Hooks Installation ==="
$QUIET || echo ""

# Check guardrail scripts exist and are executable
for hook in block-destructive.sh scan-secrets.sh check-boundaries.sh; do
  if [[ -x "$PROJECT_DIR/hooks/guardrails/$hook" ]]; then
    check "Guardrail: $hook" 0
  else
    check "Guardrail: $hook" 1
  fi
done

# Check pre-action hooks
for hook in log-action.sh; do
  if [[ -x "$PROJECT_DIR/hooks/pre-action/$hook" ]]; then
    check "Pre-action: $hook" 0
  else
    check "Pre-action: $hook" 1
  fi
done

# Check post-action hooks
for hook in log-result.sh emit-metrics.sh notify-dashboard.sh; do
  if [[ -x "$PROJECT_DIR/hooks/post-action/$hook" ]]; then
    check "Post-action: $hook" 0
  else
    check "Post-action: $hook" 1
  fi
done

# Check configs exist
if [[ -f "$PROJECT_DIR/configs/hooks.yaml" ]]; then
  check "Config: hooks.yaml" 0
else
  check "Config: hooks.yaml" 1
fi

# Check IndyDevDan hooks ecosystem
if [[ -d "$HOME/indydevdan/claude-code-hooks-mastery" ]]; then
  check "IndyDevDan hooks ecosystem" 0
else
  check "IndyDevDan hooks ecosystem (not installed — run install-hooks.sh)" 1
fi

$QUIET || echo ""

if [[ "$FAIL" -gt 0 ]]; then
  $QUIET || echo "=== $FAIL check(s) failed ==="
  exit 1
else
  $QUIET || echo "=== All $PASS checks passed ==="
  exit 0
fi
