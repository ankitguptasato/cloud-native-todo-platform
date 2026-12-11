# INC-015: NetworkPolicy Blocking Application Communication

## 1. Incident Overview

Frontend could not communicate with the backend application after a NetworkPolicy was introduced.

**Cluster:** network-policy-lab  
**Namespace:** default  
**Frontend:** frontend  
**Backend:** backend

## 2. Symptoms

Frontend HTTP requests to the backend timed out.

```bash
kubectl exec frontend -- wget -T 3 -qO- http://backend
```

Output:

```text
wget: download timed out
command terminated with exit code 1
```

## 3. Investigation

Inspected the NetworkPolicy:

```bash
kubectl describe networkpolicy backend-policy
```

Found:

```text
PodSelector: app=backend
Allowing ingress traffic:
  <none> (Selected pods are isolated for ingress connectivity)
Policy Types: Ingress
```

The policy selected backend Pods but defined no allowed ingress rules.

## 4. Root Cause

The NetworkPolicy isolated backend Pods from incoming traffic without allowing frontend communication.

## 5. Remediation

Updated the NetworkPolicy to allow TCP port 80 from frontend Pods:

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: backend-policy
spec:
  podSelector:
    matchLabels:
      app: backend
  policyTypes:
    - Ingress
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app: frontend
      ports:
        - protocol: TCP
          port: 80
```

Applied the corrected policy:

```bash
kubectl apply -f fixed-networkpolicy.yaml
```

## 6. Verification

Tested frontend-to-backend communication:

```bash
kubectl exec frontend -- wget -T 5 -qO- http://backend
```

**Result:** Nginx welcome page returned successfully.

## 7. Key Learnings

- CNI provides Kubernetes Pod networking.
- NetworkPolicy controls allowed Pod network traffic.
- Ingress controls incoming traffic.
- Egress controls outgoing traffic.
- Pod selectors identify the Pods affected by a policy.
- NetworkPolicies are additive.
- A policy selecting Pods with Ingress but no ingress rules blocks all incoming traffic unless another policy allows it.
- NetworkPolicy enforcement requires a supporting CNI plugin.
