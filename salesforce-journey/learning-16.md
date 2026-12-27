# Day 16 — When Things Go Wrong: Exceptions, Custom Exceptions & Error Logging

**Challenge:** PermiesIntelli Salesforce 30-Day Challenge  
**Day:** 16/30  
**Project:** TalentBridge

## 1. Today's Objective

The client wanted a better way to handle errors.

When something fails, users should not see complicated technical errors. Instead, developers should be able to access the actual error details for debugging.

To achieve this, I created:

- An Error Log custom object.
- A custom exception called `ApplicationException`.
- A Logger Apex class.
- A StageService Apex class.
- Two failure scenarios to test exception handling and error logging.

## 2. Error Log Custom Object

Created a custom object named **Error Log** (`Error_Log__c`) with Auto Number.

**Record Name Format:** `LOG-{00000}`

### Custom Fields

| Field Label | API Name | Data Type |
|---|---|---|
| Source | Source__c | Text (100) |
| Severity | Severity__c | Picklist |
| Message | Message__c | Long Text Area (32,768) |

**Severity Picklist Values:**
- ERROR
- WARN
- INFO

The object stores the source of the error, its severity and technical details.

## 3. ApplicationException Class

Created a custom exception to handle application-specific errors.

```java
public class ApplicationException extends Exception {}
```

**Learning:**

- A custom exception allows us to define our own application errors.
- `extends Exception` gives our class standard exception behaviour.
- It can be used to throw meaningful messages when an invalid operation is requested.

## 4. Logger Class

Created a Logger class to store technical error information in the Error Log object.

```java
public without sharing class Logger {

    public static void error(String source, Exception e) {
        insert new Error_Log__c(
            Source__c = source,
            Severity__c = 'ERROR',
            Message__c = e.getTypeName() + ': ' +
                         e.getMessage() + '\n' +
                         e.getStackTraceString()
        );
    }
}
```

**Learning:**

- `getTypeName()` identifies the exception type.
- `getMessage()` provides the actual error message.
- `getStackTraceString()` provides information about where the error occurred.
- `without sharing` allows the class to operate without enforcing record-level sharing rules.

Note: `without sharing` does not automatically bypass object permissions or field-level security.

## 5. StageService Class

Created a service class to manage application stage changes.

```java
public with sharing class StageService {

    public static final Set<String> STAGES = new Set<String>{
        'Applied', 'Screening', 'Interview',
        'Offered', 'Hired', 'Rejected'
    };

    public static Integer moveAll(Set<Id> applicationIds, String stage) {

        if (!STAGES.contains(stage)) {
            throw new ApplicationException('Unknown stage: ' + stage);
        }

        List<Application__c> apps = new List<Application__c>();

        for (Id appId : applicationIds) {
            apps.add(new Application__c(
                Id = appId,
                Stage__c = stage
            ));
        }

        try {
            update apps;
            return apps.size();

        } catch (DmlException e) {
            Logger.error('StageService.moveAll', e);
            return 0;
        }
    }
}
```

**Important concepts:**

- `with sharing`: Enforces record-level sharing rules for the service class.
- `Set<String>`: Stores the allowed application stages.
- `throw`: Raises a custom exception when an invalid stage is provided.
- `try`: Executes the database update.
- `catch`: Handles a DML exception.
- `return 0`: Indicates that the update failed without exposing the technical error to the caller.

## 6. Testing Scenario 1 — Invalid Stage

Tested the service using an invalid stage: `Interviewing`.

```java
try {
    StageService.moveAll(new Set<Id>(), 'Interviewing');

} catch (ApplicationException e) {
    System.debug('User-friendly message: ' + e.getMessage());
}
```

**Debug Output:**

```text
User-friendly message: Unknown stage: Interviewing
```

**Result:** Passed.

The custom exception correctly identified the invalid stage and returned a meaningful message.

## 7. Testing Scenario 2 — Failed Database Update

To test actual error logging, I used an existing Load Test application.

First, I identified five Load Test applications and selected Load Test 1.

Then I deleted that application intentionally.

```java
Id appId = 'a02g700000HsmAjAAJ';

Application__c app = [
    SELECT Id
    FROM Application__c
    WHERE Id = :appId
];

delete app;
```

Next, I passed the deleted application's ID to StageService.

```java
Id deletedAppId = 'a02g700000HsmAjAAJ';

Integer result = StageService.moveAll(
    new Set<Id>{deletedAppId},
    'Interview'
);

System.debug('Records updated: ' + result);
```

**Debug Output:**

```text
Records updated: 0
```

The database update failed because the application had already been deleted.

StageService caught the DML exception and called Logger to save the technical details.

### Verified Error Log Record

| Field | Actual Result |
|---|---|
| Error Number | LOG-00001 |
| Source | StageService.moveAll |
| Severity | ERROR |
| Exception | System.DmlException |
| Error | ENTITY_IS_DELETED |

The Message field also contained the stack trace, including the StageService line where the error occurred.

**Result:** Passed.

The Error Log record was successfully created and verified in Salesforce.

## 8. Problems Faced and How I Solved Them

### Problem 1 — Understanding Custom Exceptions

Initially, I was not familiar with custom exceptions or how they differ from normal Apex exceptions.

**Solution:** I understood that extending the standard `Exception` class allows us to create application-specific exceptions and throw meaningful messages.

### Problem 2 — Deleting an Application Using Only Its ID

My first attempt was:

```java
Id appId = 'a02g700000HsmAjAAJ';
delete appId;
```

Salesforce returned:

```text
DML requires SObject or SObject list type: Id
```

**Solution:** I queried the Application record first and then deleted the SObject record.

### Problem 3 — Testing a Failed Database Update

I needed a reliable way to produce a real DML exception.

**Solution:** I intentionally deleted one Load Test application and then attempted to update it through StageService. This produced the expected `ENTITY_IS_DELETED` exception.

### Problem 4 — Verifying the Logger

Returning `0` alone did not prove that the error was stored.

**Solution:** I opened the Error Logs tab and verified the actual record, including Source, Severity and Message.

## 9. Bonus Challenge

**Q1. Why is Logger declared `without sharing`?**

It allows Logger to create error records without enforcing record-level sharing restrictions of the running user.

**Q2. Why does the log survive here, but not if the exception is thrown again after logging?**

The DML exception is caught, so the transaction can complete and the log insert can commit. If an exception escapes and causes the transaction to roll back, the log insert is rolled back too.

## 10. Key Learnings

Today I learned:

1. How to create and use custom exceptions in Apex.
2. How to use `try-catch` for handling DML exceptions.
3. How to build a reusable Logger class.
4. How to store technical error details in a custom object.
5. The difference between `with sharing` and `without sharing`.
6. Why a caught exception and a rethrown exception can have different transaction outcomes.
7. Why developers should log technical details instead of exposing them directly to users.

## 11. Final Outcome

Successfully completed the Day 16 implementation.

- Created the Error Log custom object and three fields.
- Created ApplicationException, Logger and StageService.
- Tested invalid stage handling.
- Tested a failed database update.
- Verified that the technical exception and stack trace were stored in Error Logs.
- Completed the bonus challenge.

**Biggest Learning:** Good error handling means giving users understandable messages while keeping enough technical information for developers to investigate and fix problems.

**Next:** Day 17/30 — Continuing the PermiesIntelli Salesforce 30-Day Challenge.

GitHub Repository: https://github.com/Paras-Akiwate/sf30-talentbridge

#PermiesIntelliSF30
