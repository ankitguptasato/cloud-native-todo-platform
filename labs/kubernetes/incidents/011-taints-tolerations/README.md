# INC-011: Pod Scheduling Failure — Taints and Tolerations

## Overview
- **Severity:** Medium
- **Component:** Kubernetes Scheduling
- **Symptom:** Pod remained Pending because the node had an untolerated taint.

## Investigation
- Checked node taints using `kubectl describe node`.
- Applied taint `workload=database:NoSchedule`.
- Deployed `reporting-api`.
- Inspected Pod events using `kubectl describe pod`.

## Root Cause
The node had a `NoSchedule` taint, but the Pod did not have a matching toleration.

Evidence:
`0/1 nodes are available: 1 node(s) had untolerated taint(s).`

## Resolution
Added the following toleration to the Deployment:

```yaml
tolerations:
  - key: "workload"
    operator: "Equal"
    value: "database"
    effect: "NoSchedule"
```

## Verification
- Deployment rollout successful.
- Pod status: Running (1/1).
- Pod scheduled on `platform-lab-control-plane`.

## Key Learnings
- Taints repel Pods without matching tolerations.
- Tolerations allow Pods onto tainted nodes but do not guarantee scheduling there.
- `NoSchedule` prevents new non-tolerating Pods from scheduling.
- `PreferNoSchedule` is a scheduling preference.
- `NoExecute` can evict existing non-tolerating Pods.

## Files
- `broken-deployment.yaml`
- `fixed-deployment.yaml`
- `README.md`