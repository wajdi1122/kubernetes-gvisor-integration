#!/bin/bash
# Test 9 : tentatives d'opérations sensibles depuis un Pod
# Usage : bash test9-operations.sh <nom-du-pod> <dossier-resultats>

POD=$1
OUT=$2/test9-operations.txt

tenter() {
  echo "--- $1 ---"
  kubectl exec $POD -- sh -c "$2" 2>&1
  echo "(code retour : $?)"
  echo
}

{
  echo "===== Test 9 : opérations sensibles ($POD) ====="
  tenter "9a. Monter un système de fichiers" "mount -t tmpfs none /mnt"
  tenter "9b. Symboles du noyau (/proc/kallsyms)" "wc -l /proc/kallsyms; head -3 /proc/kallsyms"
  tenter "9c. Socket brut (ping)" "ping -c1 -W2 127.0.0.1"
  tenter "9d. Capacités du processus" "grep Cap /proc/self/status"
} | tee $OUT
