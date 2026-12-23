#!/bin/bash
# Usage : bilan.sh <dossier des journaux> <attendu.txt> : tests réussis par suite, comparés au PC
f=0
while read -r s a; do
  p=$(cat "$1/$s"-*.log 2>/dev/null | grep -aoE '[0-9]+ passed' | awk '{t+=$1} END{print t+0}')
  k=$(cat "$1/$s"-*.log 2>/dev/null | grep -aoE '[0-9]+ (failed|error)' | awk '{t+=$1} END{print t+0}')
  c=$(cat "$1/$s"-*.bilan 2>/dev/null | grep -oE ' [0-9]+ s :' | awk '{t+=$1} END{print t+0}')
  if [ "$a" = "?" ]; then e="jamais joués sur le PC"; elif [ "$p" = "$a" ]; then e=identique; else e=DIFFÉRENT; f=1; fi
  echo "$s : $p réussis (PC : $a), $k en échec, $c s cumulées, $e"
done < "$2"
grep -ahE '^(FAILED|ERROR) ' "$1"/*.log | cut -c1-200 | sort | head -40
exit $f
