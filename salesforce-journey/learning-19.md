# Day 19 — Batch Apex & Scheduled Apex

## Challenge: The Night Shift

**Platform:** Salesforce  
**Project:** TalentBridge Recruitment System  
**Challenge:** PermiesIntelli Salesforce 30-Day Challenge

---

## 1. Objective

The client wanted to identify applications that have not been updated recently.

Manually checking thousands of applications is difficult. So, I implemented:

- **Batch Apex:** To process multiple application records efficiently.
- **Scheduled Apex:** To execute the batch automatically at a specific time.
- **Stale Application Flag:** To identify applications that have not been updated within the configured period.

## 2. Created Is Stale Field

Created a new checkbox field on the `Application__c` object.

| Property | Value |
|---|---|
| Field Label | Is Stale |
| API Name | `Is_Stale__c` |
| Data Type | Checkbox |
| Default Value | Unchecked |

**Description:**

Indicates whether an application is stale.

**Help Text:**

Automatically checked when an active application is not updated within the configured stale period.

### Purpose

This field identifies applications that need attention from the recruitment team.

## 3. Recruiting Setting

Used the existing Recruiting Setting Custom Metadata Type.

Added and configured:

`Stale_After_Days__c`

For testing, I temporarily changed the Default record's Stale After Days value to **0**.

After completing the test, I restored it to **14 days**.

**Important learning:** Custom Settings and Custom Metadata Types are different Salesforce features. My Recruiting Setting was a Custom Metadata Type, so I had to navigate through Custom Metadata Types rather than Custom Settings.

## 4. Created StaleApplicationBatch Class

Implemented both interfaces:

- `Database.Batchable<SObject>`
- `Schedulable`

### Complete Apex Code

```java
public with sharing class StaleApplicationBatch
        implements Database.Batchable<SObject>, Schedulable {

    public Database.QueryLocator start(Database.BatchableContext context) {

        Integer days = RecruitingSettings.current()
            .Stale_After_Days__c.intValue();

        Datetime cutoff = Datetime.now().addDays(-days);

        return Database.getQueryLocator([
            SELECT Id
            FROM Application__c
            WHERE Stage__c NOT IN ('Hired', 'Rejected')
            AND Is_Stale__c = false
            AND LastModifiedDate <= :cutoff
        ]);
    }

    public void execute(
        Database.BatchableContext context,
        List<SObject> scope
    ) {
        List<Application__c> applications =
            new List<Application__c>();

        for (SObject record : scope) {
            Application__c a = (Application__c) record;
            a.Is_Stale__c = true;
            applications.add(a);
        }

        update applications;
    }

    public void finish(Database.BatchableContext context) {
        System.debug('Stale application check finished');
    }

    public void execute(SchedulableContext context) {
        Database.executeBatch(new StaleApplicationBatch(), 200);
    }
}
```

### Understanding the Three Batch Methods

**1. start()**

- Reads the configured number of stale days.
- Calculates the cutoff date.
- Finds applications that have not been updated within the configured period.
- Excludes Hired and Rejected applications.
- Excludes applications already marked as stale.
- Returns a QueryLocator containing matching records.

**2. execute()**

- Receives records in batches.
- Marks each application as stale.
- Updates the records in Salesforce.

**3. finish()**

Runs after the batch processing finishes.

I used `System.debug()` to confirm that the batch completed.

### Why Database.Batchable<SObject>?

Initially, I used `Database.Batchable<Application__c>` with a QueryLocator.

Salesforce showed a compilation error because that generic type expected an Iterable return type for the start method.

I corrected it to `Database.Batchable<SObject>`, which supports returning a QueryLocator. I then cast each scope record to `Application__c` before updating it.

## 5. Manual Batch Execution

Used Developer Console → Debug → Open Execute Anonymous Window.

```java
Database.executeBatch(new StaleApplicationBatch(), 200);
```

**Batch size:** 200 records.

This started the batch manually.

### Verification

Opened Setup → Apex Jobs.

Verified that the batch job completed successfully.

The debug log displayed:

`Stale application check finished`

## 6. Verified Stale Applications Using SOQL

Executed the following query in Developer Console → Query Editor.

```sql
SELECT Id, Name, Stage__c, Is_Stale__c, LastModifiedDate
FROM Application__c
ORDER BY LastModifiedDate DESC
```

### Actual Result

- First 6 applications showed `Is_Stale__c = true`.
- Remaining applications showed `Is_Stale__c = false`.

This confirmed that the batch updated the matching applications.

After testing, I restored the Stale After Days value to **14**.

## 7. Scheduled Apex — Nightly Execution

Implemented the Schedulable interface in the same class.

The scheduled execute method starts the batch:

```java
public void execute(SchedulableContext context) {
    Database.executeBatch(new StaleApplicationBatch(), 200);
}
```

