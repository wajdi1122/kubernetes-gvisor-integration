#!/bin/bash
# Test 5 : calcul pur vs appels système
# Usage : bash test5-cpu.sh <nom-du-pod> <dossier-resultats>

POD=$1
OUT=$2/test5-cpu.txt

{
  echo "===== Test 5a : calcul pur (awk, 3 essais) ====="
  for i in 1 2 3; do
    kubectl exec $POD -- sh -c 'time awk "BEGIN{for(i=0;i<5000000;i++)s+=i}"' 2>&1 | grep real
  done
  echo
  echo "===== Test 5b : appels système (dd 1 octet x 500000, 3 essais) ====="
  for i in 1 2 3; do
    kubectl exec $POD -- dd if=/dev/zero of=/dev/null bs=1 count=500000 2>&1 | grep copied
  done
} | tee $OUT
