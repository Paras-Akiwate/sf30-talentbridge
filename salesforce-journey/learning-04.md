# Day 4 — Validation Rules & Formula Fields

## Challenge
PermiesIntelli Salesforce 30-Day Challenge — TalentBridge Recruitment Agency

## Objective
Improve data quality and enforce recruitment business rules using Salesforce Validation Rules and Formula Fields.

## What I Built

### 1. Candidate Experience Validation Rule

- Object: Candidate
- Rule Name: `Experience_Not_Negative`
- Purpose: Prevent recruiters from entering negative experience values.
- Formula:

```sql
Total_Experience__c < 0
```

- Error Message: `Experience cannot be negative.`
- Error Location: Total Experience field.

**Testing:** Tried entering `-2` years for Sneha Rao. Salesforce blocked the entry and displayed the validation error. Restored her experience to `0.0`.

### 2. Application Validation Rule

- Object: Application
- Rule Name: `Job_Must_Be_Open`
- Purpose: Prevent new applications for closed job openings.
- Formula:

```sql
AND(
    ISNEW(),
    ISPICKVAL(Job_Opening__r.Status__c, "Closed")
)
```

- Error Message: `This job is closed and cannot take new applications.`
- Error Location: Top of Page.

**Testing:** Tried creating a new application for the closed Java Lead position. Salesforce blocked the record successfully.

### 3. Formula Checkbox Field — Meets Experience

- Object: Application
- Field Label: Meets Experience
- Field Name: `Meets_Experience`
- Data Type: Formula
- Return Type: Checkbox

**Formula:**

```sql
Candidate__r.Total_Experience__c >= Job_Opening__r.Min_Experience__c
```

**Purpose:** Automatically checks whether a candidate meets the minimum experience required for a job opening.

### 4. Verified Formula Result
| Application | Candidate | Experience | Required | Result |
|---|---|---:|---:|---|
| APP-0001 | Priya Sharma | 3.0 | 2.0 | TRUE |
| APP-0002 | Arjun Reddy | 1.5 | 1.0 | TRUE |
| APP-0003 | Sneha Rao | 0.0 | 1.0 | FALSE |

Verified all three results in the Application records.

## Key Learnings

- How Salesforce Validation Rules protect data quality.
- How comparison operators validate numeric field values.
- How `AND()` combines multiple conditions.
- How `ISNEW()` identifies newly created records.
- How `ISPICKVAL()` checks a picklist value.
- How Formula Fields calculate values automatically.
- How cross-object formulas access related records through relationship fields.
- How Checkbox Formula Fields return TRUE or FALSE.

## Bonus Learning — Why Use ISNEW()?

The `ISNEW()` function ensures that the validation rule applies only when a new Application record is created.

Without `ISNEW()`, users could also be blocked from editing existing applications if their associated job opening becomes Closed later.

Using `ISNEW()` allows existing application records to remain editable while preventing new applications for closed jobs.

## Challenges

Understanding cross-object formula syntax and validation rule conditions was challenging at first.

I worked through the formulas step by step, checked their syntax, and tested them using actual Candidate and Application records.

## Screenshots

See the `screenshot-day-04` folder for implementation and testing screenshots.

1. `Day4_01_Experience_Not_Negative.png`
2. `Day4_02_Negative_Experience_Blocked.png`
3. `Day4_03_Job_Must_Be_Open.png`
4. `Day4_04_Closed_Job_Application_Blocked.png`
5. `Day4_05_Meets_Experience_Formula.png`
6. `Day4_06_Meets_Experience_Results.png`
7. `Day4_07_ISNEW_Bonus_Explanation.png` (optional)

## Next Step

Continue with Day 5 of the PermiesIntelli Salesforce 30-Day Challenge.

#PermiesIntelliSF30 #Salesforce #LearningInPublic
