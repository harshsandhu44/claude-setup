#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

green=$'\033[32m'
red=$'\033[1;31m'
reset=$'\033[0m'

log()  { printf "${green}==>${reset} %s\n" "$1"; }
fail() { printf "${red}error:${reset} %s\n" "$1" >&2; exit 1; }

# Pull latest
log "Pulling latest changes..."
git -C "$REPO_DIR" pull

# Re-render settings.json (symlinks are already live)
dst="$CLAUDE_DIR/settings.json"
[[ -f "$dst" ]] || fail "$dst not found — run bootstrap.sh first."

rendered=$(sed "s|\$HOME|$HOME|g" "$REPO_DIR/settings.json")

if [[ -f "$REPO_DIR/settings.local.json" ]]; then
  printf '%s' "$rendered" | jq -s '.[0] * .[1]' - "$REPO_DIR/settings.local.json" > "$dst"
  log "Re-rendered settings.json (merged settings.local.json)"
else
  printf '%s\n' "$rendered" > "$dst"
  log "Re-rendered settings.json"
fi

log "Done."
