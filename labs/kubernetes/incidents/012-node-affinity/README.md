# INC-012: Pod Scheduling Failure — Node Affinity

## Overview
- **Severity:** Medium
- **Component:** Kubernetes Scheduling
- **Symptom:** Pod remained Pending because no node matched its required node affinity.

## Investigation
- Checked available node labels using `kubectl get nodes --show-labels`.
- Added the node label `workload=general`.
- Deployed `analytics-api` with an incorrect node affinity requirement.
- Inspected Pod events using `kubectl describe pod`.

## Root Cause

The Deployment required a node with the label `workload=database`, but the available node had `workload=general`.

Scheduler event:
`0/1 nodes are available: 1 node(s) didn't match Pod's node affinity/selector.`

## Resolution

Updated the required node affinity value from `database` to `general`.

## Verification
- Deployment rollout successful.
- Pod status: Running.
- Ready: 1/1.
- Pod scheduled on `platform-lab-control-plane`.

## Key Learnings
- Node affinity controls Pod scheduling based on node labels.
- `requiredDuringSchedulingIgnoredDuringExecution` enforces a hard requirement.
- `preferredDuringSchedulingIgnoredDuringExecution` expresses a soft preference.
- `operator: In` checks whether a label value belongs to the specified values list.
- A toleration allows a Pod onto a tainted node, while node affinity selects nodes based on labels.

## Files
- `broken-deployment.yaml`
- `fixed-deployment.yaml`
- `README.md`