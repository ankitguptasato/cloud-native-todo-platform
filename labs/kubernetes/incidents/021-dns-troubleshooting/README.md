# INC-021: Kubernetes DNS Troubleshooting

## Overview

This incident focuses on troubleshooting Kubernetes DNS resolution and Service connectivity issues.

The objective is to understand how CoreDNS resolves Kubernetes Service names, how Pods discover Services through DNS, and how to distinguish DNS failures from application connectivity failures.

**Environment:**
- Kubernetes: Kind
- Cluster: `dns-lab`
- CNI: Default Kind networking (`kindnet`)
- Namespace: `dns-troubleshooting`
- DNS implementation: CoreDNS

## Learning Objectives

- Understand the role of CoreDNS in Kubernetes.
- Understand the `kube-dns` ClusterIP Service.
- Understand Kubernetes Service DNS naming conventions.
- Inspect Pod DNS configuration through `/etc/resolv.conf`.
- Understand DNS search domains and `ndots`.
- Troubleshoot NXDOMAIN errors.
- Understand the relationship between Services, EndpointSlices, and backend Pods.
- Distinguish DNS resolution failures from Service connectivity failures.
- Troubleshoot incorrect Service targetPort configuration.

## Architecture

```text
                  DNS Client Pod
                    10.244.0.7
                         |
                         | DNS Query
                         v
                 kube-dns Service
                    10.96.0.10
                         |
                         v
                    CoreDNS Pods
                         |
                         | Resolves Service name
                         v
                 Backend Service
                  10.96.197.154
                         |
                         | TCP Port 80
                         v
                   Backend Pod
                    10.244.0.5
                    NGINX :80
```

## Kubernetes Resources

| Resource | Name | Purpose |
|---|---|---|
| Namespace | dns-troubleshooting | Isolated troubleshooting environment |
| Deployment | frontend | Frontend application |
| Deployment | backend | Backend application |
| Service | backend | Stable internal endpoint for backend |
| Pod | dns-client | DNS and connectivity testing |

## 1. Verify Kubernetes DNS Infrastructure

### Check CoreDNS Pods

```bash
kubectl get pods -n kube-system
```

Verified that CoreDNS Pods were running successfully.

### Check kube-dns Service

```bash
kubectl get svc -n kube-system
```

Example:

```text
NAME       TYPE        CLUSTER-IP   PORT(S)
kube-dns   ClusterIP   10.96.0.10   53/UDP,53/TCP,9153/TCP
```

**Key concepts:**

- CoreDNS performs DNS resolution.
- The `kube-dns` Service provides a stable ClusterIP for DNS queries.
- UDP/TCP port 53 is used for DNS.
- Port 9153 exposes CoreDNS metrics.

### Inspect EndpointSlices

```bash
kubectl get endpointslices -n kube-system -l kubernetes.io/service-name=kube-dns
```

EndpointSlices show the backend CoreDNS Pod addresses associated with the Service.

## 2. Understand Pod DNS Configuration

Inspect the DNS configuration inside the diagnostic Pod:

```bash
kubectl exec -n dns-troubleshooting dns-client -- cat /etc/resolv.conf
```

Example:

```text
search dns-troubleshooting.svc.cluster.local svc.cluster.local cluster.local
nameserver 10.96.0.10
options ndots:5
```

**Explanation:**

| Configuration | Purpose |
|---|---|
| nameserver | DNS server used by the Pod |
| search | DNS suffixes automatically appended by the resolver |
| ndots:5 | Controls when a name is treated as sufficiently qualified for an absolute lookup before search processing |

The Pod uses `10.96.0.10`, the Kubernetes DNS Service IP.

## 3. Verify Kubernetes Service DNS Resolution

The full Kubernetes Service DNS format is:

```text
<service-name>.<namespace>.svc.cluster.local
```

For this incident:

```text
backend.dns-troubleshooting.svc.cluster.local
```

Test DNS resolution:

```bash
kubectl exec -n dns-troubleshooting dns-client -- nslookup backend.dns-troubleshooting.svc.cluster.local
```

Expected result:

```text
Name:    backend.dns-troubleshooting.svc.cluster.local
Address: 10.96.197.154
```

The DNS response points to the Service ClusterIP, not directly to the backend Pod IP.

### Verify Service and Pod IPs

```bash
kubectl get pods -n dns-troubleshooting -o wide
kubectl get svc backend -n dns-troubleshooting
```

Example:

| Resource | IP |
|---|---|
| Backend Pod | 10.244.0.5 |
| Backend Service | 10.96.197.154 |
| DNS Service | 10.96.0.10 |

### Test Application Connectivity

```bash
kubectl exec -n dns-troubleshooting dns-client -- wget -qO- http://backend
```

The NGINX welcome page confirmed that DNS resolution and HTTP connectivity were working.

## 4. Incident Scenario 1: DNS Resolution Failure (NXDOMAIN)

### Incident Description

The application could not resolve the backend Service hostname.

The requested hostname contained a typo:

```text
backed.dns-troubleshooting.svc.cluster.local
```

The actual Service name was:

```text
backend
```

### Reproduce the Failure

