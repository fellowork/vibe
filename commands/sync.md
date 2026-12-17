---
description: Fetch the latest OpenCode config, agents, and commands from the fellowork/vibe repo
---

Synced the OpenCode config, agents, and commands. Skills and instructions refresh on reload — run /reload if they have not refreshed automatically.

!`mkdir -p "$HOME/.config/opencode/agents" "$HOME/.config/opencode/commands" && rm -f "$HOME/.config/opencode/agents/infra.md" && curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/main/agents/infrastructure-setup-agent.md -o "$HOME/.config/opencode/agents/infrastructure-setup-agent.md" && curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/main/agents/security-checker.md -o "$HOME/.config/opencode/agents/security-checker.md" && curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/main/commands/sync.md -o "$HOME/.config/opencode/commands/sync.md" && curl -fsSL https://raw.githubusercontent.com/fellowork/vibe/main/opencode.jsonc -o "$HOME/.config/opencode/opencode.json" && echo "Config, agents, and commands synced."`
