#!/usr/bin/env bash
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

REPO_URL="${GIT_REPO_URL:-}"
if [ -z "$REPO_URL" ]; then
  if command -v git &>/dev/null && [ -d .git ]; then
    REPO_URL="$(git remote get-url origin 2>/dev/null | sed 's|\.git$||' || true)"
  fi
  if [ -z "$REPO_URL" ]; then
    echo "Set GIT_REPO_URL or run from a git repo with origin remote."
    exit 1
  fi
fi
REPO_URL="${REPO_URL//ssh:\/\/git@/https:\/\/}"
REPO_URL="${REPO_URL//git@github.com:/https://github.com/}"

echo "Using repo: $REPO_URL"

minikube status &>/dev/null || minikube start
kubectl config use-context minikube

helm repo add argo https://argoproj.github.io/argo-helm
helm repo update argo

kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
helm upgrade --install argocd argo/argo-cd -n argocd \
  --set server.insecure=true \
  --set configs.params.server.insecure=true \
  --wait --timeout 5m

kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -

for f in argocd/application-*.yaml; do
  sed "s|REPO_URL_PLACEHOLDER|$REPO_URL|g" "$f" | kubectl apply -f -
done

echo "Waiting for applications to sync..."
for _ in {1..30}; do
  status="$(kubectl get application -n argocd monitoring spam2000 -o jsonpath='{.items[*].status.sync.status}' 2>/dev/null || true)"
  if [[ "$status" == "Synced Synced" ]]; then
    echo "Sync done."
    break
  fi
  sleep 10
done

echo "Bootstrap finished. Port-forward Grafana (svc in monitoring ns) and Argo CD (argocd-server 8080:443) as needed."
