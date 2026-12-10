# INC-013: Kubernetes Job Failure and Troubleshooting

## Overview
- **Severity:** Medium
- **Component:** Kubernetes Jobs
- **Symptom:** Job failed after exhausting its retry limit.

## Investigation
- Checked Job status using `kubectl get jobs`.
- Inspected Job configuration and status using `kubectl describe job`.
- Found three failed Pods.
- Checked application logs using `kubectl logs`.
- Inspected Pod termination details using `kubectl describe pod`.

## Root Cause

The container command intentionally executed `exit 1`, causing the task to fail.

Evidence:
- Exit Code: 1
- Reason: Error
- Backoff Limit: 2
- Three Pods failed: initial attempt plus two retries.

## Resolution

- Deleted the failed Job because its Pod template is immutable.
- Corrected the command to execute `exit 0`.
- Recreated the Job using `fixed-job.yaml`.

## Verification
- Job status: Complete
- Completions: 1/1
- Pod status: Completed
- Restart count: 0
- Logs confirmed successful data processing.

## Key Learnings
- Jobs manage one-time tasks and ensure successful completion.
- `completions` defines the required successful executions.
- `parallelism` controls concurrent Job Pods.
- `backoffLimit` controls retries after failure.
- `restartPolicy: Never` prevents container restarts within the same Pod.
- The Job controller creates replacement Pods for retries.
- Exit code 0 indicates success; non-zero indicates failure.
- Job Pod templates are immutable after creation.
- Completed Pods can be inspected to retrieve logs.

## Files
- `broken-job.yaml`
- `fixed-job.yaml`
- `README.md`