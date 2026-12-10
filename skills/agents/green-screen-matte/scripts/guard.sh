#!/bin/zsh
# usage: guard.sh <command...>
# Runs the command at low priority and kills it if its memory footprint passes GUARD_MB (default 3072).
LIMIT=${GUARD_MB:-3072}
nice -n 10 "$@" &
P=$!
PEAK=0
while kill -0 $P 2>/dev/null; do
  LINE=$(footprint -p $P 2>/dev/null | grep -m1 "phys_footprint:")
  # footprint prints KB, MB or GB depending on size.
  F=$(echo "$LINE" | awk '{v=$2; u=$3; if(u~/^G/)v*=1024; else if(u~/^K/)v/=1024; print int(v)}')
  [ "${F:-0}" -gt $PEAK ] && PEAK=$F
  if [ "${F:-0}" -gt $LIMIT ]; then echo "guard: killed at ${F}MB (limit ${LIMIT}MB)" >&2; kill $P; fi
  sleep 1
done
wait $P
RC=$?
echo "peak footprint ${PEAK}MB" >&2
exit $RC
