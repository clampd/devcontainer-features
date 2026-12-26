#!/bin/sh
set -eu
sh "$(dirname "$0")/test.sh"
clampd status | grep -q "copilot user scope, .*/.copilot/hooks/clampd.json: intact"
echo "copilot hook ok"
