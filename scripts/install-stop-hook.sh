#!/usr/bin/env bash
# Register /mem auto-suggest Stop hook in Claude Code's global settings.json
# Claude Code 글로벌 settings.json 에 /mem 자동 제안 Stop hook 등록
#
# Behavior / 동작:
#   - Adds mem-suggest-hook.sh to hooks.Stop in ~/.claude/settings.json
#   - Skips if already registered
#   - Requires jq (brew install jq if missing)
#
# Uninstall: pass --uninstall

set -e

SETTINGS="$HOME/.claude/settings.json"
HOOK_PATH="$HOME/.claude/skills/mem/scripts/mem-suggest-hook.sh"
HOOK_MATCHER_ID="mem-suggest"

if ! command -v jq >/dev/null 2>&1; then
    echo "❌ jq required. Install: brew install jq"
    exit 1
fi

if [ ! -f "$HOOK_PATH" ]; then
    echo "❌ Hook script not found: $HOOK_PATH"
    exit 1
fi

# Initialize empty settings if missing
if [ ! -f "$SETTINGS" ]; then
    echo '{}' > "$SETTINGS"
fi

if [ "$1" = "--uninstall" ]; then
    jq --arg id "$HOOK_MATCHER_ID" '
        if .hooks.Stop then
            .hooks.Stop |= map(select((.id // "") != $id))
        else . end
        | if (.hooks.Stop // []) | length == 0 then del(.hooks.Stop) else . end
    ' "$SETTINGS" > "$SETTINGS.tmp" && mv "$SETTINGS.tmp" "$SETTINGS"
    echo "✅ /mem Stop hook uninstalled"
    exit 0
fi

# Check existing
EXISTS=$(jq --arg id "$HOOK_MATCHER_ID" '
    (.hooks.Stop // []) | map(select((.id // "") == $id)) | length
' "$SETTINGS")

if [ "$EXISTS" -gt 0 ]; then
    echo "✅ Already registered — use --uninstall to remove"
    exit 0
fi

# Append Stop hook
jq --arg id "$HOOK_MATCHER_ID" --arg cmd "$HOOK_PATH" '
    .hooks = (.hooks // {}) |
    .hooks.Stop = ((.hooks.Stop // []) + [{
        id: $id,
        hooks: [{
            type: "command",
            command: $cmd
        }]
    }])
' "$SETTINGS" > "$SETTINGS.tmp" && mv "$SETTINGS.tmp" "$SETTINGS"

echo "✅ /mem Stop hook registered → $SETTINGS"
echo ""
echo "Active from next turn:"
echo "  - Suggests /mem save only when changed lines ≥ 30"
echo "  - Silent if last /mem save was within 5 minutes"
echo ""
echo "Toggle off: touch ~/.claude/.mem-autosuggest-off"
echo "Toggle on:  rm ~/.claude/.mem-autosuggest-off"
echo "Uninstall:  $0 --uninstall"
