# INC-010: RBAC Permission Failure

## Overview
- **Severity:** Medium
- **Component:** Kubernetes RBAC
- **Symptom:** ServiceAccount could not list Pods due to missing permissions.

## Investigation
- Created ServiceAccount `developer`.
- Checked permissions using `kubectl auth can-i`.
- Initial result: `no`.

## Root Cause
The ServiceAccount had no RoleBinding granting permission to list Pods.

## Resolution
- Created Role `pod-reader` with `get`, `list`, and `watch` permissions on Pods.
- Created RoleBinding `developer-pod-reader`.
- Connected the Role to the `developer` ServiceAccount.

## Verification
- List Pods: `yes`
- Delete Pods: `no`
- Confirmed least-privilege access.

## Key Learnings
- ServiceAccount represents an application identity.
- Role defines namespace-level permissions.
- RoleBinding assigns permissions to an identity.
- ClusterRole can define cluster-wide permissions.
- RBAC follows the principle of least privilege.

## Files
- `serviceaccount.yaml`
- `role.yaml`
- `rolebinding.yaml`
- `README.md`