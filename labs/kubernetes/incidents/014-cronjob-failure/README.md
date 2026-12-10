# INC-014: Kubernetes CronJob Failure

## 1. Incident Overview

A report-generation CronJob was scheduled to run every minute, but every execution failed.

**Resource:** `report-generator`  
**Namespace:** `default`  
**Schedule:** `*/1 * * * *`

## 2. Symptoms

- CronJob created Jobs every minute.
- Jobs repeatedly showed `Failed`.
- Each failed Job created an initial Pod and one retry.
- Successful completion count remained `0/1`.

## 3. Investigation

Checked CronJobs:

```bash
kubectl get cronjobs
```

Checked Jobs:

```bash
kubectl get jobs
```

Reviewed the CronJob YAML and found this command:

```yaml
command:
  - sh
  - -c
  - echo Generating report; exit 1
```

The command explicitly returned exit code `1`, indicating failure.

The Job had `backoffLimit: 1`, allowing one retry after the initial attempt.

## 4. Root Cause

The report-generation command always exited with a failure status (`exit 1`).

## 5. Remediation

First, suspended the CronJob to prevent new failed executions:

```bash
kubectl patch cronjob report-generator --type=merge -p '{"spec":{"suspend":true}}'
```

Updated the command to:

```yaml
command:
  - sh
  - -c
  - echo Generating report; echo Report generated successfully; exit 0
```

Applied the corrected configuration and resumed the CronJob:

```bash
kubectl patch cronjob report-generator --type=merge -p '{"spec":{"suspend":false}}'
```

## 6. Verification

Checked Jobs:

```bash
kubectl get jobs
```

The new Jobs completed successfully:

```text
report-generator-29948050   Complete   1/1
report-generator-29948051   Complete   1/1
report-generator-29948052   Complete   1/1
```

Checked the latest Job logs:

```bash
kubectl logs job/report-generator-29948052
```

Output:

```text
Generating report
Report generated successfully
```

## 7. Key Learnings

- A CronJob creates Jobs according to its schedule.
- A Job creates Pods to execute the task.
- `backoffLimit` controls how many retries a Job allows.
- `suspend: true` prevents future scheduled executions; it does not delete existing Jobs.
- `concurrencyPolicy` controls overlapping executions.
- `successfulJobsHistoryLimit` and `failedJobsHistoryLimit` control retained Job history.
- Exit code `0` indicates success; a non-zero exit code indicates failure.
