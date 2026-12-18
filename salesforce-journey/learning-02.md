# Day 2 — Job Openings Management

## Challenge
PermiesIntelli Salesforce 30-Day Challenge — TalentBridge Recruitment Agency

## Objective
Build a centralized system to manage job openings, their client accounts, required experience, and job status.

## What I Built

### 1. Created a Custom Object
- Label: Job Opening
- Plural Label: Job Openings
- API Name: `Job_Opening__c`
- Record Name: Job Title
- Enabled Reports, Activities, and Search.

### 2. Created Custom Fields

| Field | Data Type | Purpose |
|---|---|---|
| Client | Lookup (Account) | Connect a job opening to a client |
| Status | Picklist | Track Open, On Hold, or Closed jobs |
| Min Experience | Number (2, 1) | Store minimum experience in years |

### 3. Created Job Opening Records

| Job Title | Client | Status | Min Experience |
|---|---|---|---|
| Salesforce Developer | Nimbus Software | Open | 2.0 |
| QA Engineer | Orbit Fintech | Open | 1.0 |
| Java Lead | Nimbus Software | Closed | 6.0 |

### 4. Created a List View
- List View Name: Open Jobs
- Filter: Status equals Open
- Displayed columns: Job Title, Client, Min Experience

### 5. Verified Account Relationship
Opened the Nimbus Software Account and checked its Job Openings related list. Verified that Salesforce Developer and Java Lead were linked to the account.

## Key Learnings
- How to create custom objects in Salesforce.
- Difference between field labels and API names.
- How Lookup Relationships connect records across objects.
- How Picklist and Number fields store structured information.
- How List Views filter and display records.
- How related lists show associated records on an Account.

## Challenges
Salesforce Setup has several configuration options, so understanding field types and relationship settings required careful attention. I completed the configuration step by step and verified the records through list views and related lists.

## Screenshots
See the `screenshot-day-02` folder for the implementation screenshots.

## Next Step
Continue with Day 3 of the PermiesIntelli Salesforce 30-Day Challenge.

#PermiesIntelliSF30 #Salesforce #LearningInPublic
