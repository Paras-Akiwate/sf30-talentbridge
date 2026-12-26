# Day 15 — Record-Level Security & Apex Managed Sharing

## Objective

The goal of Day 15 was to understand how Salesforce controls access to records using Organization-Wide Defaults (OWD), Apex Managed Sharing, and Apex sharing keywords.

### Client Requirement

TalentBridge has two clients:
- Nimbus Software
- Orbit Fintech

The requirement was that the Nimbus Software Hiring Manager must only access Nimbus Software's Job Openings and must never see Orbit Fintech's Job Openings.

---

## 1. Organization-Wide Defaults (OWD)

Changed the Default Internal Access for the Job Opening object from Public Read/Write to **Private**.

This ensures that users cannot automatically access every Job Opening record.

Also learned that Application is a detail record and its access is Controlled by Parent.

## 2. Apex Sharing Reason

Created a custom Apex Sharing Reason:

- Label: Hiring Manager
- API Name: `Hiring_Manager`

Apex Sharing Reasons help identify why a record was shared.

Unlike manual sharing, sharing records created with a custom Apex Sharing Reason can survive a change of record owner.

## 3. Hiring Manager Lookup Field

Created a Lookup(User) field on the Account object.

- Field Label: Hiring Manager
- API Name: `Hiring_Manager__c`
- Related To: User

Assigned the existing Day 5 Hiring Manager user to Nimbus Software.

Left the Hiring Manager field blank for Orbit Fintech.

## 4. Apex Managed Sharing

Created the Apex class `JobSharing`.

The class uses:

`public with sharing class JobSharing`

### What the class does

1. Collects Client Account IDs from Job Opening records.
2. Retrieves the corresponding Hiring Manager users from Account.
3. Creates Job Opening sharing records.
4. Grants Read access to the correct Hiring Manager.
5. Uses `Hiring_Manager__c` as the sharing reason.
6. Uses `Database.insert(shares, false)` to insert sharing records.

Executed the method using Execute Anonymous:

```java
JobSharing.shareWithHiringManagers([
    SELECT Id, Client__c
    FROM Job_Opening__c
]);
```

### Sharing Verification

Queried the `Job_Opening__Share` object and verified the results.

Confirmed:
- Two sharing records were created for the Hiring Manager.
- Both records had the same UserOrGroupId.
- The ParentId values were different.
- AccessLevel was Read.
- RowCause was Hiring_Manager__c.

This confirmed that the Hiring Manager received read-only access to the relevant Nimbus job records.

---

## 5. Testing Client-Level Access

Logged in as the Day 5 Hiring Manager user and tested the actual record visibility.

**Nimbus Software:**
- Salesforce Developer Job Opening was visible.
- The Hiring Manager could open its record.

**Orbit Fintech:**
- Orbit Fintech Job Openings did not appear in the list.
- The Hiring Manager could not access those jobs.

This verified that the client-level record access requirement was working.

---

## 6. Problems I Faced and How I Solved Them

### Problem 1: Finding Apex Sharing Reasons

Initially, I couldn't find Apex Sharing Reasons in the Lightning Object Manager interface.

**Solution:** Switched to Salesforce Classic and accessed the Apex Sharing Reasons setup.

### Problem 2: Hiring Manager Field Creation Error

While creating the Account lookup field, Salesforce showed a field-name error.

I also encountered a situation where Salesforce reported that `Hiring_Manager` already existed, even though it wasn't visible in the normal Fields & Relationships list.

**Solution:** Used Schema Builder to investigate the Account object. I discovered that the Lookup(User) field already existed, but its label was `User`.

Changed the field label to `Hiring Manager` while keeping the API name `Hiring_Manager__c`.

### Problem 3: Developer Console Metadata Container Error

When I tried saving the Apex class in Developer Console, I received:

`Failed to create createContainerMember for containerId=undefined`

**Solution:** Instead of repeatedly trying to create the class in Developer Console, I used Setup → Apex Classes.

The class name was already registered, so I opened the existing empty `JobSharing` class and added the code there.

### Problem 4: Verifying Sharing Records

Initially, the Developer Console Query Editor returned an unsupported sObject error when I queried `Job_Opening__Share`.

**Solution:** Checked the Query Editor configuration and successfully queried the sharing object with the correct settings.

The returned records helped verify the user, access level, parent records, and sharing reason.

### Problem 5: Understanding Actual Record Visibility

Finding a sharing record in the database was not enough to prove that the user could access the correct records.

**Solution:** Logged in as the Hiring Manager and tested both clients directly.

Nimbus jobs were accessible, while Orbit jobs were not visible.

---

## 7. Bonus Challenge — with sharing vs without sharing

The bonus challenge was to understand how Apex sharing keywords affect record-level security.

### With Sharing

```java
public with sharing class JobSharing {
```

- Enforces the current user's record-level sharing rules.
- Respects the user's access to individual records.
- Helps prevent unauthorized access to private records.

### Without Sharing

```java
public without sharing class JobSharing {
```

- Does not enforce the current user's record-level sharing rules for operations performed through that class.
- Can access records beyond the user's normal record-sharing access.
- Must be used carefully because it can expose data that should remain private.

### Purpose of the Bonus Challenge

The purpose was not simply to change a keyword. It was to understand why choosing the correct sharing mode matters when developing Salesforce applications.

In our TalentBridge scenario, the Hiring Manager should only access the jobs belonging to their assigned client.

If the class unnecessarily uses `without sharing`, it can bypass record-level restrictions and potentially expose other clients' records.

Therefore, `with sharing` is the appropriate choice for this project.

After testing the difference, I restored the original declaration:

```java
public with sharing class JobSharing {
```

This ensures the final implementation follows the intended security requirement.

**Important:** `with sharing` enforces record-level sharing, but it does not automatically enforce object-level permissions or field-level security.

---

## 8. Key Learnings

- Understood Organization-Wide Defaults and Private record access.
- Learned how Apex Managed Sharing works.
- Understood the purpose of custom Apex Sharing Reasons.
- Learned how to create sharing records using `Job_Opening__Share`.
- Practised assigning record access dynamically based on Account relationships.
- Understood the difference between `with sharing` and `without sharing`.
- Learned why record-level security is important in multi-client applications.
- Verified record access by testing with a separate Salesforce user.

## Final Outcome

Successfully implemented Apex Managed Sharing for TalentBridge.

The Nimbus Software Hiring Manager can access Nimbus job openings but cannot see Orbit Fintech job openings.

The bonus challenge also helped me understand why secure Apex development requires careful use of sharing keywords.

**Day 15 completed — Record-Level Security & Apex Managed Sharing.**</Writing
