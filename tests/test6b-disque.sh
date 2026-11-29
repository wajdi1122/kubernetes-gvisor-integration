#!/bin/bash
# Test 6b : performance disque dans le volume /data
# Usage : bash test6b-disque.sh <nom-du-pod> <dossier-resultats>

POD=$1
OUT=$2/test6b-disque.txt

{
  echo "===== Test 6b : disque ($POD) ====="

  echo "--- Écriture 200 Mo (blocs de 1 Mo, avec fsync) ---"
  for i in 1 2 3; do
    kubectl exec $POD -- dd if=/dev/zero of=/data/fichier bs=1M count=200 conv=fsync 2>&1 | grep copied
  done
  echo

  echo "--- Lecture 200 Mo (blocs de 1 Mo) ---"
  for i in 1 2 3; do
    kubectl exec $POD -- dd if=/data/fichier of=/dev/null bs=1M 2>&1 | grep copied
  done
  echo

  echo "--- Création de 1000 petits fichiers ---"
  for i in 1 2 3; do
    kubectl exec $POD -- sh -c 'mkdir -p /data/petits && time sh -c "for n in \$(seq 1 1000); do echo x > /data/petits/f\$n; done"; rm -rf /data/petits' 2>&1 | grep real
  done

  # Nettoyage
  kubectl exec $POD -- rm -f /data/fichier
} | tee $OUT
