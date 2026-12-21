# Day 10 – The Client Sends the Sheet Again (Apex DML)

## Objective

Learn how to manage Salesforce records using Apex DML operations:

- Insert
- Update
- Upsert
- Delete
- Undelete

Today's main focus was understanding **Upsert**, a new concept for me, and learning how it handles both new and existing records.

## 1. Email as an External ID

**Configuration:**

- Opened Setup → Object Manager → Candidate.
- Navigated to Fields & Relationships.
- Edited the Email field.
- Enabled the External ID option.

**Learning:**

An External ID is a field that can identify records using an external value, such as an email address received from another system.

For reliable matching, the external ID value should be unique.

## 2. Understanding Upsert

Before today, I was familiar with inserting and updating records, but Upsert was new to me.

**What is Upsert?**

Upsert combines Insert and Update operations.

- If a matching record already exists, Salesforce updates it.
- If no matching record exists, Salesforce creates a new record.

Instead of manually checking whether a record exists, Upsert handles both situations.

### Practical Implementation

```apex
List<Candidate__c> sheet = new List<Candidate__c>{
    new Candidate__c(
        Name = 'Rahul Verma',
        Email__c = 'rahul@example.com',
        Total_Experience__c = 2.5
    ),
    new Candidate__c(
        Name = 'Meena Iyer',
        Email__c = 'meena@example.com',
        Total_Experience__c = 5
    )
};

Database.UpsertResult[] results =
    Database.upsert(sheet, Candidate__c.Email__c, false);

for (Integer i = 0; i < results.size(); i++) {
    String outcome = !results[i].isSuccess()
        ? 'FAILED: ' + results[i].getErrors()[0].getMessage()
        : (results[i].isCreated() ? 'created' : 'updated');

    System.debug(sheet[i].Name + ' -> ' + outcome);
}
```

**Results:**

| Candidate | Operation | Result |
|---|---|---|
| Rahul Verma | Update | Experience changed from 2 to 2.5 |
| Meena Iyer | Insert | New candidate created |

This was my first hands-on experience with Upsert using an External ID.

## 3. Updating Applications

**Requirement:** Move all Applied applications belonging to QA Engineer to Screening.

### Apex Code

```apex
List<Application__c> apps = [
    SELECT Id, Stage__c
    FROM Application__c
    WHERE Job_Opening__r.Name = 'QA Engineer'
    AND Stage__c = 'Applied'
];

for (Application__c app : apps) {
    app.Stage__c = 'Screening';
}

update apps;

System.debug('Applications updated: ' + apps.size());
```

**Result:** 2 applications updated successfully.

- APP-0002
- APP-0003

Both applications moved from Applied to Screening.

## 4. Delete a Candidate

Used the `delete` DML statement to delete Meena Iyer.

```apex
Candidate__c meena = [
    SELECT Id, Name
    FROM Candidate__c
    WHERE Email__c = 'meena@example.com'
    LIMIT 1
];

delete meena;

System.debug('Deleted candidate: ' + meena.Name);
```

**Result:** Meena Iyer was successfully deleted and moved to the Recycle Bin.

## 5. Undelete a Candidate

Next, I restored Meena Iyer using Apex.

```apex
List<Candidate__c> deletedCandidates = [
    SELECT Id, Name, Email__c
    FROM Candidate__c
    WHERE Email__c = 'meena@example.com'
    ALL ROWS
];

if (!deletedCandidates.isEmpty()) {
    undelete deletedCandidates;
    System.debug('Restored candidate: ' + deletedCandidates[0].Name);
}
```

**Result:** Meena Iyer was successfully restored.

**Important learning:**

- A normal SOQL query does not return deleted records.
- `ALL ROWS` allows us to retrieve deleted records.
- `undelete` restores records from the Recycle Bin.

## 6. Bonus – Duplicate External ID Test

Created a temporary candidate:

- Name: Priya S
- Email: priya.sharma@example.com
- Experience: 1 year

This email was already used by Priya Sharma.

Then attempted an Upsert using the same email as the External ID.

**Result:** Salesforce returned the duplicate matching-record error because multiple existing records matched the same External ID.

Deleted Priya S again after testing to maintain unique candidate emails.

## Key Concepts Learned

| DML Operation | Purpose |
|---|---|
| Insert | Create new records |
| Update | Modify existing records |
| Upsert | Create or update records |
| Delete | Delete records |
| Undelete | Restore deleted records |

Additional concepts:

- External ID fields
- `Database.upsert()`
- `Database.UpsertResult`
- `isCreated()`
- Partial success using the `false` parameter
- SOQL with `ALL ROWS`
- Bulk updates using a single DML statement

## Challenges and Solutions

**Challenge:** Upsert was a completely new concept for me.

**Solution:** I practised using Rahul Verma, an existing candidate, and Meena Iyer, a new candidate. This helped me understand how Salesforce decides whether to update or create a record.

**Challenge:** Understanding why duplicate External IDs cause an error.

**Solution:** Created a temporary duplicate Priya record and tested the Upsert operation. Salesforce returned an error because the matching email was not unique.

## Screenshots

1. `Day10_01_Email_External_ID.png`
2. `Day10_02_Upsert_Results.png`
3. `Day10_03_QA_Applications_Updated.png`
4. `Day10_04_Meena_Deleted.png`
5. `Day10_05_Meena_Undeleted.png`
6. `Day10_06_Duplicate_Priya_Created.png`
7. `Day10_07_Duplicate_External_ID_Error.png`
8. `Day10_08_Priya_S_Cleanup.png`

## Biggest Learning

Today I learned how Upsert simplifies data imports by handling both existing and new records using an External ID. I also gained practical experience with the complete Salesforce DML record lifecycle.

**Next: Day 11/30 – Continuing the Salesforce journey.**

#PermiesIntelliSF30 #Salesforce #Apex #DML #Upsert #CRM #LearningJourney
