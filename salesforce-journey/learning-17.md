# Day 17/30 — Settings the Client Can Change

## Topic: Custom Metadata Types

### Objective
The goal was to control the maximum number of active applications a candidate can have without hard-coding the limit in Apex.

### What I Built

1. Created a Custom Metadata Type called `Recruiting_Setting__mdt`.
2. Created two Number fields:
   - `Max_Active_Applications__c`
   - `Stale_After_Days__c`
3. Created a Default record with:
   - Max Active Applications = 1
   - Stale After Days = 14
4. Created the `RecruitingSettings` Apex class to read the configuration using `getInstance('Default')`.
5. Added safe fallback values (3 and 14) if the Default record is missing.
6. Added `limitActiveApplications()` to `ApplicationTriggerHandler`.
7. Connected the method to the before-insert section of `ApplicationTrigger`.

### How It Works

The application limit is retrieved dynamically from Custom Metadata.

- If a candidate already has the maximum number of active applications, Salesforce blocks the new application.
- Hired and Rejected applications are excluded from the active count.
- The limit can be changed without modifying Apex code.

### Problem I Faced

Initially, the application was saved even though the limit was set to 1.

After checking the Default Custom Metadata record, I discovered that I had entered the values in the wrong fields:

- Max Active Applications was 14.
- Stale After Days was 1.

### How I Fixed It

I corrected the Default record:

- Max Active Applications = 1
- Stale After Days = 14

After correcting the values, the trigger successfully blocked the additional application.

### Testing Results

| Test | Expected Result | Actual Result |
|---|---|---|
| Limit = 1 | Block the second active application | Passed |
| Limit changed to 2 | Allow the second active application | Passed |

The important part was that I changed the Custom Metadata record without changing the Apex code.

### Bonus Challenge

**Why is Custom Metadata better than a constant or Custom Setting?**

- Constants require code changes and redeployment.
- Custom Settings records generally need separate data migration or configuration.
- Custom Metadata records are deployable with the application's metadata.
- Admins can maintain business rules without changing Apex code.

### Key Learnings

- Understanding Custom Metadata Types and records.
- Reading configuration through `getInstance()`.
- Using safe fallback values in Apex.
- Avoiding hard-coded business rules.
- Integrating configurable settings with Apex triggers.

### Conclusion

Today I learned how to make Salesforce business rules configurable using Custom Metadata Types. The biggest takeaway was that business requirements can change without requiring a developer to modify Apex code.

**Next: Day 18/30**

#PermiesIntelliSF30 #Salesforce #Apex #CustomMetadata #SalesforceDevelopment
