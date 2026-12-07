# INC-008: ConfigMap Configuration Failure

## Overview
- **Severity:** Medium
- **Component:** Kubernetes Deployment / ConfigMap
- **Symptom:** Notification API Pod could not start.

## Investigation

1. Checked Pod status: `CreateContainerConfigError`.
2. Inspected Pod Events using `kubectl describe`.
3. Confirmed ConfigMap `notification-config` existed.
4. Found the error: `couldn't find key NOTIFICATION_TYPE`.
5. Compared Deployment reference with ConfigMap data.

## Root Cause

The Deployment referenced `NOTIFICATION_TYPE`, but the ConfigMap contained `NOTIFICATION_CHANNEL`.

## Resolution

Corrected the Deployment's `configMapKeyRef`:

```yaml
configMapKeyRef:
  name: notification-config
  key: NOTIFICATION_CHANNEL
```

Applied the corrected Deployment.

## Verification

- Pod status: `Running`
- Ready: `1/1`
- Restarts: `0`
- Application logs:
  - `Notification API started successfully`
  - `Channel: email`

## Prevention

- Validate ConfigMap keys against Deployment references.
- Inspect Pod Events when container configuration fails.
- Verify application startup logs after deployment.
- Keep configuration separate from application images.

## Key Learnings

- ConfigMaps and environment variables
- `configMapKeyRef`
- CreateContainerConfigError troubleshooting
- Pod Events and application logs

## Files

- `configmap.yaml`
- `broken-deployment.yaml`
- `fixed-deployment.yaml`
