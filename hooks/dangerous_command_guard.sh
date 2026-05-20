#!/usr/bin/env bash
# PreToolUse hook — blocks dangerous bash command patterns
# Claude Code passes tool input as JSON to stdin: {"command": "..."}
# Exit 2 to block the command, exit 0 to allow

TOOL_INPUT=$(cat)
COMMAND=$(echo "$TOOL_INPUT" | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    print(d.get('command', ''))
except:
    print('')
" 2>/dev/null || echo "")

[ -z "$COMMAND" ] && exit 0

block() {
  echo "BLOCKED: $1" >&2
  echo "Command was: $COMMAND" >&2
  exit 2
}

# rm -rf targeting root, home, or bare globs
echo "$COMMAND" | grep -qE 'rm\s+(-[^ ]*r[^ ]*f|-[^ ]*f[^ ]*r)\s+/' && block "rm -rf on root filesystem"
echo "$COMMAND" | grep -qE 'rm\s+(-[^ ]*r[^ ]*f|-[^ ]*f[^ ]*r)\s+(~|\$HOME)' && block "rm -rf on home directory"
echo "$COMMAND" | grep -qE 'rm\s+(-[^ ]*r[^ ]*f|-[^ ]*f[^ ]*r)\s+\*' && block "rm -rf with bare glob"

# Force push to main or master
echo "$COMMAND" | grep -qiE 'git\s+push.*(--force|-f).*(main|master)' && block "force push to main/master"
echo "$COMMAND" | grep -qiE 'git\s+push.*(main|master).*(--force|-f)' && block "force push to main/master"

# Destructive SQL
echo "$COMMAND" | grep -qiE '(DROP\s+(TABLE|DATABASE|SCHEMA)|TRUNCATE\s+TABLE)' && block "destructive SQL"

# Piping remote script directly to shell
echo "$COMMAND" | grep -qE '(curl|wget)[^|]+\|\s*(bash|sh|zsh|fish)' && block "piping remote script to shell"

# chmod 777 on system root paths
echo "$COMMAND" | grep -qE 'chmod\s+(-R\s+)?777\s+/' && block "chmod 777 on root path"

exit 0
