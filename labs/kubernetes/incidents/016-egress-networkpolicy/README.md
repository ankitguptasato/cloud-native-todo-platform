# INC-016: Egress NetworkPolicy Blocking DNS and Application Traffic

## 1. Incident Overview

Frontend could not communicate with the backend after an Egress NetworkPolicy was introduced.

**Cluster:** network-policy-lab  
**Namespace:** default  
**Frontend:** frontend  
**Backend:** backend

## 2. Symptoms

Frontend could not resolve the backend Service hostname.

```text
wget: bad address 'backend'
```

DNS lookup also failed:

```text
connection timed out; no servers could be reached
```

## 3. Investigation

Inspected the Egress NetworkPolicy:

```bash
kubectl describe networkpolicy frontend-egress-policy
```

Found that the frontend Pod was isolated for Egress connectivity with no allowed Egress rules.

Checked CoreDNS:

```bash
kubectl get pods -n kube-system -l k8s-app=kube-dns --show-labels
kubectl get svc -n kube-system kube-dns
```

CoreDNS Service IP: `10.96.0.10`

DNS ports: UDP 53 and TCP 53.

## 4. Root Cause

The default-deny Egress policy blocked all outgoing traffic from frontend, including:

- DNS requests to CoreDNS.
- HTTP requests to the backend.

## 5. Remediation

Updated the NetworkPolicy to allow DNS traffic to CoreDNS and HTTP traffic to backend.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: frontend-egress-policy
spec:
  podSelector:
    matchLabels:
      app: frontend
  policyTypes:
    - Egress
  egress:
    - to:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: kube-system
          podSelector:
            matchLabels:
              k8s-app: kube-dns
      ports:
        - protocol: UDP
          port: 53
        - protocol: TCP
          port: 53
    - to:
        - podSelector:
            matchLabels:
              app: backend
      ports:
        - protocol: TCP
          port: 80
```

Applied the corrected policy:

```bash
kubectl apply -f fixed-egress-policy.yaml
```

## 6. Verification

DNS resolution succeeded:

```bash
kubectl exec frontend -- nslookup backend
```

Resolved address:

`10.96.166.240`

HTTP connectivity succeeded:

```bash
kubectl exec frontend -- wget -T 5 -qO- http://backend
```

Result: Nginx welcome page returned successfully.

## 7. Key Learnings

- Ingress controls incoming traffic.
- Egress controls outgoing traffic.
- Default-deny Egress blocks all outgoing traffic unless explicitly allowed.
- Kubernetes DNS uses UDP/TCP port 53.
- DNS must be explicitly allowed when Egress isolation is enabled.
- namespaceSelector selects namespaces.
- podSelector selects Pods.
- Multiple NetworkPolicies are additive.
- Both source Egress and destination Ingress policies must permit communication when both Pods are isolated.
