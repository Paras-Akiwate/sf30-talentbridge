# Day 11 – Hitting the Limits (Governor Limits & Bulkification)

## Objective
Understand Salesforce Governor Limits, intentionally trigger the SOQL 101 error, and rewrite the code to make it bulk-safe.

## 1. Loading 150 Candidates

Created a new Job Opening named `Bulk Test Job` for Orbit Fintech.

- Created 150 Candidate records using Apex.
- Created 150 related Application records.
- Used only 3 DML statements for 301 records.
- Verified the Applicant Count was 150.

## 2. Understanding the Governor Limit

Executed poorly written Apex code that performed a SOQL query inside a loop.

The inner query retrieved each candidate's experience separately.

**Result:** Received the expected error:

`System.LimitException: Too many SOQL queries: 101`

### What caused the error?

The inner SOQL query executed repeatedly for each Application record. Salesforce allows a maximum of 100 SOQL queries per transaction in this context.

## 3. Fix Using a Relationship Query

Rewrote the code using a relationship query:

```apex
for (Application__c a : [
    SELECT Id, Candidate__r.Total_Experience__c
    FROM Application__c
]) {
    System.debug(a.Candidate__r.Total_Experience__c);
}

System.debug(
    'Queries used: ' + Limits.getQueries() +
    ' of ' + Limits.getLimitQueries()
);
```

**Result:** Retrieved candidate experience using a single SOQL query instead of querying separately inside the loop.

## 4. Bonus – Using Set and Map

Practised another bulk-safe approach:

- Collected Candidate IDs using `Set<Id>`.
- Retrieved candidates using one SOQL query with `IN`.
- Stored the records in `Map<Id, Candidate__c>`.
- Accessed candidate records using their IDs.

This approach used two SOQL queries.

## 5. Comparison

| Approach | SOQL Queries |
|---|---:|
| Bad code | 101+ (limit exceeded) |
| Relationship query | 1 |
| Set + Map approach | 2 |

## 6. Key Learnings

- Understanding Salesforce Governor Limits.
- Why SOQL queries should not be written inside loops.
- How to write bulk-safe Apex code.
- Using relationship queries to retrieve related records.
- Working with Sets and Maps.
- Using `Limits.getQueries()` and `Limits.getLimitQueries()` to monitor query usage.

**My biggest takeaway:** Code that works for a few records may fail with hundreds. Bulkification helps make Apex efficient and scalable.

## 7. Screenshots

1. `Day11_01_Bulk_150_Records_Created.png`
2. `Day11_02_Bulk_Test_Job_Applicant_Count.png`
3. `Day11_03_SOQL_101_Error.png`
4. `Day11_04_Bulk_Safe_Relationship_Query.png`
5. `Day11_05_Set_Map_Bulk_Safe.png`

---

**Challenge:** PermiesIntelli Salesforce 30-Day Challenge  
**Day:** 11/30
