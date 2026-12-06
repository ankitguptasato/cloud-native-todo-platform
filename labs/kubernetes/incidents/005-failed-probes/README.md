# INC-005: Kubernetes Readiness Probe Failure

## Incident Overview
The `catalog-api` Pod was Running but not Ready because its readiness probe checked the wrong port.

## Symptoms
- Pod status: Running
- Ready: 0/1
- Restart count: 0
- Service traffic could not reach this Pod.

## Investigation

Command:
```bash
kubectl describe pod -l app=catalog-api
```

Evidence:
```text
Readiness probe failed:
Get "http://10.244.0.13:8080/":
connect: connection refused
```

Container port:
```text
Port: 80/TCP
```

## Root Cause
The readiness probe checked port 8080, but Nginx was listening on port 80.

## Resolution

Changed the readiness probe port from 8080 to 80.

```yaml
readinessProbe:
  httpGet:
    path: /
    port: 80
  initialDelaySeconds: 5
  periodSeconds: 5
```

## Verification

```bash
kubectl rollout status deployment/catalog-api
kubectl get pods -l app=catalog-api
```

Result:
- Pod Running
- Ready: 1/1
- Restarts: 0

## Prevention
- Validate probe paths and ports.
- Test health endpoints.
- Monitor readiness failures.
- Configure appropriate probe timings.

## Key Learnings
- Running does not necessarily mean Ready.
- Readiness controls traffic eligibility.
- Liveness controls container restarts.
- Startup probes protect slow-starting applications.

## Files
- broken-deployment.yaml
- fixed-deployment.yaml
- README.md