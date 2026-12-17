# INC-020: Kubernetes Ingress Troubleshooting

## Objective

Practice troubleshooting Kubernetes Ingress failures by investigating the complete application traffic path:

**Client → Ingress Controller → Ingress → Service → Backend Pods**

This lab covers two common configuration problems:

1. Incorrect Service `targetPort`.
2. Incorrect Service selector resulting in no backend endpoints.

## Environment

- Kubernetes: Kind
- CNI: Calico
- Ingress Controller: NGINX Ingress Controller
- Namespace: `ingress-troubleshooting`
- Application: NGINX
- Frontend replicas: 2
- Ingress hostname: `troubleshoot.local`
- Local access: `http://localhost:8080`

## Architecture

```text
Client
  |
  | HTTP Request
  | Host: troubleshoot.local
  |
  v
NGINX Ingress Controller
  |
  v
Ingress: frontend-ingress
  |
  v
Service: frontend
  | ClusterIP
  | Port: 80
  |
  v
Frontend Pods
  | Pod Port: 80
  |
  v
NGINX Application
```

## Baseline: Verify Healthy Application

Before introducing failures, verify the Service and Pods.

```powershell
kubectl get svc frontend -n ingress-troubleshooting -o wide

kubectl get pods -n ingress-troubleshooting --show-labels

kubectl get endpointslice -n ingress-troubleshooting -l kubernetes.io/service-name=frontend
```

Expected baseline:

- Service selector: `app=frontend`
- Two frontend Pods in Running state.
- Both Pods have label `app=frontend`.
- EndpointSlice contains both Pod IP addresses.
- Backend destination port: `80`.

Test the application:

```powershell
curl.exe -i -H "Host: troubleshoot.local" http://localhost:8080/
```

Expected: HTTP 200 OK.

---

## Scenario 1: Incorrect Service targetPort

### Problem

The frontend application listens on port `80`, but the Service was configured with an incorrect `targetPort` of `8080`.

Example incorrect configuration:

```yaml
ports:
  - port: 80
    targetPort: 8080
```

### Symptoms

Ingress requests returned:

```text
HTTP/1.1 502 Bad Gateway
```

### Troubleshooting

Check the Service:

```powershell
kubectl describe svc frontend -n ingress-troubleshooting
```

Check EndpointSlice:

```powershell
kubectl get endpointslice -n ingress-troubleshooting -l kubernetes.io/service-name=frontend
```

The EndpointSlice showed:

- Frontend Pod IP addresses.
- Destination port `8080`.

This indicated that the Service discovered the Pods but attempted to forward traffic to the wrong port.

### Root Cause

The Service `targetPort` did not match the port on which the NGINX application listens.

### Resolution

Correct the Service configuration:

```yaml
ports:
  - port: 80
    targetPort: 80
```

Apply the updated manifest:

```powershell
kubectl apply -f labs/kubernetes/incidents/020-ingress-troubleshooting/apps.yaml
```

Verify the EndpointSlice and test the Ingress again.

Expected result: HTTP 200 OK.

---

## Scenario 2: Incorrect Service Selector

### Problem

The Service selector was deliberately changed from:

```yaml
selector:
  app: frontend
```

To:

```yaml
selector:
  app: frontend-app
```

However, the actual frontend Pods still had the label:

```yaml
app: frontend
```

### Symptoms

The frontend Pods remained healthy, but the Service could not discover them.

EndpointSlice output:

```yaml
endpoints: null
ports: null
```

The Ingress request returned:

```text
HTTP/1.1 502 Bad Gateway
```

Note: This lab uses the NGINX annotation `nginx.ingress.kubernetes.io/service-upstream: "true"`. With this configuration, the observed response for the missing endpoints was HTTP 502.

### Troubleshooting

Check Service selector:

```powershell
kubectl get svc frontend -n ingress-troubleshooting -o wide
```

Check Pod labels:

```powershell
kubectl get pods -n ingress-troubleshooting --show-labels
```

Check EndpointSlice:

```powershell
kubectl get endpointslice -n ingress-troubleshooting -l kubernetes.io/service-name=frontend -o yaml
```

Compare the Service selector with the actual Pod labels.

### Root Cause

The Service selector did not match the frontend Pod labels.

Kubernetes therefore could not associate any Pods with the Service.

### Resolution

Restore the correct selector:

```yaml
selector:
  app: frontend
```

Apply the manifest:

```powershell
kubectl apply -f labs/kubernetes/incidents/020-ingress-troubleshooting/apps.yaml
```

Verify that both frontend Pod IPs appear in the EndpointSlice.

Also ensure the Service `targetPort` is `80`.

Test the Ingress again:

```powershell
curl.exe -i -H "Host: troubleshoot.local" http://localhost:8080/
```

Expected result: HTTP 200 OK.

---

## Important Kubernetes Concepts

### Service port vs targetPort

| Field | Purpose |
|---|---|
| `port` | Port exposed by the Kubernetes Service. |
| `targetPort` | Destination port on the backend Pod. |
| `containerPort` | Port declaration in the container specification; it does not configure the application listener. |

### EndpointSlice

EndpointSlice is a Kubernetes-managed resource that tracks backend addresses and ports associated with a Service.

Useful command:

```powershell
kubectl get endpointslice -n ingress-troubleshooting
```

An empty EndpointSlice can indicate:

- Incorrect Service selector.
- No matching Pods.
- Matching Pods that are not eligible as ready endpoints.

### HTTP 502 vs HTTP 503

| Status | Meaning |
|---|---|
| 502 Bad Gateway | The proxy could not obtain a valid response from its upstream. |
| 503 Service Unavailable | The service is currently unable to handle the request. |

The exact response depends on the Ingress Controller and upstream configuration. Do not assume every missing-endpoint situation produces HTTP 503.

## Useful Troubleshooting Commands

```powershell
# Check Ingress
kubectl describe ingress frontend-ingress -n ingress-troubleshooting

# Check Service
kubectl describe svc frontend -n ingress-troubleshooting

# Check Pods and labels
kubectl get pods -n ingress-troubleshooting --show-labels

# Check EndpointSlices
kubectl get endpointslice -n ingress-troubleshooting -l kubernetes.io/service-name=frontend

# Check Ingress Controller logs
kubectl logs -n ingress-nginx deployment/ingress-nginx-controller --since=5m

# Test Ingress
curl.exe -i -H "Host: troubleshoot.local" http://localhost:8080/
```

## Key Takeaways

1. A Running Pod does not guarantee that a Service can reach it.
2. Service selectors must match backend Pod labels.
3. Service `targetPort` must match the actual application listening port.
4. EndpointSlice is an important troubleshooting resource.
5. Always inspect the complete traffic path when troubleshooting Ingress failures.
6. Use Ingress Controller logs to investigate upstream errors.
7. HTTP 502 and 503 can both occur during backend availability problems, depending on proxy configuration.

**Status:** Completed  
**Incident:** INC-020  
**Topics:** Kubernetes Ingress, NGINX, Services, Selectors, EndpointSlices, HTTP 502, HTTP 503