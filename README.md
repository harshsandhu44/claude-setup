# claude-setup

My Claude Code configuration — skills, settings, and scripts — portable across machines.

## What's in here

| Path | Symlinked to | Purpose |
|------|-------------|---------|
| `CLAUDE.md` | `~/.claude/CLAUDE.md` | Behavioral guidelines for Claude |
| `skills/` | `~/.claude/skills/` | Custom slash command skills |
| `scripts/` | `~/.claude/scripts/` | Shell scripts (statusline, etc.) |
| `settings.json` | `~/.claude/settings.json` | Permissions, hooks, preferences (rendered, not symlinked) |

## Prerequisites

This repo assumes your machine setup repo has already installed:
- `claude` CLI (`@anthropic-ai/claude-code`)
- `jq`

## Bootstrap (fresh machine)

```bash
git clone https://github.com/harshsandhu44/claude-setup ~/Code/github/claude-setup
cd ~/Code/github/claude-setup
./bootstrap.sh
```

The script is interactive — it will prompt before each step. To preview what it would do without making changes:

```bash
./bootstrap.sh --dry-run
```

## Machine-specific settings

Some settings vary per machine (e.g. `preferredNotifChannel`). To override:

```bash
cp settings.local.json.example settings.local.json
# edit settings.local.json
```

`settings.local.json` is gitignored. The bootstrap and sync scripts automatically merge it into the rendered `~/.claude/settings.json`.

## MCP servers

Add local MCP servers to `settings.local.json` under `mcpServers` — they'll be merged into `~/.claude/settings.json` on bootstrap/sync:

```json
{
  "mcpServers": {
    "filesystem": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-filesystem", "/Users/you/projects"]
    }
  }
}
```

See the [MCP server registry](https://github.com/modelcontextprotocol/servers) for available servers.

## Staying in sync

After pulling changes on an existing machine:

```bash
./sync.sh
```

This runs `git pull` and re-renders `settings.json`. Symlinked files (skills, scripts, CLAUDE.md) update automatically.
