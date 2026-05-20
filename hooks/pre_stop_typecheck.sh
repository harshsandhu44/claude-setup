#!/usr/bin/env bash
# Stop hook — runs TypeScript type-check before Claude declares done
# Exit 2 + message causes Claude to see the errors and fix them before stopping

ROOT=""
CURRENT=$(pwd)
while [ "$CURRENT" != "/" ]; do
    if [ -f "$CURRENT/package.json" ]; then
        ROOT="$CURRENT"
        break
    fi
    CURRENT=$(dirname "$CURRENT")
done

[ -z "$ROOT" ] && exit 0
[ ! -f "$ROOT/tsconfig.json" ] && exit 0

cd "$ROOT"

# Prefer an explicit typecheck script, fall back to tsc directly
if node -e "const p=require('./package.json'); const s=p.scripts||{}; process.exit(s.typecheck||s['type-check']||s.tsc ? 0 : 1)" 2>/dev/null; then
    SCRIPT=$(node -e "const p=require('./package.json'); const s=p.scripts||{}; console.log(s.typecheck||s['type-check']||s.tsc)" 2>/dev/null)
    RESULT=$(npm run "${SCRIPT%% *}" 2>&1)
else
    RESULT=$(npx --no-install tsc --noEmit 2>&1)
fi

if [ $? -ne 0 ]; then
    echo "TypeScript errors — fix before finishing:"
    echo "$RESULT"
    exit 2
fi

exit 0
