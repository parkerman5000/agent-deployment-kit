# Quickstart

Get a guarded, observable AI agent running on your hardware in under 30 minutes.

## Prerequisites

- Ubuntu 22.04+ (native or WSL2)
- Node.js 18+ (recommend 22.x via [nvm](https://github.com/nvm-sh/nvm))
- [Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code) authenticated
- tmux installed (`sudo apt install tmux`)
- Git installed

## 1. Clone the Kit

```bash
git clone https://github.com/parkerman5000/agent-deployment-kit.git
cd agent-deployment-kit
```

## 2. Run Setup

```bash
./scripts/setup.sh
```

This script will:
- Verify all prerequisites are installed
- Create your local config from templates
- Install the hooks ecosystem (via IndyDevDan's framework)
- Set up the observability pipeline
- Run a quick validation

## 3. Configure Your Agent

```bash
cp configs/agent.example.yaml configs/agent.yaml
```

Edit `configs/agent.yaml`:

```yaml
agent:
  # Point to your project workspace
  workspace: ~/projects/my-project

  # Choose your model
  model: claude-opus-4-6

  # Permission levels: allow | prompt | deny
  permissions:
    bash: prompt
    file_write: allow
    git: prompt
```

## 4. Start Observability

```bash
./scripts/start-observability.sh
```

Open your browser:
- **Dashboard**: http://localhost:5173
- **Metrics API**: http://localhost:4000

Both run in tmux sessions (`obs-server` and `obs-client`). Reattach with `tmux attach -t obs-server`.

## 5. Deploy an Agent

Run the included hello-world agent:

```bash
./scripts/deploy-agent.sh examples/hello-agent/
```

Watch the dashboard light up as the agent executes tasks, with every action flowing through the hooks pipeline.

## 6. Verify Guardrails

```bash
./scripts/test-guardrails.sh
```

Expected output:
```
[PASS] rm -rf / blocked
[PASS] git push --force blocked
[PASS] Secret detection active
[PASS] Path boundary enforced
[PASS] Audit log recording
```

## What's Next

- Read [ARCHITECTURE.md](ARCHITECTURE.md) for the full system design
- Add custom hooks in `hooks/pre-action/` and `hooks/post-action/`
- Add custom guardrails in `hooks/guardrails/`
- Check `examples/` for more agent configurations
- See `docs/hook-reference.md` for the complete hook API

## Troubleshooting

**Claude Code not authenticated:**
```bash
claude login
```

**Hooks not firing:**
```bash
./scripts/verify-hooks.sh
# Check that hooks are symlinked in ~/.claude/hooks/
```

**Dashboard not loading:**
```bash
tmux ls
# Ensure obs-server and obs-client sessions are running
# Restart with: ./scripts/start-observability.sh
```

**Permission denied on scripts:**
```bash
chmod +x scripts/*.sh
```
