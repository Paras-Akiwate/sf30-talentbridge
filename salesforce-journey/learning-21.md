# Day 21 — Break-Fix Lab: The Job That Never Ran

## 1. Today's Objective

Today's challenge focused on debugging a failed background job in Salesforce.

The TalentBridge Recruiting team reported that no applications were flagged as stale over the weekend.

The reason was that an admin had cleared the `Stale_After_Days__c` field in the Default Recruiting Setting.

The objective was to:
- Reproduce the batch failure.
- Identify the root cause.
- Add safe default values for missing configuration.
- Log batch execution failures.
- Schedule the nightly job again.

## 2. Reproducing the Incident

First, navigated to:

**Setup → Custom Metadata Types → Recruiting Setting → Manage Records → Default**

Cleared the **Stale After Days** field and saved the record.

Then executed the batch manually using Developer Console → Execute Anonymous.

```java
Database.executeBatch(new StaleApplicationBatch(), 200);
```

### Result

The batch failed.

Apex Jobs displayed:

```text
First error: Attempt to de-reference a null object
```

This reproduced the incident successfully.

## 3. Finding the Root Cause

Opened Setup → Apex Jobs and inspected the failed batch job.

Then examined the `start()` method in `StaleApplicationBatch`.

Original code:

```java
Integer days = RecruitingSettings.current()
    .Stale_After_Days__c.intValue();
```

### Why did it fail?

- `RecruitingSettings.current()` returned the Default metadata record.
- `Stale_After_Days__c` was empty.
- An empty numeric field returns `null`.
- Apex attempted to execute `.intValue()` on null.
- This caused a null pointer exception.

**Important learning:** Always check configuration values before calling methods on them.

## 4. Removing the Scheduled Job Before Editing

Before editing the Apex classes, navigated to:

**Setup → Scheduled Jobs**

Deleted the existing `Nightly stale check` job.

An additional scheduled job was also using `StaleApplicationBatch`, so Salesforce initially prevented saving the class.

Deleted the remaining scheduled job using the same batch class.

### Important concept

Salesforce can prevent editing a scheduled Apex class or its dependencies while scheduled jobs are pending or in progress.

Therefore, check Scheduled Jobs before making changes to a scheduled class.

## 5. Fixing RecruitingSettings

Opened the `RecruitingSettings` Apex class.

Updated the `current()` method to handle missing metadata records and empty numeric values.

### Updated code

```java
public static Recruiting_Setting__mdt current() {
    if (cached == null) {
        Recruiting_Setting__mdt s =
            Recruiting_Setting__mdt.getInstance('Default');

        cached = new Recruiting_Setting__mdt(
            Max_Active_Applications__c =
                s?.Max_Active_Applications__c ?? 3,
            Stale_After_Days__c =
                s?.Stale_After_Days__c ?? 14
        );
    }
    return cached;
}
```

### Understanding the code

**`getInstance('Default')`**

Retrieves the Default Recruiting Setting metadata record.

**Safe navigation operator (`?.`)**

Checks whether the object is null before accessing its field.

**Null-coalescing operator (`??`)**

Uses a fallback value when the expression on the left is null.

| Setting | Fallback Value |
|---|---:|
| Max Active Applications | 3 |
| Stale After Days | 14 |

### Why create a new metadata object?

Custom Metadata records are read-only at runtime.

We cannot update the original metadata record directly.

Instead, we create a new in-memory `Recruiting_Setting__mdt` object and assign safe values to the `cached` variable.

This does not modify the actual Default metadata record.

## 6. Running the Batch Again

After saving the fix, executed the batch again:

```java
Database.executeBatch(new StaleApplicationBatch(), 200);
```

Navigated to Setup → Apex Jobs and refreshed the page.

### Result

The latest `StaleApplicationBatch` job showed:

**Status: Completed**

The fallback value of 14 days allowed the batch to proceed even though the actual metadata field remained empty.

## 7. Adding Failure Logging in finish()

Next, updated the `finish()` method in `StaleApplicationBatch`.

### Updated code

