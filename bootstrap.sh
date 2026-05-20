#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
DRY_RUN=false

for arg in "$@"; do
  case $arg in
    --dry-run) DRY_RUN=true ;;
  esac
done

green=$'\033[32m'
yellow=$'\033[33m'
red=$'\033[1;31m'
reset=$'\033[0m'

log()  { printf "${green}==>${reset} %s\n" "$1"; }
warn() { printf "${yellow}skip:${reset} %s\n" "$1"; }
fail() { printf "${red}error:${reset} %s\n" "$1" >&2; exit 1; }
dry()  { printf "${yellow}[dry-run]${reset} %s\n" "$1"; }

prompt() {
  local answer
  read -rp "$1 [y/N] " answer
  [[ "${answer,,}" == "y" ]]
}

# Preflight
command -v claude >/dev/null 2>&1 || fail "claude CLI not found — run your machine setup repo first."
command -v jq    >/dev/null 2>&1 || fail "jq not found — run your machine setup repo first."

$DRY_RUN && log "Dry run — no changes will be made."

# Symlink helper
do_symlink() {
  local src="$1" dst="$2" label="$3"
  if $DRY_RUN; then
    dry "symlink $src → $dst"
    return
  fi
  prompt "Symlink $label?" || { warn "$label"; return; }
  [[ -e "$dst" || -L "$dst" ]] && fail "$dst already exists — remove it first."
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  log "Symlinked $label"
}

# Render settings.json: substitute $HOME placeholder, optionally merge settings.local.json
render_settings() {
  local dst="$CLAUDE_DIR/settings.json"
  if $DRY_RUN; then
    dry "render settings.json → $dst"
    if [[ -f "$REPO_DIR/settings.local.json" ]]; then
      dry "merge settings.local.json"
    fi
    return
  fi
  prompt "Render and copy settings.json?" || { warn "settings.json"; return; }
  [[ -e "$dst" ]] && fail "$dst already exists — remove it first."
  mkdir -p "$CLAUDE_DIR"

  local rendered
  rendered=$(sed "s|\$HOME|$HOME|g" "$REPO_DIR/settings.json")

  if [[ -f "$REPO_DIR/settings.local.json" ]]; then
    printf '%s' "$rendered" | jq -s '.[0] * .[1]' - "$REPO_DIR/settings.local.json" > "$dst"
    log "Rendered settings.json (merged settings.local.json)"
  else
    printf '%s\n' "$rendered" > "$dst"
    log "Rendered settings.json"
  fi
}

do_symlink "$REPO_DIR/CLAUDE.md"  "$CLAUDE_DIR/CLAUDE.md"  "CLAUDE.md"
do_symlink "$REPO_DIR/skills"     "$CLAUDE_DIR/skills"     "skills/"
do_symlink "$REPO_DIR/scripts"    "$CLAUDE_DIR/scripts"    "scripts/"
do_symlink "$REPO_DIR/hooks"      "$CLAUDE_DIR/hooks"      "hooks/"
render_settings

# Make hook scripts executable
if ! $DRY_RUN; then
  chmod +x "$REPO_DIR/hooks/"*.sh 2>/dev/null || true
fi

log "Done."
