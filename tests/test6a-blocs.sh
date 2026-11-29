#!/bin/bash
# Test 6a : copie de 500 Mo avec des blocs de tailles différentes
# Usage : bash test6a-blocs.sh <nom-du-pod> <dossier-resultats>

POD=$1
OUT=$2/test6a-blocs.txt

{
  echo "===== Test 6a : copie de 500 Mo par blocs ====="
  for CFG in "4k 128000" "64k 8000"; do
    read BS COUNT <<< "$CFG"
    echo "--- Blocs de $BS ($COUNT blocs), 3 essais ---"
    for i in 1 2 3; do
      kubectl exec $POD -- dd if=/dev/zero of=/dev/null bs=$BS count=$COUNT 2>&1 | grep copied
    done
  done
} | tee $OUT
