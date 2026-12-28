# eks-platform-gitops

Argo CD manifests for the cluster built by
[eks-platform-infra](https://github.com/priyanka-sre/eks-platform-infra).

**Status:** checked in CI, and deployed to a temporary `kind` cluster in GitHub Actions. It has not been run on an EKS cluster.

## How it works

```mermaid
flowchart LR
  git[This repository] --> root[root Application]
  root --> projects[AppProjects]
  root --> ms[metrics-server]
  root --> mon[kube-prometheus-stack]
  root --> set[services ApplicationSet]
  set -->|one per folder| svc[services/*]
  chart[charts/golden-service] --> svc
```

## Test run on kind

These come from [a GitHub Actions run](https://github.com/priyanka-sre/eks-platform-gitops/actions/runs/52340855107)
on a temporary `kind` cluster, **not EKS**. The full output is in
[cluster-state.txt](docs/evidence/cluster-state.txt).

![Argo CD showing four applications synced and healthy](docs/evidence/argocd-applications.png)

![Resource tree of the hello service](docs/evidence/argocd-hello.png)

The run differs from EKS in two ways: metrics-server skips kubelet certificate checks,
and Argo CD self-heal is off so that this one setting is not reverted.
Run it again from the Actions tab with the `kind end-to-end` workflow.

## Add a service

Create `services/<name>/values.yaml` and open a pull request:

```yaml
image:
  repository: <registry>/<image>
  tag: <version>
```

After the merge, Argo CD deploys it to the `svc-<name>` namespace with:

- at least two replicas, CPU autoscaling and a disruption budget
- readiness and liveness probes
- a non-root user, read-only filesystem and no Linux capabilities
- resource requests and a memory limit
- an optional Prometheus ServiceMonitor (`metrics.enabled: true`)

The chart rejects a `latest` tag.

## Install

With `kubectl` pointing at the cluster:

```bash
./bootstrap/install.sh
kubectl -n argocd port-forward svc/argocd-server 8080:443
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d
```

## Not built yet

- Admission policies and image signing.
- Alerts tied to service level objectives.
- Ingress, TLS and secrets management.