```bash
kubectl exec -n dns-troubleshooting dns-client -- nslookup backed.dns-troubleshooting.svc.cluster.local
```

Observed error:

```text
server can't find backed.dns-troubleshooting.svc.cluster.local: NXDOMAIN
```

### Troubleshooting

Check available Services:

```bash
kubectl get svc -n dns-troubleshooting
```

Observed:

```text
NAME      TYPE        CLUSTER-IP
backend   ClusterIP   10.96.197.154
```

### Root Cause

The requested DNS hostname was incorrect. No Service named `backed` existed in the namespace.

### Resolution

Use the correct Service name:

```bash
kubectl exec -n dns-troubleshooting dns-client -- nslookup backend.dns-troubleshooting.svc.cluster.local
```

DNS resolution succeeded.

**Key Learning:** NXDOMAIN means the DNS server could not find the requested DNS record. Check the hostname, namespace, and Service existence before investigating network connectivity.

## 5. Incident Scenario 2: DNS Works but Application Connectivity Fails

### Incident Description

The backend Service hostname resolved successfully, but HTTP connectivity failed.

This scenario demonstrates that successful DNS resolution does not guarantee application connectivity.

### Introduce the Failure

Original Service configuration:

```yaml
ports:
  - name: http
    port: 80
    targetPort: 80
    protocol: TCP
```

Intentionally change the targetPort:

```yaml
ports:
  - name: http
    port: 80
    targetPort: 8080
    protocol: TCP
```

Apply the incorrect configuration:

```bash
kubectl apply -f services.yaml
```

### Inspect the Service

```bash
kubectl describe svc backend -n dns-troubleshooting
```

Observed:

```text
Port:       80/TCP
TargetPort: 8080/TCP
Endpoints:  10.244.0.5:8080
```

### Verify DNS

```bash
kubectl exec -n dns-troubleshooting dns-client -- nslookup backend.dns-troubleshooting.svc.cluster.local
```

DNS still resolved successfully to:

```text
10.96.197.154
```

### Test HTTP Connectivity

```bash
kubectl exec -n dns-troubleshooting dns-client -- wget -T 5 -S -O- http://backend
```

Observed error:

```text
Connecting to backend (10.96.197.154:80)
wget: can't connect to remote host: Connection refused
```

### Investigate the Backend Application

Inspect the NGINX configuration:

```bash
kubectl exec -n dns-troubleshooting deployment/backend -- cat /etc/nginx/conf.d/default.conf
```

Observed:

```nginx
server {
    listen       80;
    listen  [::]:80;
    server_name  localhost;
}
```

### Root Cause

The backend NGINX application was listening on port 80, but the Service was forwarding traffic to port 8080.

Kubernetes Service configuration does not automatically verify that an application is listening on the configured targetPort.

### Resolution

Restore the correct Service configuration:

```yaml
ports:
  - name: http
    port: 80
    targetPort: 80
    protocol: TCP
```

Apply the fix:

```bash
kubectl apply -f services.yaml
```

Verify connectivity:

```bash
kubectl exec -n dns-troubleshooting dns-client -- wget -qO- http://backend
```

The NGINX welcome page confirmed successful connectivity.

## 6. Troubleshooting Approach

Use the following sequence when investigating Kubernetes DNS and Service connectivity issues.

| Step | Check | Command |
|---|---|---|
| 1 | CoreDNS health | `kubectl get pods -n kube-system` |
| 2 | DNS Service | `kubectl get svc kube-dns -n kube-system` |
| 3 | Pod DNS configuration | `kubectl exec -n dns-troubleshooting dns-client -- cat /etc/resolv.conf` |
| 4 | Service existence | `kubectl get svc -n dns-troubleshooting` |
| 5 | DNS resolution | `nslookup <service>.<namespace>.svc.cluster.local` |
| 6 | Service endpoints | `kubectl get endpointslices -n dns-troubleshooting` |
| 7 | Service port mapping | `kubectl describe svc backend -n dns-troubleshooting` |
| 8 | Application listener | Inspect application configuration |
| 9 | Connectivity | `wget -qO- http://backend` |

## 7. Key Takeaways

1. CoreDNS provides internal Kubernetes DNS resolution.
2. Kubernetes Services provide stable virtual IP addresses.
3. Service DNS names follow the Kubernetes DNS naming convention.
4. DNS resolution returns the Service ClusterIP.
5. EndpointSlices show which backend Pods are associated with a Service.
6. NXDOMAIN usually indicates that the requested DNS record does not exist.
7. Successful DNS resolution does not guarantee successful TCP connectivity.
8. Service `port` and `targetPort` serve different purposes.
9. The Service targetPort must match the port where the application listens.
10. Troubleshooting should isolate DNS, Service discovery, networking, and application layers.

## Incident Status

**Status: Completed**

Scenarios successfully reproduced, diagnosed, and resolved:

- DNS resolution failure caused by an incorrect Service hostname.
- Application connectivity failure caused by an incorrect Service targetPort.

**Future advanced practice:** Incorrect `dnsPolicy` and `dnsConfig`, CoreDNS troubleshooting, and DNS-related NetworkPolicy failures.