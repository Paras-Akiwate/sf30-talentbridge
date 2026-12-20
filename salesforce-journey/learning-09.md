# Day 9 – Questions the Client Asks (SOQL)

## Objective

Use SOQL to answer three business questions:

1. Which open jobs have no applicants?
2. How many applications are at each stage?
3. Who is in the Interview stage, and which client is the job associated with?

Also practise parent-to-child queries, aggregate queries, and bind variables.

## 1. Open Jobs With No Applicants

**Query:**

```sql
SELECT Name, Client__r.Name
FROM Job_Opening__c
WHERE Status__c = 'Open' AND Applicant_Count__c = 0
```

**Result:** Query executed successfully and returned 0 records.

**Learning:** A zero-row result is meaningful. It indicates that no open job currently has zero applicants.

## 2. Applications in the Interview Stage

**Query:**

```sql
SELECT Name, Candidate__r.Name, Job_Opening__r.Name,
       Job_Opening__r.Client__r.Name
FROM Application__c
WHERE Stage__c = 'Interview'
```

**Result:** Priya Sharma appeared in the Interview stage.

**Learning:** Used child-to-parent relationships with `__r` to access Candidate, Job Opening, and Client information.

## 3. Parent-to-Child Query (Subquery)

**Query:**

```sql
SELECT Name,
    (SELECT Name, Stage__c, Candidate__r.Name
     FROM Applications__r)
FROM Job_Opening__c
```

**Result:** Successfully retrieved related applications under job openings. The returned application records included:

- APP-0003 – Applied
- APP-0002 – Applied

**Learning:** Parent-to-child queries use a child relationship name followed by `__r` to retrieve related child records.

## 4. Aggregate SOQL – Count by Stage

**Apex Code:**

```apex
for (AggregateResult row : [
    SELECT Stage__c, COUNT(Id) total
    FROM Application__c
    GROUP BY Stage__c
]) {
    System.debug(row.get('Stage__c') + ': ' + row.get('total'));
}
```

**Result:**

| Stage | Application Count |
|---|---:|
| Applied | 5 |
| Interview | 1 |
| **Total** | **6** |

**Learning:** Used `GROUP BY`, `COUNT()` and `AggregateResult` to summarize application records by stage.

## 5. Bonus – Bind Variables

**Apex Code:**

```apex
Decimal minYears = 2;

List<Candidate__c> experiencedCandidates = [
    SELECT Name, Email__c, Total_Experience__c
    FROM Candidate__c
    WHERE Total_Experience__c >= :minYears
];

System.debug(experiencedCandidates);
```

**Result:**

| Candidate | Experience |
|---|---:|
| Priya Sharma | 3 years |
| Rahul Verma | 2 years |
| Anita Das | 4 years |

**Learning:**

- `:minYears` passes an Apex variable into a SOQL query.
- Bind variables separate query structure from values.
- They help prevent SOQL injection and make queries easier to maintain.

## Key Concepts Learned

- SOQL filtering using `WHERE`.
- Child-to-parent relationship queries.
- Parent-to-child relationship queries and subqueries.
- Aggregate functions such as `COUNT()`.
- Grouping records using `GROUP BY`.
- Accessing aggregate values through `AggregateResult`.
- Using Apex bind variables in SOQL.

## Challenges and Solutions

**Challenge:** Understanding relationship queries and how to retrieve related records.

**Solution:** Practised both child-to-parent and parent-to-child queries using the Candidate, Application, and Job Opening objects created in earlier days.

**Challenge:** Understanding how grouped query results are accessed in Apex.

**Solution:** Used `AggregateResult` and `row.get()` to retrieve the stage and count.

## Screenshots

1. `Day9_01_Open_Jobs_No_Applicants.png`
2. `Day9_02_Interview_Applications.png`
3. `Day9_03_Parent_Child_Subquery.png`
4. `Day9_04_Application_Count_By_Stage.png`
5. `Day9_05_Bind_Variable_Query.png`

## Biggest Learning

SOQL is more than retrieving records. It can connect related objects, filter business data, and generate useful summaries for real-world business requirements.

**Next:** Day 10 – Duplicate Prevention.

#PermiesIntelliSF30 #Salesforce #SOQL #Apex #CRM #LearningJourney
