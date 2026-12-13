# INC-017: Kubernetes NetworkPolicy Namespace Isolation

## Objective
Restrict access to backend Pods so that only applications running in `frontend-ns` can communicate with them.

## Environment
- Kubernetes: Kind
- CNI: Calico v3.31.0
- Backend namespace: `backend-ns`
- Frontend namespace: `frontend-ns`
- Unauthorized namespace: `unauthorized-ns`

## Architecture

```text
frontend-ns
  └── frontend Pod
         |
         | TCP 80 — ALLOWED
         v
backend-ns
  └── backend Pod (Nginx)

unauthorized-ns
  └── unauthorized-client Pod
         |
         | TCP 80 — BLOCKED
         v
backend-ns
```

## NetworkPolicy Configuration

The `backend-namespace-policy` selects backend Pods and allows ingress only from namespaces labelled `kubernetes.io/metadata.name: frontend-ns` on TCP port 80.

## Troubleshooting and Verification

### Test 1: Authorized namespace

```powershell
kubectl exec frontend -n frontend-ns -- wget -T 5 -qO- http://backend.backend-ns
```

Result: SUCCESS. Nginx welcome page returned.

### Test 2: Unauthorized namespace

```powershell
kubectl exec unauthorized-client -n unauthorized-ns -- wget -T 5 -qO- http://backend.backend-ns
```

Result: BLOCKED. Request timed out.

## Key Learnings

- NetworkPolicies are namespace-scoped resources.
- `podSelector` selects destination Pods in the policy's namespace.
- `namespaceSelector` selects source namespaces using namespace labels.
- Namespace selectors can enforce environment-level network isolation.
- Kubernetes NetworkPolicies are additive: multiple policies can contribute allowed traffic.
- NetworkPolicy enforcement requires a CNI plugin that supports it, such as Calico.

## Incident Resolution

Successfully restricted backend access to the authorized frontend namespace while blocking unauthorized namespace traffic.