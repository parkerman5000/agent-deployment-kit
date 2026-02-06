# Hook Reference

Complete reference for the Agent Deployment Kit lifecycle hooks system.

## Hook Types

### PreToolCall

Fires before any tool execution. Can block the action.

**Input (stdin JSON):**
```json
{
  "hook_type": "PreToolCall",
  "tool_name": "Bash",
  "tool_input": {
    "command": "git status"
  },
  "session_id": "abc123",
  "timestamp": "2026-02-06T12:00:00Z"
}
```

**Exit codes:**
- `0` — Allow the action
- `1` — Block the action (reason on stderr)

### PostToolCall

Fires after tool execution completes. Cannot block (informational only).

**Input (stdin JSON):**
```json
{
  "hook_type": "PostToolCall",
  "tool_name": "Bash",
  "tool_input": {
    "command": "git status"
  },
  "tool_output": "On branch main...",
  "exit_code": 0,
  "session_id": "abc123",
  "timestamp": "2026-02-06T12:00:01Z"
}
```

### Notification

Fires on system events (session start/end, errors, etc.).

**Input (stdin JSON):**
```json
{
  "hook_type": "Notification",
  "event": "session_start",
  "session_id": "abc123",
  "timestamp": "2026-02-06T12:00:00Z"
}
```

## Writing Custom Hooks

### Basic Structure

```bash
#!/usr/bin/env bash
set -euo pipefail

# Read action context from stdin
INPUT=$(cat)

# Extract fields with jq
TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // empty')

# Your logic here
if [[ "$TOOL_NAME" == "Bash" ]]; then
  COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty')
  # Check command...
fi

# Exit 0 = allow, Exit 1 = block (pre-hooks only)
exit 0
```

### Node.js Hook

```javascript
#!/usr/bin/env node

import { readFileSync } from 'fs';

const input = JSON.parse(readFileSync('/dev/stdin', 'utf8'));

if (input.tool_name === 'Bash') {
  const command = input.tool_input?.command || '';
  // Your logic here
}

// Exit 0 = allow, Exit 1 = block
process.exit(0);
```

### Registration

Add your hook to `configs/hooks.yaml`:

```yaml
hooks:
  pre_action:
    - name: my-custom-hook
      path: ./hooks/pre-action/my-hook.sh
      enabled: true
      priority: 5
```

Lower priority numbers run first. Guardrails (priority 1-3) always run before custom hooks.

## Built-in Guardrails

| Guardrail | File | Blocks |
|---|---|---|
| Destructive commands | `hooks/guardrails/block-destructive.sh` | `rm -rf`, force push, `DROP TABLE`, etc. |
| Secrets scanner | `hooks/guardrails/scan-secrets.sh` | AWS keys, API tokens, PATs in file writes |
| Path boundaries | `hooks/guardrails/check-boundaries.sh` | File operations on `/etc/`, `/usr/`, `/var/` |

## Environment Variables

| Variable | Default | Description |
|---|---|---|
| `ADK_LOG_DIR` | `./logs` | Directory for audit logs |
| `ADK_METRICS_PORT` | `4000` | Port for metrics API |
| `ADK_METRICS_HOST` | `localhost` | Host for metrics API |
| `ADK_DASHBOARD_PORT` | `5173` | Port for dashboard |
| `ADK_DASHBOARD_HOST` | `localhost` | Host for dashboard |

## Testing Hooks

Use the test harness to validate your hooks:

```bash
# Test that a hook blocks a specific input
echo '{"tool_name":"Bash","tool_input":{"command":"rm -rf /"}}' | ./hooks/guardrails/block-destructive.sh
echo $?  # Should be 1

# Test that a hook allows safe input
echo '{"tool_name":"Bash","tool_input":{"command":"ls"}}' | ./hooks/guardrails/block-destructive.sh
echo $?  # Should be 0
```

Run the full test suite:

```bash
./scripts/test-guardrails.sh
```
