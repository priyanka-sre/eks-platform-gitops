# eks-platform-gitops

Argo CD manifests for the cluster built by
[eks-platform-infra](https://github.com/priyanka-sre/eks-platform-infra).

**Status:** checked in CI by linting, rendering and schema validation. It has not been run on an EKS cluster.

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
