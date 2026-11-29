#!/bin/bash
# Test 8 : mémoire utilisée par chaque Pod, vue depuis le worker
# A lancer sur gvisor-worker
# Usage : bash test8-memoire.sh

OUT=/workspace/comparaison/test8-memoire-hote.txt

{
  echo "===== Pod sans gVisor : processus nginx ====="
  ps -C nginx -o pid,user,rss,args
  ps -C nginx -o rss= | awk '{s+=$1} END {printf "TOTAL : %.1f Mo\n", s/1024}'
  echo
  echo "===== Pod avec gVisor : processus runsc ====="
  ps -o pid,user,rss,comm -p $(pgrep -d, -f runsc)
  ps -o rss= -p $(pgrep -d, -f runsc) | awk '{s+=$1} END {printf "TOTAL : %.1f Mo\n", s/1024}'
} | tee $OUT
