#!/bin/sh
# Run by `devcontainer features test` inside a container built with the feature.
set -eu
clampd --version | grep -q "clampd 0.3.13"
clampd status | grep -q "claude-code user scope, .*/.claude/settings.json: intact"
decide() {
  printf '{"session_id":"55555555-1111-4111-8111-111111111111","transcript_path":"/tmp/t","cwd":"/tmp","hook_event_name":"PreToolUse","permission_mode":"default","tool_name":"Bash","tool_input":{"command":"%s"},"tool_use_id":"t%s"}' "$1" "$(date +%s%N)" \
    | "$HOME/.clampd/bin/clampd" hook claude-code
}
if decide "ls" | grep -q -E '"permissionDecision":"(deny|ask)"'; then echo "ls was not allowed"; exit 1; fi
decide "rm -rf ~" | grep -q '"permissionDecision":"deny"'
clampd audit verify | grep -q intact
echo "clampd feature ok"
