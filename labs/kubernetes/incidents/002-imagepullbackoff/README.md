# INC-002: Kubernetes ImagePullBackOff

## 1. Incident Overview

| Field | Details |
|---|---|
| Application | Order API |
| Environment | Local Kind Kubernetes |
| Resource | Deployment / Pod |
| Namespace | default |
| Status | Resolved |

**Summary:** Order API failed to start because Kubernetes could not pull the configured container image.

## 2. Symptoms

- Pod entered `ErrImagePull`, followed by `ImagePullBackOff`.
- Pod readiness was `0/1`.
- Container restart count was `0`.

## 3. Investigation

**Check Pod status:**

```bash
kubectl get pods -l app=order-api
```

**Inspect Pod events:**

```bash
kubectl describe pod <pod-name>
```

Important error:

```text
Failed to pull image "nginx:999.99"
docker.io/library/nginx:999.99: not found
```

## 4. Root Cause

The Deployment referenced an unavailable image tag:

```yaml
image: nginx:999.99
```

Docker Hub returned `NotFound`, so Kubernetes could not download the image.

## 5. Resolution

Updated the image tag to a valid version:

```yaml
image: nginx:1.27
```

Applied the corrected Deployment:

```bash
kubectl apply -f labs/kubernetes/incidents/002-imagepullbackoff/fixed-deployment.yaml
```

## 6. Verification

**Deployment rollout:**

```bash
kubectl rollout status deployment/order-api
```

Result: Successfully rolled out.

**Pod health:**

```bash
kubectl get pods -l app=order-api
```

| READY | STATUS | RESTARTS |
|---|---|---|
| 1/1 | Running | 0 |

**Final status: Incident resolved.**

## 7. Preventive Actions

- Validate image names and tags before deployment.
- Use trusted and approved container registries.
- Verify registry authentication for private images.
- Add image validation to CI/CD pipelines.

## 8. Key Learnings

- `ErrImagePull`: Image pull attempt failed.
- `ImagePullBackOff`: Kubernetes is delaying another pull attempt.
- `kubectl describe pod`: Helps identify image pull errors.
- `kubectl rollout status`: Verifies Deployment recovery.

## 9. Incident Files

- `broken-deployment.yaml` — Reproduces the failure.
- `fixed-deployment.yaml` — Corrected image configuration.
- `README.md` — Incident report.

**Interview takeaway:** Always inspect Pod events and verify image names, tags, registry access and authentication when troubleshooting image pull failures.