```java
public void finish(Database.BatchableContext context) {
    AsyncApexJob job = [
        SELECT Status, NumberOfErrors, ExtendedStatus
        FROM AsyncApexJob
        WHERE Id = :context.getJobId()
    ];

    if (job.NumberOfErrors > 0) {
        insert new Error_Log__c(
            Source__c = 'StaleApplicationBatch',
            Severity__c = 'ERROR',
            Message__c = job.NumberOfErrors +
                ' failed batch(es): ' + job.ExtendedStatus
        );
    }
}
```

### Understanding the code

**`Database.BatchableContext`**

Provides information about the current batch execution.

**`context.getJobId()`**

Returns the ID of the current asynchronous job.

**`AsyncApexJob`**

Stores information about asynchronous Apex jobs.

**`NumberOfErrors`**

Shows the number of batch execution errors.

**`ExtendedStatus`**

Provides additional information about the job's status.

**`Error_Log__c`**

Stores failure information for future investigation.

### Important limitation

The `finish()` method runs only when the batch successfully gets through `start()`.

It can log errors from failed batch execution scopes, but it cannot handle a failure that prevents `start()` from succeeding.

That is why both changes are important:
1. `RecruitingSettings` protects against missing configuration before batch processing.
2. `finish()` logs failures that occur during batch processing.

## 8. Scheduling the Nightly Job Again

After saving the updated batch class, scheduled the job again using Execute Anonymous.

```java
System.schedule(
    'Nightly stale check',
    '0 0 2 * * ?',
    new StaleApplicationBatch()
);
```

### Understanding the CRON expression

```text
0 0 2 * * ?
```

| Field | Value | Meaning |
|---|---|---|
| Seconds | 0 | At second zero |
| Minutes | 0 | At minute zero |
| Hours | 2 | At 2 AM |
| Day of Month | * | Every day |
| Month | * | Every month |
| Day of Week | ? | No specific weekday |

Navigated to Setup → Scheduled Jobs and verified that `Nightly stale check` appeared again.

The scheduling request was accepted and the job was visible in Scheduled Jobs.

**Note:** Queued means the scheduling request was accepted; it does not mean the nightly batch has already executed.

## 9. Bonus — TalentBridge Incident Report

**TalentBridge — Monday Incident Report**

1. **What failed:** StaleApplicationBatch failed because `Stale_After_Days__c` was empty, causing a null pointer exception in `start()`.
2. **Why nobody noticed:** The failure happened during `start()`, so `finish()` did not run and no Error Log was created.
3. **Prevention:** Added null-safe default values (14 days and 3 applications) in `RecruitingSettings.current()` and failure logging in `finish()` for batch execution errors.

## 10. What Was Challenging?

- Understanding why an empty Custom Metadata field caused a null pointer exception.
- Learning how to use safe navigation (`?.`) and null coalescing (`??`).
- Understanding why Salesforce prevented editing a class while scheduled jobs were pending.
- Understanding the difference between failures in `start()` and failures during batch execution.
- Learning how `AsyncApexJob` helps monitor background jobs.

## 11. Key Takeaways

Today's biggest learning was that background jobs need proper error handling and monitoring.

A scheduled job should not silently fail because of missing configuration.

I learned to follow a debugging process:

1. Check Scheduled Jobs.
2. Check Apex Jobs.
3. Read the actual error.
4. Inspect the relevant code and configuration.
5. Fix the root cause.
6. Add failure logging.
7. Verify the job and reschedule it.

This is an important skill for working with real-world Salesforce applications.

## 12. Screenshot Checklist

- [ ] `Day21_01_Stale_After_Days_Empty.png`
- [ ] `Day21_02_Batch_Failure_Apex_Jobs.png`
- [ ] `Day21_03_Nightly_Scheduled_Job_Before_Delete.png`
- [ ] `Day21_04_RecruitingSettings_Null_Fallback_Fix.png`
- [ ] `Day21_05_Batch_Completed_After_Fix.png`
- [ ] `Day21_06_Batch_Failure_Logging.png`
- [ ] `Day21_07_Nightly_Job_Rescheduled.png`

## 13. Final Status

**Day 21 — Completed**

- Reproduced the failed batch.
- Identified the null pointer exception.
- Added safe fallback values.
- Successfully executed the batch again.
- Added failure logging to `finish()`.
- Scheduled the nightly job again.
- Prepared the TalentBridge incident report.

**Next: Day 22 — Continuing the Salesforce 30-Day Challenge.**
