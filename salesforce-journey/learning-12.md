# Day 12 – Apex Triggers and Handler Class

## Objective
Prevent duplicate job applications and automatically close a job when a candidate is hired.

## 1. What I Built

- Created an Apex handler class named `ApplicationTriggerHandler`.
- Created an Apex trigger named `ApplicationTrigger` on `Application__c`.
- Used a SOQL query to check whether a candidate has already applied for the same job.
- Used `addError()` to block duplicate applications.
- Automatically changed the related Job Opening status to `Closed` when an application moved to `Hired`.

## 2. Key Concepts Learned

- **Apex Triggers:** Execute code automatically when records are inserted or updated.
- **Handler Class:** Keeps business logic separate from trigger code.
- **Trigger.new:** Provides the new versions of records being processed.
- **Trigger.oldMap:** Provides previous record values.
- **Set:** Helps collect unique IDs and avoid duplicate processing.
- **SOQL:** Retrieves existing application records.
- **addError():** Prevents a record from being saved when a condition is violated.
- **Bulk-safe Apex:** Handles multiple records efficiently.

## 3. Testing and Results

### Test 1: Block Duplicate Applications

- Tried creating another application for Arjun on the QA Engineer job.
- Salesforce displayed the error:

`This candidate has already applied for this job.`

**Result:** Duplicate application successfully blocked.

### Test 2: Automatically Close Filled Jobs

- Opened Priya's Salesforce Developer application.
- Changed the application stage to `Hired`.
- Saved the application.
- Checked the related Salesforce Developer Job Opening.

**Result:** Job status automatically changed to `Closed`.

## 4. Bonus Challenge – Understanding the Logic

**Q1. Why does the trigger only call the handler?**

To keep trigger code clean and separate business logic for easier maintenance and testing.

**Q2. Why compare with `oldMap`?**

To detect when the application changes to Hired, rather than running the job-closing logic every time an already-hired application is updated.

## 5. Biggest Learning

I learned how Apex triggers and handler classes work together to automate business processes. I also understood why keeping trigger logic separate and writing bulk-safe code is important in Salesforce development.

## 6. Screenshots

1. `Day12_01_ApplicationTriggerHandler.png`
2. `Day12_02_ApplicationTrigger.png`
3. `Day12_03_Duplicate_Blocked.png`
4. `Day12_04_Job_Automatically_Closed.png`

## 7. Next Step

Continue with Day 13 of the PermiesIntelli Salesforce 30-Day Challenge.

**Challenge:** #PermiesIntelliSF30
