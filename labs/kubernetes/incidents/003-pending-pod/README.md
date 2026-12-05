# INC-003: Kubernetes Pod Stuck in Pending

## Incident Overview
The `inventory-api` Pod remained in `Pending` because its resource requests exceeded the node's available capacity.

## Symptoms
- Pod status: `Pending`
- Ready: `0/1`
- Deployment could not schedule its Pod.

## Investigation
Command:
```bash
kubectl describe pod <pod-name>
```

Scheduler event:
```text
FailedScheduling
0/1 nodes are available:
1 Insufficient cpu, 1 Insufficient memory.
```

## Root Cause
The Deployment requested:
- CPU: `20` cores
- Memory: `64Gi`

These requests exceeded the available node capacity.

## Resolution
Updated resource requests in `fixed-deployment.yaml`:

```yaml
resources:
  requests:
    cpu: "100m"
    memory: "128Mi"
```

Applied the corrected Deployment.

## Verification
```bash
kubectl rollout status deployment/inventory-api
kubectl get pods
```

Result:
- Deployment successfully rolled out.
- Pod status: `Running`
- Ready: `1/1`
- Restarts: `0`

## Prevention
- Set realistic CPU and memory requests.
- Check node allocatable resources before deployment.
- Monitor scheduling events and resource utilization.

## Key Learning
Kubernetes schedules Pods based on resource requests. Excessive requests can prevent scheduling even when the application image is valid.

## Files
- `broken-deployment.yaml`
- `fixed-deployment.yaml`
- `README.md`