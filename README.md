# Agent Deployment Kit

**Ship autonomous AI agents in 30 minutes.** Production-ready scaffolding for Claude Code agents with lifecycle hooks, guardrails, and observability — built on bare metal.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

> Built by [mpowerio.ai](https://mpowerio.ai) — we don't theorize, we ship.
> Hooks ecosystem powered by [IndyDevDan's Claude Code Hooks Mastery](https://github.com/indydevdan/claude-code-hooks-mastery).

---

## What This Is

A turnkey deployment kit for running autonomous AI agents with Claude Code on your own hardware. No cloud lock-in. No walled gardens. Open protocols (MCP, hooks), real guardrails, full observability.

**Built for:**
- Teams deploying Claude Code agents on dedicated GPU servers
- Developers who want hooks-driven lifecycle management out of the box
- Anyone who needs agent guardrails that actually prevent damage

## Architecture

```mermaid
graph TB
    subgraph "Developer Machine"
        DEV[Developer] -->|claude code| CLI[Claude Code CLI]
    end

    subgraph "Agent Deployment Kit"
        CLI -->|triggers| HOOKS[Lifecycle Hooks Engine]

        subgraph "Hooks Layer"
            HOOKS --> PRE[Pre-Action Hooks]
            HOOKS --> POST[Post-Action Hooks]
            HOOKS --> GUARD[Guardrail Hooks]
        end

        subgraph "Core Services"
            PRE --> AGENT[Agent Runtime]
            GUARD -->|block/allow| AGENT
            AGENT --> MCP[MCP Servers]
            AGENT --> TOOLS[Tool Execution]
            POST --> OBS[Observability Pipeline]
        end

        subgraph "Safety Layer"
            GUARD --> DAMAGE[Damage Control]
            DAMAGE --> BLOCKED[Blocked Commands]
            DAMAGE --> AUDIT[Audit Log]
        end

        subgraph "Observability"
            OBS --> DASH[Dashboard :5173]
            OBS --> LOGS[Structured Logs]
            OBS --> METRICS[Metrics :4000]
        end
    end

    subgraph "Infrastructure"
        AGENT --> GPU[GPU Runtime - RTX 5090]
        AGENT --> FS[Filesystem]
        AGENT --> GIT[Git Operations]
    end
```

```mermaid
sequenceDiagram
    participant D as Developer
    participant C as Claude Code
    participant H as Hooks Engine
    participant G as Guardrails
    participant A as Agent
    participant O as Observability

    D->>C: Task instruction
    C->>H: Pre-action hook fires
    H->>G: Check guardrails
    alt Blocked
        G-->>C: DENY + reason
        C-->>D: Action blocked
    else Allowed
        G-->>H: ALLOW
        H->>A: Execute action
        A->>O: Emit telemetry
        A-->>C: Result
        C->>H: Post-action hook fires
        H->>O: Log outcome
        C-->>D: Response
    end
```

## 30-Minute Deploy Guide

### Prerequisites

| Requirement | Minimum | Recommended |
|---|---|---|
| OS | Ubuntu 22.04 / WSL2 | Ubuntu 24.04 on WSL2 |
| Node.js | 18.x | 22.x (via nvm) |
| GPU | Any CUDA-capable | RTX 4090+ |
| RAM | 32GB | 128GB |
| Claude Code | Authenticated CLI | Claude Max subscription |
| tmux | Installed | Installed |

### Step 1: Clone and Configure (5 min)

```bash
git clone https://github.com/parkerman5000/agent-deployment-kit.git
cd agent-deployment-kit
cp configs/agent.example.yaml configs/agent.yaml
```

Edit `configs/agent.yaml` with your server details (hostname, GPU config, workspace paths).

### Step 2: Install Hooks Ecosystem (10 min)

```bash
# Install IndyDevDan's hooks framework
./scripts/install-hooks.sh

# This will:
# - Clone claude-code-hooks-mastery into ~/indydevdan/
# - Symlink lifecycle hooks into ~/.claude/hooks/
# - Configure damage-control guardrails
# - Set up observability pipeline
```

Verify hooks are active:

```bash
./scripts/verify-hooks.sh
```

### Step 3: Launch Observability Dashboard (5 min)

```bash
# Start the observability stack in tmux sessions
./scripts/start-observability.sh

# Dashboard: http://localhost:5173
# Metrics API: http://localhost:4000
```

### Step 4: Deploy Your First Agent (5 min)

```bash
# Run the example agent with guardrails active
./scripts/deploy-agent.sh examples/hello-agent/

# Watch it work in the dashboard
```

### Step 5: Validate Guardrails (5 min)

```bash
# Run the guardrail test suite
./scripts/test-guardrails.sh

# Confirms:
# - Destructive commands are blocked (rm -rf, force push, etc.)
# - Secrets detection is active
# - Audit logging captures all actions
```

**Total: ~30 minutes from clone to running agent with full observability.**

## Project Structure

```
agent-deployment-kit/
├── hooks/              # Lifecycle hook implementations
│   ├── pre-action/     # Hooks that fire before agent actions
│   ├── post-action/    # Hooks that fire after agent actions
│   └── guardrails/     # Safety and damage-control hooks
├── configs/            # Configuration templates
│   ├── agent.example.yaml
│   ├── hooks.yaml
│   └── observability.yaml
├── scripts/            # Automation scripts
│   ├── install-hooks.sh
│   ├── deploy-agent.sh
│   ├── start-observability.sh
│   └── test-guardrails.sh
├── docs/               # Extended documentation
│   └── hook-reference.md
├── examples/           # Example agent configurations
│   └── hello-agent/
├── ARCHITECTURE.md     # Deep-dive architecture doc
├── QUICKSTART.md       # Fast-track setup guide
├── CONTRIBUTING.md     # Contribution guidelines
├── LICENSE             # MIT License
└── README.md           # You are here
```

## Key Principles

1. **Open protocols over walled gardens** — MCP, hooks, standard tooling
2. **Safety by default** — Guardrails are on from the start, not bolted on after
3. **Observable everything** — If the agent did it, you can see it
4. **Bare metal first** — Built for dedicated hardware, not ephemeral cloud instances
5. **Ship, don't theorize** — Working code beats slide decks

## Credits

- **[IndyDevDan](https://github.com/indydevdan)** — Creator of the Claude Code hooks ecosystem that powers the lifecycle management layer. His [claude-code-hooks-mastery](https://github.com/indydevdan/claude-code-hooks-mastery) project is the foundation this kit builds on.
- **[mpowerio.ai](https://mpowerio.ai)** — Orchestrating the deployment kit, production patterns, and open-source release.

## License

MIT — see [LICENSE](LICENSE).

---

*Qualified Inputs. Quantum Outputs.*
