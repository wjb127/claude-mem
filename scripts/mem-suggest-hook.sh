#!/usr/bin/env bash
# /mem auto-suggest Stop hook
#
# Behavior / 동작:
#   1. Silent if toggle file exists
#   2. Silent if not in a git repo
#   3. Silent if changed lines since last commit < 30
#   4. Silent if last /mem save was within 5 minutes
#   5. Otherwise: inject a one-line hint into Claude's next turn
#
# Registered as a Stop hook → runs at the end of every Claude Code turn.
# stdout from this script becomes additionalContext for the next turn.

set -e

# 1. Toggle off
[ -f "$HOME/.claude/.mem-autosuggest-off" ] && exit 0

# 2. Not a git repo
if ! git rev-parse --show-toplevel >/dev/null 2>&1; then
    exit 0
fi

PROJECT_ROOT="$(git rev-parse --show-toplevel)"
cd "$PROJECT_ROOT"

# 3. Changed line count (staged + unstaged)
CHANGED_LINES=$(git diff --shortstat HEAD 2>/dev/null | grep -oE '[0-9]+ insertion|[0-9]+ deletion' | grep -oE '[0-9]+' | awk '{s+=$1} END {print s+0}')

if [ "${CHANGED_LINES:-0}" -lt 30 ]; then
    exit 0
fi

# 4. Recent /mem save check (latest memory file mtime)
if [ -d "$PROJECT_ROOT/memory" ]; then
    LATEST_MEM_MTIME=$(find "$PROJECT_ROOT/memory" -type f -name '*.md' -exec stat -f %m {} \; 2>/dev/null | sort -n | tail -1)
    NOW=$(date +%s)
    if [ -n "$LATEST_MEM_MTIME" ]; then
        ELAPSED=$((NOW - LATEST_MEM_MTIME))
        if [ "$ELAPSED" -lt 300 ]; then
            exit 0
        fi
    fi
fi

# 5. Inject hint
cat <<EOF
[mem auto-suggest] ${CHANGED_LINES} lines changed since last commit.
Worth saving? Try \`/mem save <topic>\`.
To silence: \`touch ~/.claude/.mem-autosuggest-off\`.
EOF
