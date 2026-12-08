# INC-009: PVC Pending — Persistent Storage Troubleshooting

## Overview
- **Severity:** Medium
- **Component:** Kubernetes Persistent Storage
- **Symptom:** PVC remained Pending because its StorageClass did not exist.

## Investigation
- Checked available StorageClasses using `kubectl get storageclass`.
- Inspected the PVC using `kubectl describe pvc notification-data`.
- Found the event:
  `storageclass.storage.k8s.io "slow-storage" not found`

## Root Cause
The PVC referenced `slow-storage`, but the cluster only had the default StorageClass `standard`.

## Resolution
- Changed `storageClassName` to `standard`.
- Recreated the PVC.
- Created a Pod that referenced the PVC.
- Kubernetes dynamically provisioned a PersistentVolume.

## Verification
- PVC status: Bound
- Pod status: Running
- Successfully wrote and read a file inside the mounted volume.
- Deleted and recreated the Pod.
- Confirmed the file survived Pod recreation.

## Key Learnings
- Pods reference PVCs to request persistent storage.
- StorageClasses define dynamic provisioning.
- PVs represent the allocated storage.
- `volumeMounts` defines the container mount path.
- `WaitForFirstConsumer` delays provisioning until a Pod uses the PVC.
- PVC-backed data can survive Pod deletion.

## Files
- `broken-pvc.yaml`
- `fixed-pvc.yaml`
- `broken-pod.yaml`
- `README.md`