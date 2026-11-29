#!/bin/bash
# Test 4 : temps de démarrage d'un Pod
# Usage : ./test4-demarrage.sh <runc|gvisor> <dossier-resultats> [nombre-essais]

MODE=$1
OUT=$2/test4-demarrage.txt
N=${3:-5}
TOTAL=0

# La seule différence entre les deux modes
if [ "$MODE" = "gvisor" ]; then
  RUNTIME_LINE="  runtimeClassName: gvisor"
else
  RUNTIME_LINE="  nodeSelector:
    runtime: gvisor"
fi

{
  echo "===== Temps de démarrage ($MODE) - $N essais ====="
  for i in $(seq 1 $N); do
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
    TOTAL=$(awk "BEGIN {print $TOTAL + $DUREE}")
    echo "Essai $i : $DUREE s"

    kubectl delete pod $NAME --wait=true > /dev/null
  done
  echo "Moyenne : $(awk "BEGIN {printf \"%.2f\", $TOTAL / $N}") s"
} | tee $OUT
