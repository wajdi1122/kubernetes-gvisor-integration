#!/bin/bash
# Test 4 (v2) : temps de démarrage d'un Pod
# Usage : bash test4-demarrage-v2.sh <runc|gvisor> <dossier-resultats> [nombre-essais]

MODE=$1
OUT=$2/test4-demarrage-v2.txt
N=${3:-7}
DUREES=""

if [ "$MODE" = "gvisor" ]; then
  RUNTIME_LINE="  runtimeClassName: gvisor"
else
  RUNTIME_LINE="  nodeSelector:
    runtime: gvisor"
fi

{
  echo "===== Temps de démarrage v2 ($MODE) - $N essais ====="
  for i in $(seq 1 $N); do
    # Amélioration 1 : attendre que le cluster soit en bonne santé
    kubectl wait --for=condition=Ready node --all --timeout=180s > /dev/null

    NAME=demarrage-$MODE-$i
    DEBUT=$(date +%s.%N)

    cat <<EOF | kubectl apply -f - > /dev/null
apiVersion: v1
kind: Pod
metadata:
  name: $NAME
spec:
$RUNTIME_LINE
  containers:
  - name: nginx
    image: nginx:alpine
EOF

    kubectl wait --for=condition=Ready pod/$NAME --timeout=120s > /dev/null
    FIN=$(date +%s.%N)

    DUREE=$(awk "BEGIN {printf \"%.2f\", $FIN - $DEBUT}")
    DUREES="$DUREES $DUREE"
    echo "Essai $i : $DUREE s"

    kubectl delete pod $NAME --wait=true > /dev/null
    # Amélioration 2 : laisser le cluster souffler
    sleep 15
  done

  # Amélioration 3 : statistiques
  echo $DUREES | tr ' ' '\n' | sort -n | awk '
    { v[NR] = $1; total += $1 }
    END {
      if (NR % 2) med = v[(NR+1)/2]; else med = (v[NR/2] + v[NR/2+1]) / 2
      printf "Moyenne : %.2f s\n", total / NR
      printf "Médiane : %.2f s\n", med
      printf "Min     : %.2f s\n", v[1]
      printf "Max     : %.2f s\n", v[NR]
    }'
} | tee $OUT
