# Day 8 – Duplicate Candidates

## Objective
Build a reusable Apex class using Lists, Sets, and Maps to identify duplicate candidate email addresses, even when email formatting differs.

## 1. Client Requirement
Recruiters were accidentally creating duplicate candidate records, sometimes entering the same email address with different capitalization. The goal was to identify duplicate emails and avoid contacting the same person multiple times.

## 2. Practical Implementation

### Step 1: Created a Duplicate Candidate
- Created a temporary candidate named **Priya S**.
- Used the same email address as Priya Sharma.
- Salesforce automatically displayed the email in lowercase.

### Step 2: Created Apex Class
Created an Apex class named `CandidateDuplicates`.

Implemented two reusable methods:

**byEmail()**
- Accepts a list of Candidate records.
- Groups candidates by email address using a Map.
- Skips blank email addresses.
- Uses `trim()` and `toLowerCase()` to normalize email values.

**duplicateEmails()**
- Calls the `byEmail()` method.
- Checks which email groups contain more than one candidate.
- Returns duplicate email addresses in a Set.

### Step 3: Executed and Tested
Executed the following Apex code using Execute Anonymous:

```java
List<Candidate__c> everyone = [
    SELECT Id, Name, Email__c
    FROM Candidate__c
];

System.debug(CandidateDuplicates.duplicateEmails(everyone));
```

**Debug Output:**

```text
{priya.sharma@example.com}
```

The output successfully identified Priya's duplicate email address.

### Step 4: Cleanup
- Deleted the temporary duplicate candidate **Priya S**.
- Kept the original **Priya Sharma** record.
- Prepared the org for the upcoming unique-email validation task.

## 3. Key Concepts Learned

| Concept | Purpose |
|---|---|
| List | Stores multiple records |
| Set | Stores unique values |
| Map | Stores key-value pairs |
| containsKey() | Checks whether a Map contains a key |
| trim() | Removes leading and trailing spaces |
| toLowerCase() | Converts text to lowercase |
| String.isBlank() | Checks for blank or whitespace-only strings |

## 4. Bonus Challenge

**Q1. Why do we use `toLowerCase()` and `trim()`?**

`toLowerCase()` makes email comparison case-insensitive, while `trim()` removes leading and trailing spaces.

**Q2. Why does `duplicateEmails()` return a Set instead of a List?**

A Set stores only unique values, ensuring each duplicate email appears only once.

## 5. Biggest Learning
Lists, Sets, and Maps make it easier to organize, group, and identify duplicate records in Apex. Normalizing email addresses before comparison helps detect duplicates more reliably.

## 6. Screenshots

1. `Day8_01_Duplicate_Email_Detected.png`
2. `Day8_02_Candidate_Duplicates_Class.png`
3. `Day8_03_Duplicate_Candidate_Deleted.png`

## 7. Next Step
Day 9 – Continuing the Salesforce 30-Day Challenge.

**Challenge:** PermiesIntelli Salesforce 30-Day Challenge  
**Hashtag:** #PermiesIntelliSF30
