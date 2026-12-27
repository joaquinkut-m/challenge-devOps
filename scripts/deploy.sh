#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
env_name=${1:?qa o production}
service=${2:?servicio}
image=${3:?imagen con versión}
cluster=${CLUSTER:-kambista}
scripts/render.sh "$env_name" "$service" "$image"
[[ $(kubectl config current-context) == "kind-$cluster" ]] || { echo 'Contexto kind incorrecto' >&2; exit 1; }
kind load docker-image "$image" --name "$cluster"
dir=".artifacts/$env_name/$service"
kubectl apply -f "$dir/namespace.yaml"
kubectl apply --dry-run=server --validate=strict -f "$dir/rendered.yaml"
kubectl apply -f "$dir/rendered.yaml"
scripts/verify.sh "reports-$env_name" "$service" "$env_name"
