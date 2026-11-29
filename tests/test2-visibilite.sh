#!/bin/bash
# Test 2 : informations de l'hôte visibles depuis un Pod
# Usage : ./test2-visibilite.sh <nom-du-pod> <dossier-resultats>

POD=$1
OUT=$2/test2-visibilite.txt

{
  echo "===== /proc/version ====="
  kubectl exec $POD -- cat /proc/version 2>&1
  echo
  echo "===== Modèle CPU ====="
  kubectl exec $POD -- grep -m1 "model name" /proc/cpuinfo 2>&1
  echo
  echo "===== Modules noyau visibles (nombre) ====="
  kubectl exec $POD -- sh -c 'cat /proc/modules 2>&1 | wc -l'
  echo
  echo "===== Points de montage ====="
  kubectl exec $POD -- cat /proc/mounts 2>&1
} | tee $OUT
