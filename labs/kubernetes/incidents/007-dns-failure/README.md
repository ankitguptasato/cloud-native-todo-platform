# INC-007: Kubernetes DNS Failure

## Overview
- **Severity:** Medium
- **Component:** Kubernetes DNS / Service Discovery
- **Symptom:** Pod could not resolve `profile-api` using its Kubernetes Service name.

## Investigation

1. Checked Pod status: `Running`.
2. Inspected `/etc/resolv.conf`.
3. Found incorrect DNS server: `192.168.65.254`.
4. Ran `nslookup profile-api`; Kubernetes Service lookup failed.
5. Compared with the working CoreDNS address: `10.96.0.10`.

## Root Cause

The Pod used `dnsPolicy: None` with an incorrectly configured custom DNS server (`192.168.65.254`).

The DNS server could not resolve Kubernetes Service records.

## Resolution

Changed the Pod DNS policy to:

```yaml
dnsPolicy: ClusterFirst
```

Recreated the Pod using the corrected manifest.

## Verification

- Pod status: `Running`
- DNS server: `10.96.0.10`
- Service DNS: `profile-api.default.svc.cluster.local`
- Resolved Service IP: `10.96.24.141`
- HTTP connectivity: Successful
- Nginx welcome page returned successfully.

Note: BusyBox nslookup displayed NXDOMAIN for unsuccessful search candidates, but the intended Service FQDN resolved successfully.

## Prevention

- Use `ClusterFirst` for normal Kubernetes application Pods.
- Inspect `/etc/resolv.conf` when investigating DNS failures.
- Validate DNS resolution and HTTP connectivity separately.
- Use custom DNS policies only when required.

## Key Learnings

- Understand Kubernetes DNS policies.
- Troubleshoot CoreDNS and Service discovery.
- Understand DNS search domains and FQDNs.
- Distinguish DNS resolution failures from application connectivity failures.

## Files

- `profile-api.yaml`
- `broken-dns-client.yaml`
- `fixed-dns-client.yaml`
- `dns-client-default.yaml`
- `dns-client-none.yaml`
