# Day 18 — Work in the Background: Queueable Apex

## Objective

The goal of Day 18 was to calculate a Profile Score for every candidate using Queueable Apex.

The scoring process runs asynchronously in the background so recruiters do not have to wait while Salesforce calculates candidate scores.

## 1. Profile Score Field

Created a custom field on Candidate:

- Field Label: Profile Score
- API Name: `Profile_Score__c`
- Data Type: Number
- Length: 3
- Decimal Places: 0

### Scoring criteria

| Profile detail | Points |
|---|---:|
| Email available | 25 |
| Phone available | 25 |
| Experience greater than 0 | 25 |
| At least one Application | 25 |
| **Maximum score** | **100** |

## 2. Queueable Apex Class

Created `CandidateScoringJob`, implementing the Queueable interface.

```java
public with sharing class CandidateScoringJob implements Queueable {

    private final Set<Id> candidateIds;

    public CandidateScoringJob(Set<Id> candidateIds) {
        this.candidateIds = candidateIds;
    }

    public void execute(QueueableContext context) {

        List<Candidate__c> people = [
            SELECT Id, Email__c, Phone__c, Total_Experience__c,
                (SELECT Id FROM Applications__r LIMIT 1)
            FROM Candidate__c
            WHERE Id IN :candidateIds
        ];

        for (Candidate__c c : people) {

            Integer score = 0;

            if (String.isNotBlank(c.Email__c)) {
                score += 25;
            }

            if (String.isNotBlank(c.Phone__c)) {
                score += 25;
            }

            if (c.Total_Experience__c != null &&
                c.Total_Experience__c > 0) {
                score += 25;
            }

            if (!c.Applications__r.isEmpty()) {
                score += 25;
            }

            c.Profile_Score__c = score;
        }

        update people;
    }
}
```

### What I learned

- `implements Queueable` makes a class eligible for asynchronous execution.
- The constructor receives candidate record IDs.
- `execute()` performs the background processing.
- `System.enqueueJob()` submits the job to Salesforce.
- The returned Job ID can be monitored in Setup → Apex Jobs.

## 3. Manual Queueable Execution

Used Execute Anonymous to submit all existing candidates:

```java
Set<Id> everyone = new Map<Id, Candidate__c>(
    [SELECT Id FROM Candidate__c]
).keySet();

Id jobId = System.enqueueJob(
    new CandidateScoringJob(everyone)
);

System.debug('Queued job ' + jobId);
```

Salesforce returned a Queueable Job ID, and the job status changed to Completed in Apex Jobs.

I also checked candidate records using SOQL and found scores such as 75 and 50.

## 4. Automatic Execution Using a Trigger

Created `CandidateTrigger`:

```java
trigger CandidateTrigger on Candidate__c (after insert) {
    System.enqueueJob(
        new CandidateScoringJob(Trigger.newMap.keySet())
    );
}
```

Whenever a new candidate is inserted, the trigger submits a Queueable job for that candidate.

### Actual test

Created a candidate named `Queueable Test Candidate` with:

- Email: queueabletest@example.com
- Phone: 9876543210
- Experience: 2 years

The candidate automatically received a Profile Score of **75**.

The missing 25 points were because the candidate did not have an Application record.

## 5. Bonus Challenge — Why After Insert Instead of After Update?

The trigger runs only after insert because the requirement is to calculate the score when a new candidate is created.

Our Queueable class itself performs:

```java
update people;
```

If the trigger also ran after update, this update could enqueue another Queueable job, causing repeated processing.

Using only `after insert` avoids that unnecessary recursion.

**Important:** If candidate details change later, the score will not automatically recalculate with this trigger. A separate update strategy would be needed.

## 6. Bonus — Queueable Apex Test Class

Created `CandidateScoringJobTest`:

```java
@isTest
private class CandidateScoringJobTest {

    @isTest
    static void scoresCandidateCorrectly() {

        Candidate__c candidate = new Candidate__c(
            Name = 'Queueable Test',
            Email__c = 'test@example.com',
            Phone__c = '9876543210',
            Total_Experience__c = 2
        );

        insert candidate;

        Test.startTest();

        System.enqueueJob(
            new CandidateScoringJob(
                new Set<Id>{candidate.Id}
            )
        );

        Test.stopTest();

        Candidate__c result = [
            SELECT Profile_Score__c
            FROM Candidate__c
            WHERE Id = :candidate.Id
        ];

        System.assertEquals(
            75,
            result.Profile_Score__c,
            'Candidate should receive a score of 75.'
        );
    }
}
```

### Understanding the test methods

- `Test.startTest()` creates a fresh testing context for the asynchronous operation.
- `System.enqueueJob()` submits the Queueable job.
- `Test.stopTest()` executes the queued asynchronous work during the test.
- `System.assertEquals()` checks whether the actual score matches the expected score.

**Test status:** The test class was saved and compiled. The final test execution result should be recorded after confirming the method passes in the Developer Console Tests tab.

## 7. Problems Faced

1. Understanding how Queueable Apex works and how it differs from normal synchronous Apex.
2. Understanding how `System.enqueueJob()` submits a job and how to monitor it through Apex Jobs.
3. Understanding why the score was 75 instead of 100. The candidate had email, phone and experience, but no Application.
4. Understanding why the trigger should run only after insert.
5. Understanding the difference between saving/compiling a test class and actually executing the test.

## 8. Key Learnings

- Queueable Apex is useful for time-consuming background operations.
- A Queueable job can accept record IDs through its constructor.
- Salesforce provides a Job ID to monitor asynchronous execution.
- Triggers can submit Queueable jobs automatically.
- Test classes verify asynchronous processing using `Test.startTest()` and `Test.stopTest()`.
- Trigger recursion and unnecessary background jobs should be avoided.

## Final Outcome

Successfully created the Profile Score field, implemented Queueable Apex, executed manual scoring, and configured automatic scoring for newly inserted candidates.

The new candidate received a score of 75 automatically.

**GitHub Repository:**  
https://github.com/Paras-Akiwate/sf30-talentbridge

**Challenge:** PermiesIntelli Salesforce 30-Day Challenge  
**Day:** 18/30 — Work in the Background

#PermiesIntelliSF30 #Salesforce #Apex #QueueableApex #SalesforceDevelopment #LearningInPublic
