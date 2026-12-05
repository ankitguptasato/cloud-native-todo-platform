# INC-004: Container OOMKilled

## Incident Overview
The `payment-api-oom` container repeatedly restarted because its memory consumption exceeded its configured limit.

## Symptoms
- Pod repeatedly restarted.
- Container entered `CrashLoopBackOff`.
- Restart count increased.
- Container termination reason: `OOMKilled`.

## Investigation

Command:
```bash
kubectl describe pod -l app=payment-api-oom
```

Evidence:
```text
Reason: OOMKilled
Exit Code: 137
Restart Count: 5
Limits:
  memory: 32Mi
Requests:
  memory: 16Mi
```

The stress process attempted to allocate 100MB.

## Root Cause
The container attempted to allocate more memory than its configured 32Mi memory limit.

## Resolution

Updated memory resources in `fixed-deployment.yaml`:

```yaml
resources:
  requests:
    memory: "128Mi"
  limits:
    memory: "256Mi"
```

## Verification

```bash
kubectl rollout status deployment/payment-api-oom
kubectl get pods -l app=payment-api-oom
```

Result:
- Pod Running
- Ready: 1/1
- Restarts: 0

## Prevention
- Set realistic memory requests and limits.
- Monitor memory utilization.
- Configure alerts for OOMKilled events.
- Investigate memory leaks and application memory growth.

## Key Learnings
- Requests influence Pod scheduling.
- Limits restrict container resource consumption.
- OOMKilled indicates termination due to memory exhaustion.
- Exit code 137 indicates SIGKILL, commonly associated with OOM termination in this scenario.

## Files
- `broken-deployment.yaml`
- `fixed-deployment.yaml`
- `README.md`