# GitOps

Minikube + VictoriaMetrics + Grafana + spam2000, all driven from Git via Argo CD.

## Prerequisites

- minikube
- kubectl
- helm
- Git repo pushed to GitHub (for Argo CD to pull)

## One-command deploy

```bash
./bootstrap.sh
```

Uses `git remote get-url origin` as the repo URL, or set `GIT_REPO_URL` (e.g. `https://github.com/user/GitOps`). Ensures minikube is up, installs Argo CD, creates Applications for `apps/monitoring` and `apps/spam2000`, and waits for sync.

If the monitoring app fails to sync (Helm dependency resolution), run once and commit the lockfile and charts:

```bash
cd apps/monitoring && helm repo add vm https://victoriametrics.github.io/helm-charts && helm dependency update
```

Then commit `Chart.lock` and the `charts/` directory and push.

## GitOps

Manifests and Helm values live in this repo. Argo CD watches the repo and keeps the cluster in sync. Change `apps/spam2000/values.yaml` (e.g. `replicaCount`, image tag) or `apps/monitoring/values.yaml`, push, and Argo CD will apply the diff (or sync manually in the UI).

## After bootstrap

- **Grafana**: `kubectl get svc -n monitoring` and port-forward the Grafana service to 3000. Login admin / admin (or value from `apps/monitoring/values.yaml`).
- **Argo CD UI**: `kubectl port-forward -n argocd svc/argocd-server 8080:443`, open https://localhost:8080 (accept self-signed). User `admin`, password: `kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d`.

## Stack

| Component    | Technology        | Role                          |
|------------|-------------------|-------------------------------|
| Orchestration | Minikube        | Local Kubernetes              |
| Monitoring | VictoriaMetrics   | Metrics storage + scrape      |
| Visualization | Grafana         | Dashboards                    |
| Package manager | Helm          | App and monitoring releases   |
| App        | spam2000 (andriiuni/spam2000) | Metrics producer              |

Dashboards: “Cluster overview” (pods, nodes, CPU, memory) and “Spam2000” (scrape health and app metrics). Both use the VictoriaMetrics datasource.
