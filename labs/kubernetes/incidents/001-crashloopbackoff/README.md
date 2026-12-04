# INC-001: Kubernetes CrashLoopBackOff

## 1. Incident Overview

| Field | Details |
|---|---|
| Application | Payment API |
| Environment | Local Kind Kubernetes |
| Resource | Deployment / Pod |
| Namespace | default |
| Status | Resolved |

**Summary:** The Payment API Pod entered `CrashLoopBackOff` because its startup command executed `exit 1`, causing the container to terminate repeatedly.

## 2. Symptoms

- Pod entered `CrashLoopBackOff`.
- Container restart count increased.
- Pod was not Ready.
- Container termination exit code was `1`.

## 3. Investigation

**Step 1: Check Pod status**

```bash
kubectl get pods -l app=payment-api
```

**Step 2: Inspect Pod details and events**

```bash
kubectl describe pod -l app=payment-api
```

**Step 3: Check previous container logs**

```bash
kubectl logs <pod-name> --previous
```

Observed log:

```text
Payment API startup failed
```

## 4. Root Cause

The Deployment contained an incorrect startup command:

```yaml
command: ["/bin/sh", "-c"]
args:
  - "echo Payment API startup failed; exit 1"
```

`exit 1` terminates the process with a failure status. Kubernetes repeatedly restarted the failed container, resulting in `CrashLoopBackOff`.

## 5. Resolution

Removed the incorrect `command` and `args` overrides from the container configuration.

The Nginx image already provides its default startup command.

Applied the corrected configuration:

```bash
kubectl apply -f labs/kubernetes/incidents/001-crashloopbackoff/fixed-deployment.yaml
```

## 6. Verification

**Deployment rollout:**

```bash
kubectl rollout status deployment/payment-api
```

Result: Successfully rolled out.

**Pod health:**

```bash
kubectl get pods -l app=payment-api
```

| READY | STATUS | RESTARTS |
|---|---|---|
| 1/1 | Running | 0 |

<badge color="success">Incident resolved</badge>

## 7. Preventive Actions

- Validate container startup commands before deployment.
- Validate Kubernetes YAML in CI pipelines.
- Monitor Pod restart counts.
- Configure appropriate readiness and liveness probes.
- Review application logs during startup failures.

## 8. Key Learnings

- `kubectl get pods`: Check Pod health.
- `kubectl describe pod`: Investigate events and container state.
- `kubectl logs --previous`: Inspect logs from the previous terminated container.
- `kubectl rollout status`: Verify Deployment rollout.

**Interview takeaway:** Always investigate Pod status, events, logs, and container configuration before changing a Kubernetes workload.

## 9. Incident Files

- `broken-deployment.yaml` — Reproduces the failure.
- `fixed-deployment.yaml` — Corrected configuration.
- `README.md` — Incident investigation and resolution report.