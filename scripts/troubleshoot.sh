#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
cluster=${CLUSTER:-kambista}
[[ $(kubectl config current-context) == "kind-$cluster" ]] || exit 1
kind load docker-image reports-api:v1 --name "$cluster"
k=(kubectl -n devops-test)
case "${1:-fixed}" in
  original)
    # Ejecutar solo en el clúster de laboratorio, antes de aplicar la solución.
    git show origin/broken-deployment:broken-deployment/00-namespace.yaml | kubectl apply -f -
    for f in mongodb service configmap deployment; do
      git show "origin/broken-deployment:broken-deployment/$f.yaml" |
        sed 's|reports-api:v0|reports-api:v1|' | kubectl apply -f -
    done ;;
  config)
    kubectl apply -f broken-deployment/configmap.yaml
    "${k[@]}" rollout restart deployment/reports-api ;;
  probe)
    kubectl apply -f broken-deployment/deployment.yaml
    "${k[@]}" rollout status deployment/reports-api --timeout=240s ;;
  fixed)
    kubectl apply -f broken-deployment/00-namespace.yaml
    kubectl apply -f broken-deployment/
    scripts/verify.sh devops-test reports-api qa ;;
  *) echo 'original | config | probe | fixed' >&2; exit 2 ;;
esac
