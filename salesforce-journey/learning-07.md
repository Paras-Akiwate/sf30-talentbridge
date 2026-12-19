# Day 7 – Import Day: Your First Apex

## Objective

Load three new candidates into TalentBridge using Apex and handle invalid data without losing valid records.

The client requested three candidates for the Salesforce Developer job. One candidate had invalid experience data, which triggered the validation rule created on Day 4.

## 1. Concepts Learned

- **Apex:** Salesforce's programming language used to execute business logic.
- **DML Operations:** Operations such as `insert`, `update`, and `delete` to manipulate Salesforce records.
- **All-or-None:** A normal DML operation fails completely if one record in the batch fails.
- **Partial Success:** `Database.insert(records, false)` allows valid records to be saved while invalid records are rejected.
- **SaveResult:** Helps identify whether individual records were successfully inserted.
- **Debug Logs:** Used to inspect execution results and errors.

## 2. Developer Console Setup

Enabled Developer Console from Salesforce Setup.

Opened:

Gear Icon → Developer Console → Debug → Open Execute Anonymous Window.

Used the Execute Anonymous Window to run Apex code.

## 3. Initial Apex Execution – All-or-None

Created three Candidate records:

| Candidate | Email | Experience |
|---|---|---:|
| Rahul Verma | rahul@example.com | 2 |
| Anita Das | anita@example.com | 4 |
| Kiran Kumar | kiran@example.com | -1 |

Executed the following DML statement:

```java
insert people;
```

### Result

The execution failed with:

```text
System.DmlException: Insert failed.
FIELD_CUSTOM_VALIDATION_EXCEPTION:
Experience cannot be negative: [Total_Experience__c]
```

The Day 4 validation rule rejected Kiran's negative experience.

Because normal `insert` uses all-or-none behaviour, none of the three candidates were saved.

## 4. Fixed the Code – Partial Success

Replaced the normal insert statement with:

```java
Database.SaveResult[] results = Database.insert(people, false);
```

Used a loop to identify failed records:

```java
for (Integer i = 0; i < results.size(); i++) {
    if (!results[i].isSuccess()) {
        System.debug(
            people[i].Name + ': ' +
            results[i].getErrors()[0].getMessage()
        );
    }
}
```

This allowed Salesforce to insert valid records and report errors for invalid records.

### Result

- Rahul Verma – Successfully inserted.
- Anita Das – Successfully inserted.
- Kiran Kumar – Rejected due to negative experience.

## 5. Created Applications Automatically

Queried the Salesforce Developer Job Opening:

```java
Job_Opening__c job = [
    SELECT Id FROM Job_Opening__c
    WHERE Name = 'Salesforce Developer'
    LIMIT 1
];
```

Created applications only for successfully inserted candidates:

```java
List<Application__c> apps = new List<Application__c>();

for (Candidate__c c : people) {
    if (c.Id != null) {
        apps.add(new Application__c(
            Job_Opening__c = job.Id,
            Candidate__c = c.Id
        ));
    }
}

insert apps;

System.debug(apps.size() + ' applications created');
```

### Result

```text
2 applications created
```

Two applications were automatically created for Rahul and Anita.

## 6. Corrected Kiran's Data

After checking the invalid record, the client confirmed that Kiran Kumar actually had one year of experience.

Manually created Kiran's Candidate record with:

- Name: Kiran Kumar
- Email: kiran@example.com
- Total Experience: 1

Then manually created his Application and linked it to the Salesforce Developer job.

## 7. Final Verification

Checked the Salesforce Developer Job Opening.

**Final Applicant Count: 4**

| Candidate | Application Creation |
|---|---|
| Priya Sharma | Existing record |
| Rahul Verma | Created using Apex |
| Anita Das | Created using Apex |
| Kiran Kumar | Created manually after data correction |

The Roll-Up Summary field automatically updated the Applicant Count to 4.

## 8. Challenges Faced

The initial Apex insert failed because Kiran's negative experience violated the validation rule created on Day 4.

Initially, all three candidates were rejected because normal DML insert uses all-or-none behaviour.

I fixed this using `Database.insert(people, false)` and `Database.SaveResult[]` to identify failed records and continue with valid ones.

## 9. Key Learnings

- How to execute Apex using Developer Console.
- How to insert multiple records using Apex.
- Difference between normal DML insert and partial-success insert.
- How to use `Database.SaveResult[]` and `getErrors()`.
- How to create related records using Apex.
- How validation rules protect Salesforce data.
- How to use debug logs to identify and investigate errors.

## 10. Screenshots

1. `Day7_01_Developer_Console_Enabled.png`
2. `Day7_02_All_Or_None_Failure.png`
3. `Day7_03_Partial_Success_Log.png`
4. `Day7_04_Candidates_Inserted.png`
5. `Day7_05_Apex_Applications.png`
6. `Day7_06_Kiran_Corrected_Data.png`
7. `Day7_07_Final_Applicant_Count.png`

---

**Day 7 Status: Completed**

Successfully used Apex to insert candidates, handle invalid data through partial success, and create related applications.

**Challenge:** #PermiesIntelliSF30  
**Project:** TalentBridge – Recruitment Management System
