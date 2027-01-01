#!/bin/sh
# Two copies of the game on this computer, one opens a room and one joins.
cd "$(dirname "$0")/.."
godot --headless --path . -- --net --host > /tmp/net_host.txt 2>&1 &
godot --headless --path . -- --net > /tmp/net_guest.txt 2>&1
wait
for f in host guest; do echo "== $f"; grep -E "PASS|FAIL|RESULT|SCRIPT|Parse" /tmp/net_$f.txt; done
