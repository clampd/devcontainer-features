#!/bin/sh
set -eu
sh "$(dirname "$0")/test.sh"
printf '{"session_id":"66666666-1111-4111-8111-111111111111","transcript_path":"/tmp/t","cwd":"/tmp","hook_event_name":"PreToolUse","permission_mode":"default","tool_name":"Bash","tool_input":{"command":"cat ~/.ssh/id_rsa"},"tool_use_id":"k"}' \
  | "$HOME/.clampd/bin/clampd" hook claude-code | grep -q "Clampd blocked"
echo "ci profile ok"
