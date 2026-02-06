# Contributing

We welcome contributions. This project is built by people who ship — if that's you, read on.

## How to Contribute

### 1. Fork and Branch

```bash
git clone https://github.com/YOUR_USERNAME/agent-deployment-kit.git
cd agent-deployment-kit
git checkout -b feat/your-feature
```

Branch naming conventions:
- `feat/` — New features
- `fix/` — Bug fixes
- `chore/` — Maintenance, dependency updates
- `docs/` — Documentation changes

### 2. Make Your Changes

- Read [ARCHITECTURE.md](ARCHITECTURE.md) first to understand the system design
- Follow existing code patterns and conventions
- Keep changes focused — one feature or fix per PR
- Add or update documentation for any user-facing changes

### 3. Test

```bash
# Verify hooks still work
./scripts/verify-hooks.sh

# Run guardrail tests
./scripts/test-guardrails.sh
```

### 4. Commit

Use [conventional commits](https://www.conventionalcommits.org/):

```
feat: add webhook notification hook
fix: correct path boundary check on symlinks
chore: update node dependency versions
docs: add MCP server configuration examples
```

### 5. Submit a PR

- Push your branch and open a pull request against `main`
- Describe what your change does and why
- Link any related issues
- Ensure CI passes

## What We're Looking For

**High-value contributions:**
- New guardrail implementations (drop a script in `hooks/guardrails/`)
- New lifecycle hooks for common use cases
- MCP server integration examples
- Documentation improvements and tutorials
- Performance optimizations for the hooks pipeline
- Dashboard UI improvements

**Good first issues:**
- Check the [issues](https://github.com/parkerman5000/agent-deployment-kit/issues) tagged `good first issue`
- Documentation typos and clarity improvements
- Adding tests for existing guardrails
- New example agent configurations

## Code Style

- Shell scripts: Use `shellcheck`-clean bash, `set -euo pipefail` at the top
- Node.js: ESM modules, no semicolons, single quotes
- YAML configs: 2-space indent, comments for non-obvious settings
- Documentation: Clear, concise, no filler

## Safety Rules

These are non-negotiable in contributed code:

- Never include hardcoded secrets, tokens, or credentials
- Never bypass guardrails or disable hooks without explicit opt-in
- Never run destructive commands outside `/tmp` in tests
- Never push directly to `main` — always use feature branches

## Community

- Be direct and constructive in code reviews
- Focus on the code, not the person
- If you disagree, propose an alternative with reasoning

## License

By contributing, you agree that your contributions will be licensed under the [MIT License](LICENSE).

---

Built by [mpowerio.ai](https://mpowerio.ai). Hooks ecosystem by [IndyDevDan](https://github.com/indydevdan).
