# Day 3 — Candidates & Applications Management

## Challenge
PermiesIntelli Salesforce 30-Day Challenge — TalentBridge Recruitment Agency

## Objective
Build a Candidate and Application management system to track candidates applying for different job openings and monitor application stages.

## What I Built

### 1. Created the Candidate Custom Object
- Label: Candidate
- Plural Label: Candidates
- API Name: `Candidate__c`
- Record Name: Candidate Name
- Data Type: Text
- Enabled Reports and Search.
- Created a Candidate tab.

### 2. Created Candidate Fields

| Field | Data Type | Purpose |
|---|---|---|
| Email | Email | Store candidate email addresses |
| Phone | Phone | Store candidate contact numbers |
| Total Experience | Number (2, 1) | Store experience in years |

### 3. Created the Application Custom Object
- Label: Application
- Plural Label: Applications
- API Name: `Application__c`
- Record Name: Application Number
- Data Type: Auto Number
- Display Format: `APP-{0000}`
- Starting Number: 1
- Enabled Reports and Activities.
- Created an Application tab.

### 4. Created Master-Detail Relationships

Created two Master-Detail relationship fields on the Application object:

| Field | Related Object | Purpose |
|---|---|---|
| Job Opening | Job Opening | Connect an application to a job opening |
| Candidate | Candidate | Connect an application to a candidate |

The Application object works as a junction object between Candidate and Job Opening.

### 5. Created the Stage Picklist

Created a Stage field on the Application object with these values:

- Applied (Default)
- Screening
- Interview
- Offered
- Hired
- Rejected

### 6. Created the Applicant Count Roll-Up Summary

On the Job Opening object, created a Roll-Up Summary field:

- Field Label: Applicant Count
- Summary Type: COUNT
- Summarized Object: Applications
- Filter Criteria: All records

This field automatically counts the applications linked to each job opening.

### 7. Created Candidate Records

| Candidate | Email | Total Experience |
|---|---|---|
| Priya Sharma | priya.sharma@example.com | 3.0 years |
| Arjun Reddy | arjun.reddy@example.com | 1.5 years |
| Sneha Rao | sneha.rao@example.com | 0.0 years |

### 8. Created Application Records

| Application | Job Opening | Candidate | Stage |
|---|---|---|---|
| APP-0001 | Salesforce Developer | Priya Sharma | Applied |
| APP-0002 | QA Engineer | Arjun Reddy | Applied |
| APP-0003 | QA Engineer | Sneha Rao | Applied |

### 9. Verified Applicant Count

Opened the QA Engineer record and verified its Applicant Count field.

**Expected and verified result: 2**

Both Arjun Reddy and Sneha Rao have applied for the QA Engineer position.

## Bonus Challenge — Roll-Up Summary on Account

Explored whether a Roll-Up Summary field could be created on the Account object to count related Job Openings.

The relationship between Account and Job Opening is a Lookup Relationship. Salesforce Roll-Up Summary fields require a Master-Detail relationship between the master and detail objects.

Therefore, a standard Roll-Up Summary field cannot directly count Job Openings on Account through the existing Lookup relationship.

## Key Learnings

- How to create Custom Objects and custom fields.
- How Auto Number fields generate unique application numbers.
- Difference between Lookup and Master-Detail Relationships.
- How to create a junction object using two Master-Detail relationships.
- How Picklist fields manage application stages.
- How Roll-Up Summary fields calculate related record counts.
- How to verify relationships and record counts in Salesforce.

## Challenges

Understanding how Master-Detail Relationships work with a junction object was a new concept for me. I configured both relationships step by step and tested them by creating application records.

I also learned why a Roll-Up Summary field works with Master-Detail relationships but not directly with a Lookup relationship.

## Screenshots

See the `screenshot-day-03` folder for all nine implementation screenshots.

## Next Step

Continue with Day 4 of the PermiesIntelli Salesforce 30-Day Challenge and explore more Salesforce features.

---

**Learning in public, one day at a time!**

#PermiesIntelliSF30 #Salesforce #LearningInPublic #BCAStudent #JavaFullStack
