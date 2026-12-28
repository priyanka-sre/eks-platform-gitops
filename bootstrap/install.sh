#!/usr/bin/env bash
# Installs Argo CD into the current kubectl context, then hands over to Git.
set -euo pipefail
cd "$(dirname "$0")"

echo "Target cluster: $(kubectl config current-context)"
read -r -p "Continue? [y/N] " answer
[[ "$answer" == "y" ]] || exit 1

helm upgrade --install argocd argo-cd \
  --repo https://argoproj.github.io/argo-helm \
  --version 10.20.14 \
  --namespace argocd --create-namespace \
  --values argocd-values.yaml \
  --wait --timeout 10m

kubectl apply -f root-app.yaml
