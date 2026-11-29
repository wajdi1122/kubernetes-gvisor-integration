#!/bin/bash
# Test 7 : nombre de requêtes HTTP servies par seconde
# Usage : bash test7-reseau.sh <nom-du-pod-nginx> <dossier-resultats>

POD=$1
OUT=$2/test7-reseau.txt
IP=$(kubectl get pod $POD -o jsonpath='{.status.podIP}')

{
  echo "===== Test 7 : réseau ($POD, IP $IP) ====="
  echo "10 000 requêtes, 10 en parallèle, 3 essais, pause de 60 s"
  for i in 1 2 3; do
    echo "--- Essai $i ---"
    kubectl exec client-bench -- ab -q -n 10000 -c 10 http://$IP/ 2>&1 \
      | grep -E "Failed requests|Requests per second|Time per request.*\(mean\)|  99%|apr_|rror|timed out|reset"
    echo "(code retour : ${PIPESTATUS[0]})"
    [ $i -lt 3 ] && sleep 60
  done
} | tee $OUT