### Scheduled the Nightly Job

Used Execute Anonymous:

```java
System.schedule(
    'Nightly stale check',
    '0 0 2 * * ?',
    new StaleApplicationBatch()
);
```

**Schedule:** Every day at 2:00 AM.

### Verification

Opened Setup → Scheduled Jobs.

Verified:

| Property | Result |
|---|---|
| Job Name | Nightly stale check |
| Type | Scheduled Apex |
| Next Scheduled Run | 31 December 2026, 2:00 AM |
| Status | Scheduled |

I accidentally executed the scheduling code a second time.

Salesforce displayed:

`System.AsyncException: The Apex job named "Nightly stale check" is already scheduled for execution.`

I checked Scheduled Jobs and confirmed that the first job was already scheduled successfully.

**Learning:** Always verify existing scheduled jobs before scheduling them again.

---

## 8. Bonus Challenge — Weekday Scheduling

The bonus challenge was to schedule the same batch from Monday to Friday at 7:00 AM.

### CRON Expression

```text
0 0 7 ? * MON-FRI
```

### Apex Code

```java
System.schedule(
    'Weekday stale check',
    '0 0 7 ? * MON-FRI',
    new StaleApplicationBatch()
);
```

Executed successfully without errors.

### What is CRON?

CRON is a time-based scheduling expression used to define when an automated job should run.

Salesforce Scheduled Apex uses CRON expressions to schedule Apex classes.

### Understanding CRON Fields

```text
Seconds Minutes Hours Day-of-month Month Day-of-week
   0       0      7       ?         *      MON-FRI
```

| Symbol | Meaning |
|---|---|
| `0` | Zero seconds or minutes |
| `*` | Every possible value |
| `?` | No specific value |
| `MON-FRI` | Monday to Friday |

### My Two Scheduled Jobs

| Job Name | CRON Expression | Schedule |
|---|---|---|
| Nightly stale check | `0 0 2 * * ?` | Every day at 2 AM |
| Weekday stale check | `0 0 7 ? * MON-FRI` | Monday–Friday at 7 AM |

Both jobs use the same `StaleApplicationBatch` class but run on different schedules.

Verified the scheduled jobs through Setup → Scheduled Jobs.

**Note:** Both schedules are configured independently. If both run close together, the batch query excludes records already marked as stale.

---

## 9. What I Learned

1. Batch Apex is useful when processing large numbers of records.
2. The `start()`, `execute()` and `finish()` methods have different responsibilities.
3. QueryLocator helps retrieve large record sets for batch processing.
4. Scheduled Apex automates the execution of Apex classes.
5. A class can implement both Batchable and Schedulable interfaces.
6. CRON expressions control the execution schedule.
7. Custom Metadata Types and Custom Settings are different.
8. Apex Jobs and Scheduled Jobs help monitor background processing.
9. Always verify the results instead of assuming that successful execution means every record was updated.

## 10. Challenges Faced

**1. Finding Recruiting Setting**

Initially, I searched under Custom Settings, but Salesforce showed no custom settings. I later found Recruiting Setting under Custom Metadata Types.

**2. Batchable Interface Compilation Error**

My first generic type declaration did not match the QueryLocator return type. I corrected the class to use `Database.Batchable<SObject>`.

**3. Verifying Batch Results**

I checked Apex Jobs and used SOQL to confirm which applications were actually marked stale.

**4. Duplicate Scheduled Job**

I executed the same scheduling code twice. Salesforce prevented a duplicate job because the first job was already scheduled.

These issues helped me understand the implementation instead of just writing Apex code.

---

## 11. Screenshot Checklist

- [x] `Day19_01_Is_Stale_Field.png`
- [x] `Day19_02_StaleApplicationBatch_Class.png`
- [x] `Day19_03_Stale_Days_Set_To_Zero.png`
- [x] `Day19_04_Batch_Execute_Anonymous.png`
- [x] `Day19_05_Apex_Batch_Completed.png`
- [x] `Day19_06_Stale_Applications_Flagged.png`
- [x] `Day19_07_Stale_Days_Restored_14.png`
- [x] `Day19_08_Nightly_Schedule_Code.png`
- [x] `Day19_09_Nightly_Scheduled_Jobs.png`
- [x] `Day19_10_Weekday_Cron_Code.png`
- [x] `Day19_11_Bonus_Weekday_Scheduled_Job.png`

---

## Final Outcome

**Day 19 completed successfully, including the bonus challenge.**

Implemented Batch Apex to identify stale applications, tested the batch manually, verified the updated records, and configured two independent Scheduled Apex jobs.

**Main concepts:** Batch Apex, Scheduled Apex, QueryLocator, CRON Expressions, Custom Metadata Types and Apex Jobs.

`#PermiesIntelliSF30`
