#!/bin/bash
# drive.sh <folder> start | stop | <commands on standard input>
D="$1"; mkdir -p "$D"
if [ "$2" = start ]; then
  exec 9>&-
  cd "$(dirname "$0")/.."
  nohup xvfb-run -a -s "-screen 0 1280x720x24" "${GODOT:-godot}" --path . --audio-driver Dummy --resolution 1280x720 res://tests/drive.tscn -- "$D" > "$D/log.txt" 2>&1 &
  sleep 5; echo started; exit
fi
[ "$2" = stop ] && echo quit > "$D/cmd.tmp" || cat > "$D/cmd.tmp"
# one tester moves at a time, so that every game runs at a fair speed
exec 9>/tmp/typehigh-drive.lock; flock -w 300 9 || { echo "busy, try again"; exit 1; }
mv "$D/cmd.tmp" "$D/cmd"
[ "$2" = stop ] && exit
for i in $(seq 550); do [ -f "$D/out" ] && { cat "$D/out"; mv "$D/out" "$D/last"; exit; }; sleep 0.2; done
echo "no answer; see $D/log.txt"; exit 1
