#!/bin/bash
# Test 10 : performances PostgreSQL avec pgbench
# Usage : bash test10-pgbench.sh <nom-du-pod-postgres> <dossier-resultats>

POD=$1
OUT=$2/test10-pgbench.txt

{
  echo "===== Test 10 : pgbench ($POD) ====="

  echo "--- Initialisation (échelle 5 = 500 000 comptes) ---"
  kubectl exec $POD -- pgbench -U postgres -i -s 5 postgres 2>&1 | grep "done in"

  for i in 1 2 3; do
    echo "--- Essai $i : 4 clients, 15 secondes ---"
    kubectl exec $POD -- pgbench -U postgres -c 4 -j 2 -T 15 -P 5 postgres 2>&1 \
      | grep -E "tps =|latency average|failed"
  done
} | tee $OUT
