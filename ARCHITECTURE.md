# Architecture

Deep-dive into the Agent Deployment Kit's design decisions, component interactions, and extension points.

## Design Philosophy

This kit follows a **hooks-first architecture**. Every agent action passes through a lifecycle pipeline before and after execution. This gives operators full control over what agents can do, complete visibility into what they did, and the ability to extend behavior without modifying core agent code.

The architecture is inspired by [IndyDevDan's Claude Code hooks ecosystem](https://github.com/indydevdan/claude-code-hooks-mastery), which pioneered the lifecycle hook pattern for Claude Code agents.

## System Layers

```
┌─────────────────────────────────────────────┐
│                Developer CLI                 │
├─────────────────────────────────────────────┤
│              Claude Code Runtime             │
├─────────────────────────────────────────────┤
│            Lifecycle Hooks Engine            │
│  ┌──────────┐ ┌──────────┐ ┌─────────────┐ │
│  │Pre-Action│ │Guardrails│ │ Post-Action  │ │
│  └──────────┘ └──────────┘ └─────────────┘ │
├─────────────────────────────────────────────┤
│             Core Agent Runtime               │
│  ┌─────┐ ┌──────────┐ ┌──────────────────┐ │
│  │Tools│ │MCP Server│ │ File Operations  │ │
│  └─────┘ └──────────┘ └──────────────────┘ │
├─────────────────────────────────────────────┤
│           Observability Pipeline             │
│  ┌──────┐ ┌───────┐ ┌───────────────────┐  │
│  │ Logs │ │Metrics│ │  Dashboard :5173  │  │
│  └──────┘ └───────┘ └───────────────────┘  │
├─────────────────────────────────────────────┤
│              Infrastructure                  │
│  ┌─────┐ ┌──────┐ ┌─────┐ ┌────────────┐  │
│  │ GPU │ │ Git  │ │ FS  │ │  Network   │  │
│  └─────┘ └──────┘ └─────┘ └────────────┘  │
└─────────────────────────────────────────────┘
```

## Component Details

### 1. Lifecycle Hooks Engine

The hooks engine intercepts every Claude Code action at defined lifecycle points. Hooks are shell scripts or Node.js modules that receive structured JSON context about the pending action.

**Hook Types:**

| Hook | Fires When | Can Block | Use Case |
|---|---|---|---|
| `PreToolCall` | Before any tool executes | Yes | Validate commands, check permissions |
| `PostToolCall` | After tool execution | No | Log results, emit metrics |
| `PreSubmit` | Before user prompt submission | Yes | Prompt sanitization |
| `PostSubmit` | After response generated | No | Response logging |
| `Notification` | On system events | No | Alerting, dashboard updates |

**Hook execution flow:**

```mermaid
graph LR
    ACTION[Agent Action] --> PRE[Pre-Hook]
    PRE -->|ALLOW| EXEC[Execute]
    PRE -->|DENY| BLOCK[Block + Log]
    EXEC --> POST[Post-Hook]
    POST --> LOG[Log + Metrics]
```

Hooks are configured in `configs/hooks.yaml` and live in the `hooks/` directory. Each hook receives:

```json
{
  "hook_type": "PreToolCall",
  "tool_name": "Bash",
  "tool_input": { "command": "rm -rf /tmp/test" },
  "timestamp": "2026-02-06T12:00:00Z",
  "session_id": "abc123"
}
```

### 2. Guardrail System

Guardrails are specialized pre-action hooks that enforce safety policies. They run before every tool call and can block execution.

**Built-in guardrails:**

- **Destructive Command Blocker** — Blocks `rm -rf`, `git push --force`, `git reset --hard`, `DROP TABLE`, and similar destructive patterns outside `/tmp`
- **Secrets Scanner** — Detects API keys, tokens, and credentials in code before they reach git
- **Path Boundary Enforcer** — Prevents agent from operating outside designated workspace directories
- **Resource Limiter** — Caps file sizes, command timeouts, and process counts

Guardrails are composable. Add your own by dropping a script into `hooks/guardrails/` that reads stdin JSON and exits 0 (allow) or 1 (deny with reason on stderr).

### 3. Observability Pipeline

Every hook execution emits structured events to the observability pipeline:

```
Hook fires → Event emitted → Metrics server (:4000) → Dashboard (:5173)
                           → Structured log file
                           → Audit trail
```

**Dashboard** (port 5173): Real-time view of agent actions, blocked commands, hook execution times, and session history. Built on the IndyDevDan observability stack.

**Metrics API** (port 4000): JSON API for hook execution counts, latency percentiles, block rates, and session metadata. Integrates with external monitoring.

**Audit Log**: Append-only log of every action taken, blocked, or errored. Stored in `logs/audit.jsonl`.

### 4. Agent Runtime

The agent runtime is Claude Code itself, configured via `configs/agent.yaml`:

```yaml
agent:
  workspace: ~/projects/my-project
  model: claude-opus-4-6
  permissions:
    bash: prompt        # ask before shell commands
    file_write: allow   # allow file creation/editing
    git: prompt         # ask before git operations

hooks:
  enabled: true
  config: ./configs/hooks.yaml

observability:
  dashboard: true
  metrics_port: 4000
  dashboard_port: 5173
  log_dir: ./logs
```

### 5. MCP Integration

The kit supports Model Context Protocol (MCP) servers for extending agent capabilities. MCP servers run as sidecar processes and expose tools to the agent.

Configure MCP servers in `configs/agent.yaml`:

```yaml
mcp_servers:
  - name: filesystem
    command: npx @anthropic/mcp-server-filesystem
    args: ["/home/user/workspace"]
  - name: github
    command: npx @anthropic/mcp-server-github
    env:
      GITHUB_TOKEN: "${GITHUB_TOKEN}"
```

## Extension Points

### Adding Custom Hooks

1. Create a script in `hooks/pre-action/` or `hooks/post-action/`
2. Make it executable (`chmod +x`)
3. Register it in `configs/hooks.yaml`
4. The script receives action context on stdin as JSON
5. Pre-action hooks: exit 0 to allow, exit 1 to block (reason on stderr)
6. Post-action hooks: exit code is logged but doesn't affect execution

### Adding Custom Guardrails

Same as hooks, but placed in `hooks/guardrails/`. Guardrails always run before other pre-action hooks and have the highest priority for blocking.

### Custom Observability Integrations

The metrics API at `:4000` exposes a REST interface. Point your existing monitoring (Grafana, Datadog, etc.) at it, or write custom consumers for the `logs/audit.jsonl` stream.

## Security Model

- **Principle of least privilege**: Agents start with minimal permissions; hooks enforce boundaries
- **Defense in depth**: Guardrails + filesystem permissions + git branch protection
- **Audit everything**: Every action is logged regardless of outcome
- **No secrets in code**: Secrets scanner runs pre-commit; environment variables for sensitive values
- **Workspace isolation**: Agents are confined to their configured workspace path

## Performance Considerations

- Hooks add ~5-15ms per action (shell script hooks) or ~2-5ms (Node.js hooks)
- Observability pipeline is async; does not block agent execution
- Dashboard uses WebSocket for real-time updates without polling
- Audit log uses append-only writes for minimal I/O overhead
- GPU operations (local model inference, if configured) run on dedicated CUDA streams
