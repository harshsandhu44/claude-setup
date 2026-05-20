#!/usr/bin/env bash
# PostToolUse hook — runs formatter on files written/edited by Claude
# Receives JSON on stdin: {"tool_name": "...", "tool_input": {"file_path": "..."}, ...}

PAYLOAD=$(cat)
FILE=$(echo "$PAYLOAD" | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    print(d.get('tool_input', {}).get('file_path', ''))
except:
    print('')
" 2>/dev/null || echo "")

[ -z "$FILE" ] && exit 0
[ ! -f "$FILE" ] && exit 0

# Walk up to find project root
ROOT=""
CURRENT=$(dirname "$FILE")
while [ "$CURRENT" != "/" ]; do
    if [ -f "$CURRENT/package.json" ] || [ -f "$CURRENT/Cargo.toml" ] || [ -f "$CURRENT/pyproject.toml" ]; then
        ROOT="$CURRENT"
        break
    fi
    CURRENT=$(dirname "$CURRENT")
done

[ -z "$ROOT" ] && exit 0
cd "$ROOT"

if [ -f "package.json" ]; then
    if [ -f "node_modules/.bin/prettier" ]; then
        node_modules/.bin/prettier --write "$FILE" 2>/dev/null || true
    elif command -v prettier > /dev/null 2>&1; then
        prettier --write "$FILE" 2>/dev/null || true
    fi
elif [ -f "Cargo.toml" ]; then
    rustfmt "$FILE" 2>/dev/null || true
elif [ -f "pyproject.toml" ] || [ -f "setup.py" ]; then
    ruff format "$FILE" 2>/dev/null || black "$FILE" 2>/dev/null || true
fi

exit 